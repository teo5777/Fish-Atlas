# Fish Atlas project workflow

## Runtime dependencies

Use the image-generation tool exposed in the current Codex session (normally `mify_image`) to create the fish-only source; this is a tool dependency, not a second Skill dependency. If unavailable, use a user-provided source image. The web template, font and background assets are bundled. PNG export requires a modern browser and local HTTP serving. The bundled Swift/CoreGraphics chroma extractor is macOS-only; on Windows/Linux choose a compatible local chroma-key/removal implementation, then validate its alpha edge before placing it in the template.

## Output mode selection

At the start of every request, explicitly choose one mode:

- **Single mode**: one standalone fish poster plus its source, cutout, selected background and final image. Do not create a social draft by default.
- **Collection mode**: a named theme with a defined scope, planned item list/count and release order. Confirm whether fish will be generated one by one before the final progress/lighting board. Store the theme under `专题/主题名｜theme-slug/`, with `collection.json`, an optional `范围清单.md`, and a final `点亮图/` image. Individual fish editions still use their normal Chinese-English fish folders and link back to the collection.

If the user mentions a topic but does not define its scope, ask for the theme name and planned range instead of assuming a collection.

## Project setup and repeat use

1. Resolve the project root. Prefer the user-provided folder; for the ongoing collection use `~/Desktop/鱼图志/`.
2. At the project root keep exactly one `template/`, `Fish.md`, and `catalog.json`. If `template/` does not exist, copy the current Skill's `assets/template/` there. If it exists, update that same directory in place when the Skill template changes; do not create per-fish template copies. Preserve project-specific labels, defaults, and settings while merging template improvements.
3. Before generating, read `Fish.md` and `catalog.json`. If the Chinese/English name pair is already present, reuse that fish's folder. Never create a second species folder because of a new post angle or new image variant.
4. Create a new edition inside the existing fish folder when the user requests another version. Keep prior files unchanged unless the user explicitly asks to replace them.

## Fish and direction

- Generate one isolated fish, side profile, mouth/head clearly facing **left**, tail pointing right. State both ends explicitly in the prompt. Use a uniform solid chroma matte, never a checkerboard. Add a crisp thin dark contour, but do not add a poster frame.
- Choose chroma by contrast: cyan for warm red/orange/yellow/gold fish; magenta for olive/green/silver/black fish; blue for pale fish. Do not choose green for green fish.
- Inspect the source orientation before cutting out. If the mouth is on the right, keep the original and horizontally mirror a separate source/cutout before composition. Do not rotate 180 degrees. Inspect again after cutout and after export. Record direction values in metadata.
- Use `scripts/extract-fish-clean.swift` for matching chroma mode. Style 1 keeps the existing invocation, for example `swift "scripts/extract-fish-clean.swift" source.png fish-cutout.png chroma-magenta 32 1`.

## Style selection

- Select the complete style bundle **before generating the fish illustration**. Style determines the fish-art treatment, background, layout, and typography together.
- **Style 1 — vintage fish atlas:** use a matching restrained vintage/specimen fish illustration with the existing espresso/aged-paper visual treatment, centered fish, lower bilingual title composition, and Alimama DongFang DaKai.
- **Style 2 — expressive hand-drawn graffiti illustration (default):** generate a separate fish image with mature ink-and-gouache hand-drawn character. Keep species anatomy recognizable and avoid childish/chibi proportions, photorealism, and textbook specimen rendering. Pair it with one of the three approved backgrounds and an upper-fish/lower-information split. Center the complete lower group as one unit: Chinese name on the left, a vertical divider, then three left-aligned right-side lines (English name, English supplemental information, Chinese supplemental information). Use Alimama ShuHeiTi Bold.
- Never directly reuse a fish illustration generated for the other style as the final fish asset. It may be used as a species/shape reference, but generate a fresh illustration in the selected target style. Do not combine the old fish artwork with the new background/layout or vice versa.
- For Style 2, the bundled pink-salmon illustration is an approved style reference only. It may guide the drawing's confident black boundaries, expressive hand-drawn character, and painted fills, but it must not contribute salmon anatomy, proportions, color bands, or markings to a different species. Tell the image model explicitly to preserve only rendering style and redraw the requested species from verified traits. Keep the same provider/model and shared style clauses through a series; record model/provider and prompt in archive metadata. If another device has a different model configured, disclose that before generating.
- **Canonical Style 2 prompt recipe:** “Use the supplied pink-salmon image only as a reference for drawing style: mature expressive hand-drawn graffiti-like fish illustration, confident black ink contour, energetic but controlled interior strokes, and layered gouache/acrylic-like painted fills. Do not copy the salmon species, anatomy, proportions, pink lateral stripe, fin shapes, or markings. Draw one unmistakable [species/common name], with verified [species-defining body silhouette, head/mouth, fins, markings and palette], full horizontal side profile, head/mouth left and tail right. Avoid childish picture-book art, chibi proportions, photorealism, and textbook specimen realism. Use a continuous, unmistakable near-black (#111111) outer boundary, about 5–6 px at 1024 px image height; allow small hand-drawn width variation without gaps. Use strong black internal contour lines for head, gill cover and fins, slightly finer than the outside edge. Keep the marks bold and purposeful, with a few expressive hatch/brush accents; reduce repeated scale engraving and avoid filling the whole body with dense tiny marks. Keep species palette and distinctive traits accurate. One fish only, centered and fully visible. Flat solid magenta #ff00ff matte edge-to-edge; no checkerboard, gradient, shadow, scene, text, label, frame, splashes, sticker, or extra object.” Replace only the bracketed species details; preserve all shared style clauses.
- Model output is not pixel-deterministic. Use the generated strong black outline as-is by default; for Style 2 extract with `swift "scripts/extract-fish-clean.swift" source.png cutout.png chroma-magenta 64 1 0` (remove matte, defringe, no added stroke). Inspect the cutout and final poster before considering any extra outline. Style 1 keeps the existing command without the final outline argument unless requested.
- For Style 2, keep image generation text-free and use the code template for all text. The content is locked to exactly four fields: Chinese name, English name, English supplemental information, and Chinese supplemental information. Do not add a series number, family label, scientific-name field, caption, or other text. Center the whole group in the lower section with the Chinese name, vertical divider, and left-aligned three-line information column.
- When a user switches styles in the template after uploading art, the app marks the existing illustration invalid for that style and disables export until a fresh target-style illustration is uploaded. The user must not be encouraged to bypass this check.
- Style 2's approved preset list is limited to the retained pale-mint technical drawing, plain white/light-gray grid, banana-yellow/light-gray grid, and orange/light-gray grid. The three plain grids use 112 px spacing and have no decorative shapes. Do not expand the palette or add content fields without user confirmation.
- Style 2 has no taxonomy, scientific-name, series-number, or extra descriptor fields beyond its approved English and Chinese supplemental information. Remove unsupported text instead of carrying sample values across species.

## Composition

- Canvas: 1536×2048 px, 3:4 portrait.
- Canvas stays 1536×2048 px (3:4). Both styles use an upper 75% fish zone and lower 25% information zone. Style 1 keeps its legacy centered bilingual title; Style 2 uses a left Chinese name and a right three-line information group with a rule below it. Fit the target-style fish illustration proportionally; do not crop fins/barbels/tail or distort.
- Fish-size control is a numeric percentage input only, range 50–140 (no slider). The fish zone is the full upper 75% square; Style 1 defaults to 110% and Style 2 to 100%. Preview and export must not clip the fish or bleed into the information area.
- Keep the Style 1 default at 110% and Style 2 default at 100% unless the user explicitly changes it. Record the actual `--fish-size-percent` per edition.
- Style 1 title: lower centered two-line group in Alimama DongFang DaKai. Style 2 information group: center the Chinese name, vertical divider, and left-aligned right column containing English name, English supplement, and Chinese supplement as one unit. Use Alimama ShuHeiTi Bold.
- Provide a numeric Chinese-English title gap in canvas pixels. Series-wide default remains 24 px; preserve the user's chosen value and record `--title-gap-px` in metadata.
- Style 2 has exactly four bundled background presets: `technical-mint.png` for the retained pale-mint technical drawing; `style2-grid-light.svg` for a pure white background; `style2-grid-color.svg` for a banana-yellow background; and `style2-grid-orange.svg` for an orange background. All three plain grid backgrounds share light-gray 112 px spacing and contain no decorative shapes. Style 1 default background remains `espresso-ochre.png`. Keep preview and export backgrounds identical. A user-provided custom background remains allowed.
- Keep the desktop preview sticky and sized to the viewport; on narrow/mobile screens it returns to normal page flow. If a fish appears cut in a screenshot while scrolling controls, distinguish viewport scroll from actual image clipping.
- Open the page through local HTTP, not `file://`: from project root run `python3 -m http.server 8765` and open `http://127.0.0.1:8765/template/`. Browser local-file security can taint canvas and block `toBlob()`; the template shows a specific recovery message and checks canvas readability before encoding.
- Export through template and inspect orientation, alpha fringe, composition, spelling, top/fins/tail boundaries, and 1536×2048 dimensions.

## Naming and project structure

Use the exact convention `中文名｜English Name｜必要后缀.ext`. Example: `鹦嘴鱼｜Parrotfish｜抠图.png`.

```text
鱼图志/
├── template/                         # project-global; do not duplicate per species
├── Fish.md                           # one row per distinct fish; check before generating
├── catalog.json                      # post editions/copy uniqueness
└── 鹦嘴鱼｜Parrotfish/
    ├── 原图/鹦嘴鱼｜Parrotfish｜原图｜edition.png
    ├── 抠图/鹦嘴鱼｜Parrotfish｜抠图｜edition.png
    ├── 成品/鹦嘴鱼｜Parrotfish｜成品｜edition.png
    ├── 成品/鹦嘴鱼｜Parrotfish｜背景｜edition.png
    └── metadata.json
```

`Fish.md` is the human-readable unique-name index. `catalog.json` tracks editions and assets. Keep these current whenever adding a species/edition. Never overwrite existing original art; version suffixes identify new outputs.

## Archive invocation

```sh
python3 "scripts/create_entry.py" \
  --root "$HOME/Desktop/鱼图志" \
  --name-zh '鹦嘴鱼' --name-en 'Parrotfish' \
  --post-slug 'beak-and-reef-colors' \
  --generated-art '/path/to/source.png' \
  --cutout '/path/to/cutout.png' \
  --background '/path/to/selected-background.png' \
  --poster '/path/to/poster-3x4.png' \
  --fish-size-percent 110 \
  --title-gap-px 24 \
  --background-name 'cloud-celadon' \
  --direction-standard mouth-left \
  --direction-flipped
```

The script creates the global template only when absent, writes/updates one fish-named folder, uses Chinese-English filenames, appends a version rather than replacing old files, and updates `Fish.md`/`catalog.json`. Pass `--visual-style style2-cute` for the default bundle or `--visual-style style1-vintage` for the preserved vintage bundle. Save the exact generation prompt in `--prompt`, and pass `--image-model` / `--image-provider` when known. Its CLI retains optional headline, angle, and social-copy arguments for user-directed archive cases, but the standard workflow does not create or request them. It must not snapshot/copy the global template into every fish folder.
