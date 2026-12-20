from lib import *
# ---------- tools ----------
L='tools-starter-kit'
s=''
# tape coil
s+=f'<circle cx="80" cy="78" r="36" fill="{ACC}" stroke="{O}" stroke-width="2.5"/><circle cx="80" cy="78" r="12" fill="{W}" stroke="{O}" stroke-width="2"/>'
s+=p("M112 64 L196 64 L196 82 L112 82 Z",ACC)
s+="".join(ln(f"M{x} 64 L{x} {70 if i%2 else 74}",1.5) for i,x in enumerate(range(122,196,8)))
# chalk
s+=p("M226 54 L282 54 L254 100 Z",F2)
# scissors
s+=p("M310 40 L376 112",F,3)+p("M376 40 L310 112",F,3)
s+=f'<circle cx="320" cy="124" r="12" fill="{W}" stroke="{O}" stroke-width="2.5"/><circle cx="366" cy="124" r="12" fill="{W}" stroke="{O}" stroke-width="2.5"/>'
s+=dot(343,76,3)
# L-square
s+=p("M40 150 L58 150 L58 252 L170 252 L170 270 L40 270 Z",F)
s+="".join(ln(f"M58 {y} L{64 if i%2 else 68} {y}",1.3) for i,y in enumerate(range(160,250,10)))
s+="".join(ln(f"M{x} 252 L{x} {246 if i%2 else 242}",1.3) for i,x in enumerate(range(68,170,10)))
# hip curve ruler
s+=p("M196 150 C230 170 250 220 254 272 L238 274 C234 226 216 184 186 164 Z",F)
# iron
s+=p("M290 250 C292 214 318 198 360 198 L372 198 L372 250 Z",F2)+p("M320 198 C320 176 336 168 356 168 L372 168 L372 198",'none')
s+=badge(80,130,1)+badge(254,120,2)+badge(343,152,3)+badge(110,232,4)+badge(330,280,5)
write(f'lesson-{L}.svg',s)
cap(L,0,"1 measuring tape · 2 tailor's chalk · 3 shears · 4 L-square and hip-curve ruler · 5 steam iron.",
      "1 فیتہ · 2 درزی چاک · 3 قینچی · 4 ایل اسکیل اور گولائی والی اسکیل · 5 بھاپ والی استری۔")

# ---------- fabric prep ----------
L='fabric-prep-shrinkage'
s=p("M40 60 L180 60 L180 200 L40 200 Z",F)+dim(40,220,180,220)+dim(20,60,20,200)
s+=arrow(200,130,240,130,O,2.5)
s+=p("M260 70 L384 70 L384 194 L260 194 Z",F2)+guide("M260 60 L384 60 L384 194")+dim(260,214,384,214)+dim(400-8,70,400-8,194)
s+=badge(110,240,1)+badge(322,234,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"Shrink test: 1 mark a 10 × 10 inch square, wash and dry it. 2 Measure again; the loss in each direction is the shrinkage to allow for.",
      "سکڑن کا ٹیسٹ: 1 دس ضرب دس انچ کا چوکور نشان لگا کر دھو کر سکھائیں۔ 2 دوبارہ ناپیں؛ ہر طرف جو کمی آئی وہی سکڑن ہے۔")
write(f'step-{L}-1.svg',s)
cap(L,1,"1 Before washing: 10 × 10 inches. 2 After washing: measure both ways.","1 دھونے سے پہلے: 10 ضرب 10 انچ۔ 2 دھونے کے بعد: دونوں طرف ناپیں۔")
s=p("M30 60 L170 40 L190 220 L50 240 Z",F)+stitch("M40 150 L180 130")+badge(110,120,1)
s+=arrow(30,50,14,36,O)+arrow(190,230,206,246,O)
s+=arrow(214,140,250,140,O,2.5)
s+=p("M270 50 L380 50 L380 230 L270 230 Z",F)+ln("M270 140 L380 140",1.6,B)+badge(325,122,2)
s+=ln("M270 50 L380 50",4)+ln("M270 230 L380 230",4)
write(f'step-{L}-5.svg',s)
cap(L,5,"1 Pull one cross thread to find the true cross grain. 2 Pull the cloth on the opposite bias until edges and the pulled-thread line are square.",
      "1 ایک آڑا دھاگا کھینچ کر سیدھی آڑی لائن نکالیں۔ 2 کپڑے کو الٹے کونوں سے کھینچیں جب تک کنارے اور دھاگے کی لائن سیدھے کونے پر نہ آ جائیں۔")

# ---------- grain & layout ----------
L='cutting-layout-grain'
def selv(x1,y,x2): return ln(f"M{x1} {y} L{x2} {y}",5)+"".join(ln(f"M{x} {y-5} L{x} {y+5}",1.2,W) for x in range(x1+6,x2,9))
s=p("M40 50 L360 50 L360 250 L40 250 Z",F)+selv(40,50,360)+selv(40,250,360)
s+=hgrain(110,80,320)+grain(200,80,220)+dim(120,220,270,90,True,O,1.6)
s+=badge(330,110,1)+badge(214,232,2)+badge(110,214,3)+badge(380,50,4)
write(f'lesson-{L}.svg',s)
cap(L,0,"1 Lengthwise grain (warp), parallel to the selvedge: most pieces run this way. 2 Cross grain (weft). 3 Bias at 45°: stretches most. 4 Selvedge, the finished edge.",
      "1 لمبائی کا دھاگا (تانا)، کنارے کے متوازی: زیادہ تر پیس اسی رخ کاٹیں۔ 2 آڑا دھاگا (بانا)۔ 3 ترچھا 45 درجے پر: سب سے زیادہ کھنچتا ہے۔ 4 سیلوج، کپڑے کا پکا کنارا۔")
s=p("M40 70 L360 70 L360 150 L40 150 Z",F2)+p("M40 150 L360 150 L360 230 L40 230 Z",F)+fold("M40 150 L360 150")
s+=selv(40,70,360)+arrow(200,230,200,160,O,2)+badge(380,150,1)+badge(380,70,2)
s+=carrow("M60 240 C40 230 30 190 40 160",40,175,40,160,O)
write(f'step-{L}-2.svg',s)
cap(L,2,"Fold right sides together along the length. 1 Fold edge = centre front / back. 2 Both selvedges lie exactly together.",
      "سیدھی طرف اندر رکھ کر لمبائی میں تہہ کریں۔ 1 تہہ والا کنارا = سامنے/پیچھے کا بیچ۔ 2 دونوں سیلوج بالکل ایک ساتھ ہوں۔")
s=p("M20 40 L380 40 L380 270 L20 270 Z",F2)+fold("M20 270 L380 270")+selv(20,40,380)
s+=p("M30 262 L30 120 C50 118 64 112 70 100 L110 104 L118 150 L124 262 Z",F)+grain(70,170,240)+badge(76,210,1)
s+=p("M140 262 L140 112 C152 112 160 110 166 104 L206 108 L214 150 L220 262 Z",F)+grain(178,170,240)+badge(182,210,2)
s+=p("M236 262 L236 160 C266 160 290 150 300 130 L330 262 Z",F)+grain(272,200,250)+badge(286,226,3)
s+=p("M300 60 L370 60 L370 120 L300 120 Z",F)+hgrain(90,310,360)+badge(335,140,4)
write(f'step-{L}-3.svg',s)
cap(L,3,"Plan all pieces before chalking. 1 Front and 2 back on the fold · 3 sleeve · 4 collar and small pieces in the gaps. Arrows = grain.",
      "چاک لگانے سے پہلے سب پیس رکھ کر دیکھیں۔ 1 آگا اور 2 پیچھا تہہ پر · 3 آستین · 4 کالر اور چھوٹے پیس خالی جگہ میں۔ تیر = دھاگے کا رخ۔")
s=p("M90 40 L250 40 L270 230 L90 240 Z",F)+sa("M80 30 L260 30 L282 238 L80 256")
s+=dim(250,40,260,30,True,B,1.6)+badge(290,50,1)
s+=dim(180,240,180,256,True,B,1.6)+badge(200,272,2)
s+=fold("M90 40 L90 240")+badge(70,140,3)
s+=ln("M90 40 L250 40",2.5)
write(f'step-{L}-4.svg',s)
cap(L,4,"Solid line = stitching line, dotted = cutting line. 1 Seam allowance about 3/8–1/2 inch. 2 Hem allowance 1–1 1/2 inches. 3 No allowance on the fold.",
      "سیدھی لائن = سلائی، نقطے = کٹائی کی لائن۔ 1 سلائی کی گنجائش تقریباً 3/8 سے 1/2 انچ۔ 2 تُرپائی کی گنجائش 1 سے 1.5 انچ۔ 3 تہہ پر کوئی گنجائش نہیں۔")
s=""
for i,x0 in enumerate((40,206)):
    s+=p(f"M{x0} 50 L{x0+150} 50 L{x0+150} 250 L{x0} 250 Z",F)
    for y in range(66,250,22): s+=ln(f"M{x0} {y} L{x0+150} {y}",3,B if i==0 else B)
s+=ln("M190 40 L190 260",2.5,O)+ln("M206 40 L206 260",2.5,O)+check(198,24)
write(f'step-{L}-5.svg',s)
cap(L,5,"Stripes and checks must meet at the seam: line up the same stripe on both pieces before cutting the second one.",
      "دھاری اور چیک سلائی پر آ کر ملیں: دوسرا پیس کاٹنے سے پہلے دونوں پر ایک ہی دھاری برابر کریں۔")
s=p("M60 40 L300 40 L320 260 L60 260 Z",F)
s+=p("M180 40 L186 50 L192 40 Z",B,1)+p("M310 150 L300 154 L311 160 Z",B,1)+p("M310 170 L300 174 L311 180 Z",B,1)
s+=badge(186,24,1)+badge(338,165,2)+cross(150,150)+cross(150,190)+badge(124,170,3)
write(f'step-{L}-6.svg',s)
cap(L,6,"1 Single notch: centre or shoulder point. 2 Double notch: back of sleeve and armhole. 3 Chalk cross: pocket or dart position.",
      "1 ایک نشان: بیچ یا کندھے کا پوائنٹ۔ 2 دو نشان: آستین اور موڈھے کا پچھلا حصہ۔ 3 چاک کا کراس: جیب یا ڈارٹ کی جگہ۔")
