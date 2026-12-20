import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from gen import *  # noqa


def kameez(fill=FILL, length=432, slit=330, hem='straight', flare=0, waist=None,
           sleeve_kind='full', collar='band', plk='buttons', bottom='shalwar',
           bottom_fill=FILL2, neck_depth=12, extras='', bottom_kw=None, under=''):
    out = under
    bk = bottom_kw or {}
    top = length - 14
    if bottom == 'shalwar':
        out += shalwar(top, bottom_fill, **bk)
    elif bottom == 'trouser':
        out += trouser(top, bottom_fill, **bk)
    elif bottom == 'cigarette':
        out += trouser(top, bottom_fill, leg=(160, 188))
    elif bottom == 'churidar':
        out += trouser(top, bottom_fill, leg=(170, 190))
        out += gathers([164, 166, 168, 232, 234, 236], 446, 474)
    elif callable(bottom):
        out += bottom(top)
    out += both(sleeve(sleeve_kind, fill))
    out += cuff_line(sleeve_kind)
    out += path(kameez_body(length, slit, hem, flare, fill, waist, neck_depth), fill)
    if slit and hem == 'straight':
        out += slits(slit, length, flare)
    elif slit and hem == 'round':
        out += slits(slit, length, flare)
    if collar == 'band':
        out += band_collar()
    elif collar == 'shirt':
        out += shirt_collar()
    elif collar == 'round':
        out += round_neck()
    elif collar == 'v':
        out += path('M170 52 L200 104 L230 52', 'none', THIN)
    elif collar == 'sherwani':
        out += path('M172 54 C178 32 222 32 228 54 C218 64 182 64 172 54 Z', FILL2)
    if plk == 'buttons':
        out += placket()
    elif plk == 'hidden':
        out += placket(hidden=True)
    elif plk == 'long':
        out += placket(60, 190, 5)
    if hem == 'straight':
        out += hem_stitch(length, 132 + flare * 0.2, 268 - flare * 0.2) if not flare else ''
    out += extras
    return out


D = {}

# ---------------------------------------------------------------- classics: men
D['classic-shalwar-kameez'] = kameez(length=420, slit=326, hem='round', collar='band', plk='buttons',
                                     bottom_kw={'width': 1.15})
D['classic-pathani-kabuli'] = kameez(fill='#E3D6C8', length=440, slit=340, hem='round', collar='shirt', plk='long',
                                     bottom_kw={'width': 1.2},
                                     extras=path('M226 122 L256 120 L258 156 L228 158 Z', '#E3D6C8', THIN)
                                     + line((227, 130), (257, 128)))
D['classic-kurta-sherwani-collar'] = kameez(fill='#F4EFE1', length=440, slit=340, hem='straight', collar='sherwani',
                                            plk='buttons', bottom='churidar', bottom_fill='#E6D3B3')
D['classic-nehru-waistcoat'] = kameez(fill='#FFFFFF', length=430, slit=330, collar='band', plk='none',
                                      bottom_kw={'width': 1.1}) + jacket(300, '#3A3F4B', lapel=False, band=True,
                                                                          sleeves=False, waistcoat=True, buttons=6)
D['classic-sherwani'] = (trouser(420, '#E6D3B3', leg=(168, 190))
                         + gathers([164, 166, 168, 232, 234, 236], 446, 474)
                         + jacket(430, '#F4EFE1', lapel=False, band=True, buttons=8, pockets=False, flare=10)
                         + both(lambda m: line(m((C + 10, 80)), m((C + 14, 420)), style=f'stroke="#C9A227" stroke-width="2" fill="none"'))
                         + dots([180, 220], [110, 150, 190], '#C9A227', 2.5))
D['classic-two-piece-suit'] = (pant('#2B3550', waist_y=236, hem_y=478, rise=80)
                               + jacket(300, '#2B3550', lapel=True, buttons=2, lapel_fill='#43537A'))

# dress shirt: yoke, collar, placket, barrel cuffs, curved hem (shirt-tail)
def dress_shirt(fill='#FFFFFF', slim=False, camp=False, short=False):
    out = ''
    sk = 'short' if short else ('slim' if slim else 'full')
    out += both(sleeve(sk, fill))
    if not short:
        out += both(lambda m: poly(m, [(304, 236), (338, 230), (342, 256), (306, 262)], FILL2, THIN))
        out += both(lambda m: button(*m((322, 248)), 3))
    hem = 340 if camp else 360
    w = 268 if slim else 274
    if camp:
        body = sym((C, 58), [('C', (212, 58), (224, 56), (230, 50)), ('L', (262, 70)), ('L', (274, 140)),
                             ('L', (278, hem)), ('L', (C, hem + 2))])
    else:
      body = sym((C, 58), [('C', (212, 58), (224, 56), (230, 50)), ('L', (262, 70)), ('L', (272, 140)),
                         ('C', (w, 220), (w, 280), (w, hem - 20)),
                         ('C', (w - 2, hem + 4), (236, hem + 18), (C, hem + 18))])
    out += path(body, fill)
    if not camp:
        out += path('M174 54 C190 66 210 66 226 54 L262 70', 'none', TOP)  # yoke seam
        out += shirt_collar()
        out += placket(62, hem + 4, 7)
    else:
        out += both(lambda m: poly(m, [(C, 64), ((212, 60), (224, 54), (230, 50)), (246, 70), (222, 100), (C + 2, 130)], FILL2))
        out += ''.join(button(C, y, 3.5) for y in (150, 196, 242, 288, 334))
        out += line((C + 6, 132), (C + 6, hem + 6), style=THIN + ' fill="none"')
        out += both(lambda m: poly(m, [(C + 30, 150), (C + 62, 150), (C + 62, 186), (C + 30, 186)], 'none', THIN))
    if slim:
        out += both(lambda m: line(m((C + 44, 180)), m((C + 46, 300)), style=THIN + ' fill="none"'))
    elif not camp:
        out += path('M228 128 L258 128 L258 160 C250 166 236 166 228 160 Z', 'none', THIN)
    return out


D['classic-dress-shirt'] = dress_shirt(slim=True)
D['classic-dress-pant'] = pant('#3A3F4B', pleats=1)
D['classic-chinos'] = pant('#C3B091', chino=True, crease=False, cuffed=True)

# ---------------------------------------------------------------- classics: women
D['classic-straight-shirt-shalwar'] = kameez(fill='#F4A6B8', length=410, slit=320, collar='round', plk='none',
                                             sleeve_kind='three4', bottom_fill='#F8D3DC',
                                             extras=path('M170 52 C182 74 218 74 230 52 L226 50 C214 66 186 66 174 50 Z', ACCENT, THIN)
                                             + hem_stitch(410))
D['classic-a-line-kurti'] = kameez(fill='#F6C1A0', length=400, slit=0, flare=46, collar='round', plk='none',
                                   sleeve_kind='three4', bottom='cigarette', bottom_fill='#FBE3D3',
                                   extras=path('M190 72 L200 96 L210 72', 'none', THIN))


def anarkali(fill, length=440, kalis=9, border=26):
    out = trouser(length - 20, FILL2, leg=(172, 190)) + gathers([166, 168, 170, 230, 232, 234], 450, 474)
    out += both(sleeve('slim', fill))
    bodice = sym((C, 66), [('C', (212, 66), (224, 58), (230, 52)), ('L', (262, 70)), ('L', (270, 140)),
                           ('C', (264, 158), (262, 168), (262, 176)), ('L', (C, 176))])
    out += flare_skirt(172, length, 62, 150, fill, kalis=kalis, border=border)
    out += path(bodice, fill)
    out += path('M138 176 C170 184 230 184 262 176', 'none', THIN)
    out += round_neck()
    return out


D['classic-anarkali'] = anarkali('#2F4BA0')
D['classic-short-kurti-trouser'] = kameez(fill='#FFFFFF', length=330, slit=280, collar='round', plk='none',
                                          sleeve_kind='three4', bottom='trouser', bottom_fill='#4F6D8F',
                                          bottom_kw={'leg': (150, 190)},
                                          extras=path('M190 70 L200 100 L210 70', 'none', THIN) + hem_stitch(330))
D['classic-peshwas-maxi'] = (anarkali('#722F37', length=470, kalis=13, border=0)
                             + both(lambda m: line(m((C + 30, 100)), m((C + 28, 168)), style=f'stroke="#C9A227" stroke-width="2" fill="none"'))
                             + dots([186, 200, 214], [96, 120, 144], '#C9A227', 2.5))


def sharara(fill, top_y, gharara=False):
    # two wide flared legs from the waist; gharara: fitted to the knee then gathered
    out = ''
    if gharara:
        knee = 380
        for s in (-1, 1):
            xo = C + s * 76
            xi = C + s * 6
            out += path(f'M{xi} {top_y} L{xo} {top_y} C{C + s * 80} {top_y + 60} {C + s * 72} {knee - 30} {C + s * 72} {knee} '
                        f'L{C + s * 10} {knee} Z', fill)
            out += path(f'M{C + s * 72} {knee} C{C + s * 100} {knee + 40} {C + s * 120} 452 {C + s * 128} 478 '
                        f'L{C + s * 4} 478 L{C + s * 10} {knee} Z', fill)
            out += path(f'M{C + s * 70} {knee - 8} L{C + s * 12} {knee - 8} L{C + s * 10} {knee + 8} L{C + s * 74} {knee + 8} Z', '#C9A227', THIN)
            out += gathers([C + s * (24 + 14 * i) for i in range(4)], knee + 12, knee + 40)
    else:
        for s in (-1, 1):
            out += path(f'M{C + s * 4} {top_y} L{C + s * 70} {top_y} C{C + s * 96} {top_y + 80} {C + s * 120} 420 {C + s * 132} 478 '
                        f'L{C + s * 4} 478 Z', fill)
            out += gathers([C + s * (28 + 18 * i) for i in range(4)], top_y + 30, top_y + 70)
            out += path(f'M{C + s * 130} 466 L{C + s * 6} 466 L{C + s * 4} 478 L{C + s * 132} 478 Z', '#C9A227', THIN)
    return out


D['classic-sharara'] = kameez(fill='#BEDC9C', length=330, slit=280, collar='round', plk='none', sleeve_kind='three4',
                              bottom=lambda top: sharara('#BEDC9C', top), extras=hem_stitch(330))


def lehenga(choli_fill, skirt_fill, border='#C9A227', dupatta=None, long_choli=False):
    out = ''
    out += flare_skirt(196 if not long_choli else 300, 470, 60 if not long_choli else 74, 170, skirt_fill, kalis=11)
    out += path(f'M{C - 170} 470 C{C - 100} 480 {C - 30} 482 {C} 482 C{C + 30} 482 {C + 100} 480 {C + 170} 470 '
                f'L{C + 164} 448 C{C + 100} 458 {C + 30} 460 {C} 460 C{C - 30} 460 {C - 100} 458 {C - 164} 448 Z', border, THIN)
    out += both(sleeve('three4', choli_fill))
    if long_choli:
        body = kameez_body(330, 0, 'straight', 18, choli_fill, None, 16)
    else:
        body = sym((C, 70), [('C', (214, 70), (224, 58), (230, 52)), ('L', (262, 70)), ('L', (270, 140)),
                             ('C', (266, 158), (262, 172), (262, 184)), ('C', (240, 190), (220, 192), (C, 192))])
    out += path(body, choli_fill)
    out += path('M168 52 C178 84 222 84 232 52', 'none', THIN)
    if dupatta:
        out += path('M262 70 C300 120 318 240 330 330 C334 360 340 400 346 430 L322 436 C312 360 296 240 254 110 Z', dupatta)
        out += ''.join(f'<circle cx="{x}" cy="{y}" r="2.5" fill="#FFFFFF"/>' for x, y in ((284, 150), (296, 200), (306, 250), (314, 300), (320, 350), (328, 400)))
    return out


D['classic-lehenga-choli'] = lehenga('#C1121F', '#C1121F', dupatta='#E75480')
D['classic-cigarette-pant-suit'] = kameez(fill='#1C1C1C', length=400, slit=320, collar='round', plk='none',
                                          sleeve_kind='three4', bottom='cigarette', bottom_fill='#F5F1E8',
                                          extras=path('M190 70 L200 100 L210 70', 'none', 'stroke="#F5F1E8" stroke-width="1.8" fill="none"'))


def saree_blouse():
    out = both(sleeve('short', '#C9A227'))
    body = sym((C, 112), [('C', (212, 110), (224, 80), (230, 54)), ('L', (262, 70)), ('L', (270, 140)),
                          ('C', (268, 160), (266, 176), (266, 190)), ('C', (240, 198), (220, 196), (C, 186))])
    out += path(body, '#C9A227')
    out += both(lambda m: line(m((C + 34, 188)), m((C + 40, 150)), style=THIN + ' fill="none"'))
    out += both(lambda m: line(m((C + 20, 120)), m((C + 30, 100)), style=THIN + ' fill="none"'))
    # saree drape suggestion
    out += path('M120 210 C160 220 240 222 290 206 L300 478 L100 478 Z', '#1C1C1C')
    out += path('M262 70 C286 120 300 170 300 206 L300 478 L340 478 C336 360 320 200 282 80 Z', '#C1121F')
    out += path('M300 478 L340 478 L338 456 L300 456 Z', '#C9A227', THIN)
    out += path('M100 470 L300 470', 'none', f'stroke="#C9A227" stroke-width="6"')
    return out


D['classic-saree-blouse'] = saree_blouse()
D['classic-churidar-pajama'] = kameez(fill='#F4EFE1', length=400, slit=320, collar='band', plk='buttons',
                                      bottom='churidar', bottom_fill='#FFFFFF')


def abaya(fill='#1C1C1C'):
    out = path(sym((C, 64), [('C', (212, 64), (224, 58), (230, 52)), ('L', (262, 70)),
                             ('L', (330, 100)), ('L', (360, 250)), ('L', (318, 258)), ('L', (282, 160)),
                             ('C', (290, 260), (308, 380), (318, 476)), ('L', (C, 480))]), fill)
    out += line((C, 66), (C, 478), style='stroke="#8B6F5A" stroke-width="2" fill="none"')
    out += both(lambda m: line(m((359, 240)), m((320, 248)), style='stroke="#8B6F5A" stroke-width="3" fill="none"'))
    out += path('M168 52 C176 76 224 76 232 52', 'none', 'stroke="#8B6F5A" stroke-width="3" fill="none"')
    out += ''.join(f'<circle cx="200" cy="{y}" r="3" fill="#8B6F5A"/>' for y in (100, 150, 200))
    return out


D['classic-abaya'] = abaya()


def kids(content, s=0.72):
    return scale_group(content, C - C * s, 500 - 500 * s - 14, s)


D['classic-kids-shalwar-kameez'] = kids(kameez(fill='#87CEEB', length=410, slit=320, collar='band', plk='buttons',
                                               bottom_kw={'width': 1.0}, bottom_fill='#FFFFFF'))


def frock(fill, tiers=(330, 400), length=440, sleeve_kind='cap', bodice_end=200):
    out = flare_skirt(bodice_end - 4, length, 62, 140, fill, tiers=tiers)
    out += both(sleeve(sleeve_kind, fill))
    body = sym((C, 64), [('C', (212, 64), (224, 58), (230, 52)), ('L', (262, 70)), ('L', (270, 140)),
                         ('C', (266, 160), (262, 180), (262, bodice_end)), ('L', (C, bodice_end))])
    out += path(body, fill)
    out += round_neck()
    out += path(f'M138 {bodice_end} C170 {bodice_end + 6} 230 {bodice_end + 6} 262 {bodice_end}', 'none', THIN)
    return out


D['classic-kids-frock'] = kids(frock('#F4A6B8', tiers=(320,), length=430)
                               + both(lambda m: poly(m, [(C, 72), ((210, 72), (224, 64), (231, 52)), ((244, 62), (246, 84), (230, 92)), ((216, 96), (204, 90), (C, 76))], '#FFFFFF', THIN))
                               + path('M146 196 C176 204 224 204 254 196 L254 206 C224 214 176 214 146 206 Z', '#C8A2C8', THIN), 0.74)

# ---------------------------------------------------------------- trends
D['trend-straight-long-shirt'] = kameez(fill='#9CAF88', length=440, slit=300, collar='round', plk='none',
                                        sleeve_kind='three4', bottom='trouser', bottom_fill='#F4EFE1',
                                        bottom_kw={'leg': (148, 186)},
                                        extras=path('M174 50 C184 80 216 80 226 50 L222 48 C212 72 188 72 178 48 Z', ACCENT, THIN)
                                        + hem_stitch(440)
                                        + path('M130 418 L270 418 L272 440 L128 440 Z', ACCENT, THIN))


def dhoti(top):
    out = path(f'M{C - 64} {top} L{C + 64} {top} C{C + 80} {top + 30} {C + 70} 440 {C + 44} 462 '
               f'L{C + 44} 478 L{C + 10} 478 L{C + 8} 452 L{C - 8} 452 L{C - 10} 478 L{C - 44} 478 L{C - 44} 462 '
               f'C{C - 70} 440 {C - 80} {top + 30} {C - 64} {top} Z', '#2F7F7A')
    out += path(f'M{C - 50} {top + 6} C{C - 30} {top + 70} {C + 30} {top + 70} {C + 50} {top + 6}', 'none', THIN)
    out += path(f'M{C - 40} {top + 10} C{C - 20} {top + 56} {C + 20} {top + 56} {C + 40} {top + 10}', 'none', TOP)
    out += path(f'M{C - 30} {top + 14} C{C - 14} {top + 44} {C + 14} {top + 44} {C + 30} {top + 14}', 'none', TOP)
    out += both(lambda m: poly(m, [(C + 44, 462), (C + 44, 478), (C + 10, 478), (C + 10, 466)], '#D4A017', THIN))
    return out


D['trend-dhoti-shalwar'] = kameez(fill='#D4A017', length=320, slit=270, collar='round', plk='none', sleeve_kind='three4',
                                  bottom=dhoti, extras=hem_stitch(320))
D['trend-gharara-farshi-revival'] = kameez(fill='#1F6F50', length=330, slit=280, collar='round', plk='none',
                                           sleeve_kind='full', bottom=lambda top: sharara('#1F6F50', top, gharara=True),
                                           extras=path('M130 316 L270 316 L270 330 L130 330 Z', '#C9A227', THIN)
                                           + dots([186, 200, 214], [96, 112], '#C9A227', 2.5))
D['trend-new-bridal-reds'] = (lehenga('#C2185B', '#C2185B', dupatta='#F08060')
                              + dots([150, 175, 200, 225, 250], [300, 340, 380, 420], '#E9D7B4', 3)
                              + dots([186, 200, 214], [110, 140, 170], '#E9D7B4', 3))


def coord(fill='#708238'):
    out = trouser(330, fill, leg=(144, 186))
    out += both(sleeve('three4', fill))
    out += path(sym((C, 58), [('C', (212, 58), (224, 56), (230, 50)), ('L', (262, 70)), ('L', (276, 140)),
                              ('L', (280, 340)), ('L', (C, 344))]), fill)
    out += round_neck()
    out += placket(60, 140, 3)
    out += line((128, 330), (272, 330))
    out += both(lambda m: line(m((268, 290)), m((262, 290)), style=THIN + ' fill="none"'))
    out += line((148, 464), (186, 464)) + line((214, 464), (252, 464))
    return out


D['trend-coord-sets'] = coord()


def angrakha(fill='#F6C1A0'):
    out = flare_skirt(196, 440, 66, 136, fill, kalis=7)
    out += both(sleeve('three4', fill))
    out += path(sym((C, 64), [('C', (212, 64), (224, 58), (230, 52)), ('L', (262, 70)), ('L', (270, 140)),
                              ('C', (266, 166), (264, 184), (264, 200)), ('L', (C, 200))]), fill)
    # overlapping panel: from left neck diagonally to right side at the waist
    out += path('M170 52 C190 80 220 150 266 196 L262 200 L220 200 C200 160 182 110 164 60 Z', '#F3D2BC', THIN)
    out += path('M170 52 C190 80 220 150 266 196', 'none', f'stroke="#3F51B5" stroke-width="3" fill="none"')
    out += path('M248 176 C262 186 270 196 268 214 M248 176 C256 192 258 206 252 222', 'none', f'stroke="#3F51B5" stroke-width="2" fill="none"')
    out += f'<circle cx="248" cy="176" r="4" fill="#3F51B5"/>'
    out += path('M136 200 C170 206 230 206 264 200', 'none', THIN)
    return out


D['trend-angrakha-overlap'] = angrakha()
D['trend-pastel-chunri-lawn'] = kameez(fill='#A8D8C3', length=410, slit=320, collar='round', plk='none',
                                       sleeve_kind='three4', bottom_fill='#E8B4B8',
                                       extras=dots([150, 175, 200, 225, 250], [180, 220, 260, 300, 340, 380], '#FFFFFF', 3)
                                       + dots([162, 187, 212, 237], [200, 240, 280, 320, 360], '#E8B4B8', 2.5)
                                       + path('M130 392 L270 392 L270 410 L130 410 Z', '#E8B4B8', THIN))
D['trend-statement-sleeves'] = kameez(fill='#BEDC9C', length=400, slit=320, collar='round', plk='none',
                                      sleeve_kind='bell', bottom='trouser', bottom_fill='#F2F0EB',
                                      bottom_kw={'leg': (152, 188)},
                                      extras=both(lambda m: path(f'M{pt(m((294, 262)))} C{pt(m((318, 274)))} {pt(m((350, 274)))} {pt(m((370, 262)))}', 'none', f'stroke="#C98B8B" stroke-width="5" fill="none"'))
                                      + hem_stitch(400))
D['trend-men-soft-colour-kurta'] = kameez(fill='#9CAF88', length=430, slit=330, collar='band', plk='hidden',
                                          bottom='trouser', bottom_fill='#F3F5F9', bottom_kw={'leg': (152, 190)})
D['trend-open-waistcoat-prince-coat'] = (kameez(fill='#F4EFE1', length=440, slit=340, collar='band', plk='buttons',
                                                bottom='churidar', bottom_fill='#F4EFE1')
                                         + jacket(330, '#36454F', lapel=False, band=False, sleeves=False, waistcoat=True,
                                                  buttons=0, pockets=True)
                                         + path('M200 70 L200 330', 'none', 'stroke="#F4EFE1" stroke-width="18"')
                                         + path('M190 74 L190 330 M210 74 L210 330', 'none', THIN)
                                         + dots([180, 220], [140, 200, 260], '#6D1A36', 2.5))
D['trend-modern-shalwar-kameez-men'] = kameez(fill='#FFFFFF', length=390, slit=310, hem='straight', collar='band',
                                              plk='buttons', bottom='shalwar', bottom_fill='#FFFFFF',
                                              bottom_kw={'width': 0.86})
D['trend-pleated-wide-trousers'] = pant('#8B8589', wide=True, pleats=2)
D['trend-soft-tailored-suit'] = (pant('#6F4E37', waist_y=236, hem_y=478, wide=True, rise=80, pleats=1)
                                 + jacket(310, '#7D7D7D', lapel=True, buttons=2, lapel_fill='#8E8E8E'))
D['trend-camp-collar-summer-shirts'] = dress_shirt('#87CEEB', camp=True, short=True)
D['trend-kids-mini-me'] = (scale_group(kameez(fill='#A8D8C3', length=430, slit=330, collar='band', plk='hidden',
                                              bottom_fill='#FFFFFF')
                                       + jacket(300, '#6D1A36', lapel=False, band=True, sleeves=False, waistcoat=True, buttons=5),
                                       -40, 4, 0.92)
                           + scale_group(kameez(fill='#A8D8C3', length=430, slit=330, collar='band', plk='hidden',
                                                bottom_fill='#FFFFFF')
                                         + jacket(300, '#6D1A36', lapel=False, band=True, sleeves=False, waistcoat=True, buttons=5),
                                         196, 190, 0.58))
D['trend-tiered-a-line-dress'] = frock('#F08060', tiers=(300, 390), length=470, sleeve_kind='short', bodice_end=190)

if __name__ == '__main__':
    only = sys.argv[1:]
    for k, v in D.items():
        if only and not any(o in k for o in only):
            continue
        with open(os.path.join(OUT, f'flat-{k}.svg'), 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(svg(v))
    print(len(D), 'flats')
