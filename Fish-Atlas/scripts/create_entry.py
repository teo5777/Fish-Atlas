#!/usr/bin/env python3
"""Create or update one Chinese-English fish folder in a project-wide atlas."""
from __future__ import annotations
import argparse
import json
import os
import re
import shutil
import sys
from datetime import datetime
from pathlib import Path


def slug(value: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", value.casefold()).strip("-") or "fish"


def copy_file(source: str | None, destination: Path) -> str:
    if not source:
        return ""
    src = Path(source).expanduser().resolve()
    if not src.is_file():
        raise FileNotFoundError(f"Asset not found: {src}")
    destination.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, destination)
    return destination.name


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    project_default = os.environ.get("FISH_ATLAS_PROJECT", str(Path.home() / "Documents/Codex/fish-atlas-library"))
    parser.add_argument("--root", default=project_default, help="Project root; contains one global template/ and Fish.md (default: FISH_ATLAS_PROJECT or ~/Documents/Codex/fish-atlas-library/)")
    parser.add_argument("--mode", choices=["single", "collection"], default="single", help="single poster or collection edition")
    parser.add_argument("--collection-slug", default="")
    parser.add_argument("--collection-name", default="")
    parser.add_argument("--collection-scope", default="")
    parser.add_argument("--collection-items-file", help="Markdown/JSON file listing the planned collection scope")
    parser.add_argument("--collection-board", help="Current collection progress/lighting-board image")
    parser.add_argument("--collection-status", choices=["planned", "in-progress", "complete"], default="in-progress")
    parser.add_argument("--template", help="Optional template directory to merge into the project-wide template")
    parser.add_argument("--name-zh", required=True)
    parser.add_argument("--name-en", required=True)
    parser.add_argument("--post-slug", default="first-edition")
    parser.add_argument("--visual-style", choices=["style1-vintage", "style2-cute"], default="style2-cute", help="Matched fish-art, layout, font and background bundle")
    parser.add_argument("--image-model", default="", help="Image model used for source art")
    parser.add_argument("--image-provider", default="", help="Image generation provider used for source art")
    parser.add_argument("--headline", default="")
    parser.add_argument("--angle", default="")
    parser.add_argument("--prompt", default="")
    parser.add_argument("--social-copy", default="")
    parser.add_argument("--social-copy-file")
    parser.add_argument("--generated-art")
    parser.add_argument("--source-art-note", default="No separate source-art note was provided.")
    parser.add_argument("--direction-standard", default="mouth-left", choices=["mouth-left"])
    parser.add_argument("--direction-flipped", action="store_true")
    parser.add_argument("--cutout")
    parser.add_argument("--background")
    parser.add_argument("--poster")
    parser.add_argument("--fish-size-percent", type=int)
    parser.add_argument("--title-gap-px", type=int, default=24)
    parser.add_argument("--background-name", default="")
    args = parser.parse_args()
    if args.fish_size_percent is None:
        args.fish_size_percent = 110 if args.visual_style == "style1-vintage" else 100
    if args.mode == "collection" and not (args.collection_slug and args.collection_name and args.collection_scope):
        parser.error("collection mode requires --collection-slug, --collection-name and --collection-scope.")
    if not 50 <= args.fish_size_percent <= 140:
        parser.error("--fish-size-percent must be between 50 and 140.")
    if not 0 <= args.title_gap_px <= 120:
        parser.error("--title-gap-px must be between 0 and 120.")

    social = args.social_copy.strip()
    if args.social_copy_file:
        social_file = Path(args.social_copy_file).expanduser().resolve()
        if not social_file.is_file():
            parser.error(f"Social copy file not found: {social_file}")
        social = social_file.read_text(encoding="utf-8").strip()
    root = Path(args.root).expanduser().resolve()
    root.mkdir(parents=True, exist_ok=True)
    catalog_path = root / "catalog.json"
    catalog = json.loads(catalog_path.read_text(encoding="utf-8")) if catalog_path.exists() else {"fish": [], "collections": []}
    catalog.setdefault("fish", [])
    catalog.setdefault("collections", [])
    collection_dir = None
    collection_record = None
    if args.mode == "collection":
        collection_dir = root / "专题" / f"{args.collection_name}｜{args.collection_slug}"
        collection_dir.mkdir(parents=True, exist_ok=True)
        (collection_dir / "点亮图").mkdir(exist_ok=True)
        collection_record = {
            "slug": args.collection_slug,
            "name": args.collection_name,
            "scope": args.collection_scope,
            "status": args.collection_status,
            "updated_at": datetime.now().astimezone().isoformat(timespec="seconds"),
        }
        if args.collection_items_file:
            items_file = Path(args.collection_items_file).expanduser().resolve()
            if not items_file.is_file():
                parser.error(f"Collection items file not found: {items_file}")
            (collection_dir / "范围清单.md").write_text(items_file.read_text(encoding="utf-8"), encoding="utf-8")
            collection_record["scope_file"] = "范围清单.md"
        if args.collection_board:
            board = Path(args.collection_board).expanduser().resolve()
            if not board.is_file():
                parser.error(f"Collection board not found: {board}")
            board_target = collection_dir / "点亮图" / f"{args.collection_name}｜点亮图{board.suffix or '.png'}"
            shutil.copy2(board, board_target)
            collection_record["board"] = str(board_target.relative_to(collection_dir))
        (collection_dir / "collection.json").write_text(json.dumps(collection_record, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        existing_collection = next((item for item in catalog["collections"] if item.get("slug") == args.collection_slug), None)
        if existing_collection:
            existing_collection.update(collection_record)
        else:
            catalog["collections"].append(collection_record)
        catalog_path.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    project_template = root / "template"
    source_template = Path(__file__).resolve().parents[1] / "assets/template"
    if not project_template.exists():
        shutil.copytree(source_template, project_template)
    elif not project_template.is_dir():
        parser.error(f"Project template path is not a directory: {project_template}")
    if args.template:
        template_source = Path(args.template).expanduser().resolve()
        if not template_source.is_dir():
            parser.error(f"Template source is not a directory: {template_source}")
        shutil.copytree(template_source, project_template, dirs_exist_ok=True)

    name_folder = f"{args.name_zh}｜{args.name_en}"
    fish_dir = root / name_folder
    fish_dir.mkdir(exist_ok=True)
    source_dir = fish_dir / "原图"
    cutout_dir = fish_dir / "抠图"
    final_dir = fish_dir / "成品"
    social_dir = fish_dir / "文案"
    for folder in (source_dir, cutout_dir, final_dir):
        folder.mkdir(exist_ok=True)
    if social:
        social_dir.mkdir(exist_ok=True)

    fish_md = root / "Fish.md"
    existing_fish = next((item for item in catalog["fish"] if item["folder"] == name_folder), None)
    if not existing_fish:
        same_name = [item for item in catalog["fish"] if slug(item.get("name_en", "")) == slug(args.name_en)]
        if same_name:
            parser.error(f"English species name already exists under another name: {args.name_en}")
        existing_fish = {"name_zh": args.name_zh, "name_en": args.name_en, "folder": name_folder, "editions": []}
        catalog["fish"].append(existing_fish)

    for edition in existing_fish["editions"]:
        if edition.get("post_slug") == slug(args.post_slug):
            parser.error(f"This fish already has edition slug {args.post_slug!r}; choose another post-slug.")
        if args.headline and edition.get("headline", "").strip().casefold() == args.headline.strip().casefold():
            parser.error(f"This headline already exists for this fish: {args.headline}")
        if social:
            normalized_copy = re.sub(r"\s+", " ", social).strip().casefold()
            previous = re.sub(r"\s+", " ", edition.get("social_copy", "")).strip().casefold()
            if previous and previous == normalized_copy:
                parser.error("This social copy exactly matches an existing edition for this fish.")

    stamp = datetime.now().astimezone().strftime("%Y%m%d-%H%M%S")
    safe_post = slug(args.post_slug)
    edition_prefix = f"{args.name_zh}｜{args.name_en}"
    outputs: dict[str, str] = {}
    try:
        if args.generated_art:
            ext = Path(args.generated_art).suffix or ".png"
            target = source_dir / f"{edition_prefix}｜原图｜{safe_post}{ext}"
            copy_file(args.generated_art, target)
            outputs["generated_art"] = str(target.relative_to(fish_dir))
        if args.cutout:
            ext = Path(args.cutout).suffix or ".png"
            target = cutout_dir / f"{edition_prefix}｜抠图｜{safe_post}{ext}"
            copy_file(args.cutout, target)
            outputs["cutout"] = str(target.relative_to(fish_dir))
        if args.background:
            ext = Path(args.background).suffix or ".png"
            target = final_dir / f"{edition_prefix}｜背景｜{safe_post}{ext}"
            copy_file(args.background, target)
            outputs["background"] = str(target.relative_to(fish_dir))
        if args.poster:
            ext = Path(args.poster).suffix or ".png"
            target = final_dir / f"{edition_prefix}｜海报｜{safe_post}{ext}"
            copy_file(args.poster, target)
            outputs["poster"] = str(target.relative_to(fish_dir))

        edition = {
            "mode": args.mode,
            "post_slug": safe_post,
            "visual_style": args.visual_style,
            "created_at": datetime.now().astimezone().isoformat(timespec="seconds"),
            "prompt": args.prompt,
            "direction_standard": args.direction_standard,
            "direction_flipped": args.direction_flipped,
            "fish_size_percent": args.fish_size_percent,
            "title_gap_px": args.title_gap_px,
            "background_name": args.background_name,
            "source_art_note": args.source_art_note,
            "assets": outputs,
        }
        if args.headline:
            edition["headline"] = args.headline
        if args.angle:
            edition["angle"] = args.angle
        if args.image_model:
            edition["image_model"] = args.image_model
        if args.image_provider:
            edition["image_provider"] = args.image_provider
        if social:
            draft_name = f"{edition_prefix}｜小红书文案｜{safe_post}.md"
            (social_dir / draft_name).write_text(social.rstrip() + "\n", encoding="utf-8")
            edition["social_copy_file"] = str((social_dir / draft_name).relative_to(fish_dir))
            edition["social_copy"] = social
        if collection_record:
            edition["collection"] = collection_record
        existing_fish["editions"].append(edition)
        (fish_dir / "metadata.json").write_text(json.dumps({"name_zh": args.name_zh, "name_en": args.name_en, "folder": name_folder, "editions": existing_fish["editions"]}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        catalog_path.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

        rows = ["# 鱼种登记", "", "本文件是项目鱼种唯一名录。新增鱼之前先查重，名称采用文件夹规范 `中文名｜English Name`。", "", "| 中文名 | English Name | 文件夹 | 已存版本 |", "|---|---|---|---:|"]
        for item in catalog["fish"]:
            rows.append(f"| {item['name_zh']} | {item['name_en']} | `{item['folder']}/` | {len(item['editions'])} |")
        rows += ["", "## 已用名称", ""]
        for item in catalog["fish"]:
            rows.append(f"- **{item['name_zh']}｜{item['name_en']}** — {item['folder']}/")
        fish_md.write_text("\n".join(rows) + "\n", encoding="utf-8")
        print(fish_dir)
        return 0
    except Exception as error:
        print(f"create_entry: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
