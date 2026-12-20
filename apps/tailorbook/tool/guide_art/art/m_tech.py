from lib import *
LA=F2; LB=ACC
def lay(d,c=LA): return (f'<path d="{d}" fill="none" stroke="{O}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>'
                         f'<path d="{d}" fill="none" stroke="{c}" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>')
def zig(x1,x2,y1,y2,n=6):
    pts=[];h=(y2-y1)/n
    for i in range(n+1): pts.append(f"{x1 if i%2==0 else x2} {y1+i*h:.1f}")
    return f'<path d="M{" L".join(pts)}" fill="none" stroke="{B}" stroke-width="1.8"/>'
def sdot(x,y): return f'<circle cx="{x}" cy="{y}" r="3.2" fill="#FFFFFF" stroke="{O}" stroke-width="1.6"/>'
def panel_overlock():
    return lay("M10 40 L86 40 L86 98")+lay("M170 40 L94 40 L94 98",LB)+zig(80,100,58,100)+sdot(90,46)
def panel_french(stage=2):
    if stage==1:
        return lay("M10 40 L86 40 L86 70")+lay("M170 40 L94 40 L94 70",LB)+sdot(90,50)+ln("M78 64 L102 64",1.5,B)+cross(108,64,4,B)
    return lay("M10 40 L84 40 L84 88 Q90 102 98 88 L98 58")+lay("M170 40 L91 40 L91 84 Q90 88 89 84 L89 60",LB)+sdot(90,48)+sdot(76,72)
def panel_felled():
    return lay("M10 46 L104 46")+lay("M170 38 L64 38 Q52 46 64 54 L112 54",LB)+sdot(72,46)+sdot(104,46)
def panel_bound():
    return lay("M10 40 L86 40 L86 94")+lay("M170 40 L94 40 L94 94",LB)+f'<path d="M78 66 L78 98 Q90 110 102 98 L102 66" fill="none" stroke="{ACC}" stroke-width="6"/>'+ln("M75 66 L75 99 Q90 114 105 99 L105 66",1.4)+sdot(90,46)
# ---------- seams ----------
L='seams-and-finishes'
s=""
for (fx,fy),fn,n in [((10,20),panel_overlock,1),((210,20),panel_french,2),((10,160),panel_felled,3),((210,160),panel_bound,4)]:
    s+=f'<rect x="{fx}" y="{fy}" width="180" height="125" rx="14" fill="{F}" stroke="{F2}" stroke-width="1.5"/>'+g(fn(),fx,fy)+badge(fx+20,fy+20,n)
write(f'lesson-{L}.svg',s)
cap(L,0,"Seams seen from the side (two cloth colours): 1 overlocked · 2 French · 3 flat-felled · 4 bound. Circles = stitching, zig-zag = overlock thread.",
      "سلائیاں سائیڈ سے (دو رنگ = دو کپڑے): 1 اوورلاک · 2 فرنچ · 3 فلیٹ فیلڈ · 4 بائنڈنگ۔ گول نشان = سلائی، زِگ زیگ = اوورلاک دھاگا۔")
write(f'step-{L}-1.svg',g(panel_overlock(),20,20,2.0)+badge(250,180,1))
cap(L,1,"Stitch the seam, then overlock both allowances together (1) and press them to one side.","سلائی کر کے دونوں گنجائشیں اکٹھی اوورلاک کریں (1) اور ایک طرف پریس کریں۔")
write(f'step-{L}-2.svg',g(panel_french(1),6,60,1.05)+arrow(192,120,208,120,O,2.5)+g(panel_french(2),212,60,1.05)+badge(100,40,1)+badge(306,40,2))
cap(L,2,"1 Wrong sides together, stitch 1/4 inch. 2 Trim to 1/8 inch, turn, press and stitch again at 1/4 inch: the raw edges are locked inside.",
      "1 الٹی طرف اندر رکھ کر 1/4 انچ پر سلائی۔ 2 1/8 انچ تک کاٹیں، پلٹ کر پریس کریں اور پھر 1/4 انچ پر سلائی: کچے کنارے اندر بند۔")
write(f'step-{L}-3.svg',g(panel_felled(),20,30,2.0)+badge(164,76,1)+badge(228,76,2))
cap(L,3,"One allowance wraps the other and both are stitched flat: 1 and 2 are the two rows of stitching seen on the right side.",
      "ایک گنجائش دوسری کو لپیٹ لیتی ہے اور دونوں سیدھی سلی جاتی ہیں: 1 اور 2 سیدھی طرف نظر آنے والی دو سلائیاں۔")
write(f'step-{L}-4.svg',g(panel_bound(),20,20,2.0)+badge(260,250,1))
cap(L,4,"1 A bias strip wraps the raw edges for a clean inside in unlined coats and silk.","1 ترچھی پٹی کچے کناروں کو لپیٹ لیتی ہے؛ بغیر استر کوٹ اور سلک میں اندر صاف رہتا ہے۔")

# ---------- band collar ----------
L='band-mandarin-collar'
def bodice_top(tx=0,ty=0):
    s=p("M60 60 L150 40 C164 72 236 72 250 40 L340 60 L350 200 L50 200 Z",F)
    s+=stitch("M150 40 C170 50 230 50 250 40")
    return g(s,tx,ty) if (tx or ty) else s
BAND="M60 150 C140 162 260 162 340 150 L336 110 C260 120 140 120 64 110 Z"
s=bodice_top(0,90)+p("M150 130 C150 100 250 100 250 130 C250 116 150 116 150 130 Z",F2)
s=p("M60 150 L150 130 C164 162 236 162 250 130 L340 150 L350 290 L50 290 Z",F)
s+=p("M150 104 C170 90 230 90 250 104 C230 114 170 114 150 104 Z",F2)+p("M146 132 L150 104 C170 114 230 114 250 104 L254 132 C232 148 168 148 146 132 Z",F)+stitch("M152 110 C170 120 230 120 248 110")+ln("M200 116 L200 146",1.6)
s+=p("M196 146 L204 146 L204 230 L196 230 Z",F)+btn(200,166)+btn(200,196)
s+=badge(280,108,1)+badge(226,200,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"1 Band (ban) collar standing up from the neckline · 2 front placket. A mandarin collar is the same band with rounded front ends.",
      "1 گلے سے کھڑا بین کالر · 2 آگے کی پٹی۔ منڈارن کالر یہی بین ہے، آگے کے سرے گول۔")
s=p("M60 40 L150 20 C164 52 236 52 250 20 L340 40 L350 200 L50 200 Z",F)+tape("M150 20 C164 52 236 52 250 20")+tapeback("M150 20 C170 32 230 32 250 20")+badge(200,66,1)
s+=p("M60 240 L340 240",'none')+dim(60,250,340,250)+badge(200,270,2)
write(f'step-{L}-1.svg',s)
cap(L,1,"1 Measure the neckline on the cut pieces, front and back, along the stitching line. 2 That total is the collar length.",
      "1 کٹے ہوئے پیس پر آگے اور پیچھے کا گلا سلائی کی لائن پر ناپیں۔ 2 یہی کل کالر کی لمبائی ہے۔")
s=fold("M40 100 L40 210")+p("M40 200 L300 200 C330 200 344 190 350 172 L346 150 L40 150 Z",F)
s+=dim(40,222,320,222)+badge(180,240,1)+dim(366,150,366,200,True,B,1.6)+badge(384,175,2)+dim(300,136,346,136,True,B,1.6)+badge(324,118,3)
write(f'step-{L}-2.svg',s)
cap(L,2,"Half collar on the fold: 1 half neckline · 2 height 1 1/4 inches (mandarin) or 1 1/2 to 2 (ban) · 3 front: raise the end 1/4 to 1/2 inch and round the corner (mandarin).",
      "تہہ پر آدھا کالر: 1 آدھا گلا · 2 اونچائی 1.25 انچ (منڈارن) یا 1.5 سے 2 انچ (بین) · 3 آگے: سرا 1/4 سے 1/2 انچ اوپر اور کونا گول (منڈارن)۔")
s=p(BAND,F)+p("M60 150 C140 162 260 162 340 150 L336 110 C260 120 140 120 64 110 Z",ACC,1.4)
s=p("M60 120 C140 132 260 132 340 120 L336 80 C260 90 140 90 64 80 Z",ACC)+badge(30,100,1)
s+=p("M60 230 C140 242 260 242 340 230 L336 190 C260 200 140 200 64 190 Z",F)+badge(30,210,2)
write(f'step-{L}-3.svg',s)
cap(L,3,"Cut two pieces: 1 outer collar with fusing (interfacing) · 2 inner collar without fusing.","دو پیس کاٹیں: 1 باہر والا کالر فیوزنگ کے ساتھ · 2 اندر والا بغیر فیوزنگ۔")
s=p(BAND,F)+stitch("M66 146 L68 116 C140 126 260 126 330 116 L334 146")+badge(200,96,1)+ln("M60 150 C140 162 260 162 340 150",2.5)+badge(200,178,2)
write(f'step-{L}-4.svg',s)
cap(L,4,"Right sides together: 1 stitch the ends and top edge. 2 Leave the neck edge open; trim, turn and press.","سیدھی طرف اندر: 1 دونوں سرے اور اوپر کا کنارا سلیں۔ 2 نیچے کا کنارا کھلا چھوڑیں؛ کاٹ کر پلٹیں اور پریس کریں۔")
s=p("M60 200 L150 180 C164 212 236 212 250 180 L340 200 L350 290 L50 290 Z",F)
s+=g(p("M150 104 C170 90 230 90 250 104 C230 114 170 114 150 104 Z",F2)+p("M146 132 L150 104 C170 114 230 114 250 104 L254 132 C232 148 168 148 146 132 Z",F),0,-30)+arrow(200,124,200,170,O,2.5)
s+=stitch("M150 180 C164 212 236 212 250 180")+badge(290,110,1)+badge(290,190,2)
write(f'step-{L}-5.svg',s)
cap(L,5,"1 Sew the outer collar to the neckline matching centre back and fronts. 2 Fold the inner collar over the seam and top-stitch or hand-finish.",
      "1 باہر کا کالر گلے پر سلیں، پیچھے کا بیچ اور آگے کے سرے ملا کر۔ 2 اندر کا کالر سلائی پر موڑ کر اوپر سے سلائی یا ہاتھ سے پکا کریں۔")

# ---------- shirt collar with stand ----------
L='shirt-collar-with-stand'
FALL="M60 60 L340 60 L370 132 C280 120 120 120 30 132 Z"
STAND="M50 170 C140 182 260 182 350 170 L352 150 C300 158 100 158 48 150 Z"
STAND2="M40 190 C140 206 260 206 360 190 C374 188 382 178 378 164 C300 176 100 176 26 164 C22 178 28 188 40 190 Z"
s=p(FALL,F)+p(STAND2,F2)+stitch("M66 66 L334 66 L360 126")+stitch("M40 184 C140 198 260 198 360 184")+badge(200,94,1)+badge(200,214,2)+btn(36,178)
write(f'lesson-{L}.svg',s)
cap(L,0,"1 Collar (fall) with pointed ends · 2 collar stand that holds the button. The collar is sewn between the two stand pieces.",
      "1 کالر (پَتّی) نوکیلے سروں کے ساتھ · 2 کالر کا اسٹینڈ جس پر بٹن آتا ہے۔ کالر اسٹینڈ کے دو پیسوں کے بیچ سلا جاتا ہے۔")
s=p(FALL,F)+dim(60,46,340,46)+badge(200,30,1)+dim(386,60,386,132,True,B,1.6)+badge(386,150,2)
s+=p(STAND2,F2)+dim(26,240,378,240)+badge(200,258,3)+dim(392,166,392,190,True,B,1.6)
write(f'step-{L}-1.svg',s)
cap(L,1,"1 Collar length = neck size. 2 Collar point about 2 3/4 to 3 inches. 3 Stand = neck + 1/2 inch plus 1 1/4 inch button overlap; 1 1/4 to 1 1/2 inches high.",
      "1 کالر کی لمبائی = گلے کا سائز۔ 2 کالر کی نوک تقریباً 2.75 سے 3 انچ۔ 3 اسٹینڈ = گلا + 1/2 انچ، جمع 1.25 انچ بٹن کی جگہ؛ اونچائی 1.25 سے 1.5 انچ۔")
s=p(FALL,F)+stitch("M66 66 L334 66 L360 126")+stitch("M66 66 L40 126")+badge(200,40,1)+ln("M30 132 C120 120 280 120 370 132",2.5)+badge(200,150,2)
s+=p("M300 210 L370 210 L384 260 L290 260 Z",F)+stitch("M306 216 L364 216 L376 254")+cross(372,220,5,B)+badge(330,280,3)
write(f'step-{L}-3.svg',s)
cap(L,3,"1 Stitch the two collar layers around the ends and top. 2 Leave the bottom open. 3 Trim the corners close before turning.",
      "1 کالر کی دونوں تہیں سروں اور اوپر سے سلیں۔ 2 نیچے سے کھلا چھوڑیں۔ 3 پلٹنے سے پہلے کونے قریب سے کاٹ دیں۔")
s=p("M80 80 L320 80 L350 200 C260 186 140 186 50 200 Z",F)+stitch("M88 88 L312 88 L338 192")+carrow("M300 230 C340 240 360 220 350 204",352,214,350,204,O)+badge(370,240,1)
write(f'step-{L}-4.svg',s)
cap(L,4,"1 Push the points out gently and press from the under side so the seam rolls under; edge-stitch 1/8 inch.",
      "1 نوکیں آرام سے باہر نکالیں اور نیچے کی طرف سے پریس کریں تاکہ سلائی اندر رہے؛ 1/8 انچ پر کنارے کی سلائی۔")
s=p("M40 60 C140 72 260 72 360 60 C374 58 382 48 378 34 C300 46 100 46 26 34 C22 48 28 58 40 60 Z",F2)+badge(14,46,1)
s+=g(p(FALL,F),0,40,1)+badge(200,140,2)
s+=p("M40 260 C140 276 260 276 360 260 C374 258 382 248 378 234 C300 246 100 246 26 234 C22 248 28 258 40 260 Z",F2)+badge(14,250,3)
s+=arrow(200,94,200,112,O)+arrow(200,226,200,196,O)
write(f'step-{L}-5.svg',s)
cap(L,5,"Sandwich: 1 outer stand · 2 finished collar · 3 inner stand. Match centres and ends, stitch along the top of the stand.",
      "سینڈوچ: 1 باہر کا اسٹینڈ · 2 تیار کالر · 3 اندر کا اسٹینڈ۔ بیچ اور سرے ملا کر اسٹینڈ کے اوپر سلائی کریں۔")
s=p("M60 210 L150 190 C164 222 236 222 250 190 L340 210 L350 290 L50 290 Z",F)
s+=p(STAND2,F2,2.5)+p("M70 120 L330 120 L350 172 C260 162 140 162 50 172 Z",F)
s=p("M60 220 L150 200 C164 232 236 232 250 200 L340 220 L350 296 L50 296 Z",F)+g(p(FALL,F),0,72,1)+g(p(STAND2,F2),0,20,1)
s+=stitch("M150 200 C164 232 236 232 250 200")+badge(380,220,1)
write(f'step-{L}-6.svg',s)
cap(L,6,"1 Sew the outer stand to the shirt neckline, then fold the inner stand down and edge-stitch it, catching the seam.",
      "1 باہر کا اسٹینڈ قمیض کے گلے پر سلیں، پھر اندر کا اسٹینڈ نیچے موڑ کر کنارے کی سلائی کریں تاکہ سلائی پکڑی جائے۔")
s=g(p(STAND2,F2),0,40,1)+f'<rect x="44" y="210" width="34" height="8" rx="4" fill="#FFFFFF" stroke="{O}" stroke-width="1.6"/>'+btn(352,214,7)+badge(60,250,1)+badge(352,250,2)
write(f'step-{L}-7.svg',s)
cap(L,7,"1 Horizontal buttonhole on the stand. 2 Button on the other end, sewn with a short thread shank.","1 اسٹینڈ پر آڑا کاج۔ 2 دوسرے سرے پر بٹن، تھوڑی ڈنڈی چھوڑ کر سلا ہوا۔")
