"""Generate hex-sticker logo variants for epianalogues.

Lorenz attractor (Lorenz himself proposed the method of analogues in 1969) in the
background; a rising epidemic curve with a highlighted recent window and a forecast
fan in the foreground; two nearby states on the attractor marked as 'analogues'.
"""
import math, sys

W, H = 518, 600
HEX = [(259, 4), (514, 151.5), (514, 448.5), (259, 596), (4, 448.5), (4, 151.5)]


def lorenz(n=14000, dt=0.005, s=10.0, r=28.0, b=8 / 3):
    x, y, z = 1.0, 1.0, 1.0
    out = []
    def f(x, y, z):
        return s * (y - x), x * (r - z) - y, x * y - b * z
    for i in range(n + 1500):
        k1 = f(x, y, z)
        k2 = f(x + dt / 2 * k1[0], y + dt / 2 * k1[1], z + dt / 2 * k1[2])
        k3 = f(x + dt / 2 * k2[0], y + dt / 2 * k2[1], z + dt / 2 * k2[2])
        k4 = f(x + dt * k3[0], y + dt * k3[1], z + dt * k3[2])
        x += dt / 6 * (k1[0] + 2 * k2[0] + 2 * k3[0] + k4[0])
        y += dt / 6 * (k1[1] + 2 * k2[1] + 2 * k3[1] + k4[1])
        z += dt / 6 * (k1[2] + 2 * k2[2] + 2 * k3[2] + k4[2])
        if i >= 1500:
            out.append((x, y, z))
    return out



from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
import os
FONT = os.environ.get("FIRA_SEMIBOLD", "FiraSans-SemiBold.ttf")  # Fira Sans SemiBold (SIL OFL), Google Fonts

def text_path(txt, cx, baseline, size, fill):
    f = TTFont(FONT); gs = f.getGlyphSet(); cmap = f.getBestCmap()
    upm = f["head"].unitsPerEm; sc = size / upm
    names = [cmap[ord(c)] for c in txt]
    total = sum(gs[n].width for n in names) * sc
    x = cx - total / 2
    pen = SVGPathPen(gs)
    for n in names:
        tp = TransformPen(pen, (sc, 0, 0, -sc, x, baseline))
        gs[n].draw(tp); x += gs[n].width * sc
    return f'<path d="{pen.getCommands()}" fill="{fill}"/>'

PTS = lorenz()


def mix(c1, c2, t):
    a = [int(c1[i:i + 2], 16) for i in (1, 3, 5)]
    b = [int(c2[i:i + 2], 16) for i in (1, 3, 5)]
    return "#" + "".join(f"{round(a[i] + (b[i] - a[i]) * t):02x}" for i in range(3))


def attractor_svg(cx, cy, sx, sz, c1, c2, width, op, chunks=70):
    # project x-z ("butterfly"), z up
    pts = [(cx + p[0] * sx, cy - (p[2] - 25) * sz) for p in PTS]
    n = len(pts)
    step = n // chunks
    out = []
    for k in range(chunks):
        seg = pts[k * step:(k + 1) * step + 1]
        t = k / (chunks - 1)
        d = "M" + " L".join(f"{a:.1f},{b:.1f}" for a, b in seg)
        out.append(f'<path d="{d}" fill="none" stroke="{mix(c1, c2, t)}" '
                   f'stroke-width="{width}" stroke-opacity="{op}" stroke-linejoin="round"/>')
    return "\n".join(out), pts


def analogue_marks(pts, col, ring):
    # current state = last point; analogue = nearest earlier point not in its recent past
    cur_i = len(pts) - 1
    cx, cy = pts[cur_i]
    best, bi = 1e9, 0
    for i in range(0, cur_i - 600, 3):
        d = (pts[i][0] - cx) ** 2 + (pts[i][1] - cy) ** 2
        if 14**2 < d < best:
            best, bi = d, i
    ax, ay = pts[bi]
    return (f'<line x1="{cx:.1f}" y1="{cy:.1f}" x2="{ax:.1f}" y2="{ay:.1f}" stroke="{col}" stroke-width="2" stroke-dasharray="3 3"/>'
            f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="6.5" fill="{col}" stroke="{ring}" stroke-width="2"/>'
            f'<circle cx="{ax:.1f}" cy="{ay:.1f}" r="6.5" fill="{ring}" stroke="{col}" stroke-width="2.5"/>')


def epi_curve():
    # rising wave: logistic-ish growth with noise-free weekly points
    ys = []
    for i in range(22):
        ys.append(4 + 95 / (1 + math.exp(-(i - 15) / 2.6)))
    return ys


def series_svg(x0, x1, ybase, yscale, line, accent, fan, bar):
    ys = epi_curve()
    nobs = 17
    n = len(ys)
    dx = (x1 - x0) / (n - 1)
    P = [(x0 + i * dx, ybase - ys[i] * yscale) for i in range(n)]
    out = []
    # bars for observed incidence
    bw = dx * 0.62
    for i in range(nobs):
        h = ys[i] * yscale
        out.append(f'<rect x="{P[i][0] - bw / 2:.1f}" y="{ybase - h:.1f}" width="{bw:.1f}" '
                   f'height="{h:.1f}" rx="2" fill="{bar}"/>')
    # forecast fan (widening)
    up, lo = [], []
    for j, i in enumerate(range(nobs - 1, n)):
        w = 3 + j * 5.5
        up.append((P[i][0], P[i][1] - w))
        lo.append((P[i][0], min(ybase, P[i][1] + w)))
    poly = up + lo[::-1]
    out.append('<polygon points="' + " ".join(f"{a:.1f},{b:.1f}" for a, b in poly) +
               f'" fill="{fan}" fill-opacity="0.45"/>')
    # observed line
    obs = P[:nobs]
    out.append('<polyline points="' + " ".join(f"{a:.1f},{b:.1f}" for a, b in obs) +
               f'" fill="none" stroke="{line}" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/>')
    # recent window highlighted (the 'state' used to find analogues)
    win = P[nobs - 4:nobs]
    out.append('<polyline points="' + " ".join(f"{a:.1f},{b:.1f}" for a, b in win) +
               f'" fill="none" stroke="{accent}" stroke-width="6.5" stroke-linecap="round" stroke-linejoin="round"/>')
    # forecast median dashed
    fc = P[nobs - 1:]
    out.append('<polyline points="' + " ".join(f"{a:.1f},{b:.1f}" for a, b in fc) +
               f'" fill="none" stroke="{accent}" stroke-width="4" stroke-dasharray="7 6" stroke-linecap="round"/>')
    for a, b in win:
        out.append(f'<circle cx="{a:.1f}" cy="{b:.1f}" r="4.2" fill="{accent}"/>')
    # baseline
    out.append(f'<line x1="{x0 - 14:.1f}" y1="{ybase}" x2="{x1 + 14:.1f}" y2="{ybase}" '
               f'stroke="{line}" stroke-opacity="0.5" stroke-width="2"/>')
    return "\n".join(out)


PALETTES = {
    "navy": dict(bg1="#0b1d33", bg2="#13325a", border="#e8a33d", a1="#3fb7c9", a2="#9ad7e0",
                 line="#e9f1f7", accent="#f2a541", fan="#f2a541", bar="#2c5582",
                 text="#f4f7fa", ring="#0b1d33", aop=0.55),
    "teal": dict(bg1="#062c2f", bg2="#0e4a4c", border="#f05d5e", a1="#7bd3b4", a2="#d9f2e6",
                 line="#f1faf6", accent="#f05d5e", fan="#f05d5e", bar="#1d6a66",
                 text="#ffffff", ring="#062c2f", aop=0.5),
    "light": dict(bg1="#fbf7f0", bg2="#f1e9dc", border="#1f3b5c", a1="#6b8fb5", a2="#c26a3c",
                  line="#1f3b5c", accent="#d1495b", fan="#d1495b", bar="#d9cdb8",
                  text="#1f3b5c", ring="#fbf7f0", aop=0.6),
}


def build(name, p):
    hexpts = " ".join(f"{a},{b}" for a, b in HEX)
    attr, apts = attractor_svg(259, 178, 7.0, 4.9, p["a1"], p["a2"], 1.3, p["aop"])
    marks = analogue_marks(apts, p["accent"], p["ring"])
    series = series_svg(112, 406, 420, 1.55, p["line"], p["accent"], p["fan"], p["bar"])
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">
<defs>
  <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{p["bg2"]}"/><stop offset="1" stop-color="{p["bg1"]}"/>
  </linearGradient>
  <clipPath id="hex"><polygon points="{hexpts}"/></clipPath>
</defs>
<polygon points="{hexpts}" fill="url(#bg)"/>
<g clip-path="url(#hex)">
{attr}
{marks}
{series}
</g>
{text_path("epianalogues", 259, 500, 47, p["text"])}
<polygon points="{hexpts}" fill="none" stroke="{p["border"]}" stroke-width="8" stroke-linejoin="round"/>
</svg>'''


def pyramid(svgs, gap=18):
    """Tessellate three logo SVG strings: svgs[0] on top, svgs[1] bottom-left, svgs[2] bottom-right."""
    import re
    dx, dy = W + gap, 444 + gap * 0.866
    def inner(s, k):
        body = re.search(r'<svg[^>]*>(.*)</svg>', s, re.S).group(1)
        for a in ("bg", "hex"):
            body = body.replace(f'id="{a}"', f'id="{a}{k}"').replace(f'url(#{a})', f'url(#{a}{k})')
        return body
    TW, TH = 2 * W + gap, int(dy + H) + 2
    pos = [((TW - W) / 2, 0), (0, dy), (dx, dy)]
    g = "\n".join(f'<g transform="translate({x:.1f},{y:.1f})">{inner(s, k)}</g>'
                  for k, (s, (x, y)) in enumerate(zip(svgs, pos)))
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {TW} {TH}" width="{TW}" height="{TH}">\n{g}\n</svg>'


if __name__ == "__main__":
    # usage: FIRA_SEMIBOLD=/path/FiraSans-SemiBold.ttf python3 data-raw/make_logo.py man/figures
    # then: rsvg-convert -w 480 logo.svg -o logo.png; -w 360 for the logo_<variant>.png files;
    out = sys.argv[1]
    for k, v in PALETTES.items():
        open(f"{out}/logo_{k}.svg", "w").write(build(k, v))
    open(f"{out}/logo.svg", "w").write(build("light", PALETTES["light"]))  # main logo
    open(f"{out}/logo_pyramid.svg", "w").write(
        pyramid([build(k, PALETTES[k]) for k in ("navy", "light", "teal")]))
    # logo_pyramid.png: rsvg-convert -w 520
