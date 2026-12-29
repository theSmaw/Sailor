# Sailor — Privacy Policy

**Version:** 1.0
**Effective date:** 2026-12-28
**Canonical URL:** _to be populated once GitHub Pages is live — this file is the source of truth_

## TL;DR

Sailor is a Garmin watchface. It runs on your watch. It has no servers of ours and no account. The only piece of data it sends off your watch is your latitude/longitude, which goes to **stormglass.io** — and only if you have chosen to enter a Stormglass API key in Garmin Connect Mobile to enable tide information. Everything else stays on your wrist.

## Who publishes Sailor

Sailor is published by **theSmaw** as a personal, open-source Garmin Connect IQ watchface. There is no company, no team, and no commercial back-end behind it.

## What data the app touches

### Read on your watch (never leaves your watch)
- **Heart rate** from the watch sensor, to show the current BPM on the dial.
- **GPS latitude/longitude** from the watch (or the manual coordinates you enter in settings), to compute sunrise/sunset times and to request tide extremes.
- **Device settings** (12-hour vs 24-hour clock, °C vs °F, metres vs feet) to match on-dial formatting to your watch's own preferences.
- **Weather conditions** provided by Garmin's own on-device weather service (temperature, wind speed and direction, atmospheric pressure, condition code). Garmin's own privacy policy covers how that data is sourced.

### Sent off your watch
One destination, one endpoint, one circumstance:
- **stormglass.io** receives an HTTPS GET to `https://api.stormglass.io/v2/tide/extremes/point` with your latitude, longitude, and a request time window. Your Stormglass API key is sent as the `Authorization` header so the service can authenticate you. This request is only made if you have saved a Stormglass API key in the watchface's settings.

Sailor does not call any other remote endpoint. It does not report crashes. It does not send usage analytics or telemetry of any kind. There is no "Sailor server".

### Stored on your watch
- Your Stormglass API key, manual-location toggle, and manual lat/lon — set via Garmin Connect Mobile, synced to the watch in the standard Connect IQ settings channel.
- A cached copy of the most recent tide response, so the sub-dial continues to show the last known high/low after a restart.
- The watch's last known GPS latitude/longitude, so the next tide fetch can run even if a fresh GPS lock hasn't yet arrived.

Sunrise/sunset times are computed on the watch from latitude, longitude and the current date; nothing about them is stored or transmitted.

## What we don't do
- No account. No sign-up. No email required.
- No analytics, no telemetry, no crash reporting.
- No advertising. No tracking.
- No data sold or shared with third parties — there isn't any data of yours that leaves our hands, because no data of yours is ever in our hands.
- No server operated by us in version 1.0.

## Third-party services
- **Stormglass.io** — the tide data provider. Your API key, your account, your choice to enable it. Their privacy policy governs what they do with the request: <https://stormglass.io/privacy>.
- **Garmin** — the Connect IQ platform, Garmin Connect Mobile, the weather service, and the positioning service are all Garmin's. Garmin's privacy policy governs them: <https://www.garmin.com/en-US/privacy>.

## Your controls
- **Clear your Stormglass key.** Open Garmin Connect Mobile → Watch Faces → Sailor → Settings → Stormglass API Key, and delete the value.
- **Stop sending any location at all.** Delete the Stormglass key. No key, no outbound request.
- **Delete all local data.** Uninstall the watchface from your watch. Everything Sailor stored — your settings, the cached tide, the last-known location — is removed with it.
- **Revoke GPS entirely.** Disable Positioning for Sailor via your watch's Connect IQ permissions, or simply don't grant the permission on install.

## GDPR / CCPA / general data rights

Because Sailor operates no server and holds no record of you on any system it controls, there is no "data controller" record for us to disclose, correct, export, or delete under GDPR, UK GDPR, CCPA/CPRA, or similar regimes. Your data rights against third parties (Stormglass, Garmin) are governed by their own policies linked above, and you can exercise them directly with those providers.

## Changes to this policy

If Sailor's data behaviour changes materially — for example, if a server-side tide proxy is launched for users without their own key — this policy will be updated and the effective date above will change. Older versions will remain in the repository history.

## Contact

Issues, questions, or privacy concerns:
- Open an issue on the project's GitHub repository, or
- `<SUPPORT_URL>` _(to be populated when the public support channel is set up)_
