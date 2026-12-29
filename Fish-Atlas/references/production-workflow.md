# 生产与归档流程

## 运行依赖

- 图片生成使用当前 Codex 会话提供的图片工具；也可直接使用用户提供的鱼图。
- 模板、字体、背景和归档脚本随 Skill 提供。PNG 导出需现代浏览器和本地 HTTP 服务，不能通过 `file://` 打开。
- `scripts/extract-fish-clean.swift` 使用 Swift、CoreGraphics 和 ImageIO，仅适用于 macOS。其他系统需使用兼容抠图工具，并检查透明边缘。

## 选择输出模式

- **单篇**：一张海报及其原图、抠图、选用背景和成品；默认不生成社媒文案。
- **系列**：先确认主题、范围、计划鱼种和顺序，再决定是否逐条制作。系列记录放在 `专题/主题名｜theme-slug/`，包含 `collection.json`，可选范围清单和进度图。每条鱼仍归入自己的鱼种目录。
- 用户只提到一个主题但没有说明范围时，先询问主题名称和计划范围，不擅自扩成系列。

## 项目与鱼图

1. 使用用户指定的项目目录；没有指定时使用 `$HOME/Documents/Codex/fish-atlas-library/`。根目录只保留一份 `template/`、`Fish.md` 和 `catalog.json`。
2. 制作前读取 `Fish.md`、`catalog.json`。中英文名已存在时沿用已有鱼种目录；新版本追加文件，不覆盖旧原图或旧成品。
3. 生成一条鱼的完整侧面图，鱼头和鱼嘴朝左、鱼尾朝右，鱼体完整、不带文字和海报边框。用纯色抠图底，不用棋盘格。
4. 按鱼色选择对比明显的底色：红橙黄等暖色鱼用青色，银色、橄榄色或黑色鱼用洋红，浅色鱼可用蓝色。避免绿色鱼配绿色底。
5. 检查鱼头方向。若鱼嘴朝右，水平镜像独立副本后再抠图或排版；不做 180 度旋转。原图保留不变。
6. 使用 `scripts/extract-fish-clean.swift` 去底。Style 2 默认不额外描边，示例命令：

```sh
swift "scripts/extract-fish-clean.swift" source.png cutout.png chroma-magenta 64 1 0
```

暖色鱼按实际底色改用 `chroma-cyan`。检查抠图边缘、鱼鳍、鱼刺和鱼尾是否完整。

## 风格与模板

- 先选完整风格，再生成鱼图。风格一使用复古标本画法、深咖啡旧纸、底部中英标题和阿里妈妈东方大楷。风格二使用成熟手绘墨线与水粉色块、阿里妈妈数黑体。
- 两种风格的鱼图不能直接互换。切换风格时，按目标风格重新生成当前鱼种插画。
- Style 2 可参考模板粉红鲑的线条与上色，不可复制鲑鱼体型、配色、斑纹或鳍形。明确提示模型绘制目标鱼种的特征。
- Style 2 系列沿用同一图片模型和共同画法提示；强调连续、清楚的近黑色外轮廓，内侧墨线略细，排线克制并保留水粉笔触。记录模型和完整提示词到成品元数据。
- 图片生成阶段不生成文字。Style 2 只排中文名、英文名、英文补充信息和中文补充信息；资料未知时留空。不要增加编号、分类、学名或其他文案。
- Style 2 下方信息组按实际内容整体居中：左侧中文名、中间与中文标题行高相当的竖线、右侧三行左对齐信息。背景可选浅薄荷技术图纸、白底浅灰网格、香蕉黄底浅灰网格或橘色底浅灰网格；后三者均为 112 px 间距纯网格，不加装饰。
- 两种风格画布均为 1536 × 2048 px。鱼体保持宽高比，风格一默认 110%，风格二默认 100%；预览中检查鱼体不被裁切或压入文字区。
- 在项目根目录运行 `python3 -m http.server 8765`，打开 `http://127.0.0.1:8765/template/`。在模板中预览并导出 PNG；确认方向、透明边缘、文字、背景和尺寸一致。

## 归档

文件采用 `中文名｜English Name｜必要后缀.ext` 命名。每个鱼种目录包含 `原图/`、`抠图/`、`成品/` 和 `metadata.json`。`Fish.md` 是人类可读的唯一名录，`catalog.json` 记录鱼种、成品版本和系列信息。

示例：

```sh
python3 "Fish-Atlas/scripts/create_entry.py" \
  --root "$HOME/Documents/Codex/fish-atlas-library" \
  --name-zh '海鲈鱼' --name-en 'Japanese Seabass' \
  --post-slug 'style2-showcase' \
  --visual-style style2-cute \
  --image-model 'GPT Image 2' --image-provider 'Mify' \
  --generated-art '/path/to/source.png' \
  --cutout '/path/to/cutout.png' \
  --background '/path/to/background.svg' \
  --poster '/path/to/poster-3x4.png' \
  --fish-size-percent 100 \
  --background-name 'technical-mint' \
  --direction-standard mouth-left
```

`create_entry.py` 可单独接收 `--headline`、`--angle`、`--social-copy`，但默认工作流不生成这些内容。归档后检查命令输出和元数据，确认四类资产路径、风格、背景、鱼体大小与方向记录完整。
