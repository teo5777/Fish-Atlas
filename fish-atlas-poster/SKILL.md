---
name: fish-atlas-poster
description: Create and archive a consistent 3:4 vintage fish-atlas poster series for social publishing. Use when generating fish illustration posters, laying out a fish/species name in the standard template, or organizing fish artwork and per-post copy into a reusable collection.
---

# 鱼图志 · Fish Atlas

用于持续制作并管理小红书复古鱼类图鉴。Each poster uses a repeatable web-template composition: AI/art source supplies only the fish illustration; code controls the background, fixed 3:4 canvas, typography, spacing, and export. Keep a complete, non-destructive archive for each social post edition.

## Dependencies and portability

- Invoke this Skill directly with `$fish-atlas-poster`; it does not require another user-installed Skill.
- AI fish artwork comes from the image-generation tool available in the current Codex session (use `mify_image` when available). The Skill orchestrates the prompt, chroma choice, orientation check, cutout, composition, export and archive; it does not bundle or replace the image model/API. If image generation is unavailable, accept a user-provided fish source image and continue with local composition.
- The HTML template, Alimama font, backgrounds and archive helper are bundled in this Skill. To continue a collection on another computer, install/copy the Skill and separately copy the project folder (especially `template/`, `Fish.md`, and species folders).
- PNG export uses a modern browser and local HTTP server; do not open the template via `file://`.
- `scripts/extract-fish-clean.swift` uses Apple CoreGraphics and is macOS-specific. On Windows/Linux, use a compatible chroma-key/background-removal tool and inspect the transparent edges before export.
- Template layout, font, colors, backgrounds and output dimensions are deterministic; exact fish artwork can vary between model versions/computers because generation depends on the image model and prompt interpretation.

## Standard workflow

1. Read `references/production-workflow.md` before making a poster. Use the bundled `assets/template/` and preserve its layout system.
2. Ask only for missing details that block a useful result. Infer English species name where unambiguous; create a distinctive post angle/title and caption draft, but label factual claims as drafts and verify species facts before presenting them as authoritative. Include the chosen fish-size percentage in final summary; the series-wide default is 110%.
3. Create a fish-only illustration asset with a deliberately crisp, dark contour (a very thin charcoal/ink outline is preferred) and a **uniform solid chroma matte**, not a checkerboard. The matte is intentionally opaque and exists only to make segmentation reliable; it is not transparency. **Direction standard: the fish mouth/beak must face left from the viewer's perspective.** Put “mouth/head on the left, tail on the right” in the generation prompt. After generation, inspect the source before cutting; if the mouth faces right, horizontally flip the source/cutout before composing. The flip must happen before final export and must be recorded in metadata. Use a prompt such as: “one fish only, centered side profile, head and mouth clearly on the left, tail extending to the right, clean thin charcoal contour, flat solid chroma-key background, no checkerboard, no shadow, no gradient, no floor, no text.” Choose the matte to contrast with the fish: `chroma-cyan` (`#00FFFF`) for warm red/orange/yellow/gold fish; `chroma-magenta` (`#FF00FF`) for olive/green/silver/black fish; `chroma-blue` (`#0066FF`) for pale fish when cyan would overlap; avoid `chroma-green` for green fish. Use `scripts/extract-fish-clean.swift` with the matching chroma mode; it flood-fills the exterior, keeps the largest foreground component, removes isolated matte specks and applies a restrained edge-defringe pass. Inspect edges, fins, pale markings, holes and barbels; if the result has visible residue or lost detail, retry with a better source / dedicated segmentation or retain source and transparently disclose limitations. Never overwrite source art.
4. Compose with the project-wide HTML template, copied into a new project's root `template/` only once and updated in place when the Skill changes. Open the template over local HTTP (`python3 -m http.server 8765` from the project root; use `http://127.0.0.1:8765/template/`), never by double-clicking an HTML file with a `file://` URL, because local-file security can taint canvas and block PNG export. The exporter checks canvas readability before encoding; locally uploaded fish/background files are read as data URLs to avoid tainting. Default canvas is 1536×2048 (3:4); the fish is centered in the full upper 75% square. Fish size is a direct numeric percentage input only (no slider), safe range 50–140%; the series-wide default is 110%. The 140% maximum is computed to stay within the upper zone with a small safety margin. On desktop keep the preview sticky and sized to the viewport so it remains fully visible while editing lower controls; on narrow/mobile layouts return it to normal flow. Distinguish viewport scrolling from actual artwork clipping, and verify the exported PNG separately. The template includes a direction check/control; keep the fish mouth on the left by default and flip horizontally when needed. The lower 25% contains the Chinese and English names as a centered two-line group. Their separation is controlled by a direct numeric line-gap field in canvas pixels (series default 24 px; preserve this value unless the user later changes it). Use the bundled Alimama DongFang DaKai font for both languages. Preserve the user's chosen values when editing an existing design. Default title sizes are Chinese 120 px and English 50 px; both remain editable in the page. Colors are also editable. The template includes eight curated background presets plus custom background upload. Use the selected background in both preview and export. Export a PNG and confirm its pixel dimensions.
5. Read the project-root `Fish.md` before generating. One fish species has one folder named exactly `中文名｜English Name`; do not make another folder for an existing fish. If the name is already registered, reuse that folder, append an edition, and do not regenerate/replace existing images unless explicitly requested. Choose a genuinely new post angle/headline/copy and check the existing `catalog.json` and drafts. Avoid duplicate headlines, angles and exact social copy.
6. Every fish folder contains `原图/`, `抠图/`, `成品/`, `文案/`, and `metadata.json`. Name every file `中文名｜English Name｜必要后缀.ext`. Reuse the single project-root `template/`; never copy a new template into every fish folder. When the Skill template receives an update, update the project's global template in place while preserving project-specific defaults/content.
7. Archive every edition with `scripts/create_entry.py`, passing the generated source art, cutout, selected background, final poster, prompt, headline, angle, source-art note, direction and fish-size percentage. Report any asset not supplied or not retained.
7. Present links to the final poster, cutout and post folder; include the copy draft and state any factual items still needing review before publishing.

## Archive layout

Use the user's explicit project folder when provided (for example `~/Desktop/鱼图志/`). Otherwise use `$HOME/Documents/Codex/fish-atlas-library/`. Each project has one root-level `template/`, `Fish.md`, and `catalog.json`; each fish species has one folder named `中文名｜English Name`:

```text
fish-atlas-library/
├── template/                     # one project-wide, updated in place
├── Fish.md                       # unique Chinese/English fish name index
├── catalog.json                  # edition/headline/copy de-duplication
└── 麦穗鱼｜Topmouth Gudgeon/
    ├── 原图/                      # generated source art, never overwritten
    ├── 抠图/                      # final transparent cutout
    ├── 成品/                      # poster and selected background
    ├── 文案/                      # per-edition Xiaohongshu draft
    └── metadata.json
```

Do not replace/delete earlier editions. If a fish is revisited, create another edition within the same species folder. Keep `Fish.md` and `catalog.json` current. If the current task has a separate user-facing outputs folder, place a shortcut or index there without moving the project archive.

## Resources

- Production and validation details: `references/production-workflow.md`.
- Bundled HTML composition template: `assets/template/index.html`; a ready-to-open copy is at `poster-studio/index.html`.
- Collision-safe archive and duplicate checks: `scripts/create_entry.py`.
- Cutout helper for suitable flat mattes: `scripts/extract-fish-swift.swift`.
- Preferred solid-chroma plus legacy checkerboard/white/gray matte extraction and defringe: `scripts/extract-fish-clean.swift`.
- Current project snapshots: `assets/examples/`; persistent user archive: `~/Documents/Codex/fish-atlas-library/`.
