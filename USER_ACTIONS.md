# Sailor — Your Action Checklist

Every step on the path to the Connect IQ Store that **only you can do** —
things that need your Garmin/GitHub/Stormglass accounts, your physical
watch, or your personal judgement. Each item explains *why* it must be
you.

Listed in **recommended execution order** so one unlocks the next.
Statuses: ☐ todo · ◐ in progress · ☒ done.

Everything else in [`PUBLISHING.md`](PUBLISHING.md) is either done or on my
side.

---

## 1-4. GitHub repo, Pages, URL placeholders ☒ (done 2026-12-29)

Public repo live at <https://github.com/theSmaw/Sailor>. GitHub Pages serving FAQ/PRIVACY/SUPPORT at `https://thesmaw.github.io/Sailor/*`. All URL placeholders in STORE_LISTING.md and PRIVACY.md replaced with real URLs.

---

## 5. Garmin: finalize Developer account (publishing #15) ☒ (done 2026-12-29)

**Why only you:** your Garmin account + ID verification.

**Steps:**
1. Sign in at <https://developer.garmin.com/> with your Garmin Connect
   account.
2. Fill in developer profile (public name = `theSmaw`, any required
   contact fields).
3. **Skip tax info** — free apps without donations through the portal
   don't need it. Tax forms only apply to paid/IAP apps.

---

## 6. Memory profile ☒ (done 2026-12-30)

Captured peak **22.6 / 123.8 KB (~18% of budget)** on CIQ 9.1.0 simulator; stable with no observed growth. Recorded in [`CHANGELOG.md`](CHANGELOG.md).

---

## 7. Capture remaining store screenshots (publishing #12) ◐

**2 of 4 banked from the simulator:**
- ✓ `store-assets/screen_tide_unset.png` — day face, tide dial wave glyph (unset key state)
- ✓ `store-assets/screen_night.png` — always-on night mode

**Still to grab, best from your physical Fenix 8:**

1. **Populated day-face** — connect watch to Mac via USB, open Garmin Express, Devices → Capture Screenshot. Save as `store-assets/screen_day.png`. Does the Stormglass-tide-populated job better than the sim would, since your watch has the real key.
2. **(Optional) GCM settings panel** — phone screenshot of the Sailor settings in Garmin Connect Mobile. Skip if awkward; not required by Garmin.

---

## 8. Run TESTING.md checklist on the physical watch (publishing #31) ☐

Simulator session hit an SDK 9.1.0 settings-editor quirk that blocked key-dependent tests. The physical watch already has your Stormglass key loaded, so the wrist-test is the valuable signal anyway.

**Steps:**
1. Install the v1.0 build on your Fenix 8 (we do this together as part of step 9).
2. Over the first 24-48 hrs, mentally cross-check [`TESTING.md`](TESTING.md) section by section as you normally wear the watch. Most items are passive — you'll notice if anything's off.
3. Log any failures as GitHub issues at <https://github.com/theSmaw/Sailor/issues>; fix or defer before submission.

---

## 9. Daily-drive QA (publishing #18) ☐

**Why only you:** your wrist, your real sailing / commute context, and 3-5
calendar days of wear.

**Steps:**
1. Sideload the v1.0 build onto your Fenix 8 (OpenMTP → `GARMIN/APPS/`).
2. Wear it for 3-5 days, including:
   - At least one sunrise or sunset event.
   - At least one phone-offline window.
   - Both AMOLED always-on and active-face views.
3. Log any bugs; fix before submitting.

---

## 10. (Optional) Donation URL (publishing #28) ☐

**Why only you:** your payment accounts.

Donation link is **not** going in the v1.0 store listing (decided in
STORE_LISTING.md §Placeholders — option 3). You can still:

1. Pick a provider: PayPal.me, Ko-fi, Buy Me a Coffee, or GitHub
   Sponsors.
2. Set up and test with a self-donation.
3. Add a "Support the project" line to the GitHub README (not the store
   listing).

Skip this step entirely if you prefer.

---

## 11. Build the .iq bundle, then submit (publishing #19 + #38) ☐

**Why only you:** your developer account + final submission is irrevocable
until the next version.

**Steps:**

1. **Build the `.iq` bundle** (upload format; different from the sideload `.prg` we've been building):
   ```
   monkeyc -e -f monkey.jungle -y developer_key.der -o Sailor.iq
   ```
   Do this right before upload so the bundled version matches `manifest.xml`.
2. Sign in at <https://apps.garmin.com/developer/dashboard>.
3. New app → Watch Face → Fill each field from
   [`STORE_LISTING.md`](STORE_LISTING.md).
4. Upload `Sailor.iq` (not the `.prg`).
5. Upload `store-assets/sailor_icon_1024.png` as the launcher icon.
6. Upload all screenshots from `store-assets/` (at minimum: `screen_tide_unset.png`, `screen_night.png`, `screen_day.png`).
7. Set price: Free. Leave IAP off.
8. Submit for review. Expect 3-7 business days for first response.

---

## 12. Post-launch (publishing #20) — deferred, revisit after launch ☐

Open [`POST_LAUNCH.md`](POST_LAUNCH.md) after v1.0 is live. Pick a weekly check day (recommend Sunday morning, 15 min). The doc is one screen — no action needed until then.

---

## Things I've already handled (no action needed from you)

- All watchface code and its edge cases.
- AMOLED burn-in pixel-shift.
- Launcher icon design + generation pipeline.
- `[PRIVACY.md]`, `[FAQ.md]`, `[SUPPORT.md]`, `[STORE_LISTING.md]`,
  `[LICENSES.md]`, `[TESTING.md]`, `[CHANGELOG.md]`, `[PUBLISHING.md]`,
  `[USER_ACTIONS.md]`.
- `.gitignore` to protect your developer key.
- GitHub issue templates in `.github/ISSUE_TEMPLATE/`.
- Cloudflare Worker code (deferred — ready in `proxy/` if needed later).
