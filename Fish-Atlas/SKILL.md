---
name: fish-atlas
description: Create and archive 3:4 fish-atlas posters in either the preserved vintage style or the cute, species-feature-led technical-drawing style. Use when generating fish illustrations, laying out bilingual species posters, or organizing artwork into a reusable collection.
---

# 鱼图志 · Fish Atlas

用于持续制作并管理鱼类图鉴。每张海报使用可复用网页模板：图像素材提供鱼体，代码负责背景、3:4 画布、字体、排版与导出。保留完整、非破坏式的单篇归档。默认不生成或归档小红书文案，文案由用户自行控制。

## Dependencies and portability

- Invoke this Skill directly with `$fish-atlas`; it does not require another user-installed Skill.
- AI fish artwork comes from the image-generation tool available in the current Codex session (use `mify_image` when available). The Skill orchestrates the prompt, chroma choice, orientation check, cutout, composition, export and archive; it does not bundle or replace the image model/API. If image generation is unavailable, accept a user-provided fish source image and continue with local composition.
- The HTML template, Alimama fonts, backgrounds and archive helper are bundled in this Skill. To continue a collection on another computer, install/copy the Skill and separately copy the project folder (especially `template/`, `Fish.md`, and species folders).
- PNG export uses a modern browser and local HTTP server; do not open the template via `file://`.
- `scripts/extract-fish-clean.swift` uses Apple CoreGraphics and is macOS-specific. On Windows/Linux, use a compatible chroma-key/background-removal tool and inspect the transparent edges before export.
- Template layout, font, colors, backgrounds and output dimensions are deterministic; exact fish artwork can vary between model versions/computers because generation depends on the image model and prompt interpretation.
- For repeatable artwork, keep the same image model/provider and canonical Style 2 prompt across a series. Record the model and exact prompt in the edition metadata; if the other computer resolves a different model, disclose that before generating instead of silently switching.

## Standard workflow

1. First clarify the output mode: **single** (one standalone fish poster) or **collection** (a themed multi-episode series). Do not silently choose collection mode. For collection mode, confirm the theme name, source/scope, planned item list or range, release order, and whether the user wants to generate items one by one before making the final progress/lighting board.
2. Select the complete visual style bundle before generating fish art. Style choice controls the illustration treatment, background, layout, and typography together; do not mix assets across bundles.
3. Read `references/production-workflow.md` before making a poster. Use the bundled `assets/template/` and preserve its layout system.
4. Ask only for missing details that block a useful result. Infer the English species name where unambiguous. Include the selected visual style and fish-size percentage in the final summary; default fish size is 110% for Style 1 and 100% for Style 2.
5. Generate, cut out, orient, compose, export and archive as described in the production workflow.
6. Read the project-root `Fish.md` before generating. One fish species has one folder named exactly `中文名｜English Name`; do not make another folder for an existing fish. In collection mode, also read the theme record and scope list before generating each episode.
7. Every fish folder contains `原图/`, `抠图/`, `成品/`, and `metadata.json`. Name every file `中文名｜English Name｜必要后缀.ext`. Reuse the single project-root `template/`; never copy a new template into every fish folder.
8. Archive every poster edition with `scripts/create_entry.py`, passing the selected visual style, output mode and, for collection mode, theme slug/name/scope/status. Report any asset not supplied or not retained.
9. Present links to the final poster, cutout and post folder; include the selected visual style, collection state and any factual items still needing review.

## Visual styles

- **Style 1 — vintage fish atlas:** a complete bundle consisting of its own restrained vintage/specimen fish illustration, dark espresso/aged-paper background, centered fish placement, lower bilingual title group, and Alimama DongFang DaKai. Preserve this bundle as-is.
- **Style 2 — expressive hand-drawn graffiti illustration:** the default bundle, consisting of a species-led fish illustration with mature hand-drawn ink/gouache energy, strong black contour, one of three approved light/grid backgrounds, and an upper-fish/lower-information split. Center the complete lower information group as one unit: Chinese name on the left, a vertical divider next, and three left-aligned lines on the right (English name, English supplemental information, Chinese supplemental information). Keep the fish recognizable and characterful, not childish, chibi, photographic, or textbook-realistic.
- Never take a fish illustration generated for one style and place it directly into the other style's poster as if it matched. If switching styles, use the old art only as a species/shape reference and generate a fresh fish illustration in the target style. Match the selected style in generated-art, cutout, background, and poster archive assets.
- For Style 2, the bundled pink-salmon illustration is an approved **style-only reference** for confident ink boundaries, hand-drawn character, and expressive painted fills. State explicitly that its species, anatomy, proportions, and markings must not be copied. Use the canonical recipe in `references/production-workflow.md` and prioritize the new species' defining traits.
- Standardize the expressive hand-drawn direction with the canonical prompt and same model. Require a continuous, unmistakable near-black outer boundary, about 5–6 px at 1024 px image height, with lively black interior lines and controlled hatching. Avoid repetitive dense scale engraving; preserve some painted texture and line rhythm. Because the generated outline is already strong, use extraction with outline `0` by default; inspect the actual cutout and final poster before any extra stroke.
- Style 2 contains exactly four text fields: Chinese name, English name, English supplemental information, and Chinese supplemental information. Keep the full information group in the lower section. Do not add a series number, family label, scientific name, or other copy.
- Style 2 has exactly four bundled background choices: the retained pale-mint technical drawing, a plain white background with a light-gray grid, a banana-yellow background with that grid, and an orange background with that grid. The three grid backgrounds share slightly tightened 112 px spacing and contain no decorative shapes. Keep preview and export backgrounds identical.
- Keep generated imagery text-free. Enter only the four approved fields in code; verify the supplemental information and omit it if unknown rather than inheriting sample values.

## Archive layout

Use the user's explicit project folder when provided (for example `~/Desktop/鱼图志/`). Otherwise use `$HOME/Documents/Codex/fish-atlas-library/`. Each project has one root-level `template/`, `Fish.md`, and `catalog.json`; each fish species has one folder named `中文名｜English Name`:

```text
fish-atlas-library/
├── template/                     # one project-wide, updated in place
├── Fish.md                       # unique Chinese/English fish name index
├── catalog.json                  # edition/assets + collection records
├── 专题/                          # collection theme folders and progress boards
└── 麦穗鱼｜Topmouth Gudgeon/
    ├── 原图/                      # generated source art, never overwritten
    ├── 抠图/                      # final transparent cutout
    ├── 成品/                      # poster and selected background
    └── metadata.json
```

Do not replace/delete earlier editions. If a fish is revisited, create another edition within the same species folder. Keep `Fish.md` and `catalog.json` current. If the current task has a separate user-facing outputs folder, place a shortcut or index there without moving the project archive.

In collection mode, additionally keep `专题/主题名｜theme-slug/collection.json`, an optional `范围清单.md`, and `点亮图/主题名｜点亮图.png`. The board may be generated after individual fish editions are complete; do not require regenerating all fish to update the board.

## Resources

- Production and validation details: `references/production-workflow.md`.
- Bundled HTML composition template: `assets/template/index.html`; a ready-to-open copy is at `poster-studio/index.html`.
- Collision-safe archive and duplicate checks: `scripts/create_entry.py`.
- Cutout helper for suitable flat mattes: `scripts/extract-fish-swift.swift`.
- Preferred solid-chroma plus legacy checkerboard/white/gray matte extraction and defringe: `scripts/extract-fish-clean.swift`.
- Latest approved poster example: `assets/examples/flowerbone-poster-3x4.png`; persistent user archive: `~/Documents/Codex/fish-atlas-library/`.
