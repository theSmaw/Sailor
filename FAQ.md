# Sailor — Frequently Asked Questions

Short answers to the things most people ask after installing Sailor.
If yours isn't here, see [SUPPORT.md](SUPPORT.md).

---

## Tide sub-dial

### The tide dial shows a **key** icon. What do I do?

Sailor uses [stormglass.io](https://stormglass.io) for tide data, and it needs
your own free API key. One-time setup:

1. Sign up at stormglass.io (free tier is enough for this watchface).
2. Copy your API key from your Stormglass dashboard.
3. In Garmin Connect Mobile on your phone: **Garmin devices → your watch →
   Activities & App Management → Connect IQ Apps → Sailor → Settings →
   Stormglass API Key** — paste the key and tap Save.

The tide dial populates on the next refresh (up to ~6 hours after your
next GPS fix).

### The tide dial shows a **wave** icon.

This is the transient state. It means one of:

- The watch hasn't fetched tide data yet — happens on first launch and up
  to 6 hours after.
- Your phone was offline when the last fetch ran.
- The watch doesn't yet have a GPS fix at your location.

Fix: carry your phone, make sure it's connected to the internet, and if
you've just arrived somewhere new, start any activity on the watch for a
few seconds to grab a GPS fix.

### The tide dial shows an **hourglass** icon.

You've hit the Stormglass daily API quota. The free tier is 10 requests
per day, which is normally plenty — if you're seeing this regularly,
you probably have another app sharing the key. The dial resumes
automatically the next day.

### Why does tide only refresh every six hours?

Sailor is a watchface and watchfaces are strictly power-budgeted on
Garmin. A six-hour refresh covers the two tide extremes per cycle
without draining your battery.

---

## Sun / sunrise / sunset

### Sunrise or sunset isn't showing.

Sun events need a GPS fix. A watchface cannot power up the GPS on its
own — it uses the most recent fix taken by any other on-watch use:
an activity, a widget, or the Garmin weather sync.

Fix: start any activity on the watch briefly (even just "Walk" for 30
seconds and End). The sun event appears once the fix is recorded.

### At high latitudes the sun time disappears.

Correct. Above the Arctic / below the Antarctic circle during the
polar day or polar night there is no sunrise or sunset to show, so the
field renders as "icon only". It'll reappear in milder seasons.

---

## Wind

### Wind shows "--" kt.

Wind data comes from Garmin's own weather service, which syncs from
your phone. If it's blank:

- Open Garmin Connect Mobile on your phone with Bluetooth on.
- Make sure the phone has internet.
- Bring the watch close for a sync.

### Why knots? Can I change units?

Knots is intentional — it's the standard unit for wind at sea and in
aviation, and the one all marine forecasts and anemometers use.
Changing it is not currently a setting.

Temperature and tide height **do** follow your watch's unit setting
automatically (°C/°F, m/ft).

---

## Weather and temperature

### Weather icon doesn't match what I see outside.

Weather data comes from Garmin's service, synced from your phone. If
your phone hasn't synced in a while, the icon can be stale. Open
Garmin Connect Mobile with the watch nearby to force a sync.

---

## Heart rate

### Heart rate shows "--".

Either your wrist-based heart-rate monitor is off (watch Settings →
Sensors & Accessories → Wrist Heart Rate) or the strap isn't making
skin contact. Tighten the strap and give it a few seconds to settle.

---

## General

### Does Sailor work on my \<non-Fenix-8-47mm\> device?

Not in v1.0. Sailor targets the **Fenix 8 47mm AMOLED** only for this
release. Support for the other Fenix 8 variants (43mm, Solar 47, Solar
51) is planned for v1.1 once v1.0 crash reports have settled.

### Does Sailor drain my battery?

Modestly. Expect a small increase over the stock watchface because
Sailor reads the barometer every 3 hours and triggers four tide
fetches per day. It does **not** power the GPS itself.

### What data goes off my watch?

One call to `api.stormglass.io` roughly every 6 hours with your
Stormglass key, your rounded location, and a time window. Nothing
else. Full detail: [PRIVACY.md](PRIVACY.md).

### How do I uninstall?

Garmin Connect Mobile → Garmin devices → your watch → Activities &
App Management → Connect IQ Apps → Sailor → Remove. Your settings
(including the Stormglass key) are removed with the app.

### How can I support the project?

Leaving a star rating on the Connect IQ Store helps other sailors find
the watchface. Bug reports and sensible feature requests are welcome
via [SUPPORT.md](SUPPORT.md).
