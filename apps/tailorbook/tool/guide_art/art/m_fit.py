from lib import *
import re
def sym(d,fill=F,sw=2.5):
    nums=[float(x) for x in re.findall(r'-?[\d.]+',d)]
    pts=list(zip(nums[0::2],nums[1::2])); back=[(200-x,y) for x,y in pts[1:-1]][::-1]
    return p('M'+' L'.join(f'{x:g} {y:g}' for x,y in pts+back)+' Z',fill,sw)
GOOD="#2E7D4F"; RED="#B3261E"
def ba(left,right,ok_y=30):
    # before / after panels
    s=f'<line x1="200" y1="20" x2="200" y2="290" stroke="{F2}" stroke-width="2"/>'
    s+=g(left,0,0)+g(right,200,0)+bad(24,ok_y,RED)+check(224,ok_y,GOOD)
    return s
TOP="M100 60 L84 64 L40 80 L30 150 L50 152 L56 116 L58 260 L100 260"
def top(neck_gap=False, arm_tight=False, twist=False, pull=False, folds=False, back=False):
    s=sym(TOP)
    s+=p("M86 64 C92 80 108 80 114 64",'none',2)
    if neck_gap: s+=ln("M86 64 C82 80 92 96 100 92",2)+ln("M90 70 L84 76 M93 80 L87 84",1.4,ST)
    if arm_tight:
        for y in (100,110,120): s+=ln(f"M56 {y} L72 {y-10}",1.4,ST)
    if twist:
        for y in (110,125,140): s+=ln(f"M34 {y} C40 {y-8} 46 {y+4} 54 {y-6}",1.4,ST)
    if pull:
        for y in (110,140): s+=ln(f"M86 {y} L100 {y+8} L114 {y}",1.4,ST)
    if folds:
        for y in (100,112,124): s+=ln(f"M70 {y} C90 {y-4} 110 {y-4} 130 {y}",1.4,ST)
    s+=btn(100,110)+btn(100,140)+btn(100,170) if not back else ''
    return s
L='fitting-session-fixes'
s=g(top(),100,10,1)
order=[(100,66,1),(100,76,2),(100,110,3),(56,110,4),(36,140,5),(100,200,6),(100,256,7)]
s=g(top(back=True),100,10,1)
pts=[(222,64,1),(200,92,2),(200,128,3),(258,112,4),(296,154,5),(244,210,6),(200,252,7)]
for x,y,n in pts: s+=badge(x,y,n)
write(f'lesson-{L}.svg',s)
cap(L,0,"Check in this order, top down: 1 shoulders · 2 neck · 3 chest · 4 armhole · 5 sleeve · 6 waist · 7 length.",
      "اوپر سے نیچے اسی ترتیب سے چیک کریں: 1 کندھے · 2 گلا · 3 چھاتی · 4 موڈھا · 5 آستین · 6 کمر · 7 لمبائی۔")
s=ba(g(top(neck_gap=True),0,10,0.95),g(top(),0,10,0.95)+p("M82 62 L90 74 L98 62",'none',2,B)+badge(70,40,1))
write(f'step-{L}-2.svg',s)
cap(L,2,"Gaping neck: 1 take 1/4 to 1/2 inch from the front neck end of the shoulder seam, not from the neckline itself.","کھلا گلا: 1 کندھے کی سلائی میں آگے گلے کی طرف سے 1/4 سے 1/2 انچ کم کریں، گلے سے نہیں۔")
s=ba(g(top(arm_tight=True),0,10,0.95),g(top(),0,10,0.95)+ln("M54 114 L54 124",3,B)+ln("M56 126 C60 134 58 150 58 160",2,B)+badge(30,200,1)+badge(80,200,2))
write(f'step-{L}-3.svg',s)
cap(L,3,"Tight armhole: 1 lower it 1/2 inch at the underarm · 2 let out the side seam 1/4 inch each side if allowance is there.","تنگ موڈھا: 1 بغل سے 1/2 انچ نیچے کریں · 2 گنجائش ہو تو سائیڈ ہر طرف 1/4 انچ کھولیں۔")
s=ba(g(top(twist=True),0,10,0.95),g(top(),0,10,0.95)+carrow("M30 70 C20 80 22 96 30 104",30,100,32,106,B)+badge(56,46,1))
write(f'step-{L}-4.svg',s)
cap(L,4,"Twisting sleeve: 1 unpick the cap, turn the sleeve 1/4 to 1/2 inch forward or back until it hangs straight, re-sew.","مڑتی آستین: 1 کیپ کھولیں، آستین 1/4 سے 1/2 انچ آگے یا پیچھے گھمائیں جب تک سیدھی لٹکے، دوبارہ سلیں۔")
s=ba(g(top(pull=True),0,10,0.95),g(top(),0,10,0.95)+arrow(58,140,44,140,B)+arrow(142,140,156,140,B)+badge(30,170,1))
write(f'step-{L}-5.svg',s)
cap(L,5,"Buttons pulling: 1 let out the side seams (that is why you leave 1 inch). For ladies a small side bust dart helps.","بٹن کھنچ رہے ہیں: 1 سائیڈ کی سلائی کھولیں (اسی لیے 1 انچ چھوڑتے ہیں)۔ خواتین میں سائیڈ پر چھوٹا ڈارٹ مدد کرتا ہے۔")
s=ba(g(top(folds=True,back=True),0,10,0.95),g(top(back=True),0,10,0.95)+ln("M62 96 L138 96",2.4,B)+ln("M62 104 L138 104",2.4,B)+badge(30,100,1))
write(f'step-{L}-6.svg',s)
cap(L,6,"Back view, horizontal folds: 1 the back is too long between shoulder and waist; take a small tuck at the yoke or shoulder.","پیچھے سے آڑی سلوٹیں: 1 کندھے اور کمر کے بیچ پیچھا لمبا ہے؛ یوک یا کندھے پر چھوٹی تہہ لیں۔")

L='alterations-in-out'
SIDE="M60 20 L200 20 L210 290 L60 290 Z"
s=p("M40 30 L170 30 L176 280 L40 280 Z",F)+ln("M170 30 L176 280",2.5)+ln("M150 30 L156 280",2,B)+arrow(160,150,148,150,B)+badge(130,110,1)
s+=p("M230 30 L360 30 L366 280 L230 280 Z",F)+ln("M376 30 L382 280",2,B)+arrow(368,150,380,150,B)+f'<path d="M360 30 L376 30 L382 280 L366 280 Z" fill="{ACC}"/>'+badge(330,110,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"1 Take in: a new seam line inside the old one. 2 Let out: use the spare allowance (shaded) — only what is there minus 1/4 inch.","1 کم کرنا: پرانی سلائی کے اندر نئی لائن۔ 2 کھولنا: بچی گنجائش (رنگین) استعمال کریں، جتنی ہو اس میں سے 1/4 انچ کم۔")
s=p("M80 20 L220 20 L230 290 L80 290 Z",F)+ln("M220 20 L230 290",1.4,ST)+ln("M214 50 C204 120 206 200 214 290",2.4,B)+dot(216,40)+guide("M80 50 L240 50")+badge(250,150,1)+badge(250,40,2)
write(f'step-{L}-2.svg',s)
cap(L,2,"Taking in a kameez: 1 chalk a smooth new line from the armhole (2) down to the hem, the same on both sides; sew, overlock, press.","قمیض کم کرنا: 1 موڈھے (2) سے دامن تک ہموار نئی لائن، دونوں طرف برابر؛ سلیں، اوورلاک، پریس۔")
s=p("M90 40 L200 30 L200 150 C200 170 210 190 240 200 L240 290 L90 290 Z",F)+p("M300 40 L200 30",'none')
s=p("M60 40 L196 30 L200 140 C202 170 214 190 250 200 L250 280 L60 280 Z",F)+ln("M200 30 L204 140",1.4,ST)+ln("M188 32 L194 140",2.4,B)+badge(230,80,1)
s+=p("M60 20 L200 20 L200 40 L60 40 Z",F2)+ln("M196 20 L196 40",2,O)+badge(230,30,2)
write(f'step-{L}-3.svg',s)
cap(L,3,"Trouser waist: 1 take in or let out at the centre back seam, up to 1 1/2 inch in total · 2 re-sew the waistband split.","پتلون کی کمر: 1 پیچھے بیچ کی سلائی سے کم یا زیادہ کریں، کل 1.5 انچ تک · 2 کمر بند کا جوڑ دوبارہ سلیں۔")
s=p("M120 20 L280 20 L290 280 L110 280 Z",F)+guide("M112 240 L288 240")+ln("M112 240 L288 240",2.2,B)+dim(316,240,316,280,True,B,1.6)+badge(336,260,1)+p("M160 286 L240 286",'none')
write(f'step-{L}-4.svg',s)
cap(L,4,"Shortening: 1 mark the new hem with the customer in shoes; keep the original hem finish.","چھوٹا کرنا: 1 گاہک کے جوتے پہنے ہوئے نیا دامن نشان کریں؛ پرانی تُرپائی کا انداز رکھیں۔")
s=p("M60 60 L300 60 L330 220 L40 220 Z",F)+p("M40 220 L330 220 L334 250 L36 250 Z",F2)+ln("M46 200 L326 200",2.2,B)+badge(360,235,1)+badge(360,200,2)
write(f'step-{L}-5.svg',s)
cap(L,5,"Shirt sleeve: 1 remove the cuff · 2 cut to the new line and re-attach the cuff. For a kameez, shorten from the hem.","شرٹ کی آستین: 1 کف اتاریں · 2 نئی لائن پر کاٹ کر کف دوبارہ لگائیں۔ قمیض میں نیچے کی تُرپائی سے چھوٹا کریں۔")

L='pressing-finishing'
s=p("M60 220 C60 150 140 110 260 110 L330 110 C344 110 350 120 350 134 L350 200 C350 212 342 220 330 220 Z",F)
s+=p("M150 110 C150 80 170 70 200 70 L260 70 C276 70 282 80 280 110",'none',6,O)
s+=p("M40 236 L360 236",'none',3)
for x in (120,180,240,300): s+=dot(x,234,0)
for x in (100,140,180,220,260,300): s+=f'<circle cx="{x}" cy="206" r="4" fill="#FFFFFF" stroke="{O}" stroke-width="1.5"/>'
s+=ln("M200 40 C190 30 210 20 200 10 M240 40 C230 30 250 20 240 10",1.6,ST)
s+=badge(380,160,1)+badge(270,22,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"1 Iron at the right heat for the cloth · 2 steam. Press in order: collar, cuffs, sleeves, shoulders, body.","1 کپڑے کے حساب سے استری کی گرمی · 2 بھاپ۔ ترتیب: کالر، کف، آستینیں، کندھے، باقی جسم۔")

L='pricing-express'
s=ln("M60 260 L360 260",2)
bars=[(90,F2,60),(150,F2,90),(210,F2,110),(270,ACC,150)]
s=ln("M50 260 L370 260",2)
x=90
for n,(h,fill) in enumerate([(70,F2),(50,F2),(30,F2)],1):
    pass
# stacked bar: cloth/thread, labour, overhead, profit -> express adds
def stack(x,parts):
    y=260; out=""
    for h,fill in parts:
        out+=f'<rect x="{x}" y="{y-h}" width="80" height="{h}" fill="{fill}" stroke="{O}" stroke-width="2"/>'; y-=h
    return out,y
o1,y1=stack(90,[(60,F),(70,F2),(30,"#C9D3E3"),(30,ACC)])
o2,y2=stack(230,[(60,F),(70,F2),(30,"#C9D3E3"),(30,ACC),(50,B)])
s+=o1+o2+badge(70,230,1)+badge(70,165,2)+badge(70,115,3)+badge(70,85,4)+badge(330,y2+25,5)
s+=arrow(176,140,222,100,O)
write(f'lesson-{L}.svg',s)
cap(L,0,"Price = 1 materials + 2 labour + 3 shop costs + 4 profit. 5 Express orders add a rush charge on top.","قیمت = 1 سامان + 2 محنت + 3 دکان کا خرچ + 4 منافع۔ 5 ارجنٹ آرڈر پر اوپر سے اضافی چارج۔")

L='delivery-capacity'
s=""
for i in range(7):
    x=40+i*46; h=[60,80,100,120,140,190,90][i]
    fill=F2 if h<=150 else "#E7B9B4"
    s+=f'<rect x="{x}" y="{250-h}" width="34" height="{h}" rx="4" fill="{fill}" stroke="{O}" stroke-width="2"/>'
s+=f'<line x1="30" y1="100" x2="370" y2="100" stroke="{B}" stroke-width="2" stroke-dasharray="8 5"/>'+ln("M30 250 L370 250",2)
s+=badge(384,100,1)+badge(293,40,2)
write(f'lesson-{L}.svg',s)
cap(L,0,"Bars = suits due each day. 1 dashed line = what your workshop can finish in a day · 2 a day over the line: give a later date or add help.",
      "ہر بار = اس دن دینے والے سوٹ۔ 1 نقطہ دار لائن = ورکشاپ ایک دن میں کتنا تیار کر سکتی ہے · 2 لائن سے اوپر والا دن: بعد کی تاریخ دیں یا مدد لیں۔")

L='handling-complaints'
import math
s=f'<circle cx="200" cy="155" r="100" fill="none" stroke="{F2}" stroke-width="6"/>'
for i in range(5):
    a=-math.pi/2+i*2*math.pi/5
    x=200+100*math.cos(a); y=155+100*math.sin(a)
    a2=a+0.9; x2=200+100*math.cos(a2); y2=155+100*math.sin(a2)
    s+=f'<circle cx="{x:.0f}" cy="{y:.0f}" r="24" fill="{F}" stroke="{O}" stroke-width="2.5"/>'+badge(round(x),round(y),i+1)
for i in range(5):
    a=-math.pi/2+i*2*math.pi/5+0.63
    x=200+100*math.cos(a); y=155+100*math.sin(a)
    ang=math.degrees(a)+90
    s+=f'<path d="M-6 -6 L6 0 L-6 6 Z" fill="{O}" transform="translate({x:.0f} {y:.0f}) rotate({ang-90+90:.0f})"/>'
write(f'lesson-{L}.svg',s)
cap(L,0,"A calm cycle: 1 listen first · 2 check the order record · 3 offer a fix · 4 set a date · 5 follow up.","پُرسکون طریقہ: 1 پہلے سنیں · 2 آرڈر کا ریکارڈ دیکھیں · 3 حل پیش کریں · 4 تاریخ طے کریں · 5 بعد میں رابطہ کریں۔")
