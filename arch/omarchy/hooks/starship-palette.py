#!/usr/bin/env python3
"""Update only Starship's Omarchy palette after a theme change."""
from pathlib import Path
import re
import subprocess


def rgb(color):
    return [int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)]


def luminance(color):
    channels = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
                for v in rgb(color)]
    return sum(v * w for v, w in zip(channels, (0.2126, 0.7152, 0.0722)))


def contrast(a, b):
    lo, hi = sorted((luminance(a), luminance(b)))
    return (hi + 0.05) / (lo + 0.05)


def mix(a, b, amount):
    return '#' + ''.join(f'{round((x * (1 - amount) + y * amount) * 255):02x}'
                         for x, y in zip(rgb(a), rgb(b)))


def main():
    config = (Path.home() / '.config/starship.toml').resolve()  # follow the dotfiles link so the swap below keeps it
    if not config.exists():
        return
    colors = dict(line.split('\t', 1) for line in subprocess.check_output(
        ['omarchy', 'theme', 'color', '--all'], text=True).splitlines())
    background, foreground = colors['background'], colors['foreground']
    backgrounds = {
        'logo': colors['cyan'],
        'directory': colors['accent'],
        'git': mix(background, foreground, 0.32),
        'runtime': mix(background, foreground, 0.20),
        'time': mix(background, foreground, 0.16),
    }
    palette = {}
    for segment, bg in backgrounds.items():
        fg = max((foreground, background), key=lambda c: contrast(c, bg))
        if contrast(fg, bg) < 4.5:
            fg = max(('#000000', '#ffffff'), key=lambda c: contrast(c, bg))
        palette[segment + '_bg'] = bg
        palette[segment + '_fg'] = fg
    content = config.read_text()
    # Preserve every other table and any subsequent edits to prompt modules.
    content = re.sub(r'(?ms)^\[palettes\.omarchy\]\n.*?(?=^\[|\Z)', '', content)
    content = content.rstrip() + '\n\n[palettes.omarchy]\n'
    content += ''.join(f'{key} = "{value}"\n' for key, value in palette.items())
    temporary = config.with_name('.starship.toml.theme-tmp')
    temporary.write_text(content)
    temporary.chmod(config.stat().st_mode & 0o777)
    temporary.replace(config)


if __name__ == '__main__':
    main()
