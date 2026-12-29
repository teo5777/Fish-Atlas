# 鱼图志 · Fish Atlas

Fish-Atlas is a Codex Skill for creating standardized 3:4 fish-atlas posters and archiving source art, cutouts, backgrounds, and exports.

## Current capabilities

- **Style 1 — vintage atlas:** preserves the existing espresso-paper treatment, restrained specimen look, and lower bilingual title layout.
- **Style 2 — expressive hand-drawn graffiti illustration:** the default. It uses mature ink-and-gouache character, a clear strong black outer contour, and species-specific traits without looking childish or photorealistic.
- **Style bundles stay separate:** each style has its own matching fish-art treatment, background, layout, and font. A Style 1 fish is not reused directly in a Style 2 poster; switching styles requires a fresh target-style fish illustration.
- **Style 2 content and layout:** exactly four fields in a Style 1-like top/bottom split: fish above, information group below. Center the entire lower group with the Chinese name on the left, a vertical divider, and three left-aligned rows on the right: English name, English supplemental information, and Chinese supplemental information. Style 2 fish scale defaults to 100%.
- **Style 2 backgrounds:** retained pale-mint technical drawing, plus plain white, banana-yellow, or orange backgrounds with the same light-gray grid. The three grid backgrounds use 112 px spacing and have no extra decoration.
- **Fonts:** Style 2 uses the bundled `AlimamaShuHeiTi-Bold`; Style 1 retains `AlimamaDongFangDaKai`.
- **Style 2 consistency:** use the pink-salmon art as a style-only reference, not as a species reference. Keep the same image model/provider and shared prompt clauses; extract with `chroma-magenta 64 1 0` so the strong generated black contour is not thickened again.
- **Editable content:** the four approved text fields, fish size/direction, title sizes/colors/gap, and custom background.
- **Standard export:** 1536 × 2048 px (3:4) PNG. Keep generated artwork text-free and add all lettering in the template.
- The default poster workflow does not generate or archive Xiaohongshu copy; the user controls copy separately.

## Install

Requires Node.js / npm. Run:

```bash
npx skills add https://github.com/teo5777/Fish-Atlas --skill Fish-Atlas
```

To install globally for the current user, add `--global`:

```bash
npx skills add https://github.com/teo5777/Fish-Atlas --skill Fish-Atlas --global
```

Invoke the installed Skill in Codex as `$fish-atlas`.

## Use

1. Generate or provide one fish image. Standard orientation is mouth/head left, tail right; the image model should not add text.
2. Use the project-wide `template/` to select Style 1 or Style 2. Style 2 accepts only the Chinese name, English name, English supplemental information, and Chinese supplemental information.
3. From the project root, run `python3 -m http.server 8765` and open `http://127.0.0.1:8765/template/`. Do not use `file://` or PNG export may be blocked by browser security.
4. Keep one root `template/`, one root `Fish.md`, and one folder per fish named `中文名｜English Name`. Use `scripts/create_entry.py` to archive poster assets; only pass social-copy arguments when copy is explicitly requested.

## Requirements

- Codex with an image-generation tool for AI source art; a user-provided image also works.
- Modern browser and Python 3 for local preview/export.
- macOS for the bundled Swift/CoreGraphics chroma extractor. Other systems need a compatible chroma-key tool.

Layout and typography are deterministic; generated fish artwork may vary by image model/version. Verify supplemental information for the current fish rather than inheriting sample text.
