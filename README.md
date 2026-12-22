# 鱼图志 · Fish Atlas

Fish-Atlas 是一个 Codex Skill，用统一模板制作 3:4 复古鱼类图鉴海报，并整理原图、抠图、成品和小红书文案。

## 安装

需要 Node.js / npm，并在终端运行：

```bash
npx skills add https://github.com/teo5777/Fish-Atlas --skill Fish-Atlas
```

若要安装为当前用户全局可用，可添加 `--global`：

```bash
npx skills add https://github.com/teo5777/Fish-Atlas --skill Fish-Atlas --global
```

安装后在 Codex 中调用：`$fish-atlas`。

## 使用与文件结构

- 项目根目录共用一个 `template/`，另有鱼种索引 `Fish.md` 和版本目录 `catalog.json`。
- 每种鱼一个 `中文名｜English Name/` 文件夹，包含 `原图/`、`抠图/`、`成品/`、`文案/` 和 `metadata.json`。
- 鱼嘴默认朝左；鱼体大小默认 110%，可输入 50–140%；中英文字号默认 120/50 px，行距默认 24 px。
- 从项目根目录运行 `python3 -m http.server 8765`，再打开 `http://127.0.0.1:8765/template/`。不要用 `file://` 打开，否则浏览器可能阻止 PNG 导出。

## 依赖

图片生成使用当前 Codex 会话提供的图片工具；也可以上传自己的鱼图。排版导出需要现代浏览器和 Python 3。内置 Swift/CoreGraphics 抠图脚本适用于 macOS；其他系统需使用兼容的 chroma-key 工具。
