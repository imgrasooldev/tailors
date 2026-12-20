import json, os, sys
D = os.path.dirname(os.path.abspath(__file__))
g = {}
for f in ["en_lessons_1.py", "en_lessons_2.py", "en_lessons_3.py", "en_lessons_4.py", "en_lessons_5.py"]:
    exec(open(os.path.join(D, f), encoding="utf-8").read(), g)
exec(open(os.path.join(D, "en_trends.py"), encoding="utf-8").read(), g)
exec(open(os.path.join(D, "en_classics.py"), encoding="utf-8").read(), g)

doc = {
  "version": 1,
  "updated": "2026-12",
  "season": {
    "title": "Wedding & Eid 2027 season guide",
    "subtitle": "What customers will ask for this winter, in summer lawn and for Eid — and how to cut and stitch it."
  },
  "categories": [
    {"id": "basics", "title": "Basics", "summary": "Tools, measuring and preparing fabric"},
    {"id": "cutting", "title": "Cutting & drafting", "summary": "Grain, layout and basic blocks"},
    {"id": "techniques", "title": "Stitching techniques", "summary": "Seams, collars, plackets, pockets, zips, hems"},
    {"id": "garments", "title": "Garments step by step", "summary": "Kurta, shirts, pants, waistcoat, frocks, kids wear"},
    {"id": "fitting", "title": "Fitting & alterations", "summary": "Trials, fixes, alterations and finishing"},
    {"id": "business", "title": "Running the shop", "summary": "Pricing, delivery promises and customers"}
  ],
  "lessons": g["L"],
  "trends": g["T"],
  "tips": [
    "Read every measurement back to the customer before they leave.",
    "Write the fit (loose, regular, fitted) with every measurement.",
    "Pre-wash cotton and lawn before cutting; most shrinkage complaints start here.",
    "Change the machine needle every 2–3 suits.",
    "Press every seam as you sew it, not only at the end.",
    "Leave 1 inch at kameez side seams for future letting out.",
    "Match the thread colour to the fabric, especially for top-stitching.",
    "Cut the biggest pieces first, then the small ones.",
    "Notch the centre front, shoulder and sleeve centre — joining becomes exact.",
    "A basted trial saves a finished suit from being remade.",
    "Promise delivery 1–2 days after your real finishing date.",
    "Check tomorrow's deliveries every evening.",
    "Send a 'ready for pickup' message the same day the piece is ready.",
    "Keep a printed rate list at the counter — it reduces bargaining.",
    "Charge for express work; your time is worth it.",
    "Photograph the design the customer shows at booking.",
    "Close Eid bookings on a fixed date and announce it early.",
    "Take at least a 50% advance on bridal and heavy orders.",
    "Clean lint from the bobbin area every day.",
    "Use a pressing cloth on dark, silk and shiny fabrics.",
    "Bar-tack the top and bottom of every pocket opening.",
    "Offer matching kids outfits — families love it at Eid.",
    "Back up your TailorBook data every week.",
    "Keep sample swatches of trending colours to show customers.",
    "Hang long shirts and frocks overnight before levelling the hem.",
    "Use French seams on lawn and chiffon for a premium finish.",
    "Count your daily capacity honestly before the Eid rush.",
    "Pay karigars on time — good workers stay with shops they trust.",
    "Pull every button once before delivery.",
    "A small care card with the delivery builds a branded feel."
  ]
}
out = sys.argv[1]
json.dump(doc, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
print(len(doc["lessons"]), len(doc["trends"]), len(doc["tips"]))
