#!/usr/bin/env python3
"""Generate the Sailor launcher icon.

Composites the Material Symbols Outlined ⚓ anchor (Google, Apache 2.0) in
white over the dial's navy radial gradient. Produces:
  - resources/drawables/launcher_icon.png (40x40, wired via drawables.xml)
  - store-assets/sailor_icon_1024.png (1024x1024, Connect IQ Store listing)

Pipeline:
  1. macOS `qlmanage` rasterises tools/vendor/anchor_material.svg to PNG.
  2. PIL turns the rendered image into a white-with-alpha mask and composites
     it over the navy radial gradient.

See LICENSES.md for licence details. The SVG and its Apache 2.0 licence live
under tools/vendor/ and are not shipped in the .prg.
"""

import os
import shutil
import subprocess
import tempfile
from PIL import Image, ImageDraw


NAVY_EDGE = (2, 18, 38)
NAVY_INNER = (14, 40, 88)

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SVG_PATH = os.path.join(BASE, 'tools', 'vendor', 'anchor_material.svg')


def background(size: int) -> Image.Image:
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img, 'RGBA')
    cx, cy = size / 2, size / 2
    R = size / 2
    for r in range(int(R), 0, -1):
        t = r / R
        c = tuple(int(e * t + i * (1 - t)) for e, i in zip(NAVY_EDGE, NAVY_INNER))
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=c + (255,))
    return img


def rasterise_anchor(size: int) -> Image.Image:
    """Run qlmanage to rasterise the SVG, return a white-pixel + alpha mask."""
    tmp = tempfile.mkdtemp()
    try:
        subprocess.run(
            ['qlmanage', '-t', '-s', str(size), '-o', tmp, SVG_PATH],
            check=True, capture_output=True)
        out = os.path.join(tmp, os.path.basename(SVG_PATH) + '.png')
        rendered = Image.open(out).convert('RGBA').copy()
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    if rendered.size != (size, size):
        rendered = rendered.resize((size, size), Image.LANCZOS)
    # qlmanage wraps the SVG on an opaque white canvas. Our SVG paints only
    # the anchor in white and nothing else — but qlmanage draws everything
    # else in white too. Invert: average intensity of each pixel becomes the
    # ALPHA of a white-anchor sprite, so canvas-white stays visible. Not
    # quite right: we want canvas-white to become transparent, anchor-white
    # to stay opaque. Since the canvas colour == anchor colour, we can't
    # separate them. Workaround: give the SVG a NON-WHITE background colour,
    # then alpha = 1 - normalised distance to that background colour.
    return rendered


def _ql_render(size: int) -> Image.Image:
    """Rasterise with qlmanage at the requested size; return RGBA."""
    tmp = tempfile.mkdtemp()
    try:
        subprocess.run(
            ['qlmanage', '-t', '-s', str(size), '-o', tmp, SVG_PATH],
            check=True, capture_output=True)
        out = os.path.join(tmp, os.path.basename(SVG_PATH) + '.png')
        img = Image.open(out).convert('RGBA').copy()
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    if img.size != (size, size):
        img = img.resize((size, size), Image.LANCZOS)
    return img


def make_icon(size: int) -> Image.Image:
    # qlmanage flattens SVG transparency over a white canvas. To separate the
    # white anchor from the white canvas, we render twice — once with a known
    # non-white canvas colour (red) that the SVG paints the anchor over, and
    # derive the anchor's alpha from how far each pixel is from red.
    # But simpler: we already have a vendor SVG whose content is just a white
    # path. Render over a red canvas (added in the SVG's own <rect>) and
    # convert red→transparent, white→white.
    hi = max(size, 1024)
    rendered = _ql_render(hi)
    px = rendered.load()
    out = Image.new('RGBA', (hi, hi), (0, 0, 0, 0))
    op = out.load()
    for y in range(hi):
        for x in range(hi):
            r, g, b, _ = px[x, y]
            # Distance from pure red (255,0,0): anchor pixels (white) are far
            # from red, background pixels are near red. Use the green channel
            # as a cheap proxy (255 for white anchor, 0 for red background).
            alpha = g
            op[x, y] = (255, 255, 255, alpha)
    if hi != size:
        out = out.resize((size, size), Image.LANCZOS)
    bg = background(size)
    bg.alpha_composite(out)
    return bg


def main() -> None:
    store = os.path.join(BASE, 'store-assets')
    os.makedirs(store, exist_ok=True)

    make_icon(1024).save(os.path.join(store, 'sailor_icon_1024.png'), 'PNG')
    make_icon(40).save(
        os.path.join(BASE, 'resources', 'drawables', 'launcher_icon.png'),
        'PNG')

    print('Wrote store-assets/sailor_icon_1024.png')
    print('Wrote resources/drawables/launcher_icon.png')


if __name__ == '__main__':
    main()
