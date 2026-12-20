from lib import *
# kameez front top area used for placket
def front_top():
    return p("M40 40 L150 24 C162 64 238 64 250 24 L360 40 L370 290 L30 290 Z",F)
# ---------- placket ----------
L='front-placket-patti'
s=front_top()+p("M188 56 L212 56 L212 210 L188 210 Z",F)+stitch("M192 60 L192 206 M208 60 L208 206")
s+=p("M186 196 L214 196 L214 214 L186 214 Z",F)+ln("M186 196 L214 214 M214 196 L186 214",1.4)
s+=btn(200,86)+btn(200,122)+btn(200,158)+badge(240,120,1)+badge(240,205,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"Finished patti: 1 over-placket with buttons · 2 boxed bottom (square with a cross) holding both layers.",
      "تیار پٹی: 1 اوپر والی پٹی بٹنوں کے ساتھ · 2 نیچے کا ڈبہ (چوکور اور کراس) جو دونوں تہوں کو پکڑتا ہے۔")
s=front_top()+f'<path d="M188 56 L212 56 L212 210 L188 210 Z" fill="none" stroke="{B}" stroke-width="2" stroke-dasharray="6 4"/>'+ln("M200 56 L200 200",1.6,B)
s+=dim(188,234,212,234,True,B,1.6)+badge(200,254,1)+dim(240,56,240,210)+badge(258,133,2)
write(f'step-{L}-1.svg',s)
cap(L,1,"Chalk a box on the centre front: 1 width 1 to 1 1/4 inches for men (3/4 to 1 for women) · 2 length 9 to 12 inches for a kurta. Centre line = cut line.",
      "سامنے بیچ میں ڈبے کا نشان: 1 چوڑائی مردانہ 1 سے 1.25 انچ (زنانہ 3/4 سے 1) · 2 کرتے کے لیے لمبائی 9 سے 12 انچ۔ بیچ کی لائن = کاٹنے کی لائن۔")
s=p("M90 40 L150 40 L150 270 L90 270 Z",F)+fold("M120 40 L120 270")+badge(120,24,1)
s+=p("M240 40 L300 40 L300 270 L240 270 Z",F)+fold("M270 40 L270 270")+badge(270,24,2)
s+=f'<path d="M96 46 L114 46 L114 264 L96 264 Z" fill="{ACC}" opacity="0.6"/>'+f'<path d="M246 46 L264 46 L264 264 L246 264 Z" fill="{ACC}" opacity="0.6"/>'
write(f'step-{L}-2.svg',s)
cap(L,2,"Cut two strips on the straight grain, each length + 1 inch and twice the placket width + 1/2 inch: 1 over-placket (buttonholes) · 2 under-placket. Fuse half of each (shaded).",
      "سیدھے دھاگے پر دو پٹیاں: ہر ایک لمبائی + 1 انچ، چوڑائی پٹی سے دگنی + 1/2 انچ۔ 1 اوپر والی (کاج) · 2 نیچے والی۔ ہر ایک کا آدھا حصہ فیوز کریں (رنگین)۔")
s=front_top()+ln("M200 56 L200 196",2,O)+ln("M200 196 L188 210 M200 196 L212 210",2,B)+stitch("M188 56 L188 210 M212 56 L212 210")
s+=badge(170,120,1)+badge(200,236,2)
write(f'step-{L}-3.svg',s)
cap(L,3,"1 Sew a strip to each side of the box. 2 Cut down the centre and clip a small Y into the bottom corners, up to the stitching but not through it.",
      "1 ڈبے کے دونوں طرف پٹی سلیں۔ 2 بیچ سے کاٹیں اور نیچے کونوں میں چھوٹا Y کٹ دیں، سلائی تک مگر اسے کاٹے بغیر۔")
s=g(p("M40 60 L360 60 L360 240 L40 240 Z",F2),0,0)
s+=p("M120 60 L170 60 L170 240 L120 240 Z",F)+p("M230 60 L280 60 L280 240 L230 240 Z",F)+stitch("M124 60 L124 240 M166 60 L166 240 M234 60 L234 240 M276 60 L276 240")
s+=badge(145,40,1)+badge(255,40,1)
write(f'step-{L}-4.svg',s)
cap(L,4,"Inside view: 1 fold each strip to the inside, turn the raw edge under and edge-stitch so the inside is clean.",
      "اندر سے: 1 ہر پٹی اندر موڑیں، کچا کنارا نیچے کر کے کنارے کی سلائی کریں تاکہ اندر صاف رہے۔")
s=p("M120 40 L280 40 L280 270 L120 270 Z",F)+p("M180 40 L220 40 L220 220 L180 220 Z",F)+p("M180 200 L220 200 L220 236 L180 236 Z",F)
s+=f'<path d="M180 200 L220 200 L220 236 L180 236 Z M180 200 L220 236 M220 200 L180 236" fill="none" stroke="{B}" stroke-width="2.2"/>'+badge(250,218,1)
write(f'step-{L}-5.svg',s)
cap(L,5,"1 Lay the over-placket on top, then stitch a box with a cross through all layers at the bottom.","1 اوپر والی پٹی اوپر رکھیں، پھر نیچے تمام تہوں میں چوکور اور کراس سلائی کریں۔")
s=p("M150 40 L250 40 L250 270 L150 270 Z",F)
for y in (80,130,180): s+=f'<rect x="196" y="{y-11}" width="8" height="22" rx="4" fill="#FFFFFF" stroke="{O}" stroke-width="1.6"/>'
s+=badge(280,130,1)+btn(110,80,7)+btn(110,130,7)+btn(110,180,7)+badge(80,230,2)
write(f'step-{L}-6.svg',s)
cap(L,6,"1 Vertical buttonholes on the over-placket. 2 Mark through them and sew the buttons on the under-placket.","1 اوپر والی پٹی پر کھڑے کاج۔ 2 ان میں سے نشان لگا کر نیچے والی پٹی پر بٹن ٹانکیں۔")

# ---------- pockets ----------
L='kameez-side-pockets'
SIDE="M60 20 L200 20 L210 290 L60 290 Z"
BAG="M206 120 C250 120 300 150 300 200 C300 250 250 262 210 250 Z"
s=p(BAG,F2)+p(SIDE,F)+ln("M200 20 L204 120 M208 250 L210 290",2.5)+stitch("M206 120 C246 124 292 152 292 200 C292 246 248 256 209 248")
s+=dot(204,120)+dot(208,250)+badge(240,100,1)+badge(320,200,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"Front piece seen from inside: 1 pocket opening left in the side seam · 2 pocket bag stitched round to the back piece.",
      "اندر سے آگے کا پیس: 1 سائیڈ کی سلائی میں جیب کا منہ · 2 جیب کی تھیلی گول سلائی سے پیچھے والے پیس سے جڑی۔")
s=p(SIDE,F)+guide("M60 150 L220 150")+dim(232,120,232,250)+badge(252,185,1)+dim(232,20,232,110,True,B,1.6)+badge(252,65,2)+dot(204,120)+dot(208,250)
write(f'step-{L}-1.svg',s)
cap(L,1,"1 Opening about 6 to 7 inches long · 2 its top starts about 2 inches below the waist line so the hand reaches in easily.",
      "1 منہ تقریباً 6 سے 7 انچ لمبا · 2 اوپر کا سرا کمر کی لائن سے تقریباً 2 انچ نیچے تاکہ ہاتھ آسانی سے جائے۔")
s=p("M60 60 C130 60 180 90 180 150 C180 210 130 230 60 220 Z",F2)+p("M220 60 C290 60 340 90 340 150 C340 210 290 230 220 220 Z",F2)+badge(110,150,1)+badge(270,150,2)
s+=dim(60,250,180,250)
write(f'step-{L}-2.svg',s)
cap(L,2,"Cut two pairs of bags (1 for the front, 2 for the back) from lining or self cloth, about 7 inches wide and 10 inches long.",
      "تھیلیوں کے دو جوڑے کاٹیں (1 آگے، 2 پیچھے) استر یا اسی کپڑے سے، تقریباً 7 انچ چوڑی اور 10 انچ لمبی۔")
s=p(SIDE,F)+p("M206 120 C250 120 300 150 300 200 C300 250 250 262 210 250 Z",F2)+stitch("M210 124 L212 246")+badge(320,140,1)
write(f'step-{L}-3.svg',s)
cap(L,3,"1 Sew one bag to the front and one to the back along the opening, 3/8 inch from the edge; press the bags out.","1 ایک تھیلی آگے اور ایک پیچھے منہ کے ساتھ کنارے سے 3/8 انچ پر سلیں؛ تھیلیاں باہر پریس کریں۔")
s=p(BAG,F2)+p(SIDE,F)+stitch("M201 20 L205 120 C246 124 292 152 292 200 C292 246 248 256 209 248 L210 290")+badge(320,200,1)
write(f'step-{L}-4.svg',s)
cap(L,4,"1 Sew the side seam down to the opening, pivot and stitch round the bag, then continue down the side seam in one line.",
      "1 سائیڈ کی سلائی منہ تک کریں، مڑ کر تھیلی کے گرد سلیں، پھر ایک ہی لائن میں نیچے سائیڈ تک جاری رکھیں۔")
s=p(SIDE,F)+ln("M198 116 L212 124",3,B)+ln("M202 246 L216 254",3,B)+badge(240,110,1)+badge(240,262,1)
write(f'step-{L}-5.svg',s)
cap(L,5,"1 Bar-tack (short dense zig-zag) at both ends of the opening so the pocket does not tear.","1 منہ کے دونوں سروں پر بار ٹیک (چھوٹی گھنی زِگ زیگ) تاکہ جیب نہ پھٹے۔")

# ---------- invisible zip ----------
L='invisible-zip'
def zip_(x,y1,y2,open_=False):
    s=p(f"M{x-14} {y1} L{x+14} {y1} L{x+14} {y2} L{x-14} {y2} Z",F2,1.6)
    for yy in range(y1+6,y2-4,8): s+=ln(f"M{x-4} {yy} L{x+4} {yy}",2,O)
    s+=f'<rect x="{x-6}" y="{y1-10}" width="12" height="14" rx="3" fill="{B}"/>'
    return s
s=p("M40 30 L196 30 L196 280 L40 280 Z",F)+p("M204 30 L360 30 L360 280 L204 280 Z",F)+ln("M200 34 L200 220",1.4,ST)
s+=f'<rect x="194" y="22" width="12" height="14" rx="3" fill="{B}"/>'+stitch("M200 220 L200 280")+badge(230,120,1)+badge(230,250,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"From the right side: 1 the zip is hidden in the seam, only the pull shows · 2 the seam below continues normally.",
      "سیدھی طرف سے: 1 زِپ سلائی میں چھپی، صرف کھینچنے والا حصہ نظر آتا ہے · 2 نیچے سلائی عام طرح جاری۔")
s=zip_(200,30,270)+p("M250 120 C250 100 300 100 320 110 L320 140 L250 140 Z",F2)+arrow(244,130,222,130,O)+badge(330,170,1)
write(f'step-{L}-2.svg',s)
cap(L,2,"1 Open the zip and press the coils flat with a cool iron from the back, so the needle can stitch close to them.","1 زِپ کھول کر پیچھے سے ہلکی استری سے دانتے سیدھے کریں تاکہ سوئی ان کے قریب چل سکے۔")
s=p("M60 30 L200 30 L200 280 L60 280 Z",F)+zip_(200,40,250)+stitch("M190 44 L190 240")+dot(190,240)+badge(160,140,1)+badge(170,262,2)
write(f'step-{L}-3.svg',s)
cap(L,3,"1 Zip face down on the right side, coil on the seam line; stitch close to the coil with an invisible-zip foot. 2 Stop at the bottom stop.",
      "1 زِپ الٹی، دانتے سلائی کی لائن پر؛ انویزیبل زِپ پاؤں سے دانتوں کے قریب سلیں۔ 2 نیچے کے اسٹاپ پر رکیں۔")
s=p("M200 30 L340 30 L340 280 L200 280 Z",F)+zip_(200,40,250)+stitch("M210 44 L210 240")+dot(210,240)+badge(240,140,1)
write(f'step-{L}-4.svg',s)
cap(L,4,"1 Sew the other side the same way; check the zip is not twisted and the top edges are level.","1 دوسری طرف بھی اسی طرح سلیں؛ دیکھیں زِپ مُڑی نہ ہو اور اوپر کے سرے برابر ہوں۔")
s=p("M40 30 L196 30 L196 280 L40 280 Z",F)+p("M204 30 L360 30 L360 280 L204 280 Z",F)+ln("M200 34 L200 220",1.4,ST)
s+=ln("M194 214 L194 280",2.4,B)+dot(194,214,4,B)+badge(160,250,1)
write(f'step-{L}-5.svg',s)
cap(L,5,"1 With a normal zip foot, close the seam starting 1/8 inch above and just outside the end of the zip stitching.","1 عام زِپ پاؤں سے زِپ کی سلائی کے سرے سے 1/8 انچ اوپر اور ذرا باہر سے سلائی بند کریں۔")

# ---------- hem & slits ----------
L='hem-daaman-slits'
def kam_bottom(curve,tx):
    hem=f"M20 220 L120 220" if curve==0 else ("M20 230 C50 236 90 236 120 210" if curve==1 else "M20 232 C60 250 100 230 120 196")
    return g(p(f"M20 40 L110 40 L116 150 L120 {220 if curve==0 else 210 if curve==1 else 196} {hem[1:].split(' ',2)[2] if False else ''}",'none',0)+
             p(f"M20 40 L110 40 L116 140 L120 {220 if curve==0 else 210 if curve==1 else 196} "+("L20 220 Z" if curve==0 else "C90 236 50 236 20 230 Z" if curve==1 else "C100 230 60 250 20 232 Z"),F)
             +ln("M116 140 L120 "+str(220 if curve==0 else 210 if curve==1 else 196),2.5)+ln("M117 140 L108 140",2),tx,20)
s=kam_bottom(0,0)+kam_bottom(1,130)+kam_bottom(2,260)+badge(70,268,1)+badge(200,268,2)+badge(330,268,3)
write(f'lesson-{L}.svg',s)
cap(L,0,"Half kameez, side seam on the right: 1 straight daaman · 2 gently curved daaman · 3 round (shirt-tail) daaman. The short line marks where the slit (chaak) starts.",
      "آدھی قمیض، دائیں سائیڈ کی سلائی: 1 سیدھا دامن · 2 ہلکا گول دامن · 3 پورا گول دامن۔ چھوٹی لائن = چاک شروع ہونے کی جگہ۔")
s=p("M60 20 L300 20 L310 270 L60 270 Z",F)+ln("M305 150 L310 270",2.5)+ln("M305 150 L292 150",2)+dim(330,150,330,270)+badge(350,210,1)+guide("M60 150 L300 150")
write(f'step-{L}-2.svg',s)
cap(L,2,"1 The slit starts at the hip line (dotted) or 1 to 2 inches above it; longer shirts need longer slits.","1 چاک ہپ لائن (نقطے) سے یا اس سے 1 سے 2 انچ اوپر سے شروع ہو؛ لمبی قمیض میں چاک بھی لمبا۔")
s=p("M60 20 L200 20 L200 270 L60 270 Z",F)+p("M200 20 L340 20 L340 270 L200 270 Z",F)
s+=p("M186 120 L214 120 L214 270 L186 270 Z",ACC,1.6)+stitch("M194 130 L194 270 M206 130 L206 270 M194 130 L206 130")+badge(240,190,1)+ln("M200 20 L200 120",2.5)
write(f'step-{L}-3.svg',s)
cap(L,3,"1 Face the slit with a strip (or turn the allowance twice) and stitch a small box across the top so it never tears.",
      "1 چاک پر پٹی لگائیں (یا گنجائش دو بار موڑیں) اور اوپر آڑی چھوٹی سلائی کریں تاکہ کبھی نہ پھٹے۔")
LAY='<path d="{d}" fill="none" stroke="#1F3A5F" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><path d="{d}" fill="none" stroke="#DCE3EE" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>'
s=LAY.format(d="M40 110 L310 110 Q336 110 336 132 Q336 154 310 154 L236 154 Q222 154 222 143 Q222 132 236 132 L300 132")
s+=f'<circle cx="246" cy="143" r="3.4" fill="#FFFFFF" stroke="{O}" stroke-width="1.6"/>'+dim(236,186,336,186,True,B,1.6)
s+=badge(286,206,1)+badge(246,92,2)
write(f'step-{L}-4.svg',s)
cap(L,4,"Double-fold hem seen from the side: 1 about 1 inch for a kameez · 2 stitch close to the inner fold (or hand-hem for formal wear).",
      "دوہری تُرپائی سائیڈ سے: 1 قمیض کے لیے تقریباً 1 انچ · 2 اندر کی تہہ کے قریب سلائی (یا فارمل کپڑوں میں ہاتھ کی تُرپائی)۔")
