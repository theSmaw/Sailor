import Toybox.Activity;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;

class SailingView extends WatchUi.WatchFace {

    const MS_TO_KNOTS = 1.94384;

    // palette
    const C_WHITE = 0xFFFFFF;
    const C_STEEL = 0x9FB8D0;   // muted nautical blue-grey for labels
    const C_RED = 0xFF2D2D;     // regatta red accent
    const C_TIDE = 0x66C0FF;    // light blue
    const C_DK = 0x335577;

    private var _w as Number = 260;
    private var _h as Number = 260;
    private var _cx as Number = 130;
    private var _cy as Number = 130;
    private var _r as Number = 130;
    private var _bg as BitmapResource?;
    private var _lowPower as Boolean = false;
    private var _s as Float = 1.0; // pixel scale relative to the 260px reference

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        _w = dc.getWidth();
        _h = dc.getHeight();
        _cx = _w / 2;
        _cy = _h / 2;
        _r = (_w < _h ? _w : _h) / 2;
        _s = _w / 260.0;
        _bg = WatchUi.loadResource(Rez.Drawables.DialBg) as BitmapResource;
    }

    function onUpdate(dc as Dc) as Void {
        if (dc has :setAntiAlias) { dc.setAntiAlias(true); }

        // Always-on (low-power) mode, mainly AMOLED: draw a dim, burn-in-safe
        // frame instead of the full bright face (which the system would clamp).
        if (_lowPower) {
            drawAlwaysOn(dc);
            return;
        }

        cacheLocationForBackground();

        drawBackground(dc);
        drawTrack(dc);
        drawSunNext(dc); // sun event (sunrise or sunset) where the wordmark used to be

        drawPressure(dc);
        drawTemp(dc);
        drawWind(dc);
        drawTide(dc);
        drawDateTime(dc);
        drawHeartRate(dc);

        drawHands(dc); // hands + center cap on top
    }

    // night-mode always-on frame: luminescent-green hands + 5-minute ticks on black
    function drawAlwaysOn(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var lume = 0x44FF6E; // luminescent green

        // AMOLED burn-in mitigation: shift the whole frame by 1 px through an
        // 8-position diamond walk, changing every 15 min. No pixel stays lit at
        // the same coordinate for more than 15 min, and the pattern takes 2 h
        // to repeat. Sub-millimeter on a 454 px display -- imperceptible.
        var t = System.getClockTime();
        var bucket = ((t.hour * 60 + t.min) / 15) % 8;
        var shifts = [[0, 0], [1, 0], [1, 1], [0, 1], [-1, 1], [-1, 0], [-1, -1], [0, -1]];
        var cx = _cx + shifts[bucket][0];
        var cy = _cy + shifts[bucket][1];

        // five-minute ticks around the rim
        dc.setColor(lume, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth((3 * _s).toNumber());
        var outer = _r - (4 * _s).toNumber();
        var inner = _r - (15 * _s).toNumber();
        for (var m = 0; m < 60; m += 5) {
            var a = Math.toRadians(m * 6.0);
            var sin = Math.sin(a);
            var cos = Math.cos(a);
            dc.drawLine(cx + outer * sin, cy - outer * cos, cx + inner * sin, cy - inner * cos);
        }

        // hands: lume-filled dauphine outlines inset from the day hand's edge,
        // so it reads as the luminous insert (not the whole hand) glowing.
        var minAngle = t.min * 6.0;
        var hourAngle = (t.hour % 12) * 30.0 + t.min * 0.5;
        drawLumeHand(dc, cx, cy, hourAngle, (_r * 0.50).toNumber(), 5.2 * _s, lume);
        drawLumeHand(dc, cx, cy, minAngle, (_r * 0.76).toNumber(), 3.8 * _s, lume);
        dc.setColor(lume, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, (3 * _s).toNumber());
    }

    // dauphine hand outline filled with a single colour (for the lume night mode)
    function drawLumeHand(dc as Dc, cx as Number, cy as Number, angleDeg as Float, len as Number, halfW as Float, color as Number) as Void {
        var a = Math.toRadians(angleDeg);
        var ux = Math.sin(a);
        var uy = -Math.cos(a);
        var vx = Math.cos(a);
        var vy = Math.sin(a);
        var tipX = cx + ux * len;
        var tipY = cy + uy * len;
        var blX = cx + vx * halfW;
        var blY = cy + vy * halfW;
        var brX = cx - vx * halfW;
        var brY = cy - vy * halfW;
        var tlX = cx - ux * (len * 0.16);
        var tlY = cy - uy * (len * 0.16);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[tipX, tipY], [blX, blY], [tlX, tlY], [brX, brY]]);
    }

    // ---------- dial ----------

    function drawBackground(dc as Dc) as Void {
        // dark navy fill behind, in case the bitmap doesn't cover the whole screen
        dc.setColor(0x021226, 0x021226);
        dc.clear();
        if (_bg != null) {
            if (_bg.getWidth() == _w && _bg.getHeight() == _h) {
                dc.drawBitmap(0, 0, _bg);
            } else {
                dc.drawScaledBitmap(0, 0, _w, _h, _bg);
            }
        }
    }

    // classic chapter ring: fine minute ticks + applied baton hour indices
    function drawTrack(dc as Dc) as Void {
        // fine minute ticks (skip the hour positions, which get batons)
        var mw = (1.4 * _s).toNumber();
        if (mw < 1) { mw = 1; }
        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(mw);
        var mOuter = _r - (4 * _s).toNumber();
        var mInner = _r - (9 * _s).toNumber();
        for (var m = 0; m < 60; m++) {
            if (m % 5 == 0) { continue; }
            var a = Math.toRadians(m * 6.0);
            var sin = Math.sin(a);
            var cos = Math.cos(a);
            dc.drawLine(_cx + mOuter * sin, _cy - mOuter * cos,
                        _cx + mInner * sin, _cy - mInner * cos);
        }

        // applied baton hour indices
        var bOuter = _r - (4 * _s).toNumber();
        var bInner = _r - (17 * _s).toNumber();
        var hw = 2.3 * _s;
        for (var h = 1; h < 12; h++) {
            drawBaton(dc, h * 30.0, bOuter, bInner, hw, C_WHITE);
        }
        // red 12 index (a touch longer and bolder)
        drawBaton(dc, 0.0, bOuter, _r - (19 * _s).toNumber(), 2.7 * _s, C_RED);
    }

    // filled radial baton marker centred on the given angle
    function drawBaton(dc as Dc, angleDeg as Float, rOuter as Number, rInner as Number, hw as Float, color as Number) as Void {
        var a = Math.toRadians(angleDeg);
        var sn = Math.sin(a);
        var cs = Math.cos(a);
        var ox = sn;        // radial unit (outward)
        var oy = -cs;
        var px = cs;        // perpendicular unit
        var py = sn;
        var oX = _cx + ox * rOuter;
        var oY = _cy + oy * rOuter;
        var iX = _cx + ox * rInner;
        var iY = _cy + oy * rInner;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [oX + px * hw, oY + py * hw],
            [oX - px * hw, oY - py * hw],
            [iX - px * hw, iY - py * hw],
            [iX + px * hw, iY + py * hw]
        ]);
    }

    // top-of-dial: sun-on-horizon icon + the next sun event time
    // Next sun event: today's sunrise if before it, today's sunset if between
    // sunrise and sunset, otherwise tomorrow's sunrise.
    function drawSunNext(dc as Dc) as Void {
        // always show the sun icon; only show the time when we have valid data
        drawSunHorizon(dc, _cx, (_h * 0.18).toNumber(), (6 * _s).toNumber());

        var pos = locationDegrees();
        if (pos == null) { return; }
        var lat = pos[0].toFloat();
        var lon = pos[1].toFloat();
        var s = Sun.times(lat, lon);
        var srH = s[:sunrise];
        var ssH = s[:sunset];
        // Polar day / polar night: both values are null together. Keep the
        // icon on screen (drawn above) and skip the time text.
        if (srH == null || ssH == null) { return; }

        var t = System.getClockTime();
        var nowH = t.hour + t.min / 60.0 + t.sec / 3600.0;

        var nextH;
        if (nowH < (srH as Float)) {
            nextH = srH as Float;
        } else if (nowH < (ssH as Float)) {
            nextH = ssH as Float;
        } else {
            // past today's sunset — the next event is tomorrow's sunrise
            var tmrw = Sun.timesFor(lat, lon, 1);
            var tmrwSr = tmrw[:sunrise];
            if (tmrwSr == null) { return; } // polar transition — icon only
            nextH = tmrwSr as Float;
        }
        var timeStr = hourToHHMM(nextH);

        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h * 0.225, Graphics.FONT_XTINY, timeStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ---------- analog hands ----------

    function drawHands(dc as Dc) as Void {
        var t = System.getClockTime();
        var minAngle = t.min * 6.0;
        var hourAngle = (t.hour % 12) * 30.0 + t.min * 0.5;

        // faceted dauphine hands (polished two-tone + thin dark edge)
        drawDauphineHand(dc, hourAngle, (_r * 0.56).toNumber(), 7.5 * _s);
        drawDauphineHand(dc, minAngle, (_r * 0.83).toNumber(), 5.5 * _s);

        // red anchor second hand — only while the watch is active (high power)
        if (!_lowPower) {
            drawSecondHand(dc, t.sec * 6.0);
        }

        // centre cap
        dc.setColor(C_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx, _cy, (5 * _s).toNumber());
        dc.setColor(C_RED, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx, _cy, (3 * _s).toNumber());
    }

    // faceted dauphine hand: light/dark halves split along the axis + thin dark edge
    function drawDauphineHand(dc as Dc, angleDeg as Float, len as Number, halfW as Float) as Void {
        var a = Math.toRadians(angleDeg);
        var ux = Math.sin(a);
        var uy = -Math.cos(a);
        var vx = Math.cos(a);
        var vy = Math.sin(a);

        var tipX = _cx + ux * len;
        var tipY = _cy + uy * len;
        var blX = _cx + vx * halfW;          // widest at the hub
        var blY = _cy + vy * halfW;
        var brX = _cx - vx * halfW;
        var brY = _cy - vy * halfW;
        var tlX = _cx - ux * (len * 0.16);   // small counterweight tail
        var tlY = _cy - uy * (len * 0.16);

        // faceted front: light half + darker half meeting on the tip-hub ridge
        dc.setColor(0xF2F2F2, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[tipX, tipY], [blX, blY], [_cx, _cy]]);
        dc.setColor(0xA8B4C2, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[tipX, tipY], [brX, brY], [_cx, _cy]]);
        // tail
        dc.fillPolygon([[blX, blY], [tlX, tlY], [brX, brY]]);

        // thin dark edge for definition
        var ew = (1.5 * _s).toNumber();
        if (ew < 1) { ew = 1; }
        dc.setColor(0x0A1A28, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(ew);
        dc.drawLine(tipX, tipY, blX, blY);
        dc.drawLine(tipX, tipY, brX, brY);
        dc.drawLine(blX, blY, tlX, tlY);
        dc.drawLine(brX, brY, tlX, tlY);
    }

    // long red second hand with an anchor counterweight at the tail
    function drawSecondHand(dc as Dc, angleDeg as Float) as Void {
        var a = Math.toRadians(angleDeg);
        var ux = Math.sin(a);
        var uy = -Math.cos(a);
        var vx = Math.cos(a);
        var vy = Math.sin(a);
        var tipL = _r * 0.86;
        var tailL = 12.0;

        dc.setColor(C_RED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(_cx - ux * tailL, _cy - uy * tailL, _cx + ux * tipL, _cy + uy * tipL);

        // anchor extends further along the tail (outward = -u)
        drawAnchor(dc, _cx - ux * tailL, _cy - uy * tailL, -ux, -uy, vx, vy);
    }

    // anchor motif at (bx,by); o = outward distance along tail, q = sideways
    function drawAnchor(dc as Dc, bx as Float, by as Float, ox as Float, oy as Float, vx as Float, vy as Float) as Void {
        dc.setColor(C_RED, Graphics.COLOR_TRANSPARENT);

        // ring (shackle)
        dc.setPenWidth(2);
        dc.drawCircle(bx + ox * 5.0, by + oy * 5.0, 4.0);

        // stock (crossbar) just below the ring
        var s1 = ap(bx, by, ox, oy, vx, vy, 11.0, 8.0);
        var s2 = ap(bx, by, ox, oy, vx, vy, 11.0, -8.0);
        dc.drawLine(s1[0], s1[1], s2[0], s2[1]);

        // shank down the centre to the crown
        dc.setPenWidth(3);
        var sh1 = ap(bx, by, ox, oy, vx, vy, 9.0, 0.0);
        var sh2 = ap(bx, by, ox, oy, vx, vy, 28.0, 0.0);
        dc.drawLine(sh1[0], sh1[1], sh2[0], sh2[1]);

        // arms: smooth outer semicircle (centre o=18, radius 10) crown -> fluke tips.
        // Tips stay at o>=18, well below the stock (o=11), so the U doesn't reach the cross.
        var prev = null as Array<Float>?;
        for (var deg = -90; deg <= 90; deg += 12) {
            var th = Math.toRadians(deg.toFloat());
            var o = 18.0 + 10.0 * Math.cos(th);
            var q = 10.0 * Math.sin(th);
            var pt = ap(bx, by, ox, oy, vx, vy, o, q);
            if (prev != null) {
                dc.drawLine(prev[0], prev[1], pt[0], pt[1]);
            }
            prev = pt;
        }

        // flukes: triangular blades at the arm tips, pointing outward (kept below the stock)
        fillTri(dc, bx, by, ox, oy, vx, vy, 18.0, 10.0, 15.0, 15.0, 23.0, 15.0);
        fillTri(dc, bx, by, ox, oy, vx, vy, 18.0, -10.0, 15.0, -15.0, 23.0, -15.0);
    }

    function ap(bx as Float, by as Float, ox as Float, oy as Float, vx as Float, vy as Float, o as Float, q as Float) as Array<Float> {
        return [bx + ox * o + vx * q, by + oy * o + vy * q];
    }

    function fillTri(dc as Dc, bx as Float, by as Float, ox as Float, oy as Float, vx as Float, vy as Float,
                     o1 as Float, q1 as Float, o2 as Float, q2 as Float, o3 as Float, q3 as Float) as Void {
        dc.fillPolygon([
            [bx + ox * o1 + vx * q1, by + oy * o1 + vy * q1],
            [bx + ox * o2 + vx * q2, by + oy * o2 + vy * q2],
            [bx + ox * o3 + vx * q3, by + oy * o3 + vy * q3]
        ]);
    }

    function drawHand(dc as Dc, angleDeg as Float, length as Number, baseW as Number, tipW as Number, color as Number) as Void {
        var a = Math.toRadians(angleDeg);
        var dx = Math.sin(a);
        var dy = -Math.cos(a);
        var px = Math.cos(a);   // perpendicular
        var py = Math.sin(a);
        var tipX = _cx + dx * length;
        var tipY = _cy + dy * length;
        var tailLen = length * 0.14;
        var bx = _cx - dx * tailLen;
        var by = _cy - dy * tailLen;
        var hw = baseW / 2.0;
        var tw = tipW / 2.0;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [bx + px * hw, by + py * hw],
            [tipX + px * tw, tipY + py * tw],
            [tipX - px * tw, tipY - py * tw],
            [bx - px * hw, by - py * hw]
        ]);
    }

    // ---------- data fields ----------

    // wind sub-dial: compass needle + speed inside a ring (9 o'clock)
    function drawWind(dc as Dc) as Void {
        var cx = (_w * 0.265).toNumber();
        var cy = (_h * 0.51).toNumber();
        var r = (_h * 0.13).toNumber();

        var cc = (Toybox has :Weather) ? Weather.getCurrentConditions() : null;
        var bearing = (cc != null) ? cc.windBearing : null;
        var speed = (cc != null) ? cc.windSpeed : null; // m/s

        drawSubdialRing(dc, cx, cy, r, 225.0); // highlight lower-left (outer side)

        // north reference tick (red)
        dc.setColor(C_RED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(cx, cy - r + 1, cx, cy - r + 6);

        if (bearing != null) {
            drawWindVane(dc, cx, cy - (r * 0.20).toNumber(), (r * 0.46).toNumber(), bearing.toFloat());
        }

        var knots = (speed != null) ? (speed * MS_TO_KNOTS).format("%d") : "--";
        dc.setColor(C_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy + (r * 0.55).toNumber(), Graphics.FONT_XTINY, knots + " kn",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // compass needle: red half into the wind, pale half trailing; (cx,cy) = pivot.
    // sin/cos are periodic so 0 and 360 render to the same pixel, and any
    // out-of-range value (e.g. a misbehaving upstream) wraps naturally.
    function drawWindVane(dc as Dc, cx as Number, cy as Number, len as Number, bearing as Float) as Void {
        var b = Math.toRadians(bearing);
        var hx = Math.sin(b);
        var hy = -Math.cos(b);
        var ox = Math.cos(b);   // perpendicular (base width)
        var oy = Math.sin(b);
        var hw = len * 0.24;

        var blx = cx + ox * hw;
        var bly = cy + oy * hw;
        var brx = cx - ox * hw;
        var bry = cy - oy * hw;

        dc.setColor(C_RED, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[cx + hx * len, cy + hy * len], [blx, bly], [brx, bry]]);
        dc.setColor(0xCCCCCC, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[cx - hx * len, cy - hy * len], [blx, bly], [brx, bry]]);
        dc.setColor(C_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, 2);
    }

    // tide sub-dial: state / time / height inside a matching ring (3 o'clock)
    function drawTide(dc as Dc) as Void {
        var cx = (_w * 0.735).toNumber();
        var cy = (_h * 0.51).toNumber();
        var r = (_h * 0.13).toNumber();

        drawSubdialRing(dc, cx, cy, r, 315.0); // highlight lower-right (outer side)

        var hasTide = false;
        var rising = false;
        var timeStr = "";
        var heightStr = "";

        var raw = Application.Storage.getValue("tide");
        if (raw instanceof Lang.Dictionary) {
            var td = raw as Lang.Dictionary;
            var high = td["high"];
            var low = td["low"];
            if (high instanceof Lang.Dictionary || low instanceof Lang.Dictionary) {
                // pick the next FUTURE extreme: skip ones whose dt is in the past,
                // so a high that already happened isn't shown as if upcoming.
                var now = Time.now().value();
                var hd = high as Lang.Dictionary or Null;
                var ld = low as Lang.Dictionary or Null;
                if (hd != null && (hd["dt"] as Number) <= now) { hd = null; }
                if (ld != null && (ld["dt"] as Number) <= now) { ld = null; }
                if (hd != null || ld != null) {
                    var nextIsHigh = true;
                    var nextDt = 0;
                    var nextH = null;
                    if (hd != null && ld != null) {
                        nextIsHigh = ((hd["dt"] as Number) <= (ld["dt"] as Number));
                        nextDt = (nextIsHigh ? hd["dt"] : ld["dt"]) as Number;
                        nextH = nextIsHigh ? hd["h"] : ld["h"];
                    } else if (hd != null) {
                        nextDt = hd["dt"] as Number; nextH = hd["h"];
                    } else {
                        nextIsHigh = false; nextDt = ld["dt"] as Number; nextH = ld["h"];
                    }
                    rising = nextIsHigh;
                    timeStr = hhmm(nextDt);
                    if (nextH != null) {
                        var hM = nextH as Float;
                        var imperial = System.getDeviceSettings().elevationUnits == System.UNIT_STATUTE;
                        heightStr = imperial ? ((hM * 3.28084).format("%.1f") + "ft")
                                             : (hM.format("%.1f") + "m");
                    } else {
                        heightStr = "";
                    }
                    hasTide = true;
                }
            }
        }

        if (hasTide) {
            var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
            // trend arrow: green up = coming in, red down = going out
            drawTrend(dc, cx, (cy - r * 0.56).toNumber(), rising ? 1 : -1);
            dc.setColor(C_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, cy, Graphics.FONT_TINY, timeStr, just);
            // height, a touch smaller so it fits inside the ring
            dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
            var hy = (cy + r * 0.58).toNumber();
            var hvf = null;
            if (Graphics has :getVectorFont) {
                var hsz = (dc.getFontHeight(Graphics.FONT_XTINY) * 0.86).toNumber();
                hvf = Graphics.getVectorFont({ :face => ["RobotoRegular", "RobotoCondensedRegular"], :size => hsz });
            }
            if (hvf != null) {
                dc.drawText(cx, hy, hvf, heightStr, just);
            } else {
                dc.drawText(cx, hy, Graphics.FONT_XTINY, heightStr, just);
            }
        } else {
            // Categorise the no-tide state so the user sees a glyph that matches
            // what they can do about it:
            //   key      -> set / fix their Stormglass key in Garmin Connect Mobile
            //   hourglass-> daily quota hit; auto-refreshes within 24 h
            //   wave     -> transient (offline, no location yet, first launch)
            var err = null;
            if (raw instanceof Lang.Dictionary) {
                var e = (raw as Lang.Dictionary)["error"];
                if (e instanceof Lang.String) { err = e as String; }
            }
            if (err != null && (err.equals("nokey") || err.equals("badkey"))) {
                drawKeyIcon(dc, cx, cy, r);
            } else if (err != null && err.equals("quota")) {
                drawHourglassIcon(dc, cx, cy, r);
            } else {
                drawWaveIcon(dc, cx, cy, r);
            }
        }
    }

    // small old-fashioned key: hollow bow on the left, shaft right, two teeth
    function drawKeyIcon(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        var pw = (2.5 * _s).toNumber();
        if (pw < 2) { pw = 2; }
        dc.setPenWidth(pw);
        var bowCx = cx - (r * 0.30).toNumber();
        var bowR = (r * 0.20).toNumber();
        dc.drawCircle(bowCx, cy, bowR);
        // shaft, from bow edge to the right end
        var shaftEnd = cx + (r * 0.40).toNumber();
        dc.drawLine(bowCx + bowR, cy, shaftEnd, cy);
        // two downward teeth near the shaft end
        var toothLen = (r * 0.14).toNumber();
        var tooth1X = cx + (r * 0.22).toNumber();
        dc.drawLine(tooth1X, cy, tooth1X, cy + toothLen);
        dc.drawLine(shaftEnd, cy, shaftEnd, cy + toothLen);
    }

    // hourglass: top + bottom caps, two triangles meeting at a center waist
    function drawHourglassIcon(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        var pw = (2.5 * _s).toNumber();
        if (pw < 2) { pw = 2; }
        dc.setPenWidth(pw);
        var w = (r * 0.26).toNumber();
        var h = (r * 0.32).toNumber();
        var lx = cx - w;
        var rx = cx + w;
        var ty = cy - h;
        var by = cy + h;
        // top and bottom caps
        dc.drawLine(lx, ty, rx, ty);
        dc.drawLine(lx, by, rx, by);
        // two triangles meeting at the waist
        dc.drawLine(lx, ty, cx, cy);
        dc.drawLine(rx, ty, cx, cy);
        dc.drawLine(cx, cy, lx, by);
        dc.drawLine(cx, cy, rx, by);
    }

    // stacked wavy lines (a "sea/waves" glyph) shown when tide data is unavailable
    function drawWaveIcon(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        var pw = (2.5 * _s).toNumber();
        if (pw < 2) { pw = 2; }
        dc.setPenWidth(pw);
        var halfW = r * 0.52;
        var amp = r * 0.13;
        var nseg = 16;
        var dx = (halfW * 2.0) / nseg;
        var rows = [-(r * 0.27), 0.0, r * 0.27];
        for (var ri = 0; ri < rows.size(); ri++) {
            var yoff = rows[ri];
            var prevX = 0.0;
            var prevY = 0.0;
            var have = false;
            for (var i = 0; i <= nseg; i++) {
                var x = -halfW + dx * i;
                var y = cy + yoff + amp * Math.sin((x / halfW) * Math.PI * 2.0);
                var px = cx + x;
                if (have) {
                    dc.drawLine(prevX, prevY, px, y);
                }
                prevX = px;
                prevY = y;
                have = true;
            }
        }
    }

    // sub-dial ring drawn as a soft graded bevel: shadow on the upper-left
    // fading to a highlight on the lower-right -> reads as a recessed rim.
    // lightDeg = angle of the rim highlight peak (drawArc degrees: 0=3o'clock,
    // CCW). Point it at the OUTER, darker side of the gradient so the recess reads.
    function drawSubdialRing(dc as Dc, cx as Number, cy as Number, r as Number, lightDeg as Float) as Void {
        dc.setPenWidth((2 * _s).toNumber());
        var step = 12;
        for (var deg = 0; deg < 360; deg += step) {
            var f = Math.cos(Math.toRadians(deg + step / 2.0 - lightDeg));
            var col = lerpColor(0x32414F, 0x8AA2BA, (f + 1.0) / 2.0);
            dc.setColor(col, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, r, Graphics.ARC_COUNTER_CLOCKWISE, deg, deg + step);
        }
    }

    function lerpColor(a as Number, b as Number, t as Float) as Number {
        var r = (((a >> 16) & 0xFF) + (((b >> 16) & 0xFF) - ((a >> 16) & 0xFF)) * t).toNumber();
        var g = (((a >> 8) & 0xFF) + (((b >> 8) & 0xFF) - ((a >> 8) & 0xFF)) * t).toNumber();
        var bl = ((a & 0xFF) + ((b & 0xFF) - (a & 0xFF)) * t).toNumber();
        return (r << 16) | (g << 8) | bl;
    }

    // date + small digital time, lower centre
    function drawDateTime(dc as Dc) as Void {
        var info = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var dateStr = Lang.format("$1$ $2$", [
            (info.day_of_week as String).toUpper(),
            info.day.format("%d")
        ]);
        var t = System.getClockTime();
        var timeStr = formatHourMinute(t.hour, t.min);

        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, (_h * 0.63).toNumber() + 2, Graphics.FONT_XTINY, dateStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(C_WHITE, Graphics.COLOR_TRANSPARENT);
        var ty = (_h * 0.745).toNumber() + 2;
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        // same Roboto family as the rest of the text (SAILOR, data), sized up
        var vf = null;
        if (Graphics has :getVectorFont) {
            var sz = (dc.getFontHeight(Graphics.FONT_NUMBER_MILD) * 0.76).toNumber();
            vf = Graphics.getVectorFont({ :face => ["RobotoRegular", "RobotoCondensedRegular"], :size => sz });
        }
        if (vf != null) {
            dc.drawText(_cx, ty, vf, timeStr, just);
        } else {
            dc.drawText(_cx, ty, Graphics.FONT_NUMBER_MILD, timeStr, just);
        }
    }

    // heart icon + heart rate readout, on a single line below the time
    function drawHeartRate(dc as Dc) as Void {
        // currentHeartRate is null when the sensor can't read (watch off wrist,
        // disabled, pre-first-reading). We always draw the icon and fall back
        // to "--" so the UI has a stable layout.
        var info = Activity.getActivityInfo();
        var hr = (info != null) ? info.currentHeartRate : null;
        var str = (hr != null) ? hr.format("%d") : "--";

        var y = (_h * 0.84).toNumber() + 12;
        var h = (10 * _s).toNumber();
        var iconW = (h * 1.24).toNumber();
        var gap = (5 * _s).toNumber();
        var tw = dc.getTextWidthInPixels(str, Graphics.FONT_XTINY);
        var sx = _cx - (iconW + gap + tw) / 2;

        drawHeart(dc, sx + iconW / 2, y, h, C_RED);
        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx + iconW + gap, y, Graphics.FONT_XTINY, str,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // simple heart shape: two lobes (circles) + a triangle pointing down
    function drawHeart(dc as Dc, cx as Number, cy as Number, h as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var r = (h * 0.36).toNumber();
        var ox = (h * 0.32).toNumber();
        var oy = (h * 0.18).toNumber();
        dc.fillCircle(cx - ox, cy - oy, r);
        dc.fillCircle(cx + ox, cy - oy, r);
        dc.fillPolygon([
            [cx - h * 0.62, cy + h * 0.05],
            [cx + h * 0.62, cy + h * 0.05],
            [cx, cy + h * 0.58]
        ]);
    }

    // temperature + weather icon, upper-right
    function drawTemp(dc as Dc) as Void {
        var cc = (Toybox has :Weather) ? Weather.getCurrentConditions() : null;
        if (cc == null || cc.temperature == null) { return; }
        var x = (_w * 0.70).toNumber();
        var y = (_h * 0.305).toNumber();
        // Weather API always returns Celsius; convert for devices set to Fahrenheit.
        var tempC = cc.temperature as Number;
        var useF = System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE;
        var tempVal = useF ? (tempC * 9 / 5 + 32) : tempC;
        var tempStr = tempVal.format("%d") + "°";
        var tw = dc.getTextWidthInPixels(tempStr, Graphics.FONT_TINY);
        var k = dc.getFontHeight(Graphics.FONT_TINY) / 22.0; // icon ~ text height
        var iconW = (22 * k).toNumber();
        var gap = (6 * _s).toNumber();
        var sx = x - (tw + gap + iconW) / 2;
        dc.setColor(C_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx, y, Graphics.FONT_TINY, tempStr,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        drawWeatherIcon(dc, sx + tw + gap + iconW / 2, y, cc.condition, k);
    }

    // barometric pressure + trend, upper-left
    function drawPressure(dc as Dc) as Void {
        var x = (_w * 0.30).toNumber();
        var y = (_h * 0.305).toNumber();

        var data = getPressure();
        var hpa = data[0];
        var trend = data[1] as Number;

        var str = (hpa != null) ? (hpa as Float).format("%d") : "--";
        dc.setColor(C_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, Graphics.FONT_TINY, str,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        var tw = dc.getTextWidthInPixels(str, Graphics.FONT_TINY);
        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + tw / 2 + (4 * _s).toNumber(), y, Graphics.FONT_XTINY, "mb",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        if (trend != 0 && hpa != null) {
            drawTrend(dc, x - tw / 2 - (9 * _s).toNumber(), y, trend);
        }
    }


    // half-sun resting on a horizon line, with rays
    function drawSunHorizon(dc as Dc, sx as Number, sy as Number, rr as Number) as Void {
        // rays
        dc.setColor(0xFFAA00, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawLine(sx, sy - rr - 2, sx, sy - rr - 5);
        dc.drawLine(sx - rr - 1, sy - rr + 2, sx - rr - 3, sy - rr);
        dc.drawLine(sx + rr + 1, sy - rr + 2, sx + rr + 3, sy - rr);

        // half-sun dome (flat side on the horizon)
        dc.fillPolygon([
            [sx + rr, sy],
            [sx + rr * 0.87, sy - rr * 0.5],
            [sx + rr * 0.5, sy - rr * 0.87],
            [sx, sy - rr],
            [sx - rr * 0.5, sy - rr * 0.87],
            [sx - rr * 0.87, sy - rr * 0.5],
            [sx - rr, sy]
        ]);

        // horizon line
        dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawLine(sx - rr - 4, sy, sx + rr + 4, sy);
    }

    // ---------- data helpers ----------

    function getPressure() as Array {
        var hpa = null;
        var trend = 0;

        // current reading: live barometer (available even when history is empty)
        var info = Activity.getActivityInfo();
        if (info != null && info.ambientPressure != null) {
            hpa = info.ambientPressure / 100.0;
        }

        // trend (and a fallback value) from the pressure history
        if ((Toybox has :SensorHistory) && (SensorHistory has :getPressureHistory)) {
            var iter = SensorHistory.getPressureHistory({
                :period => new Time.Duration(3 * 60 * 60),
                :order => SensorHistory.ORDER_NEWEST_FIRST
            });
            if (iter != null) {
                var newest = iter.next();
                var oldest = newest;
                var s = iter.next();
                while (s != null) {
                    if (s.data != null) { oldest = s; }
                    s = iter.next();
                }
                if (newest != null && newest.data != null) {
                    if (hpa == null) { hpa = newest.data / 100.0; }
                    if (oldest != null && oldest.data != null) {
                        var d = (newest.data - oldest.data) / 100.0;
                        if (d > 0.5) { trend = 1; } else if (d < -0.5) { trend = -1; }
                    }
                }
            }
        }
        return [hpa, trend];
    }

    function drawTrend(dc as Dc, cx as Number, cy as Number, dir as Number) as Void {
        var s = (6 * _s).toNumber();
        if (dir > 0) {
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx, cy - s], [cx - s, cy + s], [cx + s, cy + s]]);
        } else {
            dc.setColor(C_RED, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx, cy + s], [cx - s, cy - s], [cx + s, cy - s]]);
        }
    }

    // --- weather icons (drawn with primitives, ~22px, centred at cx,cy) ---

    function weatherCat(c as Number or Null) as Symbol {
        if (c == null) { return :cloud; }
        if (c == Weather.CONDITION_CLEAR) { return :sun; }
        if (c == Weather.CONDITION_PARTLY_CLOUDY) { return :partly; }
        if (c == Weather.CONDITION_RAIN || c == Weather.CONDITION_LIGHT_RAIN
                || c == Weather.CONDITION_HEAVY_RAIN || c == Weather.CONDITION_SHOWERS
                || c == Weather.CONDITION_DRIZZLE) { return :rain; }
        if (c == Weather.CONDITION_SNOW) { return :snow; }
        if (c == Weather.CONDITION_THUNDERSTORMS) { return :storm; }
        if (c == Weather.CONDITION_FOG || c == Weather.CONDITION_HAZY) { return :fog; }
        if (c == Weather.CONDITION_WINDY) { return :wind; }
        return :cloud; // mostly/fully cloudy and anything else
    }

    function drawWeatherIcon(dc as Dc, cx as Number, cy as Number, c as Number or Null, k as Float) as Void {
        var cat = weatherCat(c);
        var pw = (2 * k).toNumber();
        if (pw < 2) { pw = 2; }
        if (cat == :sun) {
            drawSunIcon(dc, cx, cy, (6 * k).toNumber());
        } else if (cat == :partly) {
            drawSunIcon(dc, cx - (5 * k).toNumber(), cy - (5 * k).toNumber(), (4 * k).toNumber());
            drawCloudShape(dc, cx + (2 * k).toNumber(), cy + (3 * k).toNumber(), 0xDDDDDD, k);
        } else if (cat == :rain) {
            drawCloudShape(dc, cx, cy - (2 * k).toNumber(), 0xCCCCCC, k);
            dc.setColor(C_TIDE, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(pw);
            dc.drawLine(cx - (5 * k).toNumber(), cy + (6 * k).toNumber(), cx - (7 * k).toNumber(), cy + (11 * k).toNumber());
            dc.drawLine(cx, cy + (6 * k).toNumber(), cx - (2 * k).toNumber(), cy + (11 * k).toNumber());
            dc.drawLine(cx + (5 * k).toNumber(), cy + (6 * k).toNumber(), cx + (3 * k).toNumber(), cy + (11 * k).toNumber());
        } else if (cat == :snow) {
            drawCloudShape(dc, cx, cy - (2 * k).toNumber(), 0xDDDDDD, k);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx - (5 * k).toNumber(), cy + (9 * k).toNumber(), (2 * k).toNumber());
            dc.fillCircle(cx, cy + (10 * k).toNumber(), (2 * k).toNumber());
            dc.fillCircle(cx + (5 * k).toNumber(), cy + (9 * k).toNumber(), (2 * k).toNumber());
        } else if (cat == :storm) {
            drawCloudShape(dc, cx, cy - (2 * k).toNumber(), 0xBBBBBB, k);
            dc.setColor(0xFFDD33, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([
                [cx + (1 * k).toNumber(), cy + (4 * k).toNumber()], [cx - (4 * k).toNumber(), cy + (10 * k).toNumber()], [cx - (1 * k).toNumber(), cy + (10 * k).toNumber()],
                [cx - (3 * k).toNumber(), cy + (15 * k).toNumber()], [cx + (5 * k).toNumber(), cy + (7 * k).toNumber()], [cx + (1 * k).toNumber(), cy + (7 * k).toNumber()]
            ]);
        } else if (cat == :fog) {
            dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(pw);
            dc.drawLine(cx - (9 * k).toNumber(), cy - (5 * k).toNumber(), cx + (9 * k).toNumber(), cy - (5 * k).toNumber());
            dc.drawLine(cx - (9 * k).toNumber(), cy, cx + (9 * k).toNumber(), cy);
            dc.drawLine(cx - (9 * k).toNumber(), cy + (5 * k).toNumber(), cx + (9 * k).toNumber(), cy + (5 * k).toNumber());
            dc.drawLine(cx - (9 * k).toNumber(), cy + (10 * k).toNumber(), cx + (6 * k).toNumber(), cy + (10 * k).toNumber());
        } else if (cat == :wind) {
            dc.setColor(C_STEEL, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(pw);
            dc.drawLine(cx - (9 * k).toNumber(), cy - (4 * k).toNumber(), cx + (5 * k).toNumber(), cy - (4 * k).toNumber());
            dc.drawLine(cx + (5 * k).toNumber(), cy - (4 * k).toNumber(), cx + (7 * k).toNumber(), cy - (7 * k).toNumber());
            dc.drawLine(cx - (9 * k).toNumber(), cy + (3 * k).toNumber(), cx + (7 * k).toNumber(), cy + (3 * k).toNumber());
            dc.drawLine(cx + (7 * k).toNumber(), cy + (3 * k).toNumber(), cx + (9 * k).toNumber(), cy);
        } else {
            drawCloudShape(dc, cx, cy, 0xDDDDDD, k);
        }
    }

    function drawSunIcon(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        dc.setColor(0xFFAA00, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);
        var pw = (r * 0.35).toNumber();
        if (pw < 2) { pw = 2; }
        dc.setPenWidth(pw);
        for (var i = 0; i < 8; i++) {
            var a = Math.toRadians(i * 45.0);
            var ca = Math.cos(a);
            var sa = Math.sin(a);
            dc.drawLine(cx + (r * 1.35) * ca, cy + (r * 1.35) * sa, cx + (r * 1.95) * ca, cy + (r * 1.95) * sa);
        }
    }

    function drawCloudShape(dc as Dc, cx as Number, cy as Number, color as Number, k as Float) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - (5 * k).toNumber(), cy + (1 * k).toNumber(), (4 * k).toNumber());
        dc.fillCircle(cx + (5 * k).toNumber(), cy + (1 * k).toNumber(), (4 * k).toNumber());
        dc.fillCircle(cx, cy - (3 * k).toNumber(), (5 * k).toNumber());
        dc.fillRectangle(cx - (6 * k).toNumber(), cy + (1 * k).toNumber(), (12 * k).toNumber(), (4 * k).toNumber());
    }

    function hhmm(epochSec as Number) as String {
        var info = Gregorian.info(new Time.Moment(epochSec), Time.FORMAT_SHORT);
        return formatHourMinute(info.hour, info.min);
    }

    function hourToHHMM(h as Float) as String {
        var hh = h.toNumber();
        var mm = ((h - hh) * 60.0).toNumber();
        if (mm >= 60) { mm = 0; hh = (hh + 1) % 24; }
        return formatHourMinute(hh, mm);
    }

    // Formats hour/minute honouring the device's 12h/24h setting. 24h uses
    // HH:MM with zero-padded hours; 12h uses H:MM with no leading zero and
    // 0 -> 12 conversion. No AM/PM (the hour hand disambiguates).
    function formatHourMinute(h as Number, m as Number) as String {
        if (System.getDeviceSettings().is24Hour) {
            return Lang.format("$1$:$2$", [h.format("%02d"), m.format("%02d")]);
        }
        var h12 = h % 12;
        if (h12 == 0) { h12 = 12; }
        return Lang.format("$1$:$2$", [h12.format("%d"), m.format("%02d")]);
    }

    function locationDegrees() as Array<Double> or Null {
        if (Application.Properties.getValue("UseManualLocation")) {
            var mLat = Application.Properties.getValue("ManualLat").toDouble();
            var mLon = Application.Properties.getValue("ManualLon").toDouble();
            // 0.0, 0.0 is the "unset" default — fall through to GPS rather than
            // serve Gulf of Guinea data.
            if (mLat != 0.0 || mLon != 0.0) {
                return [mLat, mLon];
            }
        }
        // Prefer the live GPS fix, but fall back to the last cached fix so the
        // sun field (and tide) keep working between fresh fixes.
        var d = gpsDegrees();
        if (d != null) { return d; }
        var lat = Application.Storage.getValue("lat");
        var lon = Application.Storage.getValue("lon");
        if (lat != null && lon != null) {
            return [(lat as Numeric).toDouble(), (lon as Numeric).toDouble()];
        }
        return null;
    }

    function gpsDegrees() as Array<Double> or Null {
        var info = Position.getInfo();
        if (info == null || info.position == null
                || info.accuracy == Position.QUALITY_NOT_AVAILABLE) {
            return null;
        }
        var d = info.position.toDegrees();
        if (d[0] == 0.0 && d[1] == 0.0) { return null; }
        return d;
    }

    function cacheLocationForBackground() as Void {
        if (Application.Properties.getValue("UseManualLocation")) { return; }
        var d = gpsDegrees();
        if (d != null) {
            Application.Storage.setValue("lat", d[0]);
            Application.Storage.setValue("lon", d[1]);
        }
    }

    function onEnterSleep() as Void {
        _lowPower = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _lowPower = false;
        WatchUi.requestUpdate();
    }
}
