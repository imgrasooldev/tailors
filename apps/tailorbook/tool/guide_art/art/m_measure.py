from lib import *
BODY=("M178 56 L222 56 C236 58 248 62 254 70 L250 104 L244 126 L248 154 L246 288 L208 288 L202 168 "
      "L198 168 L192 288 L154 288 L152 154 L156 126 L150 104 L146 70 C152 62 164 58 178 56 Z")
ARM_R="M254 70 C262 80 266 110 268 140 L274 186 L260 188 L254 142 L250 104 Z"
def figure(back=False, dx=0):
    s=""
    s+=f'<circle cx="200" cy="28" r="15" fill="{FIG}"/>'+fig("M193 40 L207 40 L208 58 L192 58 Z")+fig(BODY)+fig(ARM_R)+fig(mirror_x(ARM_R,200))
    s+=f'<ellipse cx="267" cy="196" rx="7" ry="10" fill="{FIG}"/><ellipse cx="133" cy="196" rx="7" ry="10" fill="{FIG}"/>'
    if back: s+=fold("M200 58 L200 150")
    return g(s,dx,0) if dx else s
M={
 'neck': lambda: ell(200,49,11,4)+badge(170,44,'{n}'),
 'shoulder': lambda: dim(147,62,253,62)+badge(236,46,'{n}'),
 'chest': lambda: tape("M150 92 Q200 102 250 92")+tapeback("M150 92 Q200 84 250 92")+guide('M114 92 L148 92')+badge(108,92,'{n}'),
 'overarm': lambda: tape("M130 96 Q200 110 270 96")+tapeback("M130 96 Q200 86 270 96")+badge(292,80,'{n}'),
 'waist': lambda: tape("M156 126 Q200 134 244 126")+tapeback("M156 126 Q200 119 244 126")+guide('M114 126 L154 126')+badge(108,126,'{n}'),
 'hip': lambda: tape("M152 154 Q200 162 248 154")+tapeback("M152 154 Q200 147 248 154")+guide('M114 154 L150 154')+badge(108,154,'{n}'),
 'length': lambda: guide("M222 57 L324 57 M248 228 L324 228")+dim(320,58,320,228)+badge(340,143,'{n}'),
 'coat': lambda: guide("M222 57 L324 57 M248 196 L324 196")+dim(320,58,320,196)+badge(340,127,'{n}'),
 'shirtlen': lambda: guide("M222 57 L324 57 M248 200 L324 200")+dim(320,58,320,200)+badge(340,129,'{n}'),
 'sleeve': lambda: dim(262,64,284,184)+badge(296,116,'{n}'),
 'cuff': lambda: ell(267,184,9,3.5)+badge(290,200,'{n}'),
 'armhole': lambda: ell(251,86,7,19)+badge(276,78,'{n}'),
 'shalwar': lambda: guide("M156 126 L74 126 M154 288 L74 288")+dim(78,127,78,287)+badge(58,207,'{n}'),
 'paincha': lambda: ell(173,286,21,4)+ell(227,286,21,4)+badge(150,272,'{n}'),
 'thigh': lambda: tape("M154 178 Q177 185 200 178")+badge(140,186,'{n}'),
 'knee': lambda: tape("M154 230 Q174 236 195 230")+badge(140,236,'{n}'),
 'rise': lambda: guide("M200 126 L200 168")+dim(214,127,214,167)+badge(232,190,'{n}'),
 'backw': lambda: tape("M160 84 L240 84",3)+badge(200,72,'{n}'),
}
def mfig(keys, back=False):
    s=figure(back)
    for i,k in enumerate(keys,1):
        if isinstance(k,tuple): k,n=k
        else: n=i
        s+=M[k]().replace('{n}',str(n))
    return s

L='measure-shalwar-kameez'
write(f'lesson-{L}.svg', mfig(['length','shoulder','chest','waist','hip','sleeve','neck','shalwar']))
cap(L,0,"1 length · 2 shoulder · 3 chest · 4 waist · 5 hip (daaman) · 6 sleeve · 7 neck · 8 shalwar length.",
      "1 لمبائی · 2 تیرا · 3 چھاتی · 4 کمر · 5 ہپ (دامن) · 6 آستین · 7 گلا · 8 شلوار کی لمبائی۔")
write(f'step-{L}-2.svg', mfig(['length']))
cap(L,2,"1 From the shoulder beside the neck straight down to the kameez length.","1 گلے کے ساتھ کندھے سے سیدھا نیچے قمیض کی لمبائی تک۔")
write(f'step-{L}-3.svg', mfig(['shoulder','chest']))
cap(L,3,"1 Shoulder tip to shoulder tip across the back. 2 Chest at its fullest, tape level all round (dotted = back).",
      "1 پیچھے سے ایک کندھے کے کونے سے دوسرے تک۔ 2 چھاتی سب سے بھری جگہ سے، فیتہ چاروں طرف سیدھا (نقطے = پیچھے)۔")
write(f'step-{L}-4.svg', mfig(['waist','hip']))
cap(L,4,"1 Waist at the narrowest point. 2 Hip at the fullest point; this sets the daaman width.",
      "1 کمر سب سے پتلی جگہ سے۔ 2 ہپ سب سے بھری جگہ سے؛ اسی سے دامن کا گھیرا بنتا ہے۔")
write(f'step-{L}-5.svg', mfig(['sleeve','cuff','armhole']))
cap(L,5,"1 Sleeve from shoulder tip to wrist. 2 Cuff round the wrist. 3 Armhole loose round the arm joint.",
      "1 آستین کندھے کے کونے سے کلائی تک۔ 2 کف کلائی کے گرد۔ 3 موڈھا (آرم ہول) بازو کے جوڑ کے گرد ڈھیلا۔")
write(f'step-{L}-6.svg', mfig(['neck']))
cap(L,6,"1 Round the base of the neck with one finger inside the tape.","1 گردن کی جڑ کے گرد، فیتے کے اندر ایک انگلی رکھ کر۔")
write(f'step-{L}-7.svg', mfig(['shalwar','paincha']))
cap(L,7,"1 Shalwar length from the waist to the ankle. 2 Paincha (bottom opening).","1 شلوار کی لمبائی کمر سے ٹخنے تک۔ 2 پائنچہ (نیچے کا گھیرا)۔")

L='measure-pant-shirt'
write(f'lesson-{L}.svg', mfig(['neck','chest','shirtlen','sleeve','waist','hip','shalwar','thigh']))
cap(L,0,"Shirt: 1 neck · 2 chest · 3 length · 4 sleeve. Trouser: 5 waist · 6 hip · 7 length · 8 thigh.",
      "شرٹ: 1 گلا · 2 چھاتی · 3 لمبائی · 4 آستین۔ پینٹ: 5 کمر · 6 ہپ · 7 لمبائی · 8 ران۔")
write(f'step-{L}-1.svg', mfig(['neck']))
cap(L,1,"1 Collar size: round the neck where the collar sits, one finger inside.","1 کالر سائز: جہاں کالر بیٹھتا ہے وہاں گردن کے گرد، ایک انگلی اندر۔")
write(f'step-{L}-2.svg', mfig(['chest','waist','shirtlen']))
cap(L,2,"1 Chest · 2 waist · 3 shirt length from neck point to below the seat.","1 چھاتی · 2 کمر · 3 شرٹ کی لمبائی گلے کے پاس سے سیٹ کے نیچے تک۔")
write(f'step-{L}-3.svg', mfig(['shoulder','sleeve','cuff']))
cap(L,3,"1 Shoulder · 2 sleeve to the wrist bone · 3 cuff round the wrist (add ease for a watch).","1 تیرا · 2 آستین کلائی کی ہڈی تک · 3 کف کلائی کے گرد (گھڑی کی گنجائش رکھیں)۔")
write(f'step-{L}-5.svg', mfig(['waist','hip']))
cap(L,5,"1 Trouser waist where the belt sits. 2 Hip at the fullest point of the seat.","1 پینٹ کی کمر جہاں بیلٹ آتی ہے۔ 2 ہپ سیٹ کی سب سے بھری جگہ۔")
write(f'step-{L}-6.svg', mfig(['rise','shalwar']))
cap(L,6,"1 Rise: waist down to the crotch. 2 Outside length: waist to the heel or the floor.","1 رائز: کمر سے نیچے دونوں ٹانگوں کے جوڑ تک۔ 2 باہر کی لمبائی: کمر سے ایڑی یا زمین تک۔")
write(f'step-{L}-7.svg', mfig(['thigh','knee','paincha']))
cap(L,7,"1 Thigh at the top of the leg · 2 knee · 3 bottom opening.","1 ران ٹانگ کے اوپر · 2 گھٹنا · 3 نیچے کا گھیرا (موری)۔")

L='measure-suit'
write(f'lesson-{L}.svg', mfig(['overarm','chest','shoulder','coat','sleeve','waist']))
cap(L,0,"Over a shirt: 1 over-arm · 2 chest · 3 shoulder · 4 coat length · 5 sleeve · 6 waist.",
      "قمیض کے اوپر سے: 1 بازوؤں سمیت · 2 چھاتی · 3 تیرا · 4 کوٹ کی لمبائی · 5 آستین · 6 کمر۔")
write(f'step-{L}-2.svg', mfig(['chest','overarm']))
cap(L,2,"1 Chest under the arms. 2 Over-arm: round the chest with the arms down; a check on the chest size.",
      "1 بازوؤں کے نیچے سے چھاتی۔ 2 بازو نیچے رکھ کر بازوؤں سمیت گھیرا؛ چھاتی کی جانچ کے لیے۔")
write(f'step-{L}-3.svg', mfig(['shoulder','backw'],back=True))
cap(L,3,"Back view. 1 Shoulder tip to tip. 2 Across back between the armholes.","پیچھے سے۔ 1 ایک کندھے کے کونے سے دوسرے تک۔ 2 دونوں موڈھوں کے بیچ پیچھے کی چوڑائی۔")
write(f'step-{L}-4.svg', mfig(['coat']))
cap(L,4,"1 From the collar seam at the back neck down to cover the seat.","1 پیچھے گردن کی سلائی سے نیچے سیٹ ڈھکنے تک۔")
write(f'step-{L}-5.svg', mfig(['sleeve']))
cap(L,5,"1 From the shoulder tip to show about 1/2 inch of shirt cuff.","1 کندھے کے کونے سے اتنا کہ قمیض کا کف آدھا انچ نظر آئے۔")
