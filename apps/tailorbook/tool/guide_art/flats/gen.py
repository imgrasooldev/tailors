"""Generates assets/guide/art/flat-<id>.svg garment flats (front view).

Style: see assets/guide/art/STYLE.md. Symmetric outlines are written as a
right half (from a point on the centre line x=200) and mirrored.
"""
import os

OUT = 'T:/apps/tailorbook/assets/guide/art'
INK = '#1F3A5F'
FILL = '#F3F5F9'
FILL2 = '#DCE3EE'
ACCENT = '#E9D7B4'
STITCH = '#6B7A90'
C = 200.0

LINE = f'stroke="{INK}" stroke-width="2.5" stroke-linejoin="round" stroke-linecap="round"'
THIN = f'stroke="{INK}" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round"'
TOP = f'stroke="{STITCH}" stroke-width="1.4" stroke-dasharray="5 4" fill="none" stroke-linecap="round"'
FOLD = f'stroke="{STITCH}" stroke-width="1.2" stroke-dasharray="10 4 2 4" fill="none"'


def f(v):
    return ('%.1f' % v).rstrip('0').rstrip('.')


def pt(p):
    return f'{f(p[0])} {f(p[1])}'


def mx(p):
    return (2 * C - p[0], p[1])


def sym(start, segs, close=True):
    """start on the centre line; segs = [('L',p) | ('C',c1,c2,p)] for the
    right half, ending on the centre line (or anywhere: closes back)."""
    d = [f'M{pt(start)}']
    for s in segs:
        if s[0] == 'L':
            d.append(f'L{pt(s[1])}')
        else:
            d.append(f'C{pt(s[1])} {pt(s[2])} {pt(s[3])}')
    # mirrored, reversed
    pts = [start] + [s[-1] for s in segs]
    for i in range(len(segs) - 1, -1, -1):
        s = segs[i]
        prev = pts[i]
        if s[0] == 'L':
            d.append(f'L{pt(mx(prev))}')
        else:
            d.append(f'C{pt(mx(s[2]))} {pt(mx(s[1]))} {pt(mx(prev))}')
    if close:
        d.append('Z')
    return ' '.join(d)


def path(d, fill=FILL, style=LINE):
    if 'fill=' in style:
        return f'<path d="{d}" {style}/>'
    return f'<path d="{d}" fill="{fill}" {style}/>'


def line(*pts_, style=TOP):
    return f'<path d="M{pt(pts_[0])} ' + ' '.join(f'L{pt(p)}' for p in pts_[1:]) + f'" {style}/>'


def both(fn):
    """Return svg for a right-side element and its mirror. fn(m) gets a
    mapping function m(p) -> p (identity or mirror)."""
    return fn(lambda p: p) + fn(mx)


def poly(m, pts_, fill=FILL, style=LINE, close=True):
    """pts_: (x, y) for a line, or ((c1), (c2), (p)) for a cubic."""
    d = [f'M{pt(m(pts_[0]))}']
    for p in pts_[1:]:
        if isinstance(p[0], tuple):
            d.append(f'C{pt(m(p[0]))} {pt(m(p[1]))} {pt(m(p[2]))}')
        else:
            d.append(f'L{pt(m(p))}')
    if close:
        d.append('Z')
    if 'fill=' in style:
        return f'<path d="{' '.join(d)}" {style}/>'
    return f'<path d="{' '.join(d)}" fill="{fill}" {style}/>'


def button(x, y, r=4):
    return f'<circle cx="{f(x)}" cy="{f(y)}" r="{r}" fill="#FFFFFF" stroke="{INK}" stroke-width="1.5"/>'


def svg(body, w=400, h=500):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}">\n' + body + '\n</svg>\n'


# ---------------------------------------------------------------- tops

def sleeve(kind='full', fill=FILL, sh=(262, 70), arm=(272, 140)):
    """Right sleeve polygon (mirror with both())."""
    if kind == 'full':
        p = [sh, (316, 94), (342, 252), (304, 260), arm]
    elif kind == 'slim':
        p = [sh, (312, 94), (334, 254), (302, 260), arm]
    elif kind == 'three4':
        p = [sh, (316, 94), (334, 200), (296, 208), arm]
    elif kind == 'short':
        p = [sh, (318, 92), (330, 140), (292, 150), arm]
    elif kind == 'cap':
        p = [sh, (300, 84), (298, 120), arm]
    elif kind == 'bell':
        return lambda m: poly(m, [sh, (316, 94), (328, 176),
                                 ((350, 214), (366, 246), (372, 264)),
                                 ((350, 276), (316, 278), (292, 268)),
                                 ((296, 236), (298, 210), (296, 184)), arm], fill)
    elif kind == 'balloon':
        return lambda m: poly(m, [sh, ((300, 80), (330, 92), (338, 150)),
                                 ((346, 200), (338, 236), (326, 244)),
                                 (322, 262), (300, 264), (302, 244),
                                 ((290, 232), (280, 190), arm)], fill)
    elif kind == 'suit':
        p = [(258, 66), (310, 86), (338, 256), (300, 262), arm]
    else:
        raise ValueError(kind)
    return lambda m: poly(m, p, fill)


def cuff_line(kind='full'):
    if kind in ('full', 'suit'):
        return both(lambda m: line(m((339, 236)), m((302, 244))))
    if kind == 'slim':
        return both(lambda m: line(m((332, 238)), m((302, 244))))
    if kind == 'three4':
        return both(lambda m: line(m((332, 188)), m((297, 195))))
    return ''


def kameez_body(length=432, slit=330, hem='straight', flare=0, fill=FILL,
                waist=None, neck_depth=12):
    """Straight / A-line kameez body, neck at y=52, shoulders y=70."""
    hx = 272 + flare
    hem_y = length
    if hem == 'round':
        segs = [('C', (210, 52 + neck_depth), (224, 58), (230, 52)), ('L', (262, 70)), ('L', (272, 140))]
        if waist:
            segs += [('C', (270, 180), (waist, 220), (waist, 240))]
        if slit:
            segs += [('L', (hx - 2, slit))]
        segs += [('L', (hx, hem_y - 26)),
                 ('C', (hx - 10, hem_y + 4), (230, hem_y + 6), (C, hem_y + 6))]
        return sym((C, 52 + neck_depth), segs)
    segs = [('C', (212, 52 + neck_depth), (224, 58), (230, 52)), ('L', (262, 70)), ('L', (272, 140))]
    if waist:
        segs += [('C', (270, 180), (waist, 220), (waist, 240))]
    if slit:
        segs += [('L', (hx - 2, slit))]
    segs += [('L', (hx, hem_y)), ('L', (C, hem_y + 4))]
    return sym((C, 52 + neck_depth), segs)


def slits(slit, length, flare=0, side=272):
    x0 = side - 2 + flare
    x1 = side + flare
    return both(lambda m: line(m((x0, slit)), m((x0 - 8, slit)), style=THIN + ' fill="none"'))


def band_collar(fill=FILL2, h=12):
    return path(f'M170 52 C180 {52 - h} 220 {52 - h} 230 52 C220 64 180 64 170 52 Z', fill)


def shirt_collar(fill=FILL2):
    # stand + two collar points
    stand = path('M168 50 C180 38 220 38 232 50 C222 60 178 60 168 50 Z', fill)
    pts_ = both(lambda m: poly(m, [(200, 60), ((214, 58), (226, 54), (232, 50)), (240, 64), (214, 84)], fill))
    return stand + pts_


def round_neck():
    return path('M170 52 C182 74 218 74 230 52', 'none', THIN)


def placket(top=60, bottom=150, n=3, hidden=False, x=200, w=8):
    out = path(f'M{x - w} {top} L{x - w} {bottom} L{x + w} {bottom} L{x + w} {top}', 'none', THIN)
    if hidden:
        return out + line((x + w - 3, top + 4), (x + w - 3, bottom - 4))
    step = (bottom - top - 20) / max(1, n - 1)
    return out + ''.join(button(x, top + 16 + i * step) for i in range(n))


def hem_stitch(y, x0=132, x1=268):
    return line((x0, y - 8), (x1, y - 8))


# ---------------------------------------------------------------- bottoms

def shalwar(top=420, fill=FILL2, width=1.0, bottom=478):
    a = 54 * width
    return path(f'M{C - a} {top} L{C - a - 4} {bottom} L{C - 14} {bottom} L{C - 4} {top + 12} '
                f'L{C + 4} {top + 12} L{C + 14} {bottom} L{C + a + 4} {bottom} L{C + a} {top} Z', fill)


def trouser(top=420, fill=FILL2, leg=(150, 186), bottom=478):
    o, i = leg
    return path(f'M{o + 2} {top} L{o} {bottom} L{i} {bottom} L{C - 2} {top + 12} L{C + 2} {top + 12} '
                f'L{2 * C - i} {bottom} L{2 * C - o} {bottom} L{2 * C - o - 2} {top} Z', fill)


def gathers(xs, y0, y1):
    return ''.join(line((x, y0), (x + 1, y1), style=f'stroke="{STITCH}" stroke-width="1.2" fill="none"') for x in xs)


# ---------------------------------------------------------------- full pant (standalone)

def pant(fill=FILL, waist_y=60, hem_y=470, wide=False, pleats=0, crease=True,
         chino=False, cuffed=False, rise=150):
    w = 66
    hip = 76
    ho, hi = (120, 194) if wide else (140, 194)
    hy = waist_y + rise * 0.8
    segs = [('L', (C + w, waist_y)), ('C', (C + w + 6, waist_y + rise * 0.33), (C + hip, waist_y + rise * 0.6), (C + hip, hy)),
            ('L', (2 * C - ho, hem_y)), ('L', (2 * C - hi, hem_y)), ('L', (C + 2, waist_y + rise)), ('L', (C, waist_y + rise))]
    body = path(sym((C, waist_y), segs), fill)
    band = path(f'M{C - w} {waist_y} L{C + w} {waist_y} L{C + w + 1} {waist_y + 16} L{C - w - 1} {waist_y + 16} Z', FILL2)
    loops = ''.join(path(f'M{x - 3} {waist_y - 2} L{x + 3} {waist_y - 2} L{x + 3} {waist_y + 18} L{x - 3} {waist_y + 18} Z', FILL2, THIN)
                    for x in (C - 50, C - 20, C + 20, C + 50))
    btn = button(C - 8, waist_y + 8, 3.5)
    fly = path(f'M{C - 2} {waist_y + 16} L{C - 2} {waist_y + 92} C{C - 2} {waist_y + 104} {C - 14} {waist_y + 104} {C - 18} {waist_y + 96} L{C - 18} {waist_y + 16}', 'none', TOP)
    if chino:
        pockets = both(lambda m: poly(m, [(C + 48, waist_y + 16), (C + 74, waist_y + 74)], 'none', THIN, close=False))
    else:
        pockets = both(lambda m: poly(m, [(C + 52, waist_y + 16), ((C + 60, waist_y + 40), (C + 68, waist_y + 56), (C + 75, waist_y + 66))], 'none', THIN, close=False))
    pl = ''
    for k in range(pleats):
        pl += both(lambda m, k=k: line(m((C + 30 + k * 12, waist_y + 16)), m((C + 30 + k * 12, waist_y + 50)), style=THIN + ' fill="none"'))
    cr = ''
    if crease:
        cr = both(lambda m: line(m((C + 36, waist_y + 52)), m(((2 * C - ho + 2 * C - hi) / 2, hem_y - 4)), style=FOLD))
    cf = ''
    if cuffed:
        cf = both(lambda m: line(m((2 * C - ho - 1, hem_y - 18)), m((2 * C - hi + 1, hem_y - 18)), style=THIN + ' fill="none"'))
    hemst = both(lambda m: line(m((2 * C - ho - 1, hem_y - 7)), m((2 * C - hi + 1, hem_y - 7))))
    return body + band + loops + btn + fly + pockets + pl + cr + cf + hemst


# ---------------------------------------------------------------- jackets

def jacket(length=300, fill=FILL, lapel=True, band=False, open_front=False,
           pockets=True, buttons=2, sleeves=True, waistcoat=False, flare=0, lapel_fill=None):
    out = ''
    if sleeves:
        out += both(sleeve('suit', fill))
        out += both(lambda m: line(m((336, 236)), m((300, 242))))
    # body: right half drawn as a front panel from centre neck down
    hx = 272 + flare
    if waistcoat:
        body = sym((C, 70), [('C', (214, 66), (224, 60), (228, 52)), ('L', (254, 62)),
                             ('C', (250, 100), (262, 124), (270, 140)),
                             ('L', (hx, length - 24)), ('L', (C + 20, length)), ('L', (C, length - 8))])
    else:
        body = sym((C, 60), [('C', (214, 58), (224, 54), (228, 50)), ('L', (260, 66)), ('L', (272, 140)),
                             ('C', (268, 190), (266, 210), (268, 230)), ('L', (hx, length)),
                             ('C', (240, length + 4), (214, length + 4), (C, length + 2))])
    out += path(body, fill)
    if open_front:
        # inner kurta showing between open fronts
        out += path(f'M{C - 14} 76 L{C + 14} 76 L{C + 22} {length} L{C - 22} {length} Z', FILL2)
    if lapel:
        out += both(lambda m: poly(m, [(C, 60), (228, 50), (236, 72), (226, 82), (C + 4, 176)], lapel_fill or fill))
        out += both(lambda m: line(m((236, 72)), m((226, 82)), style=THIN + ' fill="none"'))
        out += path(f'M{C} 60 L{C - 10} 56 L{C - 6} 70 Z', FILL2, THIN)
    if band:
        out += path('M174 54 C182 38 218 38 226 54 C216 62 184 62 174 54 Z', FILL2)
        out += line((C, 62), (C, length - 6), style=THIN + ' fill="none"')
    if buttons:
        top = 190 if lapel else 76
        bottom = (length - 40) if not lapel else 236
        if waistcoat:
            top, bottom = 84, length - 22
        step = (bottom - top) / max(1, buttons - 1)
        for i in range(buttons):
            out += button(C + (4 if lapel else 0), top + i * step)
    if pockets:
        y = length - 70 if not waistcoat else length - 60
        if waistcoat:
            out += both(lambda m: line(m((C + 26, y)), m((C + 54, y - 4)), style=THIN + ' fill="none"'))
            out += both(lambda m: line(m((C + 30, 120)), m((C + 52, 116)), style=THIN + ' fill="none"'))
        else:
            out += both(lambda m: poly(m, [(C + 26, y), (C + 62, y - 2), (C + 62, y + 10), (C + 26, y + 12)], fill, THIN))
            out += line((C - 58, 124), (C - 30, 122), style=THIN + ' fill="none"')
    return out


# ---------------------------------------------------------------- skirts

def flare_skirt(top_y, bottom_y, top_half, bottom_half, fill=FILL, kalis=0, tiers=None, border=None):
    out = path(sym((C, top_y), [('L', (C + top_half, top_y)),
                                ('C', (C + top_half + 20, top_y + 60), (C + bottom_half - 10, bottom_y - 40), (C + bottom_half, bottom_y)),
                                ('C', (C + bottom_half * 0.6, bottom_y + 10), (C + 30, bottom_y + 12), (C, bottom_y + 12))]), fill)
    for k in range(1, kalis + 1):
        t = k / (kalis + 1)
        xt = C - top_half + 2 * top_half * t
        xb = C - bottom_half + 2 * bottom_half * t
        yb = bottom_y + 12 - 10 * (1 - abs(2 * t - 1)) * 0 - 4
        out += line((xt, top_y + 2), (xb, bottom_y + 6 * (1 - abs(2 * t - 1)) + 4), style=f'stroke="{STITCH}" stroke-width="1.2" fill="none"')
    if tiers:
        for ty in tiers:
            frac = (ty - top_y) / (bottom_y - top_y)
            hw = top_half + (bottom_half - top_half) * frac
            out += path(f'M{C - hw} {ty} C{C - hw * 0.5} {ty + 8} {C + hw * 0.5} {ty + 8} {C + hw} {ty}', 'none', THIN)
            out += gathers([C - hw * 0.7 + i * hw * 0.35 for i in range(5)], ty + 4, ty + 18)
    if border:
        bh = border
        out += path(f'M{C - bottom_half} {bottom_y} C{C - bottom_half * 0.6} {bottom_y + 10} {C - 30} {bottom_y + 12} {C} {bottom_y + 12} '
                    f'C{C + 30} {bottom_y + 12} {C + bottom_half * 0.6} {bottom_y + 10} {C + bottom_half} {bottom_y} '
                    f'L{C + bottom_half - 4} {bottom_y - bh} C{C + bottom_half * 0.6 - 4} {bottom_y - bh + 10} {C + 30} {bottom_y - bh + 12} {C} {bottom_y - bh + 12} '
                    f'C{C - 30} {bottom_y - bh + 12} {C - bottom_half * 0.6 + 4} {bottom_y - bh + 10} {C - bottom_half + 4} {bottom_y - bh} Z', ACCENT, THIN)
    return out


def dots(xs, ys, color, r=3):
    return ''.join(f'<circle cx="{f(x)}" cy="{f(y)}" r="{r}" fill="{color}"/>' for x in xs for y in ys)


def scale_group(content, tx, ty, s):
    return f'<g transform="translate({f(tx)} {f(ty)}) scale({s})">{content}</g>'
