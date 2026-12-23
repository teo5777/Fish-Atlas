# Fish Atlas project workflow

## Runtime dependencies

Use the image-generation tool exposed in the current Codex session (normally `mify_image`) to create the fish-only source; this is a tool dependency, not a second Skill dependency. If unavailable, use a user-provided source image. The web template, font and background assets are bundled. PNG export requires a modern browser and local HTTP serving. The bundled Swift/CoreGraphics chroma extractor is macOS-only; on Windows/Linux choose a compatible local chroma-key/removal implementation, then validate its alpha edge before placing it in the template.

## Output mode selection

At the start of every request, explicitly choose one mode:

- **Single mode**: one standalone fish poster plus its source, cutout, background, final image and social draft.
- **Collection mode**: a named theme with a defined scope, planned item list/count and release order. Confirm whether fish will be generated one by one before the final progress/lighting board. Store the theme under `专题/主题名｜theme-slug/`, with `collection.json`, an optional `范围清单.md`, and a final `点亮图/` image. Individual fish editions still use their normal Chinese-English fish folders and link back to the collection.

If the user mentions a topic but does not define its scope, ask for the theme name and planned range instead of assuming a collection.

## Project setup and repeat use

1. Resolve the project root. Prefer the user-provided folder; for the ongoing collection use `~/Desktop/鱼图志/`.
2. At the project root keep exactly one `template/`, `Fish.md`, and `catalog.json`. If `template/` does not exist, copy the current Skill's `assets/template/` there. If it exists, update that same directory in place when the Skill template changes; do not create per-fish template copies. Preserve project-specific labels, defaults, and settings while merging template improvements.
3. Before generating, read `Fish.md` and `catalog.json`. If the Chinese/English name pair is already present, reuse that fish's folder. Never create a second species folder because of a new post angle or new image variant.
4. Create a new post edition inside the existing fish folder only when there is a distinct angle/copy. Keep prior files unchanged unless the user explicitly asks to replace them.

## Fish and direction

- Generate one isolated fish, side profile, mouth/head clearly facing **left**, tail pointing right. State both ends explicitly in the prompt. Use a uniform solid chroma matte, never a checkerboard. Add a crisp thin dark contour, but do not add a poster frame.
- Choose chroma by contrast: cyan for warm red/orange/yellow/gold fish; magenta for olive/green/silver/black fish; blue for pale fish. Do not choose green for green fish.
- Inspect the source orientation before cutting out. If the mouth is on the right, keep the original and horizontally mirror a separate source/cutout before composition. Do not rotate 180 degrees. Inspect again after cutout and after export. Record direction values in metadata.
- Use `scripts/extract-fish-clean.swift` for matching chroma mode. Example: `swift "scripts/extract-fish-clean.swift" source.png fish-cutout.png chroma-magenta 32 1`.

## Composition

- Canvas: 1536×2048 px, 3:4 portrait.
- Upper 75%: center fish in the fixed centered square maximum. Fit proportionally; do not crop fins/barbels/tail or distort.
- Fish-size control is a numeric percentage input only, range 50–140 (no slider). The fish zone is the full upper 75% square; the series-wide default is 110%, and 140 fits within that zone with a small safety margin. Preview and export must not clip the fish or bleed into the title area.
- Keep the series-wide default at 110% unless the user explicitly changes it. Record the actual `--fish-size-percent` per edition.
- Lower 25%: centered two-line title group; Chinese and English in the bundled Alimama DongFang DaKai.
- Provide a numeric Chinese-English title gap in canvas pixels. Series-wide default remains 24 px; preserve the user's chosen value and record `--title-gap-px` in metadata.
- Keep the current requested title defaults, colors, and background choice. Background options include the original three plus five Chinese-pattern presets: 祥云青灰, 回纹朱红, 荷花松绿, 梅花紫, 窗棂金棕. User-uploaded backgrounds are also allowed. Preview and export must use the same background.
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
    ├── 文案/鹦嘴鱼｜Parrotfish｜小红书文案｜edition.md
    └── metadata.json
```

`Fish.md` is the human-readable unique-name index. `catalog.json` checks editions, headlines, angles, and exact copy. Keep these current whenever adding a species/edition. Never overwrite existing original art; version suffixes identify new outputs.

## Archive invocation

```sh
python3 "scripts/create_entry.py" \
  --root "$HOME/Desktop/鱼图志" \
  --name-zh '鹦嘴鱼' --name-en 'Parrotfish' \
  --post-slug 'beak-and-reef-colors' \
  --headline '鹦嘴鱼｜嘴部形态与珊瑚礁色彩' \
  --angle '从喙状嘴部和鳞片色彩观察形态识别' \
  --social-copy-file '/path/to/post-draft.md' \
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

The script creates the global template only when absent, writes/updates one fish-named folder, uses Chinese-English filenames, appends a version rather than replacing old files, and updates `Fish.md`/`catalog.json`. It rejects duplicate edition slug, headline, angle, or exact copy. It must not snapshot/copy the global template into every fish folder.
