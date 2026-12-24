#!/usr/bin/env python3
"""Paint Claude Desktop's "stock-plus" theme with the current Omarchy theme colours.

Fills the block between `// omarchy-colors:begin` and `// omarchy-colors:end` in
every ~/.config/Claude*/claude-desktop-extra.jsonc that has those markers.
The app reads hand edits on restart.
"""
import colorsys
import re
import sys
import tomllib
from pathlib import Path

COLORS = Path.home() / ".local/state/omarchy/current/theme/colors.toml"
# How much of the theme's background tint to keep (1 = as the theme has it, 0 = neutral grey).
BG_SATURATION = 0.3
BLOCK = re.compile(r"(// omarchy-colors:begin[^\n]*\n)(.*?)([ \t]*// omarchy-colors:end)", re.S)


def rgb(hex_):
    h = hex_.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def mix(a, b, t):
    """t of colour a over colour b."""
    return "#" + "".join(f"{round((x * t + y * (1 - t)) * 255):02x}" for x, y in zip(rgb(a), rgb(b)))


def hsl(hex_):
    r, g, b = rgb(hex_)
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    return f"{h * 360:.0f} {s * 100:.1f}% {l * 100:.1f}%"


def desaturate(hex_, keep=BG_SATURATION):
    r, g, b = rgb(hex_)
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    return "#" + "".join(f"{round(x * 255):02x}" for x in colorsys.hls_to_rgb(h, l, s * keep))


def tokens(c):
    c = dict(c)
    for k in ("background", "dark_background", "darker_background", "lighter_background"):
        if k in c:
            c[k] = desaturate(c[k])
    bg, fg = c["background"], c["foreground"]
    tint = lambda k: mix(c[k], bg, 0.25)  # dark backdrop for badges/alerts
    t = {
        "--bg-000": c.get("lighter_background", bg),
        "--bg-100": bg,
        "--bg-200": c.get("dark_background", bg),
        "--bg-300": c.get("darker_background", bg),
        "--bg-400": c.get("darker_background", bg),
        "--bg-500": c.get("darker_background", bg),
        "--text-000": c.get("bright_foreground", fg),
        "--text-100": fg,
        "--text-200": c.get("light_foreground", fg),
        "--text-300": c.get("light_foreground", fg),
        "--text-400": c.get("dark_foreground", fg),
        "--text-500": c.get("dark_foreground", fg),
        "--border-100": fg, "--border-200": fg, "--border-300": fg, "--border-400": fg,
        "--accent-brand": c["accent"],
        "--accent-000": c.get("bright_blue", c["blue"]),
        "--accent-100": c["blue"], "--accent-200": c["blue"],
        "--accent-900": c.get("selection", tint("blue")),
        "--accent-pro-000": c.get("bright_magenta", c["magenta"]),
        "--accent-pro-100": c["magenta"], "--accent-pro-200": c["magenta"],
        "--accent-pro-900": tint("magenta"),
        "--danger-000": c.get("bright_red", c["red"]),
        "--danger-100": c["red"], "--danger-200": c["red"], "--danger-900": tint("red"),
        "--warning-000": c.get("bright_yellow", c["yellow"]),
        "--warning-100": c["yellow"], "--warning-200": c["yellow"], "--warning-900": tint("yellow"),
        "--success-000": c.get("bright_green", c["green"]),
        "--success-100": c["green"], "--success-200": c["green"], "--success-900": tint("green"),
        "--oncolor-100": bg, "--oncolor-200": bg, "--oncolor-300": bg,
    }
    out = {k: hsl(v) for k, v in t.items()}
    out["--claude-foreground-color"] = fg
    out["--claude-background-color"] = bg
    return out


def main():
    c = tomllib.loads(COLORS.read_text())
    lines = ",\n".join(f'      "{k}": "{v}"' for k, v in tokens(c).items()) + ",\n"
    for f in sorted(Path.home().glob(".config/Claude*/claude-desktop-extra.jsonc")):
        text = f.read_text()
        new, n = BLOCK.subn(lambda m: m.group(1) + lines + m.group(3), text)
        if n and new != text:
            f.write_text(new)
            print(f"claude-desktop-colors: {f} updated ({sys.argv[1] if len(sys.argv) > 1 else 'current theme'})")


if __name__ == "__main__":
    main()
