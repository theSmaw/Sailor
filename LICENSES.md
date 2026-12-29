# Sailor — Font & Asset License Audit

Date of audit: 2026-12-28
Scope: everything bundled into the shipped `.prg` for Connect IQ Store submission, plus every asset in generator scripts that feeds those bundles.

## Summary

| Asset | Shipped? | Source | License | Status |
|---|---|---|---|---|
| `resources/drawables/launcher_icon.png` | Yes (40×40) | Material Symbols Outlined ⚓ Anchor SVG, composited over the dial-navy gradient | Apache 2.0 (Google) | ✅ Compliant |
| `store-assets/sailor_icon_1024.png` | Store listing | Same generator, same SVG | Apache 2.0 | ✅ Compliant |
| `tools/vendor/anchor_material.svg` | No (dev-time only) | Google Material Design Icons repo | Apache 2.0 (`tools/vendor/APACHE_LICENSE_2.0.txt`) | ✅ Compliant |
| `resources/drawables/dial_bg.png` | Yes (454×454) | Programmatic radial gradient (navy) | N/A — non-creative gradient, no copyrightable source | ✅ Compliant |
| `Graphics.FONT_XTINY` / `FONT_TINY` / `FONT_NUMBER_MILD` | No — SDK-resolved on device | Garmin device system fonts | Garmin SDK EULA (covered by CIQ developer agreement) | ✅ Compliant |
| Weather / tide / sun / HR / anchor glyphs on the dial | No bitmap shipped | Drawn programmatically in Monkey C (lines, polygons, arcs) | Project code (user) | ✅ Compliant |
| Any other `resources/*` | No bitmap or font there beyond the two above | — | — | ✅ Compliant |

### Attribution the store listing should carry
- Recommended (Apache 2.0 doesn't strictly require attribution in the end-user listing, but it's good citizenship): _"Launcher icon based on the Anchor symbol from Google Material Design Icons, licensed under Apache License 2.0."_
- No other asset requires attribution.

## Detailed findings

### 1. `launcher_icon.png` and `sailor_icon_1024.png` — ✅ Compliant (post-remediation)

**What we ship.** A white rendering of the Material Symbols Outlined ⚓ Anchor icon, composited over the dial's navy radial gradient. The icon is Google's creative work, published under the Apache License 2.0 — which explicitly permits use, modification, and redistribution of the work, including in commercial products, with attribution recommended but not required for the end-user listing.

**Source SVG location.** The source SVG (`anchor_material.svg`) and the Apache 2.0 licence text live under `tools/vendor/` and are used only by the generator. They are not shipped in the `.prg`.

**Historical note.** The launcher icon went through two abandoned sources before landing on the Material icon: Apple Symbols (replaced because Apple's font EULA doesn't clearly authorise redistribution of rendered output); then a brief attempt at Noto Sans Symbols 2 (abandoned because the TTF subset we fetched didn't actually include U+2693 — the glyph fell back to a tofu rectangle). The Material Icons SVG is cleanly licensed, cleanly rendered, and recognisably an anchor.

### 2. `dial_bg.png` — ✅ Compliant

**What we ship.** A 454×454 PNG with a smooth radial gradient from inner `rgb(26, 109, 181)` to edge `rgb(4, 25, 50)`.

**Licensing.** Radial gradients between two colours are not copyrightable subject matter (facts/mathematical functions, no creative expression). The file is the user's own output — no third-party source, no texture overlay, no photograph.

**Provenance note.** The file has no accompanying generator script in `tools/`. If a Connect IQ Store reviewer or auditor asks "where did this come from?", the answer stands on its own (programmatic gradient), but it would be stronger with a `tools/gen_dial_bg.py` that reproduces the file exactly. Non-blocking — recommend adding later if time permits.

### 3. Garmin SDK fonts — ✅ Compliant

The watchface draws text using `Graphics.FONT_XTINY`, `FONT_TINY`, and `FONT_NUMBER_MILD`. These are font identifiers that resolve to fonts bundled in the Garmin device firmware, not font files we ship. The Connect IQ Developer Agreement grants us the right to use these for apps distributed through the Connect IQ Store. No separate attribution required.

### 4. Programmatic glyphs on the dial — ✅ Compliant

Every on-dial icon (wind compass needle, weather states, tide arrows, wave / key / hourglass error glyphs, sun icon, heart icon, anchor at the end of the second hand) is drawn by Monkey C code using `dc.fillPolygon`, `dc.drawLine`, `dc.fillCircle` et al. There are no shipped bitmap fonts or icon atlases. Our own code is our own IP.

### 5. Code dependencies — ✅ Compliant

Reviewed `source/*.mc`. No vendored third-party code (no copied Stack Overflow functions, no ported libraries, no re-implemented proprietary algorithms). All code is first-party, written for this project.

External services called via network (not shipped assets, but worth noting):
- **Stormglass.io** — tides. Called with user's own API key. Their ToS permit end-user app integration with proper key handling (user-supplied, not embedded by us). No distribution concern.

## Decision & action items

1. **Done:** Launcher icon source swapped from Apple Symbols (closed) to Material Icons SVG (Apache 2.0). Both 40 px device icon and 1024 px store icon re-rendered. Generator pipeline is `qlmanage` → PIL composite.
2. **Nice-to-have:** Add `tools/gen_dial_bg.py` so `dial_bg.png` has a reproducible, documented origin.
3. **Final store listing text:** add the Material Icons attribution line to the long description when drafting listing copy (task #16).

## What this audit doesn't cover

- Privacy policy / data handling (separate task #13).
- Trademark review of the name "Sailor" (lightweight; the user should search the CIQ Store + USPTO TESS before submission).
- Terms of service for the user's Stormglass account (user's own obligation, not ours).
- Garmin Developer Agreement compliance (acceptance is per-account; user handles at account setup, task #15).
