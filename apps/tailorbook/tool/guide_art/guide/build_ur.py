import json, os, sys, copy
D = os.path.dirname(os.path.abspath(__file__))
en = json.load(open(sys.argv[1], encoding="utf-8"))
g = {}
for f in ["ur_lessons_1.py", "ur_lessons_2.py", "ur_lessons_3.py", "ur_lessons_4.py", "ur_lessons_5.py", "ur_trends.py", "ur_classics.py"]:
    exec(open(os.path.join(D, f), encoding="utf-8").read(), g)
U, UT = g["U"], g["UT"]

doc = copy.deepcopy(en)
doc["season"] = {
    "title": "شادی اور عید 2027 سیزن گائیڈ",
    "subtitle": "اس سردی، گرمیوں کی لان اور عید پر گاہک کیا مانگیں گے — اور اسے کیسے کاٹیں اور سلیں۔"
}
cat_ur = {
    "basics": ("بنیادی باتیں", "اوزار، ناپ اور کپڑے کی تیاری"),
    "cutting": ("کٹائی اور ڈرافٹ", "گرین، لے آؤٹ اور بنیادی ڈرافٹ"),
    "techniques": ("سلائی کے طریقے", "سلائیاں، کالر، پٹی، جیبیں، زپ، دامن"),
    "garments": ("کپڑے قدم بہ قدم", "کرتا، شرٹ، پتلون، واسکٹ، فراک، بچوں کے کپڑے"),
    "fitting": ("فٹنگ اور آلٹریشن", "ٹرائل، خرابیاں ٹھیک کرنا، آلٹریشن اور فنشنگ"),
    "business": ("دکان چلانا", "قیمت، ڈیلیوری کے وعدے اور گاہک"),
}
for c in doc["categories"]:
    c["title"], c["summary"] = cat_ur[c["id"]]

errors = []
for l in doc["lessons"]:
    u = U.get(l["id"])
    if not u:
        errors.append("missing lesson " + l["id"]); continue
    if len(u["steps"]) != len(l["steps"]):
        errors.append(f"step count {l['id']} en={len(l['steps'])} ur={len(u['steps'])}")
    for k in ("title", "summary", "tools", "steps", "mistakes", "proTips"):
        l[k] = u[k]
for t in doc["trends"]:
    u = UT.get(t["id"])
    if not u:
        errors.append("missing trend " + t["id"]); continue
    if len(u["colorNames"]) != len(t["colors"]):
        errors.append(f"colors {t['id']}")
    if len(u["stitching"]) != len(t["stitching"]):
        errors.append(f"stitching count {t['id']}")
    for k in ("title", "summary", "when", "details", "measurements", "stitching", "fabrics", "businessTip"):
        t[k] = u[k]
    for c, n in zip(t["colors"], u["colorNames"]):
        c["name"] = n
extra = (set(U) - {l["id"] for l in doc["lessons"]}) | (set(UT) - {t["id"] for t in doc["trends"]})
if extra: errors.append("extra ids " + str(extra))

doc["tips"] = [
    "گاہک کے جانے سے پہلے ہر ناپ پڑھ کر سنائیں۔",
    "ہر ناپ کے ساتھ فٹنگ (کھلی، عام، فٹ) لکھیں۔",
    "کاٹنے سے پہلے کاٹن اور لان دھو لیں؛ سکڑنے کی زیادہ تر شکایتیں یہیں سے شروع ہوتی ہیں۔",
    "ہر 2 سے 3 سوٹ بعد مشین کی سوئی بدلیں۔",
    "ہر سلائی کے ساتھ ساتھ پریس کریں، صرف آخر میں نہیں۔",
    "بعد میں کھولنے کے لیے قمیض کی سائیڈ پر 1 انچ چھوڑیں۔",
    "دھاگہ کپڑے سے ملائیں، خاص طور پر اوپر کی سلائی میں۔",
    "پہلے بڑے حصے کاٹیں، پھر چھوٹے۔",
    "سامنے کے بیچ، کندھے اور آستین کے بیچ پر ناچ لگائیں — جوڑ بالکل ٹھیک بیٹھتا ہے۔",
    "کچا ٹرائل تیار سوٹ کو دوبارہ بنانے سے بچاتا ہے۔",
    "اصل تیاری کی تاریخ سے 1 سے 2 دن بعد کا وعدہ کریں۔",
    "ہر شام کل کی ڈیلیوریاں دیکھ لیں۔",
    "جس دن پیس تیار ہو اسی دن 'تیار ہے، لے جائیں' کا پیغام بھیجیں۔",
    "کاؤنٹر پر چھپی ہوئی ریٹ لسٹ رکھیں — بھاؤ تاؤ کم ہوتا ہے۔",
    "جلدی کام کا چارج لیں؛ آپ کا وقت قیمتی ہے۔",
    "بکنگ پر گاہک جو ڈیزائن دکھائے اس کی تصویر لے لیں۔",
    "عید کی بکنگ ایک مقررہ تاریخ پر بند کریں اور پہلے سے اعلان کریں۔",
    "برائیڈل اور بھاری آرڈر پر کم از کم 50% ایڈوانس لیں۔",
    "ہر روز بوبن کی جگہ سے روئی صاف کریں۔",
    "گہرے، ریشمی اور چمکدار کپڑے پر پریس کا کپڑا رکھیں۔",
    "ہر جیب کے منہ کے اوپر اور نیچے بارٹیک کریں۔",
    "بچوں کے میچنگ کپڑے پیش کریں — عید پر فیملیز کو بہت پسند ہیں۔",
    "ہر ہفتے TailorBook کا بیک اپ لیں۔",
    "گاہکوں کو دکھانے کے لیے ٹرینڈ والے رنگوں کے نمونے رکھیں۔",
    "دامن برابر کرنے سے پہلے لمبی قمیض اور فراک رات بھر لٹکائیں۔",
    "پریمیم فنش کے لیے لان اور شیفون پر فرنچ سلائی کریں۔",
    "عید کے رش سے پہلے اپنی روز کی گنجائش ایمانداری سے گنیں۔",
    "کاریگر کو وقت پر پیسے دیں — اچھے کاریگر بھروسے والی دکان پر رکتے ہیں۔",
    "ڈیلیوری سے پہلے ہر بٹن ایک بار کھینچ کر دیکھیں۔",
    "ڈیلیوری کے ساتھ چھوٹا سا دیکھ بھال کارڈ برانڈ والا احساس دیتا ہے۔",
]
if len(doc["tips"]) != len(en["tips"]): errors.append("tips count")
if errors:
    print("\n".join(errors)); sys.exit(1)
json.dump(doc, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False, indent=2)
print("ok", len(doc["lessons"]), len(doc["trends"]), len(doc["tips"]))
