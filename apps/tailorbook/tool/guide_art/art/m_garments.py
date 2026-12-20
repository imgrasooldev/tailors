from lib import *
import re
def mir(d): return mirror_x(d,200)
def sym(d,fill=F,sw=2.5):
    if 'C' not in d and d.startswith('M200') and d.rstrip(' Z').split('L')[-1].strip().startswith('200'):
        nums=[float(x) for x in re.findall(r'-?[\d.]+',d)]
        pts=list(zip(nums[0::2],nums[1::2]))
        back=[(400-x,y) for x,y in pts[1:-1]][::-1]
        allp=pts+back
        return p('M'+' L'.join(f'{x:g} {y:g}' for x,y in allp)+' Z',fill,sw)
    return p(d,fill,sw)+p(mir(d),fill,sw)
# ---------- kurta ----------
KH="M200 40 L184 40 L140 52 L104 66 L62 180 L86 188 L120 110 L124 300 L196 300 L200 300 Z"
def kurta_body(badges=True):
    s=sym(KH)+ln("M124 220 L124 300",2.5)+ln(mir("M124 220 L124 300"),2.5)
    s=sym("M200 40 L184 40 L140 52 L104 66 L62 180 L86 188 L120 110 L124 290 L196 290 L200 290 Z")
    s+=f'<path d="M121 236 L126 290 L118 290 Z" fill="#FFFFFF"/>'+f'<path d="M279 236 L274 290 L282 290 Z" fill="#FFFFFF"/>'
    s+=ln("M121 236 L118 290 M121 236 L126 290",2)+ln("M279 236 L282 290 M279 236 L274 290",2)
    s+=p("M180 30 C190 26 210 26 220 30 L222 44 C210 50 190 50 178 44 Z",F2)
    s+=p("M192 46 L208 46 L208 140 L192 140 Z",F)
    for y in (66,92,118): s+=btn(200,y)
    if badges: s+=badge(240,26,1)+badge(230,100,2)+badge(96,250,3)
    return s
def kurta(sc=1,tx=0,ty=0,badges=True): return g(kurta_body(badges),tx,ty,sc)
L='mens-kurta-shalwar'
write(f'lesson-{L}.svg',kurta())
cap(L,0,"Men's kurta with shalwar: 1 ban collar · 2 front placket · 3 side slit (chaak).","مردانہ کرتا شلوار: 1 بین کالر · 2 آگے کی پٹی · 3 سائیڈ چاک۔")
def piece(d,fill=F,tx=0,ty=0): return g(p(d,fill),tx,ty)
s=""
s+=p("M20 20 L110 20 L116 280 L20 280 Z",F)+fold("M20 20 L20 280")+badge(66,150,1)
s+=p("M130 20 L220 20 L226 280 L130 280 Z",F)+fold("M130 20 L130 280")+badge(176,150,2)
s+=p("M240 20 L300 20 L322 140 L240 140 Z",F)+p("M240 160 L300 160 L322 280 L240 280 Z",F)+badge(280,80,3)+badge(280,220,3)
s+=p("M336 30 L386 30 L386 50 L336 50 Z",F2)+p("M336 60 L386 60 L386 80 L336 80 Z",F2)+badge(361,100,4)
s+=p("M346 130 L358 130 L358 230 L346 230 Z",F)+p("M366 130 L378 130 L378 230 L366 230 Z",F)+badge(362,252,5)
write(f'step-{L}-1.svg',s)
cap(L,1,"Pieces: 1 front on the fold · 2 back on the fold · 3 two sleeves · 4 two collar pieces · 5 two placket strips.","پیس: 1 آگا تہہ پر · 2 پیچھا تہہ پر · 3 دو آستینیں · 4 کالر کے دو پیس · 5 پٹی کی دو پٹیاں۔")
TOPEN="M140 40 L260 40 L360 70 L370 140 L272 128 L276 290 L124 290 L128 128 L30 140 L40 70 Z"
s=p(TOPEN,F)+ln("M140 40 L128 128 M260 40 L272 128",1.6,ST)+p("M176 40 C186 56 214 56 224 40",'none')
s+=stitch("M142 44 L132 126")+stitch("M258 44 L268 126")+badge(100,90,1)+badge(300,90,1)
write(f'step-{L}-5.svg',s)
cap(L,5,"1 Set the sleeves flat: sew each sleeve cap into the open armhole before closing the sides, easing the cap to fit.","1 آستینیں سیدھی لگائیں: سائیڈ بند کرنے سے پہلے کھلے موڈھے میں کیپ سلیں، کیپ کو ہلکا سمیٹ کر۔")
s=p(TOPEN,F)+ln("M140 40 L128 128 M260 40 L272 128",1.6,ST)+p("M176 40 C186 56 214 56 224 40",'none')
s+=stitch("M366 134 L276 124 L278 220")+stitch("M34 134 L124 124 L122 220")+ln("M276 160 L286 160 M276 196 L286 196",2.5,B)+badge(340,180,1)+badge(300,200,2)
write(f'step-{L}-6.svg',s)
cap(L,6,"1 In one line, sew from the cuff along the underarm and down the side to the slit mark. 2 Leave the pocket opening if you add a side pocket.",
      "1 ایک ہی لائن میں کف سے بغل کے نیچے اور سائیڈ پر چاک کے نشان تک سلیں۔ 2 سائیڈ جیب ہو تو اس کا منہ کھلا چھوڑیں۔")

# ---------- dress shirt ----------
SH_HALF="M200 42 L176 44 L128 60 L86 84 L56 214 L84 222 L122 120 L124 236 C150 262 180 268 200 262 Z"
def shirt(camp=False,pocket=True):
    s=sym(SH_HALF)
    if camp:
        s+=p("M176 44 L200 104 L224 44 L214 40 L200 76 L186 40 Z",F2)+p("M176 44 L150 66 L190 92 Z",F)+p(mir("M176 44 L150 66 L190 92 Z"),F)
        s+=ln("M200 104 L200 262",2)
        for y in (130,170,210,245): s+=btn(204,y)
        s=s.replace("L56 214 L84 222 L122 120","L70 140 L104 150 L122 120").replace(mir("L56 214 L84 222 L122 120"),mir("L70 140 L104 150 L122 120")) if False else s
    else:
        s+=p("M180 34 C190 30 210 30 220 34 L224 46 C210 52 190 52 176 46 Z",F2)
        s+=p("M176 46 L158 70 L196 66 L200 52 Z",F)+p(mir("M176 46 L158 70 L196 66 L200 52 Z"),F)
        s+=p("M192 52 L208 52 L208 262 L192 262 Z",F)
        for y in (80,120,160,200,240): s+=btn(200,y)
        s+=p("M56 214 L84 222 L80 240 L52 232 Z",F2)+p(mir("M56 214 L84 222 L80 240 L52 232 Z"),F2)
    if pocket: s+=p("M226 100 L256 100 L256 136 L241 142 L226 136 Z",F)
    return s
L='office-dress-shirt'
write(f'lesson-{L}.svg',shirt()+badge(240,30,1)+badge(160,170,2)+badge(272,120,3)+badge(42,246,4))
cap(L,0,"Dress shirt: 1 collar on a stand · 2 front placket · 3 chest pocket · 4 buttoned cuff.","ڈریس شرٹ: 1 اسٹینڈ والا کالر · 2 آگے کی پٹی · 3 سینے کی جیب · 4 بٹن والا کف۔")
s=""
s+=p("M20 20 L90 20 L96 150 L20 150 Z",F)+badge(56,86,1)
s+=p("M106 20 L190 20 L196 150 L106 150 Z",F)+fold("M106 20 L106 150")+badge(148,86,2)
s+=p("M206 20 L300 20 L300 54 L206 54 Z",F2)+badge(253,37,3)
s+=p("M20 170 L90 170 L110 280 L20 280 Z",F)+badge(56,226,4)
s+=p("M126 180 L230 180 L244 206 C200 200 150 200 112 206 Z",F)+badge(178,222,5)
s+=p("M126 250 C170 258 210 258 246 250 L246 266 C210 274 170 274 126 266 Z",F2)+badge(270,258,6)
s+=p("M310 70 L384 70 L384 100 L310 100 Z",F2)+badge(347,120,7)
s+=p("M320 150 L336 150 L336 230 L328 238 L320 230 Z",F)+p("M352 150 L364 150 L364 210 L352 210 Z",F)+badge(342,260,8)
write(f'step-{L}-1.svg',s)
cap(L,1,"Pieces: 1 two fronts · 2 back on the fold · 3 two yokes · 4 two sleeves · 5 collar ×2 · 6 stand ×2 · 7 cuffs ×4 · 8 sleeve plackets.",
      "پیس: 1 دو آگے · 2 پیچھا تہہ پر · 3 دو یوک · 4 دو آستینیں · 5 کالر ×2 · 6 اسٹینڈ ×2 · 7 کف ×4 · 8 آستین کی پٹیاں۔")
s=p("M60 40 L340 40 L340 90 L60 90 Z",F2)+badge(30,64,1)
s+=p("M80 90 L320 90 L330 280 L70 280 Z",F)+badge(200,190,2)
s+=p("M60 40 L340 40 L340 90 L60 90 Z",F2,2.5,O,' opacity="0.85"')
s+=ln("M30 120 C40 100 50 96 60 96",2.4,O)+carrow("M90 230 C40 220 20 160 50 110",48,118,52,104,O)+badge(30,240,3)
write(f'step-{L}-3.svg',s)
cap(L,3,"Burrito yoke: 1 back sewn between the two yokes · 2 back · 3 roll the fronts inside, sew the yoke shoulders over them, then pull everything out through the neck for clean seams.",
      "بُریٹو یوک: 1 پیچھا دونوں یوک کے بیچ سلا ہوا · 2 پیچھا · 3 آگے والے پیس اندر لپیٹ کر یوک کے کندھے ان پر سلیں، پھر سب گلے سے باہر کھینچیں، اندر صاف۔")
s=p("M80 40 L320 40 L300 280 L100 280 Z",F)+ln("M240 200 L240 280",2,O)
s+=p("M232 140 L248 128 L262 140 L262 280 L232 280 Z",F2)+stitch("M236 150 L258 150 L258 276")+ln("M236 150 L258 170 M258 150 L236 170",1.4)
s+=badge(290,170,1)+p("M150 260 L170 280 M180 260 L200 280",'none',2)+badge(176,240,2)
write(f'step-{L}-5.svg',s)
cap(L,5,"1 Tower placket: cut the slit, bind the back edge, then sew the pointed placket over the front edge with a box. 2 Two small pleats at the cuff edge.",
      "1 ٹاور پٹی: سلٹ کاٹیں، پیچھے والا کنارا باندھیں، پھر نوکیلی پٹی آگے والے کنارے پر ڈبے کی سلائی سے لگائیں۔ 2 کف کے کنارے پر دو چھوٹی پلیٹیں۔")
s=p("M40 100 L360 100 C370 100 376 108 376 118 L376 170 C376 180 370 186 360 186 L40 186 C30 186 24 180 24 170 L24 118 C24 108 30 100 40 100 Z",F)
s+=stitch("M34 110 L366 110 L366 176 L34 176 Z")+f'<rect x="44" y="138" width="34" height="10" rx="5" fill="#FFFFFF" stroke="{O}" stroke-width="1.6"/>'+btn(340,143,8)+fold("M24 143 L376 143")
s+=badge(60,214,1)+badge(340,214,2)+badge(200,80,3)
write(f'step-{L}-8.svg',s)
cap(L,8,"Cuff: 1 buttonhole · 2 button · 3 fused outer cuff; stitch the ends and bottom, turn, then sandwich the sleeve edge and edge-stitch.",
      "کف: 1 کاج · 2 بٹن · 3 فیوز والا باہر کا کف؛ سرے اور نیچے سلیں، پلٹیں، پھر آستین کا کنارا بیچ میں رکھ کر کنارے کی سلائی۔")

L='casual-shirt'
write(f'lesson-{L}.svg',shirt(camp=True)+badge(250,40,1)+badge(230,190,2))
cap(L,0,"Casual shirt: 1 camp collar lying open, no stand · 2 straight hem worn outside.","کیژول شرٹ: 1 کیمپ کالر کھلا، اسٹینڈ کے بغیر · 2 سیدھا دامن، باہر پہننے کے لیے۔")
s=p("M40 60 L360 60 L340 140 C250 128 150 128 60 140 Z",F)+badge(200,96,1)
s+=p("M60 180 L170 180 L170 280 L60 280 Z",F2)+p("M230 180 L340 180 L340 280 L230 280 Z",F2)+badge(115,230,2)+badge(285,230,2)
s+=stitch("M48 66 L352 66 L334 134")
write(f'step-{L}-4.svg',s)
cap(L,4,"1 One-piece camp collar, stitched and turned. 2 Front facings fold back over the collar ends so the collar lies open neatly.","1 ایک پیس کیمپ کالر، سل کر پلٹا ہوا۔ 2 آگے کی فیسنگ کالر کے سروں پر واپس موڑیں تاکہ کالر صاف کھلا رہے۔")

# ---------- trousers ----------
TR_HALF="M200 30 L120 30 L112 110 L118 290 L178 290 L196 130 L200 130 Z"
def pant(slim=False, flatfront=False):
    d=TR_HALF if not slim else "M200 30 L124 30 L116 110 L138 290 L184 290 L196 130 L200 130 Z"
    s=sym(d)+p("M120 30 L280 30 L280 50 L120 50 Z",F2)
    if not flatfront:
        for x in (140,170,230,260): s+=p(f"M{x} 30 L{x+6} 30 L{x+6} 52 L{x} 52 Z",F2,1.6)
        s+=stitch("M200 50 L216 50 L216 110 C216 122 206 128 200 130")+p("M128 50 L156 50",'none',2)+ln("M126 54 C134 70 148 80 160 82",2)+ln(mir("M126 54 C134 70 148 80 160 82"),2)
        s+=fold("M150 90 L150 290")+fold("M250 90 L250 290")
    else:
        s+=stitch("M122 44 L278 44")
    return s
L='dress-pant-fly-zip'
write(f'lesson-{L}.svg',pant()+badge(296,30,1)+badge(232,92,2)+badge(110,70,3)+badge(150,272,4))
cap(L,0,"Dress pant: 1 waistband with belt loops · 2 fly front · 3 slant front pocket · 4 pressed crease.","ڈریس پینٹ: 1 بیلٹ لوپ والی کمر بند · 2 فلائی زِپ · 3 ترچھی جیب · 4 استری کی کریز۔")
s=p("M80 30 L260 30 L268 110 L246 290 L120 290 L96 110 Z",F)+ln("M140 30 L144 80",2)+ln("M180 30 L186 30 L184 74 L178 30",2)+fold("M184 74 L184 290")
s+=badge(140,98,1)+badge(212,60,2)+badge(200,200,3)
write(f'step-{L}-2.svg',s)
cap(L,2,"Front: 1 dart or 2 pleat folded towards the side seam; 3 the crease line runs from the pleat straight to the hem, on the grain.","آگا: 1 ڈارٹ یا 2 پلیٹ سائیڈ کی طرف موڑی ہوئی؛ 3 کریز لائن پلیٹ سے سیدھی موری تک، دھاگے کے رخ۔")
s=p("M80 30 L300 30 L310 140 L80 140 Z",F)+p("M230 30 L300 30 L306 110 L270 112 C250 100 236 60 230 30 Z",F2)
s+=stitch("M236 36 C242 64 254 96 272 104")+p("M226 30 C230 90 260 130 300 140 L300 180 L226 180 Z",ACC,1.6,O,' opacity="0.7"')+badge(260,70,1)+badge(270,160,2)
write(f'step-{L}-3.svg',s)
cap(L,3,"1 Slant pocket opening faced and top-stitched · 2 pocket bag hanging inside, caught into the waistband and side seam.","1 ترچھی جیب کا منہ فیسنگ اور اوپر کی سلائی کے ساتھ · 2 اندر لٹکی تھیلی، کمر بند اور سائیڈ کی سلائی میں پکڑی ہوئی۔")
s=p("M60 40 L340 40 L340 260 L60 260 Z",F)+p("M140 130 L260 130 L260 150 L140 150 Z",F2)+ln("M140 140 L260 140",1.6)
s+=ln("M140 130 L140 150 M260 130 L260 150",2)+ln("M150 132 L140 140 L150 148 M250 132 L260 140 L250 148",1.6,B)+badge(200,110,1)+badge(290,140,2)+btn(200,170)
write(f'step-{L}-4.svg',s)
cap(L,4,"1 Double-welt (jetted) back pocket: two lips sewn on a chalked box, centre cut with small triangles at the ends (2), folded through and stitched.",
      "1 پیچھے کی دوہری ویلٹ جیب: چاک کیے ڈبے پر دو لبیں، بیچ سے کاٹ کر سروں پر چھوٹی تکونیں (2)، اندر موڑ کر سلائی۔")
s=p("M100 30 L300 30 L300 280 L100 280 Z",F)+ln("M200 30 L200 200",2)
s+=p("M206 40 L226 40 L226 190 L206 190 Z",F2,1.6)+stitch("M200 34 L232 34 L232 186 C232 200 214 204 200 200")+badge(260,110,1)+badge(170,110,2)
for yy in range(48,186,8): s+=ln(f"M212 {yy} L220 {yy}",1.6)
write(f'step-{L}-5.svg',s)
cap(L,5,"1 Zip sewn to the fly facing; the J-shaped top-stitching shows on the left front. 2 The fly shield sits behind on the right side.","1 زِپ فلائی فیسنگ پر سلی؛ J شکل کی اوپر سلائی بائیں آگے نظر آتی ہے۔ 2 دائیں طرف پیچھے فلائی شیلڈ۔")
s=p("M40 80 L360 80 L360 200 L40 200 Z",F2)+fold("M40 140 L360 140")+f'<path d="M46 86 L354 86 L354 136 L46 136 Z" fill="{ACC}" opacity="0.6"/>'
s+=f'<rect x="320" y="104" width="30" height="8" rx="4" fill="#FFFFFF" stroke="{O}" stroke-width="1.6"/>'+badge(200,60,1)+badge(200,224,2)+badge(336,60,3)
write(f'step-{L}-7.svg',s)
cap(L,7,"Waistband: 1 fused outer half · 2 inner half folded down along the line · 3 extension for the hook or button.","کمر بند: 1 فیوز والا باہر کا آدھا · 2 اندر کا آدھا لائن پر نیچے موڑا · 3 ہُک یا بٹن کے لیے اضافی حصہ۔")

L='ladies-cigarette-pant'
s=sym("M200 30 L124 30 L116 110 L138 290 L184 290 L196 130 L200 130 Z")+p("M120 30 L280 30 L280 50 L120 50 Z",F2)
for x in range(232,280,6): s+=ln(f"M{x} 32 L{x} 48",1.2,ST)
s+=badge(160,40,1)+badge(296,22,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"Cigarette pant: 1 flat front waistband · 2 elastic at the back half only (gathers). Slim, straight legs to the ankle.","سگریٹ پینٹ: 1 آگے سیدھی کمر بند · 2 صرف پیچھے آدھے حصے میں الاسٹک (چُنٹ)۔ پتلی سیدھی ٹانگیں ٹخنے تک۔")
s=p("M40 90 L200 90 L200 150 L40 150 Z",F2)+f'<path d="M46 96 L194 96 L194 144 L46 144 Z" fill="{ACC}" opacity="0.6"/>'+badge(120,70,1)
s+=p("M200 90 L360 90 L360 150 L200 150 Z",F2)
for x in range(206,360,8): s+=ln(f"M{x} 94 L{x} 146",1.2,ST)
s+=ln("M210 120 L350 120",3,B)+badge(280,70,2)
s3=p("M100 110 L300 110 L300 170 L100 170 Z",F2)+f'<path d="M106 116 L294 116 L294 140 L106 140 Z" fill="{ACC}" opacity="0.6"/>'+fold("M100 140 L300 140")+dim(100,200,300,200)+badge(200,90,1)+badge(200,222,2)
write(f'step-{L}-3.svg',s3)
cap(L,3,"Front flat belt: 1 fused, 1 1/2 inches finished width · 2 length = half the front waist plus seams.","آگے کی سیدھی پٹی: 1 فیوز والی، تیار چوڑائی 1.5 انچ · 2 لمبائی = آگے کی آدھی کمر جمع سلائی۔")
write(f'step-{L}-4.svg',s)
cap(L,4,"Back elastic: 1 front stays flat · 2 the elastic runs only between the side seams at the back, so the front looks tailored.","پیچھے الاسٹک: 1 آگا سیدھا رہتا ہے · 2 الاسٹک صرف پیچھے دونوں سائیڈوں کے بیچ، تاکہ آگا ٹیلرڈ لگے۔")

# ---------- waistcoat ----------
WC="M200 120 L168 40 L140 40 L132 60 C150 80 150 110 140 130 L128 250 L196 270 L200 262 Z"
def waistcoat():
    s=sym(WC)+ln("M200 120 L200 262",2)
    for y in (140,170,200,230): s+=btn(206,y)
    s+=p("M146 160 L176 156 L176 164 L146 168 Z",F2,1.6)+p(mir("M146 160 L176 156 L176 164 L146 168 Z"),F2,1.6)
    s+=stitch("M160 70 C170 120 170 180 164 258")+stitch(mir("M160 70 C170 120 170 180 164 258"))
    return s
L='mens-waistcoat'
write(f'lesson-{L}.svg',waistcoat()+badge(200,96,1)+badge(120,164,2)+badge(186,286,3))
cap(L,0,"Waistcoat (sadri): 1 V neck with button stand · 2 welt pockets · 3 pointed front hem. Dotted = darts for shape.","واسکٹ (صدری): 1 بٹن پٹی کے ساتھ V گلا · 2 ویلٹ جیبیں · 3 آگے نوکیلا دامن۔ نقطے = شکل کے ڈارٹ۔")
s=p("M20 30 L100 30 L104 260 L30 280 Z",F)+badge(62,150,1)+p("M120 30 L200 30 L204 260 L130 280 Z",F)+badge(162,150,1)
s+=p("M220 30 L370 30 L364 270 L226 270 Z",F)+fold("M295 30 L295 270")+badge(295,150,2)
s+=f'<rect x="220" y="282" width="150" height="10" rx="3" fill="{ACC}"/>'
write(f'step-{L}-2.svg',s)
cap(L,2,"1 Two fronts in the main cloth (fused) · 2 back, often in lining cloth. Cut the same shapes again in lining.","1 اصل کپڑے میں دو آگے (فیوز کے ساتھ) · 2 پیچھا، اکثر استر کا۔ یہی شکلیں استر میں بھی کاٹیں۔")
write(f'step-{L}-3.svg',g(waistcoat(),0,0)+badge(120,164,1)+badge(150,70,2))
cap(L,3,"1 Welt pockets, set before lining. 2 Sew the darts first and press them toward the centre.","1 ویلٹ جیبیں استر سے پہلے۔ 2 پہلے ڈارٹ سلیں اور بیچ کی طرف پریس کریں۔")
s=g(p(WC,F),-40,0)+g(p(WC,F2),40,0)+arrow(200,160,230,160,O,2.5)
s+=stitch("M144 44 L128 64")+badge(120,284,1)+badge(260,284,2)
write(f'step-{L}-5.svg',s)
cap(L,5,"Bag method: 1 outer and 2 lining sewn right sides together round the neck, fronts, hem and armholes; turn out through the shoulders or the side.",
      "بیگ طریقہ: 1 باہر کا اور 2 استر سیدھی طرف اندر رکھ کر گلا، آگے، دامن اور موڈھے سلیں؛ کندھوں یا سائیڈ سے پلٹیں۔")

# ---------- frocks ----------
AL="M200 40 L176 40 L150 50 L120 70 L104 140 L126 146 L136 104 L104 270 C150 284 180 286 200 286 Z"
L='a-line-frock'
s=sym(AL)+p("M176 40 C186 60 214 60 224 40",'none')+badge(200,20,1)+badge(110,240,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"A-line frock / long kurti: 1 fitted at the chest · 2 flares out evenly from under the arm to the hem.","اے لائن فراک / لمبی کرتی: 1 چھاتی پر فٹ · 2 بغل کے نیچے سے دامن تک برابر کھلتی۔")
s=fold("M80 20 L80 290")+p("M80 30 L130 30 L170 46 L176 100 L184 280 L80 280 Z",F)
s+=p("M176 100 L240 284 L184 280 Z",ACC,1.6)+ln("M176 100 L240 284",2.5,B)+badge(220,200,1)
for x in (120,150): s+=guide(f"M{x} 100 L{x} 280")
s+=badge(136,250,2)
write(f'step-{L}-2.svg',s)
cap(L,2,"1 From the underarm, swing the side seam out to add flare at the hem (shaded). 2 For more flare, slash these lines from the hem and spread.",
      "1 بغل سے سائیڈ کی لائن باہر لے جا کر دامن پر گھیر بڑھائیں (رنگین)۔ 2 زیادہ گھیر کے لیے دامن سے ان لائنوں پر کاٹ کر پھیلائیں۔")
s=sym(AL)+ln("M120 110 L280 110",2.5)
for x in range(130,272,10): s+=ln(f"M{x} 114 L{x+2} 124",1.2,ST)
s+=badge(300,100,1)
write(f'step-{L}-3.svg',s)
cap(L,3,"1 Yoke option: cut across above the bust; gather or pleat the lower part into the yoke.","1 یوک کا انداز: سینے سے اوپر آڑا کاٹیں؛ نیچے کا حصہ چُنٹ یا پلیٹ ڈال کر یوک سے جوڑیں۔")
L='kids-frock'
KF="M200 40 L180 40 L150 52 L140 72 L150 80 L152 130 L100 200 L80 270 L200 276 Z"
s=sym(KF)+ln("M150 130 L250 130",2.5)+ln("M96 210 L304 210",2)+stitch("M90 236 L310 236")
for x in range(160,242,9): s+=ln(f"M{x} 134 L{x-3} 146",1.2,ST)
s+=badge(200,96,1)+badge(320,130,2)+badge(320,210,3)
write(f'lesson-{L}.svg',s)
cap(L,0,"Kids frock: 1 lined bodice · 2 gathered skirt · 3 optional tier.","بچوں کی فراک: 1 استر والا اوپری حصہ · 2 چُنٹ والا گھیرا · 3 اضافی تہہ (ٹائر)۔")
s=fold("M120 40 L120 220")+p("M120 50 L170 50 L200 62 L206 120 L206 200 L120 200 Z",F)+p("M170 50 C160 70 140 78 120 80",'none',2)+badge(250,120,1)
write(f'step-{L}-2.svg',s)
cap(L,2,"1 Bodice: a short kameez block ending at the waist, with chest + 3 inches ease.","1 اوپری حصہ: کمر تک چھوٹا قمیض بلاک، چھاتی + 3 انچ گنجائش۔")
s=p("M40 80 L360 80 L360 240 L40 240 Z",F)+dim(40,60,360,60)+badge(200,40,1)+dim(376,80,376,240,True,B,1.6)+badge(390,160,2) if False else p("M40 80 L350 80 L350 240 L40 240 Z",F)
s+=dim(40,60,350,60)+badge(200,40,1)+dim(366,80,366,240,True,B,1.6)+badge(384,160,2)
write(f'step-{L}-3.svg',s)
cap(L,3,"Skirt: a rectangle. 1 width 2 to 2 1/2 times the waist · 2 length from waist to hem plus allowances.","گھیرا: ایک چوکور۔ 1 چوڑائی کمر سے 2 سے 2.5 گنا · 2 لمبائی کمر سے دامن تک جمع گنجائش۔")
s=p("M40 90 L360 90 L360 240 L40 240 Z",F)+stitch("M40 100 L360 100")+stitch("M40 110 L360 110")
for x in range(50,360,12): s+=ln(f"M{x} 90 L{x+4} 120",1.1,ST)
s+=ln("M30 100 L14 92 M30 110 L14 118",1.6,B)+ln("M370 100 L386 92 M370 110 L386 118",1.6,B)+badge(200,70,1)+badge(24,140,2)
write(f'step-{L}-4.svg',s)
cap(L,4,"1 Two rows of long stitches inside the seam allowance. 2 Pull the bobbin threads from both ends to gather evenly to the bodice width.","1 سلائی کی گنجائش میں لمبے ٹانکوں کی دو قطاریں۔ 2 دونوں سروں سے نیچے والے دھاگے کھینچ کر اوپری حصے کی چوڑائی تک برابر چُنٹ ڈالیں۔")
L='kids-shalwar-kameez'
s=kurta(0.8,40,30,False)
write(f'lesson-{L}.svg',s)
cap(L,0,"Kids shalwar kameez: the same cut as adults, sized from the child's measurements with room to grow.","بچوں کی شلوار قمیض: بڑوں والی کٹائی، بچے کے ناپ سے، بڑھنے کی گنجائش کے ساتھ۔")
s=p("M80 40 L240 40 L246 220 L80 220 Z",F)+p("M80 220 L246 220 L248 270 L80 270 Z",ACC,1.6)+fold("M80 220 L246 220")+badge(290,245,1)
s+=p("M262 60 L360 60 L360 110 L262 110 Z",F)+p("M330 60 L360 60 L360 110 L330 110 Z",ACC,1.6)+badge(345,134,2)
write(f'step-{L}-1.svg',s)
cap(L,1,"Room to grow: 1 keep 1 1/2 inches extra in the hem · 2 keep 1 inch extra at the sleeve end, both to let down later; add 2 inches chest ease.","بڑھنے کی گنجائش: 1 دامن میں 1.5 انچ اضافی · 2 آستین کے سرے پر 1 انچ اضافی، دونوں بعد میں کھولنے کے لیے؛ چھاتی میں 2 انچ گنجائش۔")
