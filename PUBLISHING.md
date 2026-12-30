# Sailor — Publishing Plan

Canonical plan for shipping the Sailor watchface to the Garmin Connect IQ Store.
Tasks within each section are in **suggested execution order** (top = do next).
Status: ☐ todo · ◐ in progress · ☒ done · ⊘ deferred.

> **Your personal checklist is [`USER_ACTIONS.md`](/Users/bensmawfield/WebstormProjects/watch/USER_ACTIONS.md)** — every open task that only you can do (GitHub, Garmin account, simulator, physical watch), in execution order. Everything else in this file is either done or on my side.

## Decision log

| When | Decision | Notes |
|---|---|---|
| 2026-12-27 | **Tide data architecture: Path C (hybrid proxy + user key) chosen initially.** | Cloudflare Worker proxy with 0.05° grid caching as the default path; per-user Stormglass key as override. Code + Worker written. |
| 2026-12-27 | **Pivoted to Path A (user key only) + donations for launch.** | At stage 0 with unknown demand, backend infra + ongoing maintenance aren't justified. Proxy code is ready in `proxy/` — flip `PROXY_URL` on and deploy if usage warrants. Position tide as an optional pro feature in the store listing. |
| 2026-12-27 | **Launch pricing: free + donation URL on store listing.** | Niche sailing audience responds well to free; donations are a realistic small revenue stream; preserves monetization-neutral architecture for a possible paid-pro variant later. |
| 2026-12-27 | **Launch narrow: fenix847mm only for v1.0.** | Your personal device — most-polished platform. Avoids reject-and-resubmit cycles from untested variants, and no need to recruit beta testers before launch. Expand to other Fenix 8 variants in v1.1 after real crash reports settle. |

---

## 1. Tide architecture — Path A at launch (Path C queued)

- ☒ Decide tide data architecture — Path A at launch; Path C queued in `proxy/`.
- ☒ Hybrid routing implemented. With `PROXY_URL=""` the watchface correctly behaves as Path A (user key → direct Stormglass; no key → wave glyph).
- ☒ Cloudflare Worker written and ready in `proxy/` — unused for launch, kept for a future flip.

## 2. Code work — in order

Quick housekeeping first, then user-facing polish, then testing prep.

- ☒ Stripped Changi defaults → 0.0 / 0.0. Added guards in `SailingView.locationDegrees()` and `TideBackground.onTemporalEvent()` to treat 0.0/0.0 as "unset" and fall through to GPS, so the defaults can't accidentally render Gulf of Guinea data.
- ☒ Trimmed `manifest.xml` to `fenix847mm` only. 7 other products removed.
- ☒ Added `version="1.0.0"` on `<iq:application>`. Created [`CHANGELOG.md`](/Users/bensmawfield/WebstormProjects/watch/CHANGELOG.md) with v1.0.0 release notes (features, data sources, platform, known limitations) and an `[Unreleased]` section at the top for ongoing changes.
- ☒ AMOLED burn-in compliance — `drawAlwaysOn` now applies a 1 px rigid-body shift to the whole frame via an 8-position diamond walk, changing every 15 min (2 h cycle). `drawLumeHand` takes `cx, cy` so the hands shift in lockstep with ticks + center dot.
- ☒ Edge case: honour device 12h/24h clock setting. Added `formatHourMinute(h, m)` helper that reads `is24Hour`; center time, sun-event time (`hourToHHMM`), and tide time (`hhmm`) all route through it. 12h renders as "H:MM" (no leading zero, no AM/PM); 24h unchanged as "HH:MM".
- ☒ Edge case: honour device °C/°F. `drawTemp` checks `temperatureUnits` and converts Celsius→Fahrenheit for statute devices via `(c*9/5)+32`. Kept bare `°` (no letter) for the premium look.
- ☒ Edge case: polar sunrise/sunset null handling verified. Sun.mc already returns null when cosH > 1 (polar night) or < -1 (polar day); SailingView.drawSunNext already guards with `srH == null || ssH == null`. Added intent comments to both sites. UI renders as "icon only, no time" — safe, no crash. Mental verification at lat 78° June/December confirms the algorithm triggers null. Simulator pass (polar lat/lon via Use Manual Location) folded into the TESTING.md checklist.
- ☒ Edge case: no HR sensor verified. `drawHeartRate` already null-guards both `info` and `currentHeartRate`, falling back to "--" with the heart icon still rendered. Added intent comment. Simulator pass (Heart Rate → Not Available) folded into TESTING.md.
- ☒ Edge case: wind bearing 0 vs 360 verified. `drawWindVane` uses `sin`/`cos` which are periodic, so 0 and 360 render to the same pixel and any out-of-range value wraps naturally. The red N tick is a static vertical line, unaffected by bearing. Added intent comment. Null guard already present. Simulator pass (bearing 0/180/360) folded into TESTING.md.
- ☒ Edge case: date rollover fixed. `drawSunNext` now uses three-way selection (today's sunrise → today's sunset → tomorrow's sunrise). Added `Sun.timesFor(lat, lon, dayOffset)` for the day-shift lookup; Sun.times wraps it with offset 0. Polar transition (tomorrow's sunrise null) falls back to icon-only. Year wrap handled implicitly by the algorithm's `norm()`.
- ☒ Graceful error states for tide. Three glyphs now: key (nokey/badkey → user action), hourglass (quota → wait), wave (everything else → transient). `TideBackground` maps 401 → `badkey`; `drawTide` reads `raw["error"]` and picks the right glyph. All C_STEEL, consistent with existing wave.
- ☒ Polish Stormglass key onboarding in settings. Rewrote `ApiKeyPrompt` to lead with "Optional", give a crisp 3-step setup (sign up / copy / paste), and explain the key icon users see when the setting is empty. Wired the prompt onto the `<setting>` element so it actually shows up in Garmin Connect Mobile. Build passes.
- ☒ Polish Garmin Connect Mobile settings. Wired the existing UseManualLoc prompt; added prompts for Manual Latitude and Manual Longitude with a London example and sign convention. Tide height now auto-follows the device's elevation-units setting (meters/feet) — no new toggle needed. Wind-unit and app-level 12/24h toggles intentionally not added (knots is the sailing standard; `is24Hour` is already honoured).
- ☒ Memory profile on fenix847mm simulator — **22.6 / 123.8 KB peak (~18% of budget)** on CIQ 9.1.0, stable with no observed growth. Recorded in CHANGELOG as regression baseline.

## 3. Assets

- ☒ Launcher icon designed. Composites the Material Symbols Outlined ⚓ Anchor (Google, Apache 2.0) in white over the dial's navy radial gradient. Generator at [`tools/gen_launcher_icon.py`](/Users/bensmawfield/WebstormProjects/watch/tools/gen_launcher_icon.py) emits `resources/drawables/launcher_icon.png` (40×40, wired) and `store-assets/sailor_icon_1024.png` (1024×1024, for the store listing)..
- ☒ Assets for fenix847mm finalized: dial background (native 454×454, dithered) and launcher icon (40×40, Material Icons ⚓). Store-listing 1024×1024 icon ready in `store-assets/`.

## 4. Testing

TESTING.md is the reference doc; the simulator pass must pass before daily-drive QA and submission.

- ☒ Wrote [`TESTING.md`](/Users/bensmawfield/WebstormProjects/watch/TESTING.md) — ~60-item simulator checklist across 10 sections (setup, visual active, visual always-on, happy path, tide states, GCM settings, units/formats, edge cases, lifecycle, known-limitations doc). Full pass ~30-45 min.
- ☐ Run the TESTING.md checklist on the physical fenix847mm during daily-drive (simulator session hit SDK 9.1.0 settings-editor quirk that blocks parts of the pass; wrist-test is the valuable signal anyway).
- ☒ Capture store screenshots — 3 banked, all native 454×454: `store-assets/screen_day.png` (populated day face, wrist-captured 2026-12-30), `screen_night.png` (always-on), `screen_tide_unset.png` (unset-key state). GCM-settings phone screenshot deferred — not required by Garmin.
- ☐ Daily-drive QA on fenix847mm — 3-5 days wearing the final v1.0 build before submission.

## 5. Legal & compliance

Can run in parallel with code work.

- ☒ Font & asset license audit — [`LICENSES.md`](/Users/bensmawfield/WebstormProjects/watch/LICENSES.md). Launcher-icon glyph is Material Symbols Outlined ⚓ (Google, Apache 2.0); fonts are Garmin SDK-provided; dial background is programmatically generated.
- ☒ Draft + host privacy policy — [`PRIVACY.md`](/Users/bensmawfield/WebstormProjects/watch/PRIVACY.md) live at <https://thesmaw.github.io/Sailor/PRIVACY>.

## 6. Account & publishing

Early in parallel: dev account + support channel + donation URL. Store listing copy last.

- ☒ Decide final launch pricing model — free + donation URL.
- ☒ Finalize Garmin Developer account — display name `theSmaw` registered, publisher dashboard active at <https://apps.garmin.com/developer/dashboard>. Per-app website/support URLs are entered at upload time.
- ☐ Set up donation URL (PayPal.me / Ko-fi / Buy Me a Coffee / Stripe) and test end-to-end.
- ☒ Set up user support channel — public repo [theSmaw/Sailor](https://github.com/theSmaw/Sailor) live, GitHub Pages serving FAQ/PRIVACY/SUPPORT at `https://thesmaw.github.io/Sailor/*`. Issue templates active.
- ☒ Draft store listing copy — [`STORE_LISTING.md`](/Users/bensmawfield/WebstormProjects/watch/STORE_LISTING.md). All three URLs resolved; copy is ready to paste into the Connect IQ developer portal at submission time.
- ☐ Build `.iq` submission bundle — `monkeyc -e -f monkey.jungle -y developer_key.der -o Sailor.iq`. The publisher portal wants `.iq`, not the `.prg` we've been sideloading.
- ☐ Submit to Connect IQ Store, iterate on reviewer feedback.

## 7. Post-launch

- ☒ Updates + support plan drafted — [`POST_LAUNCH.md`](/Users/bensmawfield/WebstormProjects/watch/POST_LAUNCH.md). Weekly/monthly/quarterly cadence, zero-telemetry stance, issue-label triage, patch-vs-minor release playbook, v1.1 candidate list with trigger criteria, reviewer-rejection path, and explicit exit criteria.
- Future v1.1 candidate: expand manifest to other Fenix 8 variants (43 / Solar 47 / Solar 51 / Pro 47) after v1.0 crash reports stabilise. Will need per-device layout tweaks + a fresh TESTING.md pass per added device.

## 8. Deferred — resume if traction justifies

Triggers to revisit: sustained donation revenue covering >$30/mo, user base clearly beyond Path A's comfort zone, or reviews consistently citing "tide not working" as the primary gripe.

- ⊘ Deploy proxy — code + KV namespace are ready; see `proxy/README.md` for the remaining deploy steps.
- ⊘ Worker uptime + error monitoring.
- ⊘ Stormglass quota tracking + alerting.
- ⊘ Proxy operations runbook.

---

## Working notes

- The watch project lives at `/Users/bensmawfield/WebstormProjects/watch` (not yet a git repo).
- Target device for v1.0: `fenix847mm` (Fenix 8 47mm AMOLED) only.
- Build command (from an interactive terminal with SDK + JDK on PATH):
  ```
  monkeyc -d fenix847mm -f monkey.jungle -o Sailor-fenix8.prg -y developer_key.der
  ```
- Sideload: OpenMTP → `GARMIN/APPS/` → drop the `.prg` → eject.
- Cloudflare KV namespace `TIDE_CACHE` (id `e4e878dbf8024db1b13026933091027b`) is created but unused. Leave it — free and ready if we ever deploy the proxy.
