# Guide content (offline)

`guide_en.json` and `guide_ur.json` ship inside the app; the Guide feature
reads the file for the app language (falls back to English). Both files use
the same ids. Update them with each app release (new season = new trends).

```jsonc
{
  "version": 1,
  "updated": "2026-12",                 // shown as "Updated Dec 2026"
  "season": { "title": "...", "subtitle": "..." },
  "categories": [ { "id": "basics", "title": "...", "summary": "..." } ],
  "lessons": [{
    "id": "measure-shalwar-kameez",
    "category": "basics",               // a categories[].id
    "title": "...", "summary": "...",
    "level": "beginner",                // beginner | intermediate | advanced
    "minutes": 15,                      // reading/practice time
    "garments": ["shalwar_kameez"],     // garment catalog keys (may be empty)
    "tools": ["Measuring tape", "..."],
    "steps": [ { "title": "...", "body": "...", "tip": "optional" } ],
    "mistakes": ["..."],                // common mistakes to avoid
    "proTips": ["..."]
  }],
  "trends": [{
    "id": "trend-...",
    "kind": "trend",                   // "trend" (new/upcoming) | "classic" (evergreen design); missing = "trend"
    "title": "...", "summary": "...",
    "when": "Eid ul Fitr 2027",         // season / occasion
    "audience": "women",                // men | women | kids | all
    "heat": 3,                          // 1..3 how hot the trend is
    "garments": ["kameez"],
    "details": ["what the look is"],
    "measurements": ["which measurements matter + ease (inches)"],  // optional, 3–6 items
    "stitching": ["how to cut/stitch it, 5–8 steps"],
    "fabrics": ["..."],
    "colors": [ { "name": "Sage green", "hex": "#9CAF88" } ],
    "businessTip": "how to sell / price it"
  }],
  "tips": ["short daily tip", "..."]
}
```
