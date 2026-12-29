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

## 1. GitHub: create the public repo `theSmaw/Sailor` ☐

**Why only you:** your account.

**Steps:**
1. On github.com → New repository → name `sailor` → Public → no README (we have docs already) → Create.
2. Locally, in `/Users/bensmawfield/WebstormProjects/watch`:
   ```bash
   git init
   git add .
   git status            # <- review before committing!
   git commit -m "Initial import: Sailor v1.0"
   git branch -M main
   git remote add origin git@github.com:theSmaw/Sailor.git
   git push -u origin main
   ```
3. **Before pushing: confirm `git status` does NOT list `developer_key.der` or `developer_key.pem`.** The `.gitignore` I added should keep both out, but check anyway — a leaked private key lets anyone sign apps as you.

**Unlocks:** steps 2-4 and submission requirements for store listing URLs.

---

## 2. GitHub: enable Pages ☐

**Why only you:** your repo settings.

**Steps:**
1. `theSmaw/Sailor` → Settings → Pages.
2. Source: **Deploy from a branch** → **main** → **/(root)** → Save.
3. Wait ~1-2 min, then verify these URLs load:
   - `https://thesmaw.github.io/Sailor/FAQ`
   - `https://thesmaw.github.io/Sailor/PRIVACY`
   - `https://thesmaw.github.io/Sailor/SUPPORT`

**Unlocks:** final URLs for the store listing (step 4).

---

## 3. Create one commit with `.gitignore` sanity-check ☒ (I did this)

Confirmed: the `.gitignore` excludes `*.der`, `*.pem`, `*.prg`, build-intermediate folders, and local state. Nothing else to do.

---

## 4. Fill the three URL placeholders in STORE_LISTING.md ☐

**Why only you:** the GitHub Pages URL isn't live until step 2 completes.

Edit [`STORE_LISTING.md`](STORE_LISTING.md), replacing:

| Placeholder | Fill with |
|---|---|
| `<WEBSITE_URL>` | `https://github.com/theSmaw/Sailor` |
| `<PRIVACY_URL>` | `https://thesmaw.github.io/Sailor/PRIVACY` |
| `<SUPPORT_URL>` | `https://thesmaw.github.io/Sailor/SUPPORT` |

Also edit [`PRIVACY.md`](PRIVACY.md) — fill in `<SUPPORT_URL>` (same value as above) and the "Canonical URL" line (`https://thesmaw.github.io/Sailor/PRIVACY`).

---

## 5. Garmin: finalize Developer account (publishing #15) ☐

**Why only you:** your Garmin account + ID verification.

**Steps:**
1. Sign in at <https://developer.garmin.com/> with your Garmin Connect
   account.
2. Fill in developer profile (public name = `theSmaw`, any required
   contact fields).
3. **Skip tax info** — free apps without donations through the portal
   don't need it. Tax forms only apply to paid/IAP apps.

---

## 6. Run the simulator checklist (publishing #31) ☐

**Why only you:** you've got the SDK installed and a license to run the
simulator on your Mac.

**Steps:**
1. Build: `monkeyc -d fenix847mm -f monkey.jungle -o Sailor-fenix8.prg -y developer_key.der`
2. Open the fenix847mm simulator.
3. Follow [`TESTING.md`](TESTING.md) top to bottom (~30-45 min).
4. Log any failures as GitHub issues against the new repo; fix or defer
   before submission.

---

## 7. Memory profile (publishing #10) ☐

**Why only you:** needs an interactive SDK Memory Profiler run on your
Mac. Also the regression baseline you record is a one-time snapshot
specific to your build environment.

**Steps:**
1. In the fenix847mm simulator, run **Settings → Simulation → Memory
   Monitor**.
2. Drive the watchface for ~5 minutes, including at least one tide
   refresh (**Settings → Simulation → Time → +6h** triggers the temporal
   event).
3. Note the peak heap figure.
4. Update the `Runtime heap peak: pending` line in `CHANGELOG.md` with
   the actual value.

---

## 8. Capture store screenshots (publishing #12) ☐

**Why only you:** native screenshot export from the simulator on your
Mac.

**Steps:**
1. In the fenix847mm simulator: **File → Capture Device Image** (454×454).
2. Capture the four shots recommended in STORE_LISTING.md §Screenshots:
   - Day face with live wind + tide populated.
   - Always-on (night-mode) frame.
   - Tide sub-dial with the key glyph (unset key).
   - GCM settings panel (optional).
3. Save to `store-assets/`.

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

## 11. Submit to Connect IQ Store (publishing #19) ☐

**Why only you:** your developer account + final submission is irrevocable
until the next version.

**Steps:**
1. Sign in at <https://developer.garmin.com/>.
2. New app → Watch Face → Fill each field from
   [`STORE_LISTING.md`](STORE_LISTING.md).
3. Upload the latest `Sailor-fenix8.prg`.
4. Upload `store-assets/sailor_icon_1024.png` as the launcher icon.
5. Upload the four screenshots from step 8.
6. Set price: Free. Leave IAP off.
7. Submit for review. Expect 3-7 business days for first response.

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
