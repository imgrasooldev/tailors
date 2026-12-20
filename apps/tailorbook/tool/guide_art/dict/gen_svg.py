"""Generates dict-*.svg (200x200) and measure-*.svg (400x500) drawings."""
import math
import os
import sys

OUT = sys.argv[1] if len(sys.argv) > 1 else 'T:/apps/tailorbook/assets/guide/art'
INK, F, F2, ACC, ST, BR = '#1F3A5F', '#F3F5F9', '#DCE3EE', '#E9D7B4', '#6B7A90', '#B8873B'
SKIN = '#EEF1F6'
W = 2.2  # outline weight on the 200 canvas


def n(v):
    v = round(v, 1)
    return str(int(v)) if v == int(v) else str(v)


def pt(p):
    return f'{n(p[0])} {n(p[1])}'


def mir(p, cx=100):
    return (2 * cx - p[0], p[1])


def d_of(start, segs):
    d = f'M{pt(start)}'
    for s in segs:
        if s[0] == 'L':
            d += f' L{pt(s[1])}'
        else:
            d += f' C{pt(s[1])} {pt(s[2])} {pt(s[3])}'
    return d


def mirror(start, segs, cx=100):
    return mir(start, cx), [(s[0],) + tuple(mir(q, cx) for q in s[1:]) for s in segs]


def sym(start, segs, cx=100):
    """Closed symmetric outline: start on the axis, segs go round the left
    side and end on the axis; the right side is mirrored back."""
    d = d_of(start, segs)
    pts = [start] + [s[-1] for s in segs]
    for i in range(len(segs) - 1, -1, -1):
        s, prev = segs[i], pts[i]
        if s[0] == 'L':
            d += f' L{pt(mir(prev, cx))}'
        else:
            d += f' C{pt(mir(s[2], cx))} {pt(mir(s[1], cx))} {pt(mir(prev, cx))}'
    return d + ' Z'


def P(d, fill=F, w=W):
    return (f'<path d="{d}" fill="{fill}" stroke="{INK}" stroke-width="{w}" '
            'stroke-linejoin="round" stroke-linecap="round"/>')


def Ln(d, w=W, color=INK):
    return (f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{w}" '
            'stroke-linejoin="round" stroke-linecap="round"/>')


def S(d):  # topstitch
    return f'<path d="{d}" fill="none" stroke="{ST}" stroke-width="1.3" stroke-dasharray="4 3"/>'


def FOLD(d):
    return f'<path d="{d}" fill="none" stroke="{ST}" stroke-width="1.2" stroke-dasharray="10 4 2 4"/>'


def BTN(x, y, r=3.4):
    return f'<circle cx="{n(x)}" cy="{n(y)}" r="{r}" fill="#FFFFFF" stroke="{INK}" stroke-width="1.4"/>'


def both(start, segs, fill=F, w=W, closed=True):
    """Draw a left-side shape and its mirror."""
    z = ' Z' if closed else ''
    a = d_of(start, segs) + z
    ms, mseg = mirror(start, segs)
    b = d_of(ms, mseg) + z
    if fill is None:
        return Ln(a, w) + Ln(b, w)
    return P(a, fill, w) + P(b, fill, w)


def tube(d, inner=F, w_out=8, w_in=4.6):
    """A fabric layer seen in cross-section: an outlined thick line."""
    return (f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="{w_out}" stroke-linecap="round" stroke-linejoin="round"/>'
            f'<path d="{d}" fill="none" stroke="{inner}" stroke-width="{w_in}" stroke-linecap="round" stroke-linejoin="round"/>')


def svg(body, w=200, h=200):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}">\n'
            + body + '\n</svg>\n')


ART = {}

# ---------------------------------------------------------------- necklines
NP = (80, 30)


def bodice(center, neck_segs, neckpt=NP, back=True, extra=''):
    segs = list(neck_segs) + [
        ('L', (54, 40)), ('L', (26, 56)), ('L', (32, 90)), ('L', (54, 86)),
        ('C', (52, 120), (50, 160), (50, 184)), ('L', (100, 184)),
    ]
    out = ''
    if back:
        x = neckpt[0]
        out += P(f'M{n(x)} {n(neckpt[1])} C{n(x + 8)} {n(neckpt[1] + 9)} {n(200 - x - 8)} {n(neckpt[1] + 9)} '
                 f'{n(200 - x)} {n(neckpt[1])} L{n(200 - x)} 110 L{n(x)} 110 Z', F2)
    out += P(sym(center, segs))
    # shoulder / armhole seams
    out += S('M54 41 C55 60 55 74 54 86') + S('M146 41 C145 60 145 74 146 86')
    return out + extra


def neck_stitch(d):
    return S(d)


ART['dict-necklines-round'] = bodice((100, 60), [('C', (87, 60), (80, 47), (80, 30))],
                                     extra=S('M84 31 C85 46 90 55 100 55 C110 55 115 46 116 31'))
ART['dict-necklines-v'] = bodice((100, 82), [('L', (80, 30))],
                                 extra=S('M85 31 L100 74 L115 31'))
ART['dict-necklines-boat'] = bodice((100, 44), [('C', (82, 44), (72, 40), (64, 34))], neckpt=(64, 34),
                                    extra=S('M68 37 C76 41 88 40.5 100 40.5 C112 40.5 124 41 132 37'))
ART['dict-necklines-square'] = bodice((100, 66), [('L', (82, 66)), ('L', (80, 30))],
                                      extra=S('M85 31 L86 61 L114 61 L115 31'))
ART['dict-necklines-sweetheart'] = bodice((100, 56), [('C', (97, 68), (84, 72), (82, 58)), ('L', (80, 30))],
                                          extra=S('M85 31 L86 57 C87 64 96 64 100 52 C104 64 113 64 114 57 L115 31'))
ART['dict-necklines-keyhole'] = bodice((100, 72), [('C', (93, 72), (91, 58), (96, 45)), ('C', (88, 44), (81, 40), (80, 30))],
                                       extra=Ln('M96 45 C98 41 102 41 104 45', 1.6) + BTN(100, 42, 3))
ART['dict-necklines-u'] = bodice((100, 88), [('C', (87, 88), (82, 80), (82, 64)), ('L', (80, 30))],
                                 extra=S('M86 31 L86 64 C86 77 90 83 100 83 C110 83 114 77 114 64 L114 31'))
band = (P('M82 20 C88 10 112 10 118 20 C112 28 88 28 82 20 Z', F2)
        + P('M80 30 C80 47 87 58 98 58 C101 58 101 48 98 48 C89 48 82 38 82 20 Z')
        + P('M120 30 C120 47 113 58 102 58 C99 58 99 48 102 48 C111 48 118 38 118 20 Z')
        + P('M92 58 L108 58 L108 112 L92 112 Z') + S('M95 60 L95 109 L105 109 L105 60')
        + BTN(100, 70) + BTN(100, 86) + BTN(100, 102))
ART['dict-necklines-band'] = bodice((100, 58), [('C', (87, 58), (80, 47), (80, 30))], back=False, extra=band)
high = (P('M86 24 L86 8 C92 12 108 12 114 8 L114 24 C108 30 92 30 86 24 Z')
        + P('M86 8 C92 2 108 2 114 8 C108 13 92 13 86 8 Z', F2)
        + S('M88 20 C94 25 106 25 112 20'))
ART['dict-necklines-high'] = bodice((100, 30), [('C', (92, 30), (87, 28), (86, 24))], neckpt=(86, 24), back=False, extra=high)
angr = (Ln('M82 33 C98 66 124 92 150 118', 6, INK) + Ln('M82 33 C98 66 124 92 150 118', 2.6, ACC)
        + S('M88 33 C103 62 127 86 150 108')
        + Ln('M148 118 C152 130 150 142 144 152', 1.8) + Ln('M150 118 C158 128 160 138 158 148', 1.8)
        + f'<circle cx="149" cy="118" r="3.5" fill="{ACC}" stroke="{INK}" stroke-width="1.4"/>')
ART['dict-necklines-angrakha'] = bodice((100, 44), [('C', (88, 44), (80, 37), (80, 30))], extra=angr)

# ------------------------------------------------------------------ collars
SH_SEGS = [('L', (30, 60)), ('C', (26, 90), (24, 140), (26, 184)), ('L', (100, 184))]


def shirt(center, neck_segs, extra='', back=''):
    out = back + P(sym(center, list(neck_segs) + SH_SEGS))
    out += S('M30 62 C33 100 34 140 36 184') + S('M170 62 C167 100 166 140 164 184')
    return out + extra


ROUND = [('C', (88, 60), (80, 52), (80, 40))]
INNER = P('M83 27 C90 16 110 16 117 27 C110 36 90 36 83 27 Z', F2)
BAN_L = 'M80 40 C80 52 89 60 98 60 C101 60 101 46 98 46 C89 46 83 38 83 26 Z'
BAN_R = 'M120 40 C120 52 111 60 102 60 C99 60 99 46 102 46 C111 46 117 38 117 26 Z'
PATTI = (P('M93 60 L107 60 L107 124 L93 124 Z') + S('M95.5 62 L95.5 121 L104.5 121 L104.5 62')
         + BTN(100, 74) + BTN(100, 92) + BTN(100, 110))
ART['dict-collars-ban'] = shirt((100, 60), ROUND, INNER + P(BAN_L) + P(BAN_R)
                                + S('M83 34 C86 46 92 53 98 54') + S('M117 34 C114 46 108 53 102 54') + PATTI)
leaf_l = 'M84 30 C76 34 66 44 57 54 L68 88 L96 60 C92 50 88 40 84 30 Z'
ART['dict-collars-shirt'] = shirt((100, 60), ROUND, INNER + P(BAN_L) + P(BAN_R) + PATTI
                                  + P(leaf_l) + P(d_of(*mirror((84, 30), [('C', (76, 34), (66, 44), (57, 54)), ('L', (68, 88)), ('L', (96, 60)), ('C', (92, 50), (88, 40), (84, 30))])) + ' Z')
                                  + S('M62 56 L71 82 L91 61') + S('M138 56 L129 82 L109 61') + BTN(100, 54, 3))
sher_inner = P('M82 24 C90 12 110 12 118 24 C110 32 90 32 82 24 Z', F2)
sher_l = 'M80 40 C80 52 89 60 98 60 C101 60 101 46 98 46 C88 46 82 36 82 22 Z'
sher_r = 'M120 40 C120 52 111 60 102 60 C99 60 99 46 102 46 C112 46 118 36 118 22 Z'
sher = (sher_inner + P(sher_l) + P(sher_r) + S('M83 26 C85 42 91 51 98 52') + S('M117 26 C115 42 109 51 102 52')
        + Ln('M100 60 L100 184', 2) + S('M105 62 L105 184') + ''.join(BTN(100, y, 3.4) for y in (72, 92, 112, 132, 152, 172)))
ART['dict-collars-sherwani'] = shirt((100, 60), ROUND, sher)
ch_l = 'M80 40 C80 52 86 59 93 60 C97 60 98 54 96 48 C88 46 83 38 83 26 Z'
ch_r = 'M120 40 C120 52 114 59 107 60 C103 60 102 54 104 48 C112 46 117 38 117 26 Z'


def frog(y):
    return (Ln(f'M100 {y} C94 {y - 7} 84 {y - 6} 84 {y} C84 {y + 6} 94 {y + 7} 100 {y}', 1.8)
            + Ln(f'M100 {y} C106 {y - 7} 116 {y - 6} 116 {y} C116 {y + 6} 106 {y + 7} 100 {y}', 1.8)
            + f'<circle cx="100" cy="{y}" r="3.2" fill="{ACC}" stroke="{INK}" stroke-width="1.4"/>')


ART['dict-collars-chinese'] = shirt((100, 60), ROUND, INNER + P(ch_l) + P(ch_r) + Ln('M100 60 L100 184', 2)
                                    + frog(82) + frog(110) + frog(138))
man = (INNER + P(BAN_L) + P('M120 40 C120 52 111 60 95 60 C92 60 92 46 95 46 C111 46 117 38 117 26 Z')
       + BTN(103, 53, 3) + P('M95 60 L105 60 L105 90 L95 90 Z') + S('M97.5 62 L97.5 88') + BTN(100, 75, 3))
ART['dict-collars-mandarin'] = shirt((100, 60), ROUND, man)
pp = P('M80 40 C80 52 88 60 99 61 C99 78 90 88 76 88 C62 88 54 78 55 66 C56 56 66 46 80 40 Z')
pp += P(d_of(*mirror((80, 40), [('C', (80, 52), (88, 60), (99, 61)), ('C', (99, 78), (90, 88), (76, 88)), ('C', (62, 88), (54, 78), (55, 66)), ('C', (56, 56), (66, 46), (80, 40))])) + ' Z')
pp += S('M95 64 C94 77 87 83 76 83 C65 83 60 76 60 67') + S('M105 64 C106 77 113 83 124 83 C135 83 140 76 140 67')
ART['dict-collars-peter-pan'] = shirt((100, 60), ROUND, pp + BTN(100, 100) + BTN(100, 124), back=P('M80 40 C88 47 112 47 120 40 L120 80 L80 80 Z', F2))
camp = P('M80 40 C90 48 110 48 120 40 L100 102 Z', F2)
camp_l = [('C', (74, 46), (66, 52), (57, 58)), ('L', (64, 78)), ('L', (75, 72)), ('L', (98, 102)), ('C', (91, 82), (84, 60), (80, 40))]
camp += P(d_of((80, 40), camp_l) + ' Z') + P(d_of(*mirror((80, 40), camp_l)) + ' Z')
camp += S('M62 61 L67 74 L75 69') + S('M138 61 L133 74 L125 69')
camp += Ln('M100 102 L100 184', 2) + BTN(100, 118) + BTN(100, 146) + BTN(100, 174)
ART['dict-collars-camp'] = shirt((100, 102), [('L', (80, 40))], camp)


def jacket(lapel_segs, extra=''):
    out = P(sym((100, 30), [('L', (84, 30)), ('L', (30, 52)), ('C', (24, 90), (22, 140), (24, 184)), ('L', (100, 184))]))
    out += S('M30 54 C32 100 33 140 34 184') + S('M170 54 C168 100 167 140 166 184')
    # shirt + tie in the opening
    out += P('M84 30 C90 26 110 26 116 30 L104 134 L96 134 Z', F2)
    out += P('M94 34 L106 34 L103 44 L97 44 Z', ACC) + P('M97 44 L103 44 L108 112 L100 122 L92 112 Z', ACC)
    out += P(d_of((84, 30), lapel_segs) + ' Z') + P(d_of(*mirror((84, 30), lapel_segs)) + ' Z')
    out += Ln('M100 134 L100 184', 2) + BTN(100, 150, 4) + BTN(100, 172, 4)
    out += Ln('M126 112 L152 108', 2.4) + Ln('M40 150 L66 150', 2.4) + Ln('M134 150 L160 150', 2.4)
    return out + extra


notch = [('L', (64, 46)), ('L', (72, 56)), ('L', (57, 62)), ('C', (68, 90), (86, 116), (98, 134)), ('C', (92, 100), (88, 60), (84, 30))]
ART['dict-collars-notch'] = jacket(notch)
peak = [('L', (66, 44)), ('L', (72, 51)), ('L', (50, 44)), ('C', (62, 84), (86, 116), (98, 134)), ('C', (92, 100), (88, 60), (84, 30))]
ART['dict-collars-peak'] = jacket(peak)
shawl = [('C', (64, 40), (58, 70), (70, 98)), ('C', (78, 116), (90, 128), (98, 134)), ('C', (92, 100), (88, 60), (84, 30))]
ART['dict-collars-shawl'] = jacket(shawl, S('M80 36 C66 46 62 72 73 96 C80 110 88 120 94 126') + S('M120 36 C134 46 138 72 127 96 C120 110 112 120 106 126'))

# ------------------------------------------------------------------ sleeves
TORSO_L = [('C', (93, 32), (89, 28), (88, 22)), ('L', (66, 30)), ('C', (68, 46), (68, 60), (70, 72)),
           ('C', (72, 110), (72, 150), (72, 184)), ('L', (100, 184))]


def sleeves(start, segs, extra_l='', body=None):
    out = both(start, segs)
    out += P(sym((100, 32), body or TORSO_L))
    out += P('M88 22 C92 28 108 28 112 22 C108 18 92 18 88 22 Z', F2)
    if extra_l:
        out += extra_l
    return out


def mirrored(fn_str_left):
    return fn_str_left


def two(d_left, kind='S'):
    """Return a left decoration and its mirror (paths given as start+segs)."""
    start, segs = d_left
    a = d_of(start, segs)
    b = d_of(*mirror(start, segs))
    return (S(a) + S(b)) if kind == 'S' else (Ln(a, 1.4) + Ln(b, 1.4))


ART['dict-sleeves-full'] = sleeves((66, 30), [('C', (58, 34), (50, 60), (44, 100)), ('L', (34, 166)), ('L', (55, 170)), ('C', (58, 130), (62, 100), (70, 72))],
                                   two(((36, 156), [('L', (56, 160))])))
ART['dict-sleeves-three-quarter'] = sleeves((66, 30), [('C', (58, 34), (52, 56), (48, 80)), ('L', (40, 124)), ('L', (61, 127)), ('C', (62, 104), (66, 88), (70, 72))],
                                            two(((42, 116), [('L', (61, 119))])))
ART['dict-sleeves-short'] = sleeves((66, 30), [('C', (56, 32), (50, 46), (45, 76)), ('L', (69, 81)), ('L', (70, 72))],
                                    two(((46, 69), [('L', (69, 74))])))
ART['dict-sleeves-cap'] = sleeves((66, 30), [('C', (56, 30), (50, 38), (47, 50)), ('C', (56, 53), (64, 51), (68, 47))],
                                  two(((51, 47), [('C', (58, 49), (63, 48), (67, 45))])))
ART['dict-sleeves-bell'] = sleeves((66, 30), [('C', (58, 34), (52, 60), (49, 96)), ('L', (22, 166)), ('C', (34, 174), (54, 174), (66, 168)), ('L', (61, 100)), ('C', (64, 90), (68, 80), (70, 72))],
                                   two(((49, 96), [('L', (61, 100))])))
ART['dict-sleeves-puff'] = sleeves((66, 30), [('C', (40, 20), (26, 54), (40, 78)), ('L', (70, 82)), ('L', (70, 72))],
                                   two(((40, 72), [('L', (70, 76))])) + two(((52, 27), [('L', (54, 34))]), 'L') + two(((44, 32), [('L', (48, 38))]), 'L')
                                   + two(((46, 76), [('L', (47, 68))]), 'L') + two(((56, 78), [('L', (56, 70))]), 'L'))
ART['dict-sleeves-bishop'] = sleeves((66, 30), [('C', (58, 46), (44, 96), (30, 132)), ('C', (24, 148), (30, 160), (42, 160)), ('L', (41, 176)), ('L', (61, 177)), ('L', (61, 160)), ('C', (63, 140), (65, 108), (70, 72))],
                                     two(((42, 160), [('L', (61, 160))]), 'L') + two(((44, 150), [('L', (45, 159))]), 'L') + two(((52, 148), [('L', (52, 159))]), 'L') + two(((58, 146), [('L', (58, 158))]), 'L'))
kimono_body = [('C', (93, 32), (89, 28), (88, 22)), ('L', (20, 98)), ('L', (30, 114)), ('C', (52, 104), (68, 122), (72, 150)), ('L', (72, 184)), ('L', (100, 184))]
ART['dict-sleeves-kimono'] = (P(sym((100, 32), kimono_body)) + P('M88 22 C92 28 108 28 112 22 C108 18 92 18 88 22 Z', F2)
                              + two(((24, 92), [('L', (33, 108))])))
rag = [('C', (80, 22), (68, 26), (60, 36)), ('C', (50, 60), (44, 110), (34, 166)), ('L', (55, 170)), ('C', (58, 130), (64, 96), (70, 72)), ('C', (76, 58), (84, 44), (91, 29)), ('L', (88, 22))]
rag_body = [('C', (95, 32), (93, 31), (91, 29)), ('C', (84, 44), (76, 58), (70, 72)), ('C', (72, 110), (72, 150), (72, 184)), ('L', (100, 184))]
ART['dict-sleeves-raglan'] = (both((88, 22), rag, F2) + P(sym((100, 32), rag_body))
                              + P('M88 22 C92 28 108 28 112 22 C108 18 92 18 88 22 Z', F2)
                              + two(((87, 28), [('C', (80, 44), (72, 58), (66, 72))])) + two(((36, 156), [('L', (56, 160))])))
ART['dict-sleeves-flared'] = sleeves((66, 30), [('C', (58, 34), (52, 56), (48, 80)), ('L', (28, 132)), ('C', (38, 139), (56, 139), (65, 134)), ('L', (62, 100)), ('C', (64, 90), (68, 80), (70, 72))])

# -------------------------------------------------------------------- cuffs
def sleeve(to_y=120, x_in=68, extra=''):
    out = P(f'M60 16 L140 16 L{n(200 - x_in)} {to_y} L{x_in} {to_y} Z')
    out += S('M100 16 L100 30')  # hint of the sleeve seam centre
    return out + extra


def gathers(y1, y2, xs):
    return ''.join(Ln(f'M{x} {y1} L{x} {y2}', 1.3) for x in xs)


ART['dict-cuffs-band'] = (sleeve(124) + gathers(112, 124, (78, 90, 100, 110, 122))
                          + P('M68 124 L132 124 L132 150 L68 150 Z') + S('M70 128 L130 128') + S('M70 146 L130 146'))
ART['dict-cuffs-barrel'] = (sleeve(122) + Ln('M84 108 L86 122', 1.5) + Ln('M92 108 L93 122', 1.5)
                            + P('M110 76 L120 76 L120 122 L110 122 Z') + S('M112.5 78 L112.5 120') + BTN(115, 92, 3)
                            + P('M66 122 L134 122 L134 152 C134 156 132 158 128 158 L72 158 C68 158 66 156 66 152 Z')
                            + S('M69 126 L131 126 L131 154 L69 154 Z') + BTN(124, 140, 4) + Ln('M72 140 L82 140', 2))
ART['dict-cuffs-french'] = (sleeve(120) + Ln('M86 106 L88 120', 1.5)
                            + P('M66 120 L134 120 L134 170 L66 170 Z') + Ln('M66 145 L134 145', 1.6) + S('M69 124 L131 124') + S('M69 166 L131 166')
                            + Ln('M126 132 L140 132', 2) + f'<circle cx="124" cy="132" r="5" fill="{ACC}" stroke="{INK}" stroke-width="1.5"/>'
                            + f'<circle cx="141" cy="132" r="3" fill="{ACC}" stroke="{INK}" stroke-width="1.4"/>')
ART['dict-cuffs-slit'] = (P('M60 16 L140 16 L136 162 C136 166 134 168 130 168 L127 168 L122 134 L117 168 L70 168 C66 168 64 166 64 162 Z')
                          + S('M66 160 L115 160') + S('M128 160 L134 160') + Ln('M118 134 L126 134', 2.6) + BTN(108, 146, 3) + BTN(108, 158, 3))
ART['dict-cuffs-pleated'] = (sleeve(124) + ''.join(Ln(f'M{x0} 84 L{x1} 124', 1.5) for x0, x1 in ((76, 80), (88, 90), (100, 100), (112, 110), (124, 120)))
                             + P('M68 124 L132 124 L132 150 L68 150 Z') + S('M70 128 L130 128') + S('M70 146 L130 146') + BTN(124, 137, 3))
lace = 'M66 140 ' + ' '.join(f'C{x + 2} 152 {x + 9} 152 {x + 11.3} 140' for x in [66 + i * 11.3 for i in range(6)])
ART['dict-cuffs-lace'] = (sleeve(120) + P('M68 120 L132 120 L132 140 L68 140 Z', ACC)
                          + ''.join(f'<circle cx="{x}" cy="130" r="2.6" fill="#FFFFFF" stroke="{INK}" stroke-width="1.2"/>' for x in (78, 92, 106, 120))
                          + P(lace.replace('M66 140', 'M68 140').replace('C68 152', 'C68 152') + ' Z', '#FFFFFF', 1.6))

# ----------------------------------------------------------------- plackets
RN = [('C', (87, 58), (80, 47), (80, 30))]
ART['dict-plackets-patti'] = bodice((100, 58), RN, extra=P('M92 58 L108 58 L108 116 L92 116 Z') + S('M95 60 L95 113 L105 113 L105 60')
                                    + BTN(100, 72) + BTN(100, 88) + BTN(100, 104))
ART['dict-plackets-full'] = bodice((100, 58), RN, extra=P('M93 58 L107 58 L107 184 L93 184 Z') + S('M95.5 60 L95.5 182') + S('M104.5 60 L104.5 182')
                                   + ''.join(BTN(100, y) for y in (70, 96, 122, 148, 174)))
ART['dict-plackets-hidden'] = bodice((100, 58), RN, extra=P('M93 58 L107 58 L107 184 L93 184 Z') + S('M104 62 L104 182') + BTN(100, 66, 3))
zip_teeth = ''.join(Ln(f'M{n(55.5 - (y - 108) * 0.03)} {y} L{n(59.5 - (y - 108) * 0.03)} {y}', 1.2) for y in range(110, 158, 4))
ART['dict-plackets-side'] = bodice((100, 58), RN, extra=Ln('M57.5 106 L56 160', 1.8) + zip_teeth
                                   + P('M54 100 L61 100 L61 110 L54 110 Z', ACC, 1.4) + Ln('M53 160 L61 160', 2.4))
# back views: higher neckline + centre-back seam
ART['dict-plackets-keyhole'] = bodice((100, 72), [('C', (94, 72), (92, 56), (96, 40)), ('C', (88, 40), (81, 36), (80, 30))],
                                      extra=Ln('M96 40 C98 36 102 36 104 40', 1.6) + BTN(100, 37, 3) + S('M100 74 L100 184'))
ART['dict-plackets-zip'] = bodice((100, 40), [('C', (90, 40), (81, 36), (80, 30))],
                                  extra=Ln('M100 40 L100 150', 2) + S('M96 42 L96 146 L104 146 L104 42') + Ln('M100 150 L100 184', 1.4)
                                  + P('M97 42 L103 42 L103 54 L97 54 Z', ACC, 1.4) + Ln('M100 54 L100 60', 1.6))

# -------------------------------------------------------------------- hems
LEGS = P('M62 130 L58 192 L94 192 L98 140 L102 140 L106 192 L142 192 L138 130 Z', F2)
STRAIGHT = 'M54 16 L146 16 C148 60 150 120 152 172 L48 172 C50 120 52 60 54 16 Z'
ART['dict-hems-straight'] = LEGS + P(STRAIGHT) + S('M51 165 L149 165') + FOLD('M100 20 L100 170')
ART['dict-hems-curved'] = (LEGS + P('M54 16 L146 16 C148 60 150 110 152 148 C148 166 126 177 100 178 C74 177 52 166 48 148 C50 110 52 60 54 16 Z')
                           + S('M53 150 C58 162 78 170 100 171 C122 170 142 162 147 150') + FOLD('M100 20 L100 170'))
ART['dict-hems-chaak'] = (LEGS + P('M50 104 L43 172 L50 172 Z', F2) + P('M150 104 L157 172 L150 172 Z', F2) + P(STRAIGHT)
                          + Ln('M50 104 L58 104', 2.6) + Ln('M150 104 L142 104', 2.6) + S('M51 165 L149 165') + S('M55 106 L53 164') + S('M145 106 L147 164'))
ART['dict-hems-front-slit'] = (LEGS + P(STRAIGHT) + P('M100 118 L93 172 L107 172 Z', F2) + Ln('M96 118 L104 118', 2.6)
                               + S('M51 165 L92 165') + S('M108 165 L149 165'))
ART['dict-hems-asymmetric'] = (LEGS + P('M54 16 L146 16 C148 60 150 120 152 182 C120 168 80 148 48 128 C50 90 52 60 54 16 Z')
                               + S('M52 122 C82 140 118 160 148 174'))
ART['dict-hems-kalidar'] = (P('M70 16 L130 16 C140 60 160 120 178 176 C140 186 60 186 22 176 C40 120 60 60 70 16 Z')
                            + Ln('M84 18 L58 182', 1.6) + Ln('M100 18 L100 184', 1.6) + Ln('M116 18 L142 182', 1.6)
                            + S('M26 170 C60 179 140 179 174 170'))
ART['dict-hems-tiered'] = (P('M64 16 L136 16 L140 70 L60 70 Z') + P('M56 70 L144 70 L154 124 L46 124 Z') + P('M44 124 L156 124 L170 182 L30 182 Z')
                           + ''.join(Ln(f'M{x} 70 L{x + (x - 100) * 0.02} 77', 1.2) for x in range(62, 140, 8))
                           + ''.join(Ln(f'M{x} 124 L{x + (x - 100) * 0.03} 131', 1.2) for x in range(50, 152, 8))
                           + S('M34 176 L166 176'))

# ----------------------------------------------------------------- pockets
ART['dict-pockets-side'] = (P('M36 16 L152 16 L158 184 L30 184 Z') + Ln('M152 16 L158 184', 2.6)
                            + Ln('M150 66 L158 66', 2.4) + Ln('M152 126 L160 126', 2.4)
                            + f'<path d="M153 68 C122 64 106 88 110 114 C113 134 138 138 155 124" fill="none" stroke="{ST}" stroke-width="1.6" stroke-dasharray="6 4"/>'
                            + S('M40 176 L154 176'))
ART['dict-pockets-patch'] = (P('M30 16 L170 16 L170 184 L30 184 Z') + Ln('M150 16 L150 184', 1.6) + BTN(160, 50) + BTN(160, 110)
                             + P('M66 60 L128 60 L128 124 L97 140 L66 124 Z') + S('M66 70 L128 70') + S('M70 64 L70 121 L97 135 L124 121 L124 64'))
JKT = (P('M28 16 L150 16 L150 150 C150 170 160 182 174 184 L28 184 Z') + Ln('M150 16 L150 150', 1.4) + BTN(140, 46, 4) + BTN(140, 96, 4) + S('M40 16 L40 184'))
ART['dict-pockets-welt'] = (JKT + P('M52 120 L124 120 L124 131 L52 131 Z') + S('M54 123 L122 123')
                            + Ln('M50 118 L50 133', 2.4) + Ln('M126 118 L126 133', 2.4))
ART['dict-pockets-flap'] = (JKT + Ln('M50 112 L128 112', 2)
                            + P('M52 114 L126 114 L126 138 C126 144 122 146 116 146 L62 146 C56 146 52 144 52 138 Z')
                            + S('M56 118 L56 137 C56 140 58 142 62 142 L116 142 C120 142 122 140 122 137 L122 118'))
ART['dict-pockets-chest'] = (JKT
                             + P('M62 79 L72 56 L80 76 L90 58 L98 74 L106 62 L110 76 Z', ACC)
                             + P('M52 80 L118 68 L120 80 L54 92 Z') + S('M54 84 L118 72'))
ART['dict-pockets-slant'] = (P('M24 46 L176 46 L180 184 L20 184 Z') + P('M24 28 L176 28 L176 46 L24 46 Z') + S('M26 32 L174 32') + S('M26 42 L174 42')
                             + P('M44 24 L52 24 L52 52 L44 52 Z') + P('M148 24 L156 24 L156 52 L148 52 Z') + BTN(108, 37, 3)
                             + Ln('M100 46 L100 184', 1.6) + S('M108 46 L108 106 C108 114 104 118 100 120')
                             + Ln('M58 46 L22 104', 2.2) + Ln('M142 46 L178 104', 2.2) + S('M63 46 L26 106') + S('M137 46 L174 106'))

# ----------------------------------------------------------------- bottoms
def waist(xl, y=28, gathers_on=True):
    out = Ln(f'M{xl} {y} L{200 - xl} {y}', 1.8)
    if gathers_on:
        out += ''.join(Ln(f'M{x} {y + 2} L{x} {y + 10}', 1.2) for x in range(xl + 6, 200 - xl, 9))
    return out


ART['dict-bottoms-shalwar'] = (P(sym((100, 16), [('L', (54, 16)), ('L', (54, 28)), ('C', (30, 60), (22, 112), (40, 150)), ('L', (52, 176)), ('L', (86, 176)), ('C', (88, 160), (94, 132), (100, 118))]))
                               + waist(54) + two(((74, 40), [('C', (64, 80), (56, 120), (58, 168))]))
                               + two(((51, 166), [('L', (87, 166))])) + S('M100 118 L100 70'))
ART['dict-bottoms-tulip'] = (P(sym((100, 16), [('L', (56, 16)), ('L', (56, 28)), ('C', (40, 60), (34, 110), (44, 150)), ('L', (52, 176)), ('L', (86, 176)), ('C', (88, 156), (94, 132), (100, 120))]))
                             + waist(56) + two(((86, 176), [('C', (90, 150), (66, 130), (45, 146))]), 'L') + two(((81, 172), [('C', (84, 152), (66, 138), (48, 150))])))
pat = sym((100, 16), [('L', (50, 16)), ('L', (50, 28)), ('C', (16, 60), (12, 122), (40, 158)), ('L', (48, 176)), ('L', (84, 176)), ('C', (86, 160), (94, 138), (100, 124))])
pat_folds = ''.join(two(((x, 32), [('C', (x - 22, 80), (x - 20, 130), (x - 6 + (x - 60) * 0.15, 160))]), 'L') for x in (58, 70, 82))
ART['dict-bottoms-patiala'] = P(pat) + waist(50) + pat_folds + P('M46 160 L86 160 L84 176 L48 176 Z') + P('M154 160 L114 160 L116 176 L152 176 Z')
dho = sym((100, 16), [('L', (54, 16)), ('L', (54, 28)), ('C', (34, 60), (30, 104), (44, 142)), ('L', (56, 176)), ('L', (82, 176)), ('C', (86, 158), (94, 136), (100, 128))])
ART['dict-bottoms-dhoti'] = (P(dho) + waist(54, gathers_on=False)
                             + Ln('M62 34 C76 72 120 72 134 40', 1.5) + Ln('M58 52 C78 102 124 98 140 62', 1.5) + Ln('M60 74 C80 126 122 122 138 86', 1.5)
                             + two(((54, 166), [('L', (83, 166))])))
chu = sym((100, 16), [('L', (58, 16)), ('L', (58, 28)), ('C', (50, 60), (56, 110), (64, 150)), ('L', (68, 184)), ('L', (88, 184)), ('C', (88, 150), (94, 120), (100, 108))])
ART['dict-bottoms-churidar'] = P(chu) + waist(58) + ''.join(two(((65 + (y - 150) * 0.1, y), [('C', (72, y + 4), (82, y + 4), (88, y - 2))]), 'L') for y in range(148, 182, 6))
st = sym((100, 16), [('L', (52, 16)), ('L', (54, 184)), ('L', (96, 184)), ('L', (100, 94))])
ART['dict-bottoms-straight'] = (P(st) + Ln('M52 28 L148 28', 1.8) + S('M108 28 L108 74 C108 80 104 84 100 86') + BTN(104, 22, 2.6)
                                + FOLD('M75 30 L75 182') + FOLD('M125 30 L125 182'))
cig = sym((100, 16), [('L', (54, 16)), ('C', (52, 60), (58, 130), (62, 170)), ('L', (84, 170)), ('C', (88, 130), (96, 100), (100, 90))])
ART['dict-bottoms-cigarette'] = (P(cig) + Ln('M54 28 L146 28', 1.8) + S('M108 28 L108 70 C108 76 104 80 100 82')
                                 + two(((62, 170), [('L', (62.5, 158))]), 'L') + two(((63, 164), [('L', (84, 164))])))
pal = sym((100, 16), [('L', (52, 16)), ('L', (52, 28)), ('C', (42, 80), (26, 140), (18, 184)), ('L', (96, 184)), ('L', (100, 96))])
ART['dict-bottoms-palazzo'] = P(pal) + waist(52) + two(((62, 42), [('C', (56, 100), (46, 150), (40, 182))]), 'L') + two(((78, 42), [('C', (76, 100), (72, 150), (70, 182))]), 'L')
sha = sym((100, 16), [('L', (54, 16)), ('L', (54, 28)), ('C', (52, 60), (58, 90), (60, 104)), ('C', (48, 140), (30, 170), (20, 184)), ('L', (98, 184)), ('L', (100, 96))])
ART['dict-bottoms-sharara'] = (P(sha) + waist(54) + two(((60, 104), [('L', (99, 104))]))
                               + two(((70, 106), [('C', (62, 140), (52, 166), (46, 183))]), 'L') + two(((84, 106), [('L', (78, 183))]), 'L'))
gha = sym((100, 16), [('L', (54, 16)), ('L', (54, 28)), ('C', (52, 60), (58, 90), (60, 102)), ('L', (59, 114)), ('C', (44, 140), (28, 170), (18, 184)), ('L', (98, 184)), ('L', (100, 94))])
gha_band = P('M60 102 L99 102 L99 114 L59 114 Z', ACC) + P('M140 102 L101 102 L101 114 L141 114 Z', ACC)
ART['dict-bottoms-gharara'] = (P(gha) + waist(54) + gha_band
                               + ''.join(two(((x, 116), [('L', (x - (100 - x) * 0.18, 126))]), 'L') for x in (64, 72, 80, 88, 96)))

# ------------------------------------------------------------------- seams
def stitch_v(x, y1, y2):
    return (f'<path d="M{x} {y1} L{x} {y2}" fill="none" stroke="{BR}" stroke-width="2.2" stroke-dasharray="3 3"/>'
            f'<circle cx="{x}" cy="{y1}" r="2.4" fill="{BR}"/><circle cx="{x}" cy="{y2}" r="2.4" fill="{BR}"/>')


ART['dict-seams-plain'] = (tube('M18 86 L96 86 C104 86 104 98 96 98 L58 98') + tube('M182 86 L104 86 C96 86 96 98 104 98 L142 98', F2)
                           + stitch_v(100, 76, 108))
ART['dict-seams-french'] = (tube('M18 80 L94 80 C100 80 100 86 100 92 L100 128') + tube('M182 80 L108 80 C104 80 104 86 104 92 L104 134 C104 146 90 146 90 134 L90 100', F2)
                            + f'<path d="M84 100 L112 100" fill="none" stroke="{BR}" stroke-width="2.2" stroke-dasharray="3 3"/>')
ART['dict-seams-flat-felled'] = (tube('M96 92 L182 92', F2) + tube('M18 80 L124 80 C134 80 134 104 124 104 L100 104')
                                 + stitch_v(108, 70, 114) + stitch_v(128, 70, 114))
zig = 'M150 42 ' + ' '.join(f'L{164 if i % 2 == 0 else 146} {46 + i * 5}' for i in range(22))
ART['dict-seams-overlock'] = (P('M36 34 L150 34 L150 162 L36 162 Z') + P('M30 40 L150 40 L150 168 L30 168 Z', F2)
                              + f'<path d="{zig}" fill="none" stroke="{BR}" stroke-width="1.8" stroke-linejoin="round"/>'
                              + f'<path d="M140 42 L140 160" fill="none" stroke="{BR}" stroke-width="1.8" stroke-dasharray="4 3"/>')
ART['dict-seams-bias'] = (tube('M18 98 L130 98') + tube('M92 84 L134 84 C148 84 148 112 134 112 L92 112', ACC) + stitch_v(110, 74, 122))
ART['dict-seams-piping'] = (tube('M18 84 L118 84') + tube('M18 112 L118 112', F2) + tube('M60 98 L120 98', ACC)
                            + f'<circle cx="130" cy="98" r="9" fill="{ACC}" stroke="{INK}" stroke-width="2"/>'
                            + stitch_v(112, 74, 122))

# --------------------------------------------------------- measuring charts
MW = 2.0


def Pm(d, fill=SKIN):
    return P(d, fill, MW)


def arrow(x, y, ang):
    a = math.radians(ang)
    L, Wd = 9, 4.2
    bx, by = x - L * math.cos(a), y - L * math.sin(a)
    px, py = -math.sin(a) * Wd, math.cos(a) * Wd
    return f'<path d="M{n(x)} {n(y)} L{n(bx + px)} {n(by + py)} L{n(bx - px)} {n(by - py)} Z" fill="{BR}"/>'


def dim(x1, y1, x2, y2):
    ang = math.degrees(math.atan2(y2 - y1, x2 - x1))
    return (f'<path d="M{n(x1)} {n(y1)} L{n(x2)} {n(y2)}" fill="none" stroke="{BR}" stroke-width="2"/>'
            + arrow(x2, y2, ang) + arrow(x1, y1, ang + 180))


def arc(x1, y, x2, sag=8):
    return (f'<path d="M{n(x1)} {n(y)} C{n(x1 + 4)} {n(y + sag)} {n(x2 - 4)} {n(y + sag)} {n(x2)} {n(y)}" fill="none" stroke="{BR}" stroke-width="2.2"/>'
            f'<path d="M{n(x1)} {n(y)} C{n(x1 + 4)} {n(y - sag * 0.6)} {n(x2 - 4)} {n(y - sag * 0.6)} {n(x2)} {n(y)}" fill="none" stroke="{BR}" stroke-width="1.4" stroke-dasharray="3 3"/>')


def badge(x, y, k):
    return (f'<circle cx="{n(x)}" cy="{n(y)}" r="11" fill="{BR}" stroke="#FFFFFF" stroke-width="1.5"/>'
            f'<text x="{n(x)}" y="{n(y + 5)}" font-family="Roboto, Arial, sans-serif" font-size="13" font-weight="700" fill="#FFFFFF" text-anchor="middle">{k}</text>')


def figure(cx=200, head=(54, 26), neck=(10, 80, 98), sh=(136, 110), arm_top=(122, 148),
           elbow=(114, 220), wrist=(104, 296), hand_end=(108, 328), arm_in_wrist=(122, 300),
           pit=(146, 158), torso=((148, 190), (150, 214), (152, 226)), hip=((150, 244), (148, 262), (150, 282)),
           ankle=(160, 462), foot=(150, 484), inner_ankle=(188, 460), crotch_y=294):
    nx, ny0, ny1 = neck
    segs = [
        ('L', (cx - nx, ny0)),
        ('C', (cx - nx, ny0 + 8), (cx - nx - 1, ny1 - 4), (cx - nx - 4, ny1)),
        ('C', (cx - nx - 22, ny1 + 4), (sh[0] + 10, sh[1] - 6), sh),
        ('C', (sh[0] - 10, sh[1] + 6), (arm_top[0], arm_top[1] - 18), arm_top),
        ('C', (arm_top[0] - 2, arm_top[1] + 30), (elbow[0] + 2, elbow[1] - 30), elbow),
        ('C', (elbow[0] - 3, elbow[1] + 30), (wrist[0] + 2, wrist[1] - 30), wrist),
        ('C', (wrist[0] - 6, wrist[1] + 14), (hand_end[0] - 8, hand_end[1]), hand_end),
        ('C', (hand_end[0] + 8, hand_end[1] + 2), (arm_in_wrist[0], arm_in_wrist[1] + 14), arm_in_wrist),
        ('C', (arm_in_wrist[0] + 3, arm_in_wrist[1] - 40), (pit[0] - 8, pit[1] + 40), pit),
        ('C',) + torso,
        ('C',) + hip,
        ('C', (hip[2][0] + 2, hip[2][1] + 60), (ankle[0] - 4, ankle[1] - 60), ankle),
        ('C', (ankle[0], ankle[1] + 10), (foot[0] + 8, foot[1] - 4), foot),
        ('L', (inner_ankle[0], foot[1])),
        ('C', (inner_ankle[0] + 2, foot[1] - 8), (inner_ankle[0] + 2, inner_ankle[1] + 8), inner_ankle),
        ('C', (inner_ankle[0] + 4, inner_ankle[1] - 60), (cx - 4, crotch_y + 60), (cx - 4, crotch_y + 6)),
        ('C', (cx - 3, crotch_y + 2), (cx - 1, crotch_y), (cx, crotch_y)),
    ]
    body = Pm(sym((cx, ny0), segs, cx))
    body += f'<circle cx="{cx}" cy="{head[0]}" r="{head[1]}" fill="{SKIN}" stroke="{INK}" stroke-width="{MW}"/>'
    return body


def chart(fig, marks):
    return svg(fig + ''.join(marks), 400, 500)


men = figure()
ART['measure-men'] = chart(men, [
    arc(186, 90, 214, 6), badge(236, 76, 1),
    dim(130, 114, 270, 114), badge(290, 100, 2),
    arc(150, 150, 250, 9), badge(200, 172, 3),
    arc(152, 222, 248, 8), badge(200, 244, 4),
    arc(150, 268, 250, 8), badge(176, 290, 5),
    f'<ellipse cx="263" cy="140" rx="12" ry="24" fill="none" stroke="{BR}" stroke-width="2.2"/>', badge(300, 136, 6),
    dim(112, 112, 88, 300), badge(78, 206, 7),
    arc(259, 182, 281, 5), badge(302, 184, 8),
    arc(274, 300, 297, 4), badge(316, 304, 9),
    dim(330, 106, 330, 380), badge(346, 250, 10),
    dim(362, 222, 362, 484), badge(378, 400, 11),
    arc(152, 318, 196, 6), badge(173, 340, 12),
    arc(155, 382, 193, 5), badge(173, 404, 13),
    arc(159, 456, 190, 4), badge(150, 436, 14),
])

women = figure(sh=(142, 112), arm_top=(130, 150), elbow=(122, 220), wrist=(114, 294), hand_end=(118, 324), arm_in_wrist=(130, 298),
               pit=(152, 160), torso=((150, 186), (158, 206), (162, 224)), hip=((156, 250), (142, 268), (144, 292)),
               ankle=(162, 462), foot=(154, 484), inner_ankle=(188, 460), crotch_y=300, neck=(9, 82, 98), head=(54, 25))
women += Ln('M172 172 C178 182 192 184 198 176', 1.4) + Ln('M228 172 C222 182 208 184 202 176', 1.4)
ART['measure-women'] = chart(women, [
    arc(187, 90, 213, 6), badge(236, 76, 1),
    dim(138, 116, 262, 116), badge(286, 102, 2),
    arc(152, 168, 248, 9), badge(200, 196, 3),
    arc(162, 224, 238, 7), badge(200, 244, 4),
    arc(144, 284, 256, 8), badge(172, 306, 5),
    f'<ellipse cx="256" cy="142" rx="11" ry="22" fill="none" stroke="{BR}" stroke-width="2.2"/>', badge(292, 136, 6),
    dim(120, 114, 98, 298), badge(88, 206, 7),
    arc(252, 184, 272, 5), badge(294, 186, 8),
    arc(266, 298, 287, 4), badge(306, 304, 9),
    dim(200, 98, 200, 140), badge(220, 128, 10),
    dim(330, 108, 330, 410), badge(346, 260, 11),
    dim(362, 224, 362, 484), badge(378, 400, 12),
    arc(162, 456, 190, 4), badge(152, 436, 13),
])

kid = figure(head=(92, 36), neck=(9, 126, 140), sh=(148, 150), arm_top=(138, 180), elbow=(132, 236), wrist=(124, 296), hand_end=(128, 322),
             arm_in_wrist=(140, 298), pit=(156, 190), torso=((156, 220), (156, 248), (158, 262)), hip=((156, 280), (154, 300), (156, 316)),
             ankle=(164, 460), foot=(154, 482), inner_ankle=(190, 458), crotch_y=326)
ART['measure-kids'] = chart(kid, [
    arc(189, 134, 211, 5), badge(232, 122, 1),
    dim(144, 152, 256, 152), badge(276, 140, 2),
    arc(156, 200, 244, 8), badge(200, 222, 3),
    arc(158, 262, 242, 7), badge(200, 284, 4),
    dim(132, 152, 112, 298), badge(102, 220, 5),
    dim(322, 150, 322, 380), badge(338, 260, 6),
    dim(356, 262, 356, 482), badge(372, 400, 7),
    arc(164, 454, 190, 4), badge(156, 432, 8),
])

pant_segs = [('L', (128, 58)), ('C', (120, 90), (114, 120), (116, 150)), ('C', (118, 250), (130, 350), (140, 456)),
             ('C', (140, 466), (136, 474), (128, 478)), ('L', (176, 478)), ('C', (180, 470), (182, 462), (182, 456)),
             ('C', (186, 350), (192, 260), (196, 214)), ('C', (197, 206), (199, 202), (200, 200))]
pant = Pm(sym((200, 58), pant_segs, 200)) + Ln('M128 58 L272 58', 1.4)
ART['measure-pant'] = chart(pant, [
    arc(128, 66, 272, 9), badge(240, 92, 1),
    arc(116, 146, 284, 10), badge(240, 172, 2),
    arc(124, 236, 194, 7), badge(158, 260, 3),
    arc(132, 332, 188, 6), badge(158, 354, 4),
    arc(140, 450, 182, 4), badge(160, 428, 5),
    dim(96, 60, 96, 478), badge(80, 270, 6),
    dim(200, 210, 200, 476), badge(216, 340, 7),
    dim(200, 62, 200, 194), badge(216, 120, 8),
])

os.makedirs(OUT, exist_ok=True)
for name, body in ART.items():
    content = body if body.startswith('<svg') else svg(body)
    with open(os.path.join(OUT, name + '.svg'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(content)
print(len(ART), 'files')
