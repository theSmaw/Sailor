# Sailor — Connect IQ Store Listing

Ready-to-paste copy for every field on the Connect IQ developer portal.
v1.0, drafted 2026-12-28.

---

## Placeholders to fill in before submission

| Field | Status | Fill with |
|---|---|---|
| `<WEBSITE_URL>` | TODO | GitHub repo or project page (optional field on the portal). |
| `<SUPPORT_URL>` | TODO (task #17 — fill once repo created) | `https://github.com/theSmaw/sailor/blob/main/SUPPORT.md` once the repo exists. |
| `<PRIVACY_URL>` | TODO | Public HTTPS URL of `PRIVACY.md` once GitHub Pages is live. |

Donation link is **not** included in v1.0 per the decision in PUBLISHING.md §6. Keep it in the GitHub README; revisit for v1.1.

---

## App Name

```
Sailor
```

## Short description / Tagline

(Target ≤ 80 chars; the portal uses this on search cards.)

```
A classic sailing watchface — wind, tide, pressure, and sun on one dial.
```

Alt (shorter, 56 chars):

```
Classic sailor's watchface — wind, tide, pressure, sun.
```

## Long description

```
Sailor is a watchface for people who sail. It puts the data you glance
at on deck — wind, tide, barometric pressure, next sun event, and the
weather — onto a classic analog dial.

What's on the face
• Analog dauphine hour and minute hands over a railroad minute track.
• Red second hand with an anchor on the tail.
• Wind compass at 9 o'clock — a needle that points into the wind, with
  wind speed in knots.
• Tide sub-dial at 3 o'clock — green up arrow when the tide is rising,
  red down arrow when falling, with the next extreme time and height.
• Barometric pressure (mb) with a green/red trend arrow at top-left.
• Temperature with a weather-condition icon at top-right.
• Next sunrise or sunset above the time.
• Live heart rate below the time.
• AMOLED always-on night mode: lume-green hands and five-minute ticks
  on black, with a sub-perceptible pixel shift that protects the panel
  from burn-in.

Tides — optional, free, opt-in
The tide sub-dial uses stormglass.io. Add your own free API key once in
Garmin Connect Mobile (Watch → Sailor → Settings → Stormglass API Key)
and the sub-dial will populate at your current location. Until you do,
the tide dial shows a small wave glyph; everything else on the face
works without any setup.

Data sources, briefly
Wind, weather, and temperature come from Garmin's own weather service
(synced via your phone). Pressure is read from the watch's on-device
barometer. Sunrise and sunset are computed on the watch from your last
GPS fix. Heart rate is from the optical sensor. Tides are the only
thing that calls out to the internet, and only to stormglass.io.

Units
Wind is in knots (the sailing standard). Temperature and tide height
honour your watch's unit setting. Time honours your 12/24-hour setting.

Compatibility
Garmin Fenix 8 47mm AMOLED (fenix847mm) for v1.0. Other Fenix 8 variants
are planned once v1.0 has settled.

Known limitations
A watchface cannot power the GPS itself. Sun and tide features use the
most recent GPS fix taken by any other on-watch use (an activity,
widget, or the Garmin weather sync). Tides refresh while your phone is
connected.

Privacy
Sailor runs on your watch. The only off-device call is to stormglass.io
with your own key when the tide refresh runs (roughly every six hours).
Full details at <PRIVACY_URL>.

Credits
Launcher icon uses the Material Symbols Outlined anchor glyph from
Google's Material Design Icons (Apache License 2.0).
```

## Developer Name

```
theSmaw
```

## Category

```
Watch Faces
```

## Supported Devices

Single-device launch for v1.0:

```
fēnix 8 47mm AMOLED
```

(Matches `manifest.xml` — product id `fenix847mm`.)

## Price

```
Free
```

## Keywords / Tags

Suggested set, strongest first. The portal has a small cap — if it takes 5-6, use the top ones.

1. `sailing`
2. `nautical`
3. `tide`
4. `wind`
5. `marine`
6. `anchor`
7. `yacht`
8. `boating`

## URLs

| Portal field | Value |
|---|---|
| Website | `<WEBSITE_URL>` |
| Support | `<SUPPORT_URL>` |
| Privacy Policy | `<PRIVACY_URL>` |

## Icon

Upload `store-assets/sailor_icon_1024.png`.

## Screenshots

Captured under task #12. Required set (per Connect IQ guidelines) is two or more fenix847mm screenshots at the native 454 × 454 resolution. Recommended shots:

1. Daytime face with live wind + tide data populated.
2. Always-on (night-mode) frame with lume-green hands.
3. Tide sub-dial showing the "key" glyph (pre-setup state) so reviewers understand the expected empty state.
4. Settings panel in Garmin Connect Mobile (optional, but useful for explaining the Stormglass key flow).

## Attribution footer

Include this on the GitHub README, PRIVACY page, and the "Credits" section of the long description above:

```
Launcher icon uses the Material Symbols Outlined anchor glyph from
Google's Material Design Icons, licensed under Apache License 2.0.
```

---

## Reviewer notes (not shown to users — for your own reference at submission)

- The one external endpoint is `https://api.stormglass.io/v2/tide/extremes/point`, called with the user-supplied key from `Properties.StormglassApiKey`. Code path: `source/TideBackground.mc`.
- All features work on-device without the key except the tide sub-dial, which falls back to a wave glyph.
- AMOLED burn-in: `drawAlwaysOn` applies a 1 px rigid-body shift that cycles through 8 positions every 15 min (2 h cycle). See `source/SailingView.mc`.
- Privacy policy at `<PRIVACY_URL>` discloses the single off-device call, local-storage keys (`tide`, `lat`, `lon`), and absence of analytics/telemetry.
