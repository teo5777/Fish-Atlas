# 鱼图志 · Fish Atlas

A Codex Skill for creating standardized 3:4 vintage fish-atlas posters and organizing each species' source image, cutout, final poster, and Xiaohongshu copy.

## Install

Copy the `fish-atlas-poster/` directory into `~/.codex/skills/`. Invoke it in Codex with `$fish-atlas-poster`.

## Use

1. Generate or provide one fish image. The standard is mouth/head facing left, tail facing right, on a solid chroma matte (not a checkerboard).
2. Use the bundled template. Default fish scale is 110%; Chinese/English title sizes are 120/50 px; title gap is 24 px. Fish scale is a direct numeric input (50–140%).
3. From the project root, run `python3 -m http.server 8765`; open `http://127.0.0.1:8765/template/`. Do not use `file://` because browser security can block PNG export.
4. Keep one project-wide `template/`, `Fish.md`, and one `中文名｜English Name/` folder per fish species.

## Dependencies

- AI source art: image-generation tool available in the current Codex session (or provide your own fish image).
- Preview and PNG export: modern browser and Python 3 local HTTP server.
- Bundled chroma extraction script: macOS Swift/CoreGraphics. Other operating systems need a compatible chroma-key tool.

The layout, font, backgrounds, and output size are fixed by the template; generated fish details may vary by image model/version.
