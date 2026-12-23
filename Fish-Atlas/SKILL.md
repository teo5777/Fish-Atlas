---
name: fish-atlas
description: Create and archive a consistent 3:4 vintage fish-atlas poster series for social publishing. Use when generating fish illustration posters, laying out a fish/species name in the standard template, or organizing fish artwork and per-post copy into a reusable collection.
---

# 鱼图志 · Fish Atlas

用于持续制作并管理小红书复古鱼类图鉴。Each poster uses a repeatable web-template composition: AI/art source supplies only the fish illustration; code controls the background, fixed 3:4 canvas, typography, spacing, and export. Keep a complete, non-destructive archive for each social post edition.

## Dependencies and portability

- Invoke this Skill directly with `$fish-atlas`; it does not require another user-installed Skill.
- AI fish artwork comes from the image-generation tool available in the current Codex session (use `mify_image` when available). The Skill orchestrates the prompt, chroma choice, orientation check, cutout, composition, export and archive; it does not bundle or replace the image model/API. If image generation is unavailable, accept a user-provided fish source image and continue with local composition.
- The HTML template, Alimama font, backgrounds and archive helper are bundled in this Skill. To continue a collection on another computer, install/copy the Skill and separately copy the project folder (especially `template/`, `Fish.md`, and species folders).
- PNG export uses a modern browser and local HTTP server; do not open the template via `file://`.
- `scripts/extract-fish-clean.swift` uses Apple CoreGraphics and is macOS-specific. On Windows/Linux, use a compatible chroma-key/background-removal tool and inspect the transparent edges before export.
- Template layout, font, colors, backgrounds and output dimensions are deterministic; exact fish artwork can vary between model versions/computers because generation depends on the image model and prompt interpretation.

## Standard workflow

1. First clarify the output mode: **single** (one standalone fish poster) or **collection** (a themed multi-episode series). Do not silently choose collection mode. For collection mode, confirm the theme name, source/scope, planned item list or range, release order, and whether the user wants to generate items one by one before making the final progress/lighting board.
2. Read `references/production-workflow.md` before making a poster. Use the bundled `assets/template/` and preserve its layout system.
3. Ask only for missing details that block a useful result. Infer English species name where unambiguous; create a distinctive post angle/title and caption draft, but label factual claims as drafts and verify species facts before presenting them as authoritative. Include the chosen fish-size percentage in final summary; the series-wide default is 110%.
4. Generate, cut out, orient, compose, export and archive as described in the production workflow.
5. Read the project-root `Fish.md` before generating. One fish species has one folder named exactly `中文名｜English Name`; do not make another folder for an existing fish. In collection mode, also read the theme record and scope list before generating each episode.
6. Every fish folder contains `原图/`, `抠图/`, `成品/`, `文案/`, and `metadata.json`. Name every file `中文名｜English Name｜必要后缀.ext`. Reuse the single project-root `template/`; never copy a new template into every fish folder.
7. Archive every edition with `scripts/create_entry.py`, passing the output mode and, for collection mode, theme slug/name/scope/status. Report any asset not supplied or not retained.
8. Present links to the final poster, cutout and post folder; include the copy draft, collection state and any factual items still needing review.

## Archive layout

Use the user's explicit project folder when provided (for example `~/Desktop/鱼图志/`). Otherwise use `$HOME/Documents/Codex/fish-atlas-library/`. Each project has one root-level `template/`, `Fish.md`, and `catalog.json`; each fish species has one folder named `中文名｜English Name`:

```text
fish-atlas-library/
├── template/                     # one project-wide, updated in place
├── Fish.md                       # unique Chinese/English fish name index
├── catalog.json                  # edition/headline/copy + collection records
├── 专题/                          # collection theme folders and progress boards
└── 麦穗鱼｜Topmouth Gudgeon/
    ├── 原图/                      # generated source art, never overwritten
    ├── 抠图/                      # final transparent cutout
    ├── 成品/                      # poster and selected background
    ├── 文案/                      # per-edition Xiaohongshu draft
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
- Current project snapshots: `assets/examples/`; persistent user archive: `~/Documents/Codex/fish-atlas-library/`.
