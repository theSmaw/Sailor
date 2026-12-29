# Sailor — Post-launch Plan

The playbook for life after v1.0 ships. Open this when you want to know
what to check, what to respond to, and whether anything needs shipping.

Everything here is intentionally minimal — Sailor is a single-maintainer
hobby project, and the privacy policy commits to zero in-app telemetry.
This document reflects both.

---

## 1. Monitoring cadence

| Interval | What to check | Where | Time |
|---|---|---|---|
| **Weekly** | Ratings + reviews. Install count trend. New GitHub issues. | [CIQ developer dashboard](https://apps.garmin.com/en-US/developer/) + `theSmaw/sailor` issues | 15 min |
| **Monthly** | Issue themes. Decide if a patch release is warranted. | GitHub issues grouped by `bug` / `tide` / `enhancement` label | 30 min |
| **Quarterly** | v1.1 scope decision — see §5. | This doc's "v1.1 candidate" section | 1 h |

Pick a day (e.g. Sunday morning) and anchor the weekly check to it.
Missing a week is fine; skipping a month means issues can pile up.

---

## 2. Analytics position

Sailor ships with **zero in-app telemetry**. The privacy policy commits
to this and users notice, especially the kind of user who buys a Garmin
Fenix. Keep it this way.

Everything useful you can learn comes from three external surfaces you
don't need to instrument:

- **CIQ developer dashboard** — installs, reviews, ratings. Free, no
  consent needed, updates within ~24 h of events.
- **GitHub issue volume and themes** — your real signal for what's
  broken. Three issues on the same topic in a month is the threshold
  for a patch release.
- **Stormglass dashboard** (your own personal test key) — sanity-check
  that refresh logic works globally when you travel. Not a user
  metric.

Do **not** add opt-in analytics in v1.1 or later. The zero-telemetry
promise is a feature of this watchface for its audience.

---

## 3. Issue triage

Three label buckets, pre-wired in `.github/ISSUE_TEMPLATE/`:

### `bug` — triage within 1 week

Severity:

- **P0** — crash, wrong data displayed, security issue. Fix now and
  cut a patch release (§4).
- **P1** — visual regression, broken state transition, something
  obviously wrong but not dangerous. Fix in the next patch window.
- **P2** — UX friction, inconsistent spacing, minor polish. Batch for
  v1.1.

### `tide` — mostly FAQ work

Tide questions should be largely deflected by the FAQ. If the same
underlying question lands 3+ times, treat that as a FAQ-wording bug
rather than a code bug — rewrite the FAQ entry and link the issue
closed with the updated section. No release needed.

### `enhancement` — batch quarterly

Don't act on individual feature requests outside a quarterly review.
Link them closed with "logged for v1.1 consideration" and keep them
open with the `enhancement` label. Decide the batch at the next
quarterly scope review (§5).

### No-op responses

Known-limitation requests (sun needs GPS fix, tide refreshes every 6
h, Fenix 8 47mm only) → close with a link to the matching FAQ or
SUPPORT.md section. Don't open a code task for these.

---

## 4. Release playbook

### When to bump what

| Bump | Trigger |
|---|---|
| **Patch (1.0.x)** | A P0 crash or wrong-data bug, or 3+ users hitting the same P1. Same device scope, no new features. |
| **Minor (1.x.0)** | New devices, new features, or a proxy flip. Decided at quarterly review. |
| **Major (2.0.0)** | Breaking manifest change. Not planned. Avoid. |

### Mechanics of cutting a release

1. Bump `<iq:application version>` in `manifest.xml`.
2. Move the `[Unreleased]` block in `CHANGELOG.md` under a new version
   heading (e.g. `## [1.0.1] — 2027-02-14`).
3. Build:
   ```
   monkeyc -d fenix847mm -f monkey.jungle -o Sailor-fenix8.prg -y developer_key.der
   ```
4. Tag the git commit: `git tag v1.0.1 && git push --tags`.
5. In the [CIQ developer dashboard](https://apps.garmin.com/en-US/developer/):
   open the existing Sailor app → Upload New Version → attach the
   `.prg` → paste the new CHANGELOG section as release notes → Submit.
6. Expect ~3-7 business days for re-review.
7. Once live: close the fixed issues and link to the release.

### Reviewer rejection

If Garmin bounces the submission:

- Read the rejection — it names a specific guideline, often AMOLED
  burn-in (already addressed) or icon specs.
- Fix in a patch bump following the mechanics above. **Do not open a
  new app slot** — resubmit the same one.
- The store listing copy stays as-is unless the rejection asks you to
  change it.

---

## 5. v1.1 candidate list

Each candidate carries its own "trigger to revisit" so quarterly reviews
are a checkbox exercise, not a blank page. Do not do work without a
tripped trigger.

| Candidate | Trigger |
|---|---|
| Expand manifest to other Fenix 8 variants (43mm, Solar 47, Solar 51, Pro 47) | v1.0 has ≥50 installs AND no open P0 for 30 days. Each new device is a layout pass + a fresh TESTING.md run. |
| Donation URL on store listing | ≥50 installs and ≥5 "would support this" signals (reviews, issues). See [`USER_ACTIONS.md`](USER_ACTIONS.md) step 10 for setup. |
| Deploy the Cloudflare Worker proxy | "Tide not working" is the top complaint in reviews, or ≥10 `tide`-labeled issues all citing key friction. Code is already in `proxy/`. |
| Second font option in settings | ≥3 feature requests citing legibility, from different users. |
| Stale-data staleness badge (on wind/weather) | ≥3 bug reports where the user believed stale data was current. |
| Marine-specific weather icon set | Only if someone complains the Garmin set reads wrong at sea. |

### Explicitly out of scope

- Companion app — would break the "no server" position in the privacy
  policy and multiply the maintenance surface.
- In-app opt-in analytics — see §2.
- Paid tier / IAP — would require a tax-info submission to Garmin and
  reposition the product away from the current free + hobby stance.
- Multi-location tide bookmarks — tide follows live GPS by design.

---

## 6. Support response commitments

The public commitment is what's in [SUPPORT.md](SUPPORT.md):

> Sailor is maintained by one person as a hobby project. I read every
> issue but response times vary — typically a few days, longer around
> holidays and sailing season. Issues with good reproduction steps get
> answered fastest.

No stricter SLA is promised. Resist the pull to tighten this in writing
— it will outlive your enthusiasm the first time someone opens a tide
issue on a weekend.

---

## 7. Exit criteria

"Post-launch mode" is not forever. Consider it done when:

- **3 months after launch with no open P0**, and
- Quarterly scope review has nothing in the `enhancement` queue worth
  shipping, and
- You're not wearing it on your own wrist while actively noting bugs.

At that point Sailor goes into **maintenance mode**: respond to bugs
when they land, don't cut releases proactively. If you decide to
retire the project, add a `## [maintained]` or `## [archived]` note at
the top of PUBLISHING.md and the README, and leave the store listing
up — removing it would break the watchface for existing users.
