import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Sunrise/sunset times via the classic "Sunrise/Sunset Algorithm"
// (Almanac for Computers, 1990). All angles in degrees.
module Sun {

    const ZENITH = 90.833; // official sunrise/sunset

    function sind(d as Float) as Float { return Math.sin(Math.toRadians(d)); }
    function cosd(d as Float) as Float { return Math.cos(Math.toRadians(d)); }
    function tand(d as Float) as Float { return Math.tan(Math.toRadians(d)); }
    function asind(x as Float) as Float { return Math.toDegrees(Math.asin(x)); }
    function acosd(x as Float) as Float { return Math.toDegrees(Math.acos(x)); }
    function atand(x as Float) as Float { return Math.toDegrees(Math.atan(x)); }

    function norm(v as Float, max as Float) as Float {
        while (v < 0.0) { v += max; }
        while (v >= max) { v -= max; }
        return v;
    }

    function isLeap(y as Number) as Boolean {
        return ((y % 4 == 0) && (y % 100 != 0)) || (y % 400 == 0);
    }

    function dayOfYear(year as Number, month as Number, day as Number) as Number {
        var cum = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
        var d = cum[month - 1] + day;
        if (month > 2 && isLeap(year)) { d += 1; }
        return d;
    }

    // returns local hour-of-day as Float, or null if sun never rises/sets
    function event(lat as Float, lon as Float, doy as Number, offsetHours as Float, rising as Boolean) as Float or Null {
        var lngHour = lon / 15.0;
        var t;
        if (rising) { t = doy + ((6.0 - lngHour) / 24.0); }
        else { t = doy + ((18.0 - lngHour) / 24.0); }

        var m = (0.9856 * t) - 3.289;
        var l = m + (1.916 * sind(m)) + (0.020 * sind(2.0 * m)) + 282.634;
        l = norm(l, 360.0);

        var ra = atand(0.91764 * tand(l));
        ra = norm(ra, 360.0);
        var lQuad = (l / 90.0).toNumber() * 90.0;
        var raQuad = (ra / 90.0).toNumber() * 90.0;
        ra = ra + (lQuad - raQuad);
        ra = ra / 15.0;

        var sinDec = 0.39782 * sind(l);
        var cosDec = cosd(asind(sinDec));

        var cosH = (cosd(ZENITH) - (sinDec * sind(lat))) / (cosDec * cosd(lat));
        // cosH > 1 at polar night (sun never rises), < -1 at polar day (sun
        // never sets). Either way there's no horizon crossing today, so the
        // consumer gets a null for both sunrise and sunset.
        if (cosH > 1.0 || cosH < -1.0) { return null; }

        var h;
        if (rising) { h = 360.0 - acosd(cosH); }
        else { h = acosd(cosH); }
        h = h / 15.0;

        var localMeanTime = h + ra - (0.06571 * t) - 6.622;
        var ut = norm(localMeanTime - lngHour, 24.0);
        return norm(ut + offsetHours, 24.0);
    }

    // returns { :sunrise => Float|null, :sunset => Float|null } in local hours
    function times(lat as Float, lon as Float) as Dictionary {
        return timesFor(lat, lon, 0);
    }

    // As times() but for N days from today (negative for past, positive for future).
    // The event() algorithm treats doy as continuous, so values beyond 365/366 just
    // keep marching into next year via the internal norm() modulus — no explicit
    // year-wrap handling is needed.
    function timesFor(lat as Float, lon as Float, dayOffset as Number) as Dictionary {
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var doy = dayOfYear(info.year, info.month, info.day) + dayOffset;
        var offset = System.getClockTime().timeZoneOffset / 3600.0;
        return {
            :sunrise => event(lat, lon, doy, offset, true),
            :sunset => event(lat, lon, doy, offset, false)
        };
    }
}
