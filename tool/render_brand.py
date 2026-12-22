#!/usr/bin/env python3
"""Draws the Matumizi logo and renders every brand image from it.

Usage: python3 tool/render_brand.py
Needs Google Chrome (renders the SVGs). Writes assets/brand/*.svg and *.png,
then run:
  dart run flutter_launcher_icons
  dart run flutter_native_splash:create

The mark: a receipt slipping into a wallet, on the brand purple.
"""
import pathlib
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / 'assets' / 'brand'
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'

DEFS = '''
<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
  <stop offset="0" stop-color="#9447FF"/><stop offset="1" stop-color="#5512CC"/>
</linearGradient>
<radialGradient id="glow" cx="0.2" cy="0.1" r="0.8">
  <stop offset="0" stop-color="#FFFFFF" stop-opacity="0.20"/>
  <stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>
</radialGradient>
<linearGradient id="wallet" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#FF9B5C"/><stop offset="1" stop-color="#F0561F"/>
</linearGradient>
<linearGradient id="receipt" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#EEE6FF"/>
</linearGradient>
<linearGradient id="clasp" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#F1EAFF"/>
</linearGradient>
<mask id="receiptCut">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <g transform="rotate(-6 483 396)" fill="#000000">
    <rect x="370" y="270" width="226" height="30" rx="15"/>
    <rect x="370" y="330" width="196" height="30" rx="15"/>
    <rect x="370" y="390" width="120" height="30" rx="15"/>
  </g>
  <rect x="234" y="434" width="572" height="362" rx="94" fill="#000000"/>
</mask>
<mask id="walletCut">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <path d="M312 512 H728" stroke="#000000" stroke-width="14" stroke-linecap="round"
        stroke-dasharray="30 24"/>
  <rect x="610" y="550" width="232" height="156" rx="78" fill="#000000"/>
</mask>
<mask id="claspCut">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <circle cx="690" cy="628" r="28" fill="#000000"/>
</mask>
'''

BACKGROUND = '''
<rect width="1024" height="1024" fill="url(#bg)"/>
<rect width="1024" height="1024" fill="url(#glow)"/>
'''

# The mark: a receipt slipping into a wallet, with a spark of attention.
# Everything is tilted a little, as if just put away.
TILT = 'translate(-14 6) rotate(-7 512 540)'

SYMBOL = f'''
<g transform="{TILT}">
  <rect x="318" y="196" width="330" height="400" rx="40" fill="url(#receipt)"
        transform="rotate(-6 483 396)"/>
  <g transform="rotate(-6 483 396)" fill="#8E4DF7">
    <rect x="370" y="270" width="226" height="30" rx="15"/>
    <rect x="370" y="330" width="196" height="30" rx="15" fill-opacity="0.75"/>
    <rect x="370" y="390" width="120" height="30" rx="15" fill-opacity="0.55"/>
  </g>
  <rect x="250" y="474" width="540" height="330" rx="78" fill="#2E0880" fill-opacity="0.30"/>
  <rect x="250" y="450" width="540" height="330" rx="78" fill="url(#wallet)"/>
  <path d="M312 512 H728" stroke="#FFFFFF" stroke-opacity="0.75" stroke-width="12"
        stroke-linecap="round" stroke-dasharray="30 24"/>
  <rect x="626" y="576" width="200" height="124" rx="62" fill="#2E0880" fill-opacity="0.18"/>
  <rect x="626" y="566" width="200" height="124" rx="62" fill="url(#clasp)"/>
  <circle cx="690" cy="628" r="28" fill="#6420DA"/>
</g>
<g stroke="#FF8A4C" stroke-width="30" stroke-linecap="round">
  <path d="M716 236 L748 172"/><path d="M770 296 L828 244"/>
</g>
'''

# One colour, for Android 13 themed icons: details are cut out.
SYMBOL_MONO = f'''
<g transform="{TILT}" fill="#FFFFFF">
  <rect x="318" y="196" width="330" height="400" rx="40" mask="url(#receiptCut)"
        transform="rotate(-6 483 396)"/>
  <rect x="250" y="450" width="540" height="330" rx="78" mask="url(#walletCut)"/>
  <rect x="626" y="566" width="200" height="124" rx="62" mask="url(#claspCut)"/>
</g>
<g stroke="#FFFFFF" stroke-width="30" stroke-linecap="round">
  <path d="M716 236 L748 172"/><path d="M770 296 L828 244"/>
</g>
'''

# Android adaptive icons: flutter_launcher_icons already insets these layers
# by 16% on each side, which gives the symbol about the same size as on iOS.
ADAPTIVE = ''

def svg(body, size=1024):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" '
            f'width="{size}" height="{size}"><defs>{DEFS}</defs>{body}</svg>\n')


def rounded(body):
    """The icon as a badge: rounded corners, transparent outside."""
    return (f'<clipPath id="r"><rect width="1024" height="1024" rx="230"/></clipPath>'
            f'<g clip-path="url(#r)">{body}</g>')


def centred(body, scale):
    return f'<g transform="translate(512 512) scale({scale}) translate(-512 -512)">{body}</g>'


# Google Play feature graphic (1024 x 500, uploaded in the Play Console, one
# per listing language). Play may crop the edges and draw a play button in the
# middle, so the logo and text sit in a centred band, away from the sides.
FONT = (ROOT / 'assets' / 'fonts').as_uri()


def feature_graphic(tagline, tagline_size):
    badge = 210
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 500"
  width="1024" height="500"><defs>{DEFS}
<style>
  @font-face {{ font-family: P; font-weight: 700; src: url('{FONT}/Poppins-Bold.ttf'); }}
  @font-face {{ font-family: P; font-weight: 500; src: url('{FONT}/Poppins-Medium.ttf'); }}
</style>
<linearGradient id="fg" x1="0" y1="0" x2="1024" y2="500" gradientUnits="userSpaceOnUse">
  <stop offset="0" stop-color="#9447FF"/><stop offset="1" stop-color="#4A0FB5"/>
</linearGradient>
<filter id="shadow" x="-30%" y="-30%" width="160%" height="160%">
  <feDropShadow dx="0" dy="18" stdDeviation="22" flood-color="#1E0560" flood-opacity="0.45"/>
</filter>
</defs>
<rect width="1024" height="500" fill="url(#fg)"/>
<circle cx="80" cy="40" r="300" fill="#FFFFFF" fill-opacity="0.07"/>
<circle cx="980" cy="520" r="260" fill="#FFFFFF" fill-opacity="0.05"/>
<circle cx="900" cy="70" r="70" fill="#FF8A4C" fill-opacity="0.18"/>
<g transform="translate(-6 0)">
  <g filter="url(#shadow)" transform="translate(150 {250 - badge / 2}) scale({badge / 1024})">
    {rounded(BACKGROUND + SYMBOL)}
  </g>
  <text x="404" y="246" font-family="P" font-weight="700" font-size="92"
        fill="#FFFFFF" letter-spacing="-1">Matumizi</text>
  <text x="408" y="304" font-family="P" font-weight="500" font-size="{tagline_size}"
        fill="#FFFFFF" fill-opacity="0.85">{tagline}</text>
</g>
</svg>
'''


FILES = {
    # Full icon, square: iOS and stores mask the corners themselves.
    'app_icon': (svg(BACKGROUND + SYMBOL), 1024),
    # The logo inside the app (welcome and auth screens).
    'app_logo': (svg(rounded(BACKGROUND + SYMBOL)), 512),
    # Google Play listing icon (uploaded in the Play Console, not built into
    # the app): 512 px, square and full-bleed, Play rounds the corners.
    'play_store_icon': (svg(BACKGROUND + SYMBOL), 512),
    # Android adaptive icon layers.
    'adaptive_background': (svg(BACKGROUND), 1024),
    'adaptive_foreground': (svg(f'<g transform="{ADAPTIVE}">{SYMBOL}</g>'), 1024),
    'adaptive_monochrome': (svg(f'<g transform="{ADAPTIVE}">{SYMBOL_MONO}</g>'), 1024),
    # Launch screen: Android 12+ always draws an icon, this one is empty so
    # it shows the background alone (the welcome screen brings the logo).
    'splash_blank': (svg(''), 1152),
    # Google Play feature graphics, one per listing language.
    'play_feature_graphic_fr': (feature_graphic('Suivi des dépenses et du budget', 30), (1024, 500)),
    'play_feature_graphic_en': (feature_graphic('Expense and budget tracker', 30), (1024, 500)),
}


def render(svg_path, png_path, size):
    width, height = size if isinstance(size, tuple) else (size, size)
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run([
            CHROME, '--headless', '--disable-gpu', '--hide-scrollbars',
            '--default-background-color=00000000', f'--user-data-dir={tmp}',
            f'--window-size={width},{height}', f'--screenshot={png_path}',
            svg_path.as_uri(),
        ], check=True, capture_output=True)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (content, size) in FILES.items():
        svg_path = OUT / f'{name}.svg'
        svg_path.write_text(content.replace('width="1024" height="1024"><defs>',
                                            f'width="{size}" height="{size}"><defs>', 1))
        render(svg_path, OUT / f'{name}.png', size)
        print(f'{name}.png  {size}')


main()
