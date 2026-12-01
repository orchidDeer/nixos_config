"""Build the "Cottage" app icons: every Papirus app icon, recolored into one
autumn tone and put on a rounded tile (Android "themed icons" style).

The recoloring is done on the SVG source: each color in the icon is turned
into its brightness, contrast-stretched per icon, and mapped onto the
ink -> cream ramp of its tone. No filters, so GTK and Qt render it the same.

usage: cottage-icons.py <papirus 64x64/apps dir> <out dir> <config.json>
config: {"tones": {name: {"ink", "tile"}}, "overrides": {icon: tone},
         "cream": "#rrggbb"}
"""

import colorsys
import json
import os
import re
import sys
import zlib

src, out, config_path = sys.argv[1:4]
with open(config_path) as f:
    config = json.load(f)
tones = config["tones"]
overrides = config["overrides"]
cream = config["cream"]

NAMED = {"white": "#ffffff", "black": "#000000"}
# color values of fill/stroke/stop-color/color, in attributes or style=""
COLOR_RE = re.compile(
    r"((?:fill|stroke|stop-color|flood-color|color)\s*[:=]\s*[\"']?\s*)"
    r"(#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b|white\b|black\b)"
)
ROOT_RE = re.compile(r"<svg\b[^>]*>", re.S)


def rgb(hexcolor):
    h = NAMED.get(hexcolor.lower(), hexcolor).lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    return tuple(int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))


def to_hex(c):
    return "#%02x%02x%02x" % tuple(round(max(0, min(1, v)) * 255) for v in c)


def luma(c):
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


def pick_tone(name, colors):
    """Tone from the icon's main color (its first clearly colored fill)."""
    if name in overrides:
        return overrides[name]
    for c in colors:
        h, s, v = colorsys.rgb_to_hsv(*c)
        if s < 0.25 or v < 0.2:
            continue
        deg = h * 360
        if deg < 15 or deg >= 330:
            return "maple"
        if deg < 40:
            return "pumpkin"
        if deg < 70:
            return "ochre"
        if deg < 170:
            return "moss"
        if deg < 260:
            # blue has no autumn leaf; spread blue apps over the tones
            # (stable per name) so they don't all look the same
            spread = ["moss", "ochre", "pumpkin", "maple", "berry", "bark"]
            return spread[zlib.crc32(name.encode()) % len(spread)]
        return "berry"
    return "bark"  # gray / black / white icons


def themed(name, svg):
    colors = [rgb(m.group(2)) for m in COLOR_RE.finditer(svg)]
    tone = tones[pick_tone(name, colors)]
    ink, tile = rgb(tone["ink"]), tone["tile"]
    light = rgb(cream)

    # per-icon contrast stretch (like `-auto-level -level 2%,92%`); elements
    # without a fill are black (shadows), so black is always the low end
    lumas = [luma(c) for c in colors] + [0.0]
    lo, hi = min(lumas), max(lumas)
    span = hi - lo if hi - lo > 0.05 else 1.0

    def ramp(lum):
        t = (lum - lo) / span
        t = max(0.0, min(1.0, (t - 0.02) / 0.90))
        return to_hex(tuple(i + t * (l - i) for i, l in zip(ink, light)))

    body = COLOR_RE.sub(lambda m: m.group(1) + ramp(luma(rgb(m.group(2)))), svg)

    # unwrap the original <svg> root and scale it into the tile
    root = ROOT_RE.search(body)
    end = body.rfind("</svg>")
    inner = body[root.end() : end]
    attrs = root.group(0)
    vb = re.search(r'viewBox="([^"]+)"', attrs)
    if vb:
        x, y, w, h = (float(v) for v in vb.group(1).replace(",", " ").split())
    else:
        x, y = 0.0, 0.0
        w = float(re.search(r'width="([\d.]+)', attrs).group(1))
        h = float(re.search(r'height="([\d.]+)', attrs).group(1))
    glyph = 64 * 0.64  # icon covers ~2/3 of the tile
    scale = glyph / max(w, h)
    off = (64 - glyph) / 2
    ns = " ".join(re.findall(r'xmlns(?::\w+)?="[^"]*"', attrs))
    if 'xmlns="' not in ns:
        ns = 'xmlns="http://www.w3.org/2000/svg" ' + ns
    ink_hex = to_hex(ink)
    return (
        f'<svg {ns} width="64" height="64" viewBox="0 0 64 64">\n'
        f' <rect x="2" y="2" width="60" height="60" rx="19" fill="{tile}"/>\n'
        f' <g transform="translate({off:.3f} {off:.3f}) scale({scale:.5f})'
        f' translate({-x:g} {-y:g})" fill="{ink_hex}" color="{ink_hex}">\n'
        f"{inner}\n </g>\n</svg>\n"
    )


os.makedirs(out, exist_ok=True)
count = 0
for entry in sorted(os.listdir(src)):
    if not entry.endswith(".svg") or "symbolic" in entry:
        continue
    name = entry[:-4]
    path = os.path.join(src, entry)
    target = os.readlink(path) if os.path.islink(path) else None
    # aliases stay symlinks, unless the alias has its own tone override
    if target and "/" not in target and name not in overrides:
        os.symlink(target, os.path.join(out, entry))
        continue
    with open(path) as f:
        svg = f.read()
    try:
        result = themed(name, svg)
    except Exception as e:  # odd file: keep the plain Papirus icon
        print(f"cottage-icons: skipping {name}: {e}", file=sys.stderr)
        continue
    with open(os.path.join(out, entry), "w") as f:
        f.write(result)
    count += 1

# drop symlinks whose target was skipped
for entry in os.listdir(out):
    p = os.path.join(out, entry)
    if os.path.islink(p) and not os.path.exists(p):
        os.remove(p)
print(f"cottage-icons: themed {count} icons")
