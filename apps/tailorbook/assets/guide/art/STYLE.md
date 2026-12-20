# Guide drawings: style guide

Original vector drawings, shown on a white rounded "plate" in light and dark
mode. They must look like one set, like plates in a good pattern book.

## Canvas
| Kind | viewBox | File prefix |
|---|---|---|
| Garment flat (front view) | `0 0 400 500` | `flat-<id>.svg` |
| Body / measuring figure | `0 0 400 500` | `measure-<id>.svg` |
| Pattern draft, construction diagram | `0 0 400 300` | `draft-<id>.svg`, `step-<id>.svg` |
| Visual dictionary item | `0 0 200 200` | `dict-<group>-<id>.svg` |

Keep ~16 units of empty margin. Centre the subject. Transparent background.

## Ink (inline attributes only: no `<style>`, CSS classes, filters,
markers, masks, gradients, `<use>`, external fonts or images)
- Outline: `stroke="#1F3A5F" stroke-width="2.5" stroke-linejoin="round" stroke-linecap="round"`
- Garment fill: `#F3F5F9`; second layer (lining, inner collar, cuff, trouser
  under kameez): `#DCE3EE`; accent piece (embroidery, contrast patti): `#E9D7B4`
- Topstitch / seam lines: `stroke="#6B7A90" stroke-width="1.4" stroke-dasharray="5 4"`
- Fold / centre line: `stroke="#6B7A90" stroke-width="1.2" stroke-dasharray="10 4 2 4"`
- Measurement / cutting lines: brass `stroke="#B8873B" stroke-width="2"`;
  arrowheads drawn as small filled `#B8873B` paths (no markers)
- Buttons: `r="4"` circle, fill `#FFFFFF`, outline stroke 1.5
- Callout badges: circle `r="11" fill="#B8873B"`, then
  `<text x="cx" y="cy+5" font-family="Roboto, Arial, sans-serif" font-size="13" font-weight="700" fill="#FFFFFF" text-anchor="middle">1</text>`
  (no `dominant-baseline`: the renderer ignores it, so offset y by +5).

## Text
No words in drawings (the app is English + Urdu). Only callout numbers
1, 2, 3… and single Latin letters (A, B, C) for points; their meaning is in
the JSON caption in both languages.

## Drawing quality
- Symmetric garments: draw one half and mirror the coordinates exactly.
- Real proportions (adult kameez length ≈ 1.6× chest width at the flat).
- Show construction that matters: collar band, placket, kali panels,
  side slits (chaak), darts, pleats, pocket openings, cuffs, hem curve.
- Smooth curves with cubic Béziers; no jagged polylines.
- Light faint figure under garments is optional: `#EEF1F6`, no outline.

## How the app finds drawings (by file name, no JSON edits needed)
- Trend / design `id` → `flat-<id>.svg` (card thumbnail + hero).
- Lesson `id` → `lesson-<id>.svg` (cover), and step N (1-based) →
  `step-<id>-<N>.svg` (shown under that step).
- Visual dictionary → `dict-<group>-<item>.svg`, measuring charts →
  `measure-<id>.svg`, both listed in `../dictionary_<lang>.json`.
Missing files are simply not shown.

## Review
`ART_FILTER=flat- flutter test test/art --run-skipped --update-goldens`
→ `test/art/out/sheet_<filter>_NN.png` (9 per sheet). Look at every sheet.
