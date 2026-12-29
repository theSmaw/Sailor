import Toybox.Application;
import Toybox.Background;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

// Fetches tide extremes in the background and hands a compact next-high /
// next-low summary back to the app. Hybrid routing: if the user has pasted
// a Stormglass key in settings we hit api.stormglass.io directly (power-user
// path, no proxy involvement). Otherwise we go through our Cloudflare Worker
// proxy, which caches by rounded location grid so the shared upstream key
// stays well within quota.
(:background)
class TideServiceDelegate extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    // Cloudflare Worker proxy URL. Filled in once the Worker is deployed.
    // Empty string means "no proxy configured" — in that case the watchface
    // falls back to requiring a per-user Stormglass key.
    const PROXY_URL = "";

    function onTemporalEvent() as Void {
        var lat = null;
        var lon = null;
        if (Application.Properties.getValue("UseManualLocation")) {
            var mLat = Application.Properties.getValue("ManualLat");
            var mLon = Application.Properties.getValue("ManualLon");
            // ignore the unset (0.0, 0.0) default and fall through
            if (mLat != null && mLon != null && !(mLat == 0.0 && mLon == 0.0)) {
                lat = mLat;
                lon = mLon;
            }
        }
        if (lat == null || lon == null) {
            lat = Application.Storage.getValue("lat");
            lon = Application.Storage.getValue("lon");
        }
        // no real location -> don't fetch (the view shows the wave glyph)
        if (lat == null || lon == null) {
            Background.exit({ "error" => "noloc" });
            return;
        }

        var userKey = Application.Properties.getValue("StormglassApiKey");
        var hasUserKey = (userKey != null) && ((userKey as String).length() > 0);
        var hasProxy = (PROXY_URL != null) && (PROXY_URL.length() > 0);
        if (!hasUserKey && !hasProxy) {
            Background.exit({ "error" => "nokey" });
            return;
        }

        var now = Time.now().value();
        var url;
        var params;
        var options;
        if (hasUserKey) {
            url = "https://api.stormglass.io/v2/tide/extremes/point";
            params = {
                "lat" => lat,
                "lng" => lon,
                "start" => now,
                "end" => now + 129600 // 1.5 days
            };
            options = {
                :method => Communications.HTTP_REQUEST_METHOD_GET,
                :headers => { "Authorization" => userKey },
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
            };
        } else {
            // Proxy picks the time window + caches server-side.
            url = PROXY_URL;
            params = {
                "lat" => lat,
                "lng" => lon
            };
            options = {
                :method => Communications.HTTP_REQUEST_METHOD_GET,
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
            };
        }
        Communications.makeWebRequest(url, params, options, method(:onReceive));
    }

    function onReceive(responseCode as Number, data as Dictionary or String or Null) as Void {
        if (responseCode != 200 || !(data instanceof Lang.Dictionary)) {
            var msg;
            if (responseCode == -104) {
                msg = "offline";          // no phone/internet link
            } else if (responseCode == 401) {
                msg = "badkey";           // Stormglass rejected the key
            } else if (responseCode == 402 || responseCode == 429) {
                msg = "quota";            // Stormglass daily limit hit
            } else {
                msg = "err " + responseCode;
            }
            Background.exit({ "error" => msg });
            return;
        }

        var now = Time.now().value();
        var extremes = data["data"];
        var nextHigh = null;
        var nextLow = null;
        if (extremes instanceof Lang.Array) {
            for (var i = 0; i < extremes.size(); i++) {
                var e = extremes[i] as Dictionary;
                var type = e["type"];        // "high" | "low"
                var dt = parseIsoToEpoch(e["time"] as String);
                if (dt < now) { continue; } // skip extremes already passed
                if (type.equals("high") && nextHigh == null) {
                    nextHigh = { "dt" => dt, "h" => e["height"] };
                } else if (type.equals("low") && nextLow == null) {
                    nextLow = { "dt" => dt, "h" => e["height"] };
                }
                if (nextHigh != null && nextLow != null) { break; }
            }
        }

        Background.exit({
            "high" => nextHigh,
            "low" => nextLow,
            "ts" => Time.now().value()
        });
    }

    // "2026-05-26T14:32:00+00:00" (UTC) -> unix epoch seconds
    function parseIsoToEpoch(s as String) as Number {
        var year = s.substring(0, 4).toNumber();
        var month = s.substring(5, 7).toNumber();
        var day = s.substring(8, 10).toNumber();
        var hour = s.substring(11, 13).toNumber();
        var min = s.substring(14, 16).toNumber();
        var sec = s.substring(17, 19).toNumber();
        return daysFromCivil(year, month, day) * 86400 + hour * 3600 + min * 60 + sec;
    }

    // days since 1970-01-01 (Howard Hinnant's algorithm, integer math)
    function daysFromCivil(y as Number, m as Number, d as Number) as Number {
        y -= (m <= 2) ? 1 : 0;
        var era = (y >= 0 ? y : y - 399) / 400;
        var yoe = y - era * 400;
        var doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) / 5 + d - 1;
        var doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
        return era * 146097 + doe - 719468;
    }
}
