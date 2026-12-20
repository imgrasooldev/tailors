# Guide content & drawing generators

Python scripts that produce the offline guide in `assets/guide/`. Run them
from this folder with Python 3 (`python -I <script>`), in this order, when
the season content changes:

1. `guide/build_en.py`, then `guide/build_ur.py` → `guide_en.json`,
   `guide_ur.json` (lessons, trends, classic designs, tips; ids must match).
2. `art/master.py` → `art/lesson-*.svg`, `art/step-*.svg`, and writes the
   `coverCaption` / `imageCaption` fields back into both guide files
   (safe to re-run; run it again after step 1).
3. `flats/designs.py` → `art/flat-<trend id>.svg`.
4. `dict/gen_svg.py`, `dict/gen_json.py`, `dict/validate.py` →
   `art/dict-*.svg`, `art/measure-*.svg`, `dictionary_{en,ur}.json`.

Paths inside the scripts may point at the folder they were first written in;
adjust the output folder to `../../assets/guide` before running. Drawings
follow `assets/guide/art/STYLE.md`. Review with
`ART_FILTER=<prefix> flutter test test/art --run-skipped --update-goldens`.
