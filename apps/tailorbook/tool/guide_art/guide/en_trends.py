T = []
def trend(id, title, summary, when, audience, heat, garments, details, measurements, stitching, fabrics, colors, tip, kind="trend"):
    T.append({"id": id, "kind": kind, "title": title, "summary": summary, "when": when, "audience": audience,
              "heat": heat, "garments": garments, "details": details, "measurements": measurements,
              "stitching": stitching, "fabrics": fabrics,
              "colors": [{"name": n, "hex": h} for n, h in colors], "businessTip": tip})

trend("trend-straight-long-shirt", "Straight long shirt with straight trousers",
 "Clean, long and straight: the everyday formal look for women, expected to stay strong through Eid 2027.",
 "Spring/Summer & Eid ul Fitr 2027", "women", 3, ["ladies_suit", "kameez", "trousers", "salwar_suit"],
 ["Kameez 44–48 inches long, straight cut, little or no flare", "High side slits 12–14 inches", "Straight or slightly wide trousers instead of shalwar", "Detail on neckline, sleeves and daaman border rather than all over"],
 ["Length: knee to mid-calf (44–48 in)", "Daaman at least hip + 3 in so slits don't open", "Chest ease + 3 in for a relaxed straight fit", "Trouser bottom 14–16 in (straight) or 18–20 in (wide)"],
 ["Start from the basic ladies kameez block and extend the length to 44–48 in.", "Keep the side seam straight from the waist down; no waist shaping beyond 1/2 in.", "Mark slits 12–14 in high and face them with 1.5 in facing.", "Finish the neckline with a facing and a fine piping in a contrast colour.", "Attach lace or a border on the daaman and sleeve hem before closing the side seams.", "Pair with a straight trouser: hip + 3 in ease, 1.25 in back elastic, flat front belt.", "Press the slits flat and hang the shirt; long shirts show every wrinkle."],
 ["Lawn", "Cambric", "Khaddar (winter)", "Raw silk for formals"],
 [("Sage green", "#9CAF88"), ("Powder blue", "#B0C4DE"), ("Ivory", "#F4EFE1"), ("Blush pink", "#E8B4B8")],
 "Sell shirt + trouser as one 'suit' price; offer the trouser in a matching or contrast colour as an option.")

trend("trend-dhoti-shalwar", "Dhoti shalwar with short kurti",
 "A draped, gathered U-shaped shalwar paired with a short kurti — festive, young and comfortable.",
 "Eid ul Fitr & Eid ul Adha 2027", "women", 2, ["shalwar", "frock_kurti", "ladies_suit"],
 ["Dhoti-style drape at the front, gathered into a U", "Short kurti (30–34 in) or fitted shirt", "Narrow ankle cuff or plain paincha"],
 ["Waist and hip (elastic waist)", "Length waist to ankle", "Paincha/cuff 10–12 in", "Kurti length 30–34 in, chest + 3 in ease"],
 ["Cut each leg 1.5× wider than a straight trouser at the hip.", "On the front, extend the top 8–10 in and fold it into 3–4 pleats towards the side to create the drape.", "Join the crotch with a deeper seat (add 1 in to the rise) for the drop.", "Gather the ankle into a 2 in cuff or narrow paincha.", "Elastic back waist with a flat front belt keeps the drape tidy.", "Make the kurti short and straight with side slits 6–8 in."],
 ["Raw silk", "Cotton silk", "Lawn (summer)", "Grip"],
 [("Mustard", "#D4A017"), ("Teal", "#2F7F7A"), ("Rust", "#B7472A"), ("Off-white", "#F5F1E8")],
 "Charge 20–30% more than a simple shalwar — it takes more cloth and pleating skill.")

trend("trend-gharara-farshi-revival", "Gharara and farshi shalwar revival",
 "Wedding guests and brides are bringing back gharara and floor-length farshi shalwar with short or medium shirts.",
 "Winter wedding season 2026–27", "women", 3, ["gharara", "lehenga_choli", "ladies_suit"],
 ["Gharara: fitted to the knee, then a flared, gathered bottom with a gota/lace band at the knee", "Farshi shalwar: very wide, floor-touching, often with a short shirt", "Tissue, jamawar and velvet for winter"],
 ["Waist, hip, knee (gharara joint)", "Length waist to floor with heels", "Gharara flare: 3–4 m of cloth per leg for full volume", "Shirt length 28–36 in"],
 ["Cut the upper gharara (waist to knee) like a fitted trouser leg, knee 2 in loose.", "Cut the lower part as a wide rectangle or panels, 3–4 × the knee width.", "Gather the lower part and join it at the knee; cover the joint with a 2–3 in gota or lace band.", "Line the gharara fully with soft cotton so it falls well and doesn't scratch.", "For farshi shalwar, use panels flaring from waist to floor, hem with a horsehair or crin strip for body.", "Finish the hem to floor length in the customer's wedding shoes."],
 ["Tissue", "Jamawar", "Velvet", "Raw silk", "Organza"],
 [("Antique gold", "#C9A227"), ("Emerald", "#1F6F50"), ("Deep maroon", "#6D1A36"), ("Champagne", "#E6D3B3")],
 "Price by cloth metres and lining; take an advance of at least 50% — these use a lot of fabric and time.")

trend("trend-new-bridal-reds", "Bridal reds, reworked",
 "Red stays, but in cherry, coral, rust and scarlet tones; many brides mix red with gold or soft pastel dupattas.",
 "Baraat season 2026–27", "women", 3, ["lehenga_choli", "gharara", "anarkali"],
 ["Fitted short choli or long shirt with a voluminous lehenga", "Brighter or deeper reds instead of classic crimson", "Contrast dupatta (gold, blush, pistachio) and lighter-weight embellishment"],
 ["Bust, under-bust, waist, hip", "Choli length and lehenga waist-to-floor in heels", "Armhole and bicep (fitted sleeves)", "Dupatta 2.5–3 m"],
 ["Make a muslin test of the choli; bridal bodices need a perfect fit.", "Add darts or princess seams; use cups or padding if requested.", "Cut the lehenga in 8–16 panels (kalis) for even flare; join with French seams.", "Add can-can or a net layer between lining and outer for volume.", "Attach the heavy embroidered panels last and support them with a cotton lining.", "Use a side hook-and-zip closure on the lehenga and a back zip or dori on the choli.", "Level the hem on the bride in her shoes at the final trial."],
 ["Raw silk", "Velvet", "Tissue", "Net", "Organza"],
 [("Cherry red", "#C2185B"), ("Coral", "#F08060"), ("Rust", "#B7472A"), ("Scarlet", "#D7263D"), ("Old gold", "#C5A253")],
 "Offer a bridal package: trials, minor alterations and pressing on the day — price it as one premium service.")

trend("trend-coord-sets", "Matching co-ord sets",
 "Kurta and trousers (or shirt and pants) in the same print or colour — popular in ready-to-wear and easy for tailors.",
 "All of 2027", "all", 2, ["ladies_suit", "ladies_pant_suit", "kurta_pajama", "casual_shirt", "trousers"],
 ["Same fabric top and bottom", "Short or medium kurta, boxy shirt for women; kurta-trouser for men", "Minimal embroidery, focus on cut"],
 ["Top length 30–36 in", "Chest + 4–5 in ease (relaxed)", "Trouser hip + 3 in, bottom 14–18 in"],
 ["Plan the layout so prints run the same way on top and bottom.", "Cut the top with a straight or slightly boxy silhouette and short slits.", "Use the same trim (piping or buttons) on top and bottom to tie them together.", "Make trousers with elastic back and flat front.", "Finish with French seams for light prints, overlock for heavier cotton."],
 ["Cotton", "Linen-blend", "Lawn", "Khaddar"],
 [("Olive", "#708238"), ("Stone beige", "#D6CBB8"), ("Dusty blue", "#7A9CB8"), ("Terracotta", "#C8644A")],
 "Sell a co-ord as a set price; it uses a single fabric, so your cutting is faster.")

trend("trend-angrakha-overlap", "Angrakha and wrap necklines",
 "Overlapping angrakha fronts with tie or button closures for women's festive wear and men's kurtas.",
 "Eid 2027 & wedding events", "all", 2, ["kameez", "kurta_pajama", "anarkali", "frock_kurti"],
 ["Front panels overlap diagonally across the chest", "Ties (doris) or hidden buttons at the side", "Often with a flared or A-line skirt for women"],
 ["Chest and under-bust (women)", "Overlap depth 3–5 in at the chest", "Length as design (women 40–48 in)"],
 ["From the kameez block, draw the overlap line from the shoulder near the neck down to the opposite side under the arm.", "Cut the overlapping front panel with the extension; cut a full under-panel too.", "Face the overlap edge with a 1.5 in facing or bias piping.", "Sew ties at the side seam and inside to keep the overlap closed.", "For a flared angrakha, cut the skirt from the waist with panels and join.", "Check at the trial that the overlap doesn't gape when sitting."],
 ["Cotton silk", "Lawn", "Raw silk", "Chiffon"],
 [("Ivory", "#F4EFE1"), ("Peach", "#F6C1A0"), ("Indigo", "#3F51B5"), ("Mint", "#A8D8C3")],
 "Show customers a sample or photo; angrakha takes more skill, so price it above a regular kameez.")

trend("trend-pastel-chunri-lawn", "Pastel and chunri lawn",
 "Summer 2027 lawn is expected to keep pastels and bring back traditional chunri (tie-dye style) prints with clean cuts.",
 "Summer lawn 2027", "women", 3, ["ladies_suit", "kameez", "salwar_suit"],
 ["Mint, blush, powder blue, lavender", "Chunri and floral prints", "Clean straight shapes, light lace or pearl trims"],
 ["Standard ladies kameez measurements", "Daaman for straight cut", "Trouser or shalwar as preferred"],
 ["Pre-wash lawn: it shrinks 2–4%.", "Use a straight or slightly A-line cut; let the print be the hero.", "Choose one trim (lace, pearls, or piping) — not all three.", "French seams for fine lawn; lining only in sheer areas.", "Cut sleeves to 3/4 length with a small slit or scalloped edge."],
 ["Lawn", "Voile", "Chiffon dupatta"],
 [("Mint", "#A8D8C3"), ("Blush", "#E8B4B8"), ("Powder blue", "#B0C4DE"), ("Lavender", "#B9A7D6")],
 "Promote 'lawn season' slots early (Feb–Mar); offer quick standard designs at a fixed price for volume.")

trend("trend-statement-sleeves", "Statement sleeves",
 "Bell, balloon and embroidered cuff sleeves give a simple shirt a designer look.",
 "Eid 2027 & formals", "women", 2, ["kameez", "frock_kurti", "ladies_suit"],
 ["Bell sleeve: flares from the elbow", "Balloon sleeve: gathered into a cuff", "Embroidered or laced cuff band 3–4 in"],
 ["Sleeve length", "Bicep and elbow", "Wrist (for balloon cuff)"],
 ["Bell: cut the sleeve fitted to the elbow, then slash and spread 4–8 in at the hem.", "Balloon: add 3–5 in width at the bicep and 2 in length; gather into a 3 in cuff.", "Line sheer sleeves or finish edges with a narrow rolled hem.", "Attach cuff bands with embroidery/lace before setting the sleeve.", "Ease the cap smoothly; big sleeves must still have a clean shoulder."],
 ["Chiffon", "Organza", "Lawn", "Cotton silk"],
 [("Pistachio", "#BEDC9C"), ("Dusty rose", "#C98B8B"), ("Pearl white", "#F2F0EB")],
 "Price sleeves as an add-on design (Rs 300–800 depending on work); customers can choose per order.")

trend("trend-men-soft-colour-kurta", "Men's kurta in soft colours",
 "Moving past plain white: sage, olive, dusty blue, stone and ivory kurtas with clean ban collars and hidden plackets.",
 "Eid ul Fitr 2027", "men", 3, ["kurta_pajama", "shalwar_kameez", "kameez"],
 ["Soft muted colours in wash-and-wear, cotton or karandi", "Clean ban collar 1.25–1.5 in", "Hidden placket, minimal embroidery or tone-on-tone thread work"],
 ["Chest + 5 in ease (regular), + 4 (slim)", "Length 40–42 in", "Shoulder and sleeve", "Neck + 1/2 in for the collar"],
 ["Cut a straight kurta with a straight daaman and side slits 8–10 in.", "Make a hidden placket: buttonholes on an inner strip so no buttons show.", "Use a sharp 1.5 in ban collar with fusing and 1/8 in top-stitch.", "Add side pockets on both sides.", "Optional: tone-on-tone embroidery on the collar and placket only.", "Pair with a straight shalwar or straight trouser in the same colour."],
 ["Wash-and-wear", "Cotton", "Karandi (winter)", "Boski"],
 [("Sage green", "#9CAF88"), ("Olive", "#708238"), ("Dusty blue", "#7A9CB8"), ("Stone", "#C9C0B0"), ("Ivory", "#F4EFE1")],
 "Show a colour swatch card at the counter; offer 'Eid ready by 20 Ramadan' slots at a premium.")

trend("trend-open-waistcoat-prince-coat", "Open waistcoat and prince coat layering",
 "Young men wear the waistcoat or prince coat open over a soft kurta; embroidered or jamawar waistcoats for mehndi.",
 "Wedding season 2026–27 & Eid", "men", 3, ["waistcoat", "nehru_jacket", "sherwani", "kurta_pajama"],
 ["Waistcoat slightly longer (26–27 in) and worn open", "Prince coat: knee-length, band collar, worn over kurta", "Textured fabrics: jamawar, tweed-look, raw silk"],
 ["Chest over the kurta + 3–4 in (waistcoat), + 4–5 in (prince coat)", "Back length: waistcoat 25–27 in, prince coat 40–44 in", "Shoulder and sleeve (prince coat)"],
 ["Cut the waistcoat with a slightly longer front (straight hem, no point) so it looks good open.", "Finish the inside neatly — it is seen when open: full lining and bound seams.", "Prince coat: cut like a sherwani but shorter and lighter, 1.5 in band collar, 6–7 buttons.", "Fuse the fronts fully so they hang straight when open.", "Use contrast lining or piping as a visible detail.", "Do a basted trial for the prince coat shoulders."],
 ["Jamawar", "Raw silk", "Tweed-look suiting", "Velvet (winter)"],
 [("Charcoal", "#36454F"), ("Navy", "#1F2A44"), ("Maroon", "#6D1A36"), ("Beige", "#D8C3A5")],
 "Sell kurta + waistcoat as a package; offer a matching kids waistcoat as 'father & son'.")

trend("trend-modern-shalwar-kameez-men", "Modern men's shalwar kameez cut",
 "Slightly shorter kameez, cleaner shoulders and a straighter, less baggy shalwar or trouser-shalwar.",
 "All of 2027", "men", 2, ["shalwar_kameez", "kameez", "shalwar"],
 ["Kameez 38–40 in", "Shalwar straighter, paincha 8–9 in, smaller kali", "Round or straight daaman with neat slits"],
 ["Chest + 4–5 in", "Length 38–40 in", "Shalwar paincha 8–9 in", "Aasan smaller (10 in) for a cleaner leg"],
 ["Reduce the kameez length by 2 in versus a classic cut.", "Take 1/2 in off the side seam at the waist for a slight shape.", "Cut the shalwar with a smaller kali and straighter leg.", "Keep a small aasan for comfort when sitting.", "Use a shirt collar or ban collar as the customer prefers."],
 ["Wash-and-wear", "Cotton", "Latha"],
 [("White", "#FFFFFF"), ("Grey", "#9E9E9E"), ("Navy", "#1F2A44"), ("Sand", "#C2B280")],
 "Keep the classic and modern cut as two named options in your rate card.")

trend("trend-pleated-wide-trousers", "Pleated and straighter-leg trousers",
 "Office and formal trousers move away from skinny: single pleats and straight or slightly wide legs.",
 "2027 office & formal wear", "men", 2, ["dress_pant", "trousers", "two_piece_suit"],
 ["One or two forward pleats", "Straight leg, bottom 8.5–9.5 in (men)", "Higher rise, sits at the natural waist"],
 ["Waist (natural waist)", "Hip + 3 in ease", "Thigh + 2.5–3 in", "Bottom 8.5–9.5 in"],
 ["Draft the trouser block with a slightly higher rise (+1 in).", "Add 1–1.25 in per pleat at the front waist; pleats face the pocket.", "Draw a straight leg from the knee to the hem (no taper).", "Press the pleat into a sharp crease line down to the hem.", "Finish with a 1.5 in hem or a 1.5 in turn-up (cuff) for a classic look."],
 ["Wool-blend suiting", "Cotton twill", "Linen (summer)"],
 [("Charcoal", "#36454F"), ("Taupe", "#8B8589"), ("Navy", "#1F2A44"), ("Olive", "#708238")],
 "Ask every suit customer 'pleated or flat front?' — it shows expertise and you can price pleats slightly higher.")

trend("trend-soft-tailored-suit", "Softer tailored suits",
 "Less padding, natural shoulders and a slightly relaxed fit — comfortable for weddings and office.",
 "2027 wedding & office", "men", 2, ["two_piece_suit", "three_piece_suit", "blazer"],
 ["Light or no shoulder pad", "Slightly longer coat", "Wider lapels and straighter trousers"],
 ["Chest + 4–5 in ease", "Natural shoulder width (no extension)", "Coat length to cover the seat", "Trouser as pleated/straight trend"],
 ["Use a thin shoulder pad (1/4 in) or only a sleeve head.", "Use lighter canvas/fusing so the front drapes softly.", "Widen the lapel by 1/4–1/2 in at the notch.", "Keep the sleeve slightly wider at the cuff (6 in).", "Do a basted trial to set the natural shoulder correctly."],
 ["Wool-blend", "Linen-blend (summer)", "Textured suiting"],
 [("Navy", "#1F2A44"), ("Mid grey", "#7D7D7D"), ("Brown", "#6F4E37"), ("Cream", "#F3E9D2")],
 "Offer a 'wedding suit package' with a matching waistcoat (3-piece) at a set price.")

trend("trend-camp-collar-summer-shirts", "Camp collar summer shirts",
 "Boxy short-sleeve shirts with an open camp collar in linen-look cotton — a young men's summer favourite.",
 "Summer 2027", "men", 2, ["casual_shirt"],
 ["Open one-piece collar, no stand", "Boxy fit, straight hem, untucked", "Prints, stripes or plain linen-look"],
 ["Chest + 6 in ease", "Length 28–29 in", "Short sleeve 9–10 in", "Bicep + 2 in"],
 ["Cut fronts with a 3 in grown-on facing.", "Make the camp collar in one piece and attach between body and facing.", "Keep the hem straight with 3–4 in side vents.", "Short sleeves with a 1.25 in turn-up.", "Use flat-felled or neat overlock seams — the shirt is often worn open."],
 ["Linen-blend", "Cotton", "Viscose"],
 [("Sand", "#C2B280"), ("Sky blue", "#87CEEB"), ("Olive", "#708238"), ("White", "#FFFFFF")],
 "Keep a sample shirt hanging — young customers order after seeing the fit.")

trend("trend-kids-mini-me", "Kids mini-me and matching family outfits",
 "Matching father-son kurta & waistcoat and mother-daughter frocks for Eid and weddings.",
 "Eid 2027 & weddings", "kids", 3, ["kids_shalwar_kameez", "kids_frock", "waistcoat"],
 ["Same fabric and trim as the parent's outfit", "Kids waistcoat over kurta", "Tiered or gathered frocks with soft lining"],
 ["Kids chest + 2 in growth ease", "Length plus 1.5 in extra hem", "Elastic waist for shalwar/pants"],
 ["Buy enough cloth for parent + child at once so colour matches.", "Use the same collar, placket and trim as the parent's piece.", "Soft cotton lining inside; no scratchy net on the skin.", "Elastic waist, no drawstrings for small kids.", "Leave extra hem and sleeve to let down."],
 ["Cotton", "Raw silk", "Jamawar (waistcoat)", "Lawn"],
 [("Mint", "#A8D8C3"), ("Mustard", "#D4A017"), ("Maroon", "#6D1A36"), ("Ivory", "#F4EFE1")],
 "Offer a family bundle price (parent + kids) — one of the easiest upsells in the Eid rush.")

trend("trend-tiered-a-line-dress", "Tiered and A-line dresses",
 "Long A-line and tiered dresses/frocks — eastern prints or plain — for girls and women's casual and party wear.",
 "Spring/Summer 2027", "women", 2, ["frock_kurti", "kids_frock", "anarkali"],
 ["2–3 tiers or a long A-line", "Square or V-neck, puff or 3/4 sleeves", "Waist tie or elastic"],
 ["Chest + 3 in, waist + 2 in", "Total length and tier heights", "Sleeve type and length"],
 ["Cut a fitted bodice (lined).", "Tier widths: each tier 1.5× the one above.", "Gather each tier evenly with two rows of long stitches.", "Join tiers with overlock and top-stitch flat.", "Hang 24 hours before levelling the hem."],
 ["Lawn", "Cotton voile", "Viscose", "Chiffon"],
 [("Coral", "#F08060"), ("Sky blue", "#87CEEB"), ("Butter yellow", "#F3E5AB"), ("White", "#FFFFFF")],
 "Easy to make in volume — offer a fixed 'dress price' for standard sizes.")
