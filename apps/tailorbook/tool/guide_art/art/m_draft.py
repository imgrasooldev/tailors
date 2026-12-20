from lib import *
# ---------- kameez draft ----------
FX,TOP,HEM=70,26,278
N=(96,TOP); S=(164,38); C=(178,98); WA=(171,152); HP=(184,206); HE=(190,270)
def kameez(stage, cover=False):
    s=fold(f"M{FX} {TOP-10} L{FX} {HEM+8}")
    b=""
    if stage>=1:
        s+=guide(f"M{FX} {TOP} L{C[0]+6} {TOP} L{C[0]+6} {HEM} L{FX} {HEM}")
    if stage==1 or cover:
        s+=dim(48,TOP,48,HEM-2)+(badge(30,150,1) if True else "")
    if stage>=2:
        s+=ln(f"M{N[0]} {N[1]} L{S[0]} {S[1]}")
    if stage==2:
        s+=dim(FX,12,S[0],12)+badge(120,12-0,'1')+guide(f"M{S[0]} {S[1]} L{S[0]} 12")+dim(196,TOP,196,S[1],True,B,1.6)+guide(f"M{S[0]} {S[1]} L200 {S[1]}")+badge(214,32,2)
    if stage>=3:
        s+=guide(f"M{FX} {C[1]} L{C[0]+10} {C[1]}")
    if stage==3:
        s+=dim(206,S[1],206,C[1])+guide(f"M{S[0]} {S[1]} L210 {S[1]}")+badge(224,68,1)
    if stage>=4: s+=dot(*C)
    if stage==4 or cover:
        s+=dim(FX,C[1]+14,C[0],C[1]+14)+badge(124,C[1]+14+0,'3' if cover else '1')
    if stage>=5:
        s+=guide(f"M{FX} {WA[1]} L{WA[0]} {WA[1]} M{FX} {HP[1]} L{HP[0]} {HP[1]}")
        s+=ln(f"M{C[0]} {C[1]} C{C[0]} 120 {WA[0]} 130 {WA[0]} {WA[1]} C{WA[0]} 172 {HP[0]} 186 {HP[0]} {HP[1]} L{HE[0]} {HE[1]}")
        s+=ln(f"M{HE[0]} {HE[1]} C150 {HEM+4} 110 {HEM} {FX} {HEM}")
        s+=ln(f"M{HP[0]+1} {HP[1]+10} L{HP[0]+9} {HP[1]+10}",2)
    if stage==5:
        s+=dim(FX,WA[1]-10,WA[0],WA[1]-10,True,B,1.6)+badge(120,WA[1]-24,1)+dim(FX,HP[1]-10,HP[0],HP[1]-10,True,B,1.6)+badge(124,HP[1]-24,2)+badge(212,HP[1]+20,3)
    if stage>=6:
        s+=ln(f"M{N[0]} {N[1]} C{N[0]} 46 86 56 {FX} 56")+stitch(f"M{N[0]} {N[1]} C{N[0]} 32 86 34 {FX} 34")
    if stage==6:
        s+=dim(FX,14,N[0],14,True,B,1.6)+badge(83,2+0,1) if False else ""
    if stage==6:
        s+=dim(FX,12,N[0],12,True,B,1.6)+badge(110,12,1)+dim(58,TOP,58,56,True,B,1.6)+badge(40,42,2)
    if stage>=7:
        s+=ln(f"M{S[0]} {S[1]} C{S[0]-6} 62 {S[0]-4} 94 {C[0]} {C[1]}")
        s+=stitch(f"M{S[0]} {S[1]} C{S[0]+2} 62 {S[0]+4} 92 {C[0]} {C[1]}")
    if stage==7 and not cover:
        s+=badge(140,80,1)+badge(196,74,2)
    if cover:
        s+=badge(120,12,2)+dim(206,S[1],206,C[1],True,B,1.6)+badge(222,68,'4')+badge(212,HP[1]+20,5)+badge(60,70,6)
    return s
def sleeve(tx=0,ty=0,sc=1,labels=True):
    fx=60;top=30;cuff=270;ua=(190,92);cf=(146,cuff)
    s=fold(f"M{fx} {top-10} L{fx} {cuff+8}")
    s+=p(f"M{fx} {top} C110 {top} 150 50 {ua[0]} {ua[1]} L{cf[0]} {cf[1]} L{fx} {cuff} Z",F)
    s+=guide(f"M{fx} {ua[1]} L{ua[0]} {ua[1]}")
    if labels:
        s+=dim(40,top,40,cuff)+badge(22,150,1)+dim(210,top,210,ua[1],True,B,1.6)+guide(f"M{fx} {top} L214 {top}")+badge(228,60,2)
        s+=dim(fx,ua[1]+14,ua[0]-4,ua[1]+14,True,B,1.6)+badge(124,ua[1]+30,3)+dim(fx,cuff+12,cf[0],cuff+12,True,B,1.6)+badge(160,cuff+14,4)
    return g(s,tx,ty,sc) if (tx or ty or sc!=1) else s

L='draft-basic-kameez'
s=g(kameez(7,cover=True),20,0)+sleeve(240,40,0.72,False)
write(f'lesson-{L}.svg',s)
cap(L,0,"Front half on the fold (dash-dot). 1 length · 2 shoulder · 3 chest/4 + ease · 4 armhole depth · 5 daaman and slit · 6 neck. Dotted curves = back neck and back armhole. Right: sleeve.",
      "آگے کا آدھا تہہ پر (ڈیش ڈاٹ)۔ 1 لمبائی · 2 تیرا · 3 چھاتی/4 + گنجائش · 4 موڈھے کی گہرائی · 5 دامن اور چاک · 6 گلا۔ نقطے والی لائنیں = پیچھے کا گلا اور موڈھا۔ دائیں: آستین۔")
caps={
1:("Fold the cloth, then mark 1 the full length from the top down the fold.","کپڑا تہہ کریں، پھر 1 اوپر سے تہہ کے ساتھ پوری لمبائی کا نشان لگائیں۔"),
2:("1 Half shoulder out from the fold. 2 Drop the shoulder tip about 1 to 1 1/4 inches for the slope.","1 تہہ سے آدھا تیرا باہر۔ 2 ڈھلوان کے لیے کندھے کا کونا 1 سے 1.25 انچ نیچے کریں۔"),
3:("1 Armhole depth: from the shoulder line down to the chest line (about chest/4 minus 1/2 inch for most adults).","1 موڈھے کی گہرائی: کندھے کی لائن سے چھاتی کی لائن تک (اکثر بڑوں کے لیے تقریباً چھاتی/4 منفی آدھا انچ)۔"),
4:("1 On the chest line mark chest/4 plus ease (1 to 1 1/2 inches for a regular fit).","1 چھاتی کی لائن پر چھاتی/4 جمع گنجائش (ریگولر فٹ میں 1 سے 1.5 انچ)۔"),
5:("1 Waist/4 plus ease. 2 Hip/4 plus ease, then flare to the daaman. 3 Mark the slit (chaak) start on the side seam.","1 کمر/4 جمع گنجائش۔ 2 ہپ/4 جمع گنجائش، پھر دامن تک کھولیں۔ 3 سائیڈ پر چاک شروع ہونے کا نشان۔"),
6:("1 Neck width. 2 Front neck depth (solid); the back neck (dotted) is only about 1 inch deep.","1 گلے کی چوڑائی۔ 2 آگے کے گلے کی گہرائی (سیدھی لائن)؛ پیچھے کا گلا (نقطے) صرف تقریباً 1 انچ گہرا۔"),
7:("1 Front armhole curves deeper. 2 Back armhole (dotted) is flatter; both meet at the chest line.","1 آگے کا موڈھا زیادہ گول۔ 2 پیچھے کا موڈھا (نقطے) کم گول؛ دونوں چھاتی کی لائن پر ملتے ہیں۔"),
}
for st in range(1,8):
    write(f'step-{L}-{st}.svg', g(kameez(st),80,0))
    cap(L,st,*caps[st])
write(f'step-{L}-8.svg', g(sleeve(),70,0))
cap(L,8,"Sleeve on the fold: 1 sleeve length · 2 cap height · 3 half bicep plus ease · 4 half cuff. The cap curve must equal the armhole length.",
      "آستین تہہ پر: 1 آستین کی لمبائی · 2 کیپ کی اونچائی · 3 آدھا ڈولا جمع گنجائش · 4 آدھا کف۔ کیپ کی گولائی موڈھے کے برابر ہو۔")

# ---------- shalwar ----------
L='cut-shalwar-kali-aasan'
def shalwar_flat():
    s=p("M100 40 L300 40 L300 62 L100 62 Z",F2)+stitch("M100 52 L300 52")+ln("M196 52 L196 74 M204 52 L204 74",2,B)  # nifa + nara
    s+=p("M200 62 L170 100 L200 140 L230 100 Z",ACC)   # aasan diamond
    s+=p("M100 62 L170 100 L200 140 L158 280 L104 280 L84 140 Z",F)
    s+=p(mirror_x("M100 62 L170 100 L200 140 L158 280 L104 280 L84 140 Z",200),F)
    s+=p("M100 62 L84 140 L60 250 L104 280 Z",F2)+p(mirror_x("M100 62 L84 140 L60 250 L104 280 Z",200),F2)
    s+=ln("M104 280 L158 280")+ln(mirror_x("M104 280 L158 280",200))
    return s
s=shalwar_flat()+badge(220,24,1)+badge(130,190,2)+badge(64,190,3)+badge(200,100,4)+badge(200,270,5)
write(f'lesson-{L}.svg',s)
cap(L,0,"Shalwar laid flat: 1 nifa (waist casing) with nara · 2 leg (panchay) · 3 kali panel at the side · 4 aasan (crotch square) · 5 paincha.",
      "شلوار سیدھی رکھی ہوئی: 1 نیفہ اور ناڑا · 2 پانچہ (ٹانگ) · 3 سائیڈ کی کلی · 4 آسن (بیچ کا چوکور) · 5 پائنچہ۔")
write(f'step-{L}-5.svg',shalwar_flat()+badge(200,100,'A')+badge(70,250,'K'))
cap(L,5,"Assemble: sew each kali (K) to the side of its leg, join the legs to the aasan (A) point to point, then sew the inside leg seams.",
      "جوڑنا: ہر کلی (K) اپنی ٹانگ کی سائیڈ پر لگائیں، ٹانگیں آسن (A) کے کونوں سے ملائیں، پھر اندر کی سلائی کریں۔")
# layout of cloth
s=p("M20 40 L380 40 L380 260 L20 260 Z",F2)+fold("M20 150 L380 150")
s+=p("M30 50 L150 50 L150 140 L30 140 Z",F)+badge(90,95,1)
s+=p("M30 160 L150 160 L150 250 L30 250 Z",F)+badge(90,205,1)
s+=p("M160 50 L280 50 L160 140 Z",F)+p("M280 50 L280 140 L160 140 Z",ACC)+badge(190,78,2)+badge(254,116,2)
s+=p("M160 160 L250 160 L250 250 L160 250 Z",F)+fold("M160 250 L250 160")+badge(205,205,3)
s+=dim(20,272,380,272)+badge(200,288,4)
write(f'step-{L}-1.svg',s)
cap(L,1,"Typical cloth layout: 1 two legs · 2 two kalis cut diagonally from one rectangle · 3 aasan square folded on the bias · 4 about 2 1/2 metres of 44-inch cloth for an adult.",
      "عام ترتیب: 1 دو پانچے · 2 ایک چوکور سے ترچھی کاٹی دو کلیاں · 3 آسن کا چوکور ترچھا تہہ · 4 بڑوں کے لیے 44 انچ عرض کا تقریباً ڈھائی میٹر کپڑا۔")
s=p("M120 30 L280 30 L262 280 L138 280 Z",F)+dim(120,18,280,18)+badge(200,6+8,1) if False else p("M120 40 L280 40 L262 280 L138 280 Z",F)
s+=dim(120,26,280,26)+badge(300,26,1)+dim(138,288,262,288,True,B,1.6)+badge(282,288,2)+dim(100,40,100,280)+badge(82,160,3)+grain(200,90,230)
write(f'step-{L}-2.svg',s)
cap(L,2,"Leg (panchay): 1 top width · 2 paincha width at the bottom · 3 length from waist to ankle plus nifa and hem.",
      "پانچہ: 1 اوپر کی چوڑائی · 2 نیچے پائنچے کی چوڑائی · 3 کمر سے ٹخنے تک لمبائی، نیفہ اور تُرپائی ملا کر۔")
s=p("M140 30 L260 30 L200 280 Z",F2)+dim(140,18,260,18)+badge(280,18,1)+dim(120,30,120,280)+badge(100,155,2)+grain(200,60,200)
s+=p("M300 60 L370 60 L300 260 Z",F2)+p("M370 60 L370 260 L300 260 Z",F)+fold("M300 260 L370 60")
write(f'step-{L}-3.svg',s)
cap(L,3,"Kali: a long triangle. 1 Wide end at the hem side gives the flare. 2 Length equals the leg length. Right: two kalis come from one rectangle cut on the diagonal.",
      "کلی: لمبی تکون۔ 1 چوڑا سرا گھیر دیتا ہے۔ 2 لمبائی ٹانگ کے برابر۔ دائیں: ایک چوکور کو ترچھا کاٹ کر دو کلیاں۔")
s=p("M110 50 L290 50 L290 230 L110 230 Z",ACC)+fold("M110 230 L290 50")+dim(110,250,290,250)+badge(200,268,1)
s+=dbadge(110,50,'A')+dbadge(290,230,'A')+dbadge(290,50,'B')+dbadge(110,230,'B')
write(f'step-{L}-4.svg',s)
cap(L,4,"Aasan: 1 a square, usually 10 to 12 inches. Corners A go to the inside leg seams, corners B to the front and back centre.",
      "آسن: 1 چوکور، عموماً 10 سے 12 انچ۔ کونے A اندر کی سلائی پر، کونے B آگے اور پیچھے کے بیچ میں۔")
s=p("M60 40 L340 40 L340 100 L60 100 Z",F)+fold("M60 70 L340 70")+stitch("M60 94 L340 94")+ln("M190 70 L190 130 M210 70 L210 140",2.5,B)+badge(360,70,1)
s+=p("M120 170 L280 170 L280 270 L120 270 Z",F)+stitch("M120 250 L280 250")+fold("M120 262 L280 262")+badge(300,256,2)
write(f'step-{L}-6.svg',s)
cap(L,6,"1 Nifa: fold the top over about 1 1/2 inches, stitch, leave an opening for the nara. 2 Paincha: double-fold hem, about 1 inch.",
      "1 نیفہ: اوپر سے تقریباً 1.5 انچ موڑ کر سلائی، ناڑے کے لیے جگہ چھوڑیں۔ 2 پائنچہ: دوہری تُرپائی، تقریباً 1 انچ۔")

# ---------- trouser block ----------
L='draft-trouser-block'
Y={'w':28,'h':84,'c':114,'k':200,'b':280}
FRONT="M62 28 L150 28 L150 84 C152 100 160 110 172 114 L152 200 L148 280 L92 280 L84 200 L60 114 L58 84 Z"
BACK ="M230 22 L330 28 L338 84 L340 114 L318 200 L312 280 L252 280 L246 200 L208 118 C220 116 226 104 230 84 Z"
def trouser(stage,cover=False):
    s=""
    if stage>=1:
        for k,y in Y.items(): s+=guide(f"M40 {y} L370 {y}")
    if stage==1:
        s+=badge(26,Y['w'],'1')+badge(26,Y['h'],'2')+badge(26,Y['c'],'3')+badge(26,Y['k'],'4')+badge(26,Y['b'],'5')
    if stage>=2 and stage<6 and not cover:
        s+=ln("M62 28 L150 28 L150 84 L172 114 L152 200 L148 280 L92 280 L84 200 L60 114 L58 84 Z" if stage>=5 else "M58 84 L150 84 M60 114 L172 114",2.5)
    if stage==2:
        s+=dim(58,72,150,72)+badge(104,58,1)+dim(150,128,172,128,True,B,1.6)+badge(162,144,2)
    if stage>=3 and stage<6 and not cover:
        s+=ln("M230 22 L330 28 L338 84 L340 114 L318 200 L312 280 L252 280 L246 200 L208 118 L230 84 Z" if stage>=5 else "M230 84 L338 84 M208 118 L340 114",2.5)
    if stage==3:
        s+=dim(230,72,338,72)+badge(284,58,1)+dim(208,132,230,132,True,B,1.6)+badge(218,148,2)
    if stage==4:
        s+=ln("M62 28 L150 28 M230 22 L330 28",2.5)+p("M100 28 L104 62 L108 28",'none',2)+p("M270 25 L276 70 L282 26",'none',2)+p("M300 26 L305 64 L310 27",'none',2)
        s+=badge(104,80-0,1)+badge(290,90,2)+dim(222,22,222,34,True,B,1.6)
    if stage==5:
        s+=badge(98,236,1)+badge(262,236,2)+grain(118,130,260)+grain(280,130,260)
    if stage>=6 or cover:
        s+=p(FRONT,F)+p(BACK,F)+grain(112,140,250)+grain(280,140,250)
        s+=p("M100 28 L104 62 L108 28",'none',2)+p("M270 25 L276 70 L282 26",'none',2)
    if stage==6:
        s+=badge(178,88,1)+badge(212,92,2)
    if stage==7 and not cover:
        s+=sa("M52 20 L156 20 L158 84 C160 100 168 108 182 110 L160 200 L156 292 L86 292 L76 200 L50 114 L48 84 Z")
        s+=sa("M224 14 L338 20 L348 84 L350 114 L328 200 L322 292 L244 292 L236 200 L198 120 C212 112 218 100 222 84 Z")
        s+=badge(46,250,1)+badge(224,284,2) if not cover else ''
    if cover:
        s+=badge(104,250,'F')+badge(282,250,'B')
    return s
write(f'lesson-{L}.svg',trouser(7,cover=True))
cap(L,0,"Trouser block: F front and B back. The back is wider, with a longer crotch extension and a raised, tilted centre back.",
      "پینٹ کا بلاک: F آگا اور B پیچھا۔ پیچھا زیادہ چوڑا، کروچ کا حصہ لمبا، اور پیچھے کا بیچ اونچا اور ترچھا۔")
tc={1:("Base lines: 1 waist · 2 hip · 3 crotch (rise) · 4 knee · 5 hem.","بنیادی لائنیں: 1 کمر · 2 ہپ · 3 کروچ (رائز) · 4 گھٹنا · 5 موری۔"),
2:("Front: 1 hip/4 minus about 1/2 inch. 2 Front crotch extension about hip/16.","آگا: 1 ہپ/4 منفی تقریباً آدھا انچ۔ 2 آگے کا کروچ حصہ تقریباً ہپ/16۔"),
3:("Back: 1 hip/4 plus about 1/2 inch. 2 Back crotch extension about hip/8, longer than the front.","پیچھا: 1 ہپ/4 جمع تقریباً آدھا انچ۔ 2 پیچھے کا کروچ حصہ تقریباً ہپ/8، آگے سے لمبا۔"),
4:("1 Front dart or pleat. 2 Back darts take in the extra waist. Raise the centre back about 1/2 to 1 inch.","1 آگے کا ڈارٹ یا پلیٹ۔ 2 پیچھے کے ڈارٹ کمر کی زیادہ چوڑائی کم کرتے ہیں۔ پیچھے کا بیچ آدھا سے 1 انچ اونچا کریں۔"),
5:("Shape the legs equally either side of the crease line: 1 front, 2 back (back about 1 inch wider at knee and hem).","کریز لائن کے دونوں طرف برابر شکل دیں: 1 آگا، 2 پیچھا (گھٹنے اور موری پر تقریباً 1 انچ زیادہ)۔"),
6:("Curve the crotch smoothly: 1 front shallow curve, 2 back deeper curve.","کروچ کی گولائی ہموار بنائیں: 1 آگے کم گہری، 2 پیچھے زیادہ گہری۔"),
7:("Add allowances (dotted): 1 seams 1/2 inch, extra 1 inch at the back seam for alterations. 2 Hem 1 1/2 inches.","گنجائش لگائیں (نقطے): 1 سلائی آدھا انچ، پیچھے کی سلائی میں آلٹریشن کے لیے 1 انچ زیادہ۔ 2 موری 1.5 انچ۔")}
for st in range(1,8):
    write(f'step-{L}-{st}.svg',trouser(st)); cap(L,st,*tc[st])
