# Changelog

All notable changes to the Sailor watchface.

## [Unreleased]

### Added
- AMOLED burn-in pixel-shift on the always-on frame — 1 px rigid-body offset cycling through 8 positions every 15 min (sub-perceptible, satisfies Connect IQ AMOLED review).
- Distinct tide-sub-dial glyphs for the three error states: key (set / fix your Stormglass API key), hourglass (daily quota hit, auto-refreshes), wave (transient — offline, no location yet, first launch).

### Changed
### Fixed
- Sun event and tide times now honour the device's 12-hour setting (previously always 24h). 12h formatting drops the leading zero from the hour (e.g. "7:30" not "07:30"); 24h unchanged. Center time is unified onto the same helper.
- The Stormglass API Key setting in Garmin Connect Mobile now shows its help text — previously the prompt string was defined but not wired, so users saw only the title.
- Use Manual Location, Manual Latitude, and Manual Longitude settings now show help text (format, example coordinates, and sign convention).
- Tide height now honours the device's elevation-units setting — statute devices see feet (e.g. `9.2ft`), metric devices see meters (e.g. `2.8m`).

### Assets
- Branded launcher icon: Material Symbols Outlined ⚓ Anchor (Google, Apache 2.0) composited white over the dial-navy radial gradient. 40×40 device launcher + 1024×1024 store listing.
- Temperature now honours the device's Celsius/Fahrenheit setting (previously always showed the Celsius number regardless). Fahrenheit devices now see the converted value.
- Sun event time now rolls over correctly: between today's sunset and midnight, we show *tomorrow's* sunrise instead of today's past sunset.

## [1.0.0] — 2026-12-31

Initial public release. Approved by Garmin < 24 h after submission. Live at <https://apps.garmin.com/en-US/apps/85b589dc-5ef4-4482-8375-9f3b1d88d455>.

### Features
- Classic analog dial over a dithered navy gradient with railroad minute track and applied baton hour markers.
- Dauphine hour + minute hands; red second hand with an anchor on its tail.
- Live wind compass needle (knots + direction) in a recessed sub-dial at 9 o'clock.
- Tide sub-dial at 3 o'clock — green up arrow when the tide is rising, red down arrow when falling, next extreme time + height.
- Barometric pressure with green/red trend arrow (mb) at top-left.
- Temperature + weather-condition icon at top-right.
- Next sun event (sunrise or sunset) above the time.
- Live heart rate below the time.
- AMOLED always-on night mode: lume-green dauphine hands + 5-minute ticks on black.

### Data sources
- Wind + weather + temperature: `Toybox.Weather` (Garmin's weather, synced from the phone).
- Pressure + trend: on-device barometer via `SensorHistory` with an `Activity.getActivityInfo().ambientPressure` fallback.
- Tides: Stormglass.io — users supply their own free API key via Garmin Connect Mobile (optional; without one the tide sub-dial shows a wave glyph).
- Sun times: on-device Sunrise/Sunset Algorithm using the watch's last GPS fix.
- Heart rate: on-device optical sensor.

### Platform
- Garmin Fenix 8 47mm AMOLED (`fenix847mm`) only. Other Fenix 8 variants planned for v1.1.

### Build footprint — regression baseline (fenix847mm)

Captured from `monkeyc --build-stats`. Future releases should match or beat these.

| | Code | Data |
|---|---|---|
| Foreground | 15,031 B | 2,061 B |
| Background | 1,498 B | 725 B |

- Total PRG size (with resources): **342,492 B** (~334 KB). Dominated by `dial_bg.png`.
- Runtime heap peak: **22.6 / 123.8 KB (~18% of budget)** — measured on the CIQ 9.1.0 simulator with weather, wind, pressure, HR null and tide error=noloc. No observed growth over the capture window; stable at the baseline.

### Known limitations
- A watchface cannot power on the GPS — sun and tide features need a recent GPS fix from any other on-watch use (activity, widget, etc.).
- Tides require a free Stormglass.io key and will only refresh while the phone is connected.
