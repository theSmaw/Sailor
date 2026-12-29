# Sailor — Testing Checklist

The simulator QA pass that gates every Connect IQ Store submission. Full pass is
~30-45 min of focused work. Any `[ ]` left unchecked blocks submission.

Target device: **fenix847mm** (Fenix 8 47mm AMOLED, 454×454).

Run through the sections in order — later checks assume earlier ones passed.

---

## 1. Setup

- [ ] `git status` clean (no uncommitted debug patches). Note: repo not yet init'd — skip until it is.
- [ ] Fresh build from HEAD: `monkeyc -d fenix847mm -f monkey.jungle -o Sailor-fenix8.prg -y developer_key.der` → **BUILD SUCCESSFUL**, no warnings beyond known ones.
- [ ] Launch the fenix847mm simulator with the built `.prg`.
- [ ] Clear any stale simulator state: delete `$TMPDIR/com.garmin.connectiq/GARMIN/APPS/SETTINGS/*.SET` before first run so property defaults apply.
- [ ] In the sim menu, enable: **Simulation → GPS → Enabled** (with a valid sample position), **Weather → Current Conditions → populate** (temperature, wind, condition), **Heart Rate → a plausible value (e.g. 72)**.

## 2. Visual — active face (awake)

Set sim clock to something with varied minute/hour positions (e.g. 10:37).

- [ ] Navy radial gradient fills the whole dial. No visible banding.
- [ ] Railroad minute track (60 fine ticks) runs the full perimeter.
- [ ] Twelve applied **baton hour markers** on the hour positions (filled white bars).
- [ ] Red **12 o'clock marker** stands out from the other batons.
- [ ] **Dauphine** hour + minute hands render with faceted edges + thin dark outline.
- [ ] **Red second hand** sweeps once per second; **anchor shape** at the tail.
- [ ] Red center cap sits over the hand pivot; hands rotate about its center.
- [ ] Left (9 o'clock) **sub-dial**: recessed ring (soft shadow upper-left → highlight lower-left), red N tick at top, two-tone compass needle, "X kn" label inside.
- [ ] Right (3 o'clock) **sub-dial**: recessed ring (mirrored bevel), green/red trend arrow near top, `HH:MM` time, height value below (e.g. `2.8m` or `9.2ft`).
- [ ] Top left: `▼` / `▲` pressure trend + value + `mb` on one line.
- [ ] Top right: temperature (bare `°`) + weather-condition icon to its right.
- [ ] Above the time: sun-horizon icon with the next sun event time below it.
- [ ] Center: short date (e.g. `WED 27`) just above the large digital time.
- [ ] Below the time: heart icon + HR value side by side, centered.

## 3. Visual — always-on (sleep)

Trigger the sim's sleep mode (**Simulation → Watch Faces → Enable Low Power Mode** or equivalent).

- [ ] Background is solid black.
- [ ] Only lume-green hour + minute **dauphine hands** are drawn — no second hand.
- [ ] Twelve lume-green **5-minute ticks** are visible at the rim.
- [ ] Small lume-green center dot where the hands meet.
- [ ] **No sub-dials, no wordmark, no data fields** are visible.
- [ ] Set sim time stepwise through `:00`, `:14`, `:15`, `:29`, `:30`, `:44`, `:45` — zoom the sim view; the whole frame should sit at a *slightly* different 1 px offset between the 15-min boundaries. Hands + ticks + dot shift together as one unit (no visible jitter, no element drifts relative to another).

## 4. Functional — happy path

- [ ] **Weather + temperature**: set temperature to `20`, verify display shows `20°`.
- [ ] Change condition to **Clear** → sun icon. **Partly Cloudy** → partly-cloud icon. **Rain** → rain icon. **Snow** → snowflake. **Thunderstorms** → storm. **Fog/Hazy** → fog. **Windy** → wind glyph.
- [ ] **Wind bearing**: set to `90°` → needle points right (east). Set to `180°` → points down. Set to `270°` → points left.
- [ ] **Wind speed**: set to `5 m/s` → readout shows `10 kn` (±1 from rounding).
- [ ] **Pressure**: with sensor history populated, the `▲`/`▼` trend arrow and `mb` value render. Confirm no `--` placeholder on a running device.
- [ ] **Heart rate**: set to `72` → center-bottom shows `72` with red heart icon.
- [ ] **GPS fix**: enable sim GPS near a known location (e.g. 51.5074, -0.1278 for London). Sun event time populates within one update cycle. Verify the hour matches a plausible London sunrise/sunset for the sim date.
- [ ] **Date**: center shows short weekday + day (e.g. `WED 27`).

## 5. Tide states (the three glyphs)

Seed `Application.Storage` via the sim's Storage editor or temporary debug write.

- [ ] Payload `{ "high" => {dt, h}, "low" => {dt, h}, "ts" => now }` with future `dt` values → tide sub-dial shows **trend arrow + HH:MM + height**.
- [ ] Payload `{ "error" => "nokey" }` → **key glyph** (hollow bow, shaft, two teeth).
- [ ] Payload `{ "error" => "badkey" }` → **key glyph** (same shape — both actionable).
- [ ] Payload `{ "error" => "quota" }` → **hourglass glyph** (two triangles with caps).
- [ ] Payload `{ "error" => "offline" }` → **wave glyph** (3 stacked wavy lines).
- [ ] No payload at all (fresh install) → **wave glyph**.
- [ ] Payload with both high/low whose `dt` values are *already past* → wave glyph (past extremes correctly filtered).

## 6. Settings UI (Garmin Connect Mobile)

Open **GCM → Watch Faces → Sailor → Settings**. Verify each entry shows its help text under the title.

- [ ] **Stormglass API Key** → prompt starts "Optional — needed only for the tide sub-dial…"
- [ ] **Use Manual Location** → prompt "On = use the lat/lon below. Off = use watch GPS."
- [ ] **Manual Latitude** → prompt mentions "Decimal degrees, e.g. 51.5074 for London…"
- [ ] **Manual Longitude** → prompt mentions "Decimal degrees, e.g. -0.1278 for London…"
- [ ] Enable Use Manual Location, set lat/lon to London, save. Watchface sun-event time changes to London-plausible on next update.

## 7. Units & formats

Toggle device settings via **Simulation → Settings → Watch Settings**.

- [ ] **24h clock**: center time shows `HH:MM` zero-padded (e.g. `13:45`). Sun time + tide time same format.
- [ ] **12h clock**: center shows `H:MM` with no leading zero (e.g. `1:45`). Sun + tide flip too. No AM/PM anywhere.
- [ ] **Midnight edge in 12h**: set clock to `00:30` → shows `12:30`.
- [ ] **Temperature Metric**: shows Celsius value (e.g. `15°`).
- [ ] **Temperature Statute**: shows Fahrenheit value (e.g. `59°` for 15 C).
- [ ] **Elevation Metric**: tide height shows `Xm` (e.g. `2.8m`).
- [ ] **Elevation Statute**: tide height shows `Xft` (e.g. `9.2ft`). Fits inside the sub-dial ring.

## 8. Edge cases

- [ ] **Polar sun — polar night**: Use Manual Location on, lat `78.0`, lon `16.0`, sim date in December. Sun icon shown with **no time text**. No crash.
- [ ] **Polar sun — polar day**: same lat/lon, sim date in June. Same outcome.
- [ ] **HR unavailable**: **Simulation → Heart Rate → Not Available** → HR row shows `--` beside the heart icon. No crash.
- [ ] **Wind bearing 0 vs 360**: set to each — needle renders identically (pointing up). Red N tick unchanged either way.
- [ ] **Past-sunset rollover**: set GPS to London, sim time to `23:30`. Sun event time shown is **tomorrow's sunrise**, not today's past sunset. Confirm by comparing to today's sunrise displayed at e.g. `06:00` — tomorrow's value should be within ~2 min of it.
- [ ] **Year rollover**: set sim date to `Dec 31 23:45`, London coords → tomorrow's sunrise computes correctly for Jan 1 (plausible value, no crash).
- [ ] **No GPS fix**: disable sim GPS, UseManualLocation off → sun time text hidden (icon stays). Tide shows wave glyph.
- [ ] **Unset manual location**: UseManualLocation on, ManualLat `0.0`, ManualLon `0.0` → treated as unset, falls back to GPS / cached fix (not Gulf of Guinea).

## 9. Lifecycle

- [ ] Change a setting in GCM (e.g. toggle Use Manual Location) → watchface reflects the change on the next update tick without reload.
- [ ] Sleep → wake transition: watchface returns to the full active face; no stale always-on artifacts remain.
- [ ] Force a cold start (close + reopen sim) → settings persist; cached GPS fix (if any) survives; tide Storage survives.
- [ ] First launch with no cached tide payload → wave glyph (consistent with the "no data yet" state).

## 10. Known limitations (not bugs — document, don't block)

- A watchface cannot power on the GPS itself. Sun and tide features depend on a recent fix from another app (activity, widget). Expected behavior: fields may be hidden until the next GPS use.
- Tides require a free Stormglass.io API key (user supplies). Without one, the key glyph is **intended** behavior, not a bug.
- Tide fetches only run while the phone is connected (`Communications` needs BLE). Offline wave glyph with no phone is **expected**.
- Always-on 1 px frame shift is below human perception at wrist distance. Not a visual defect.

---

## Memory profile (separate)

Covered by its own task. The TESTING pass just requires "profile was run and peak recorded in CHANGELOG under the current version header" — not a numeric gate here.
