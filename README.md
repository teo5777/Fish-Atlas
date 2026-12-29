# 鱼图志 · 鱼类图鉴海报 Skill

用统一模板制作 3:4 鱼类海报，并把原图、透明抠图、背景、成品和元数据归档到鱼种目录。海报字体、布局、背景与导出尺寸由模板统一控制；鱼类插画由当前会话的图片生成工具生成，也可以使用用户提供的图片。

## 成品示例

### 风格一 · 复古图鉴：狮子鱼

![风格一狮子鱼海报](Fish-Atlas/assets/examples/style1-lionfish-poster-3x4.png)

### 风格二 · 手绘涂鸦图鉴：海鲈鱼

![风格二海鲈鱼海报](Fish-Atlas/assets/examples/style2-japanese-seabass-poster-3x4.png)

## 能力

- **两套完整视觉风格**：风格一保留深咖啡纸纹、复古图鉴插画和大楷字体；默认风格二使用成熟手绘墨线与水粉色块、数黑体和上鱼下信息布局。切换风格后需提供匹配目标风格的新鱼图。
- **可编辑海报模板**：支持鱼种中英文名、风格二中英补充信息、鱼体大小与方向、字体参数和自定义背景。风格二下方信息组整体居中，中文名、竖线、右侧左对齐三行信息依次排列。
- **四种风格二背景**：浅薄荷技术图纸、白底浅灰网格、香蕉黄底浅灰网格、橘色底浅灰网格。三款纯网格间距为 112 px，不含额外装饰。
- **透明抠图与标准导出**：支持纯色 chroma 素材清理；PNG 输出固定为 1536 × 2048 px。所有文字由模板后期排版，鱼图生成阶段不加字。
- **单篇与系列归档**：检查鱼种名录避免重复建档；按鱼种归档原图、抠图、成品、背景和元数据；系列可记录范围、状态与进度图。默认不生成社媒文案。

## 实现架构

```text
Fish-Atlas/
├── SKILL.md                         # 触发说明、核心规则与简明工作流
├── agents/openai.yaml               # Codex 展示信息和默认提示
├── references/production-workflow.md # 生成、模板、导出与归档细则
├── assets/template/
│   ├── index.html                   # 单页编辑器与 PNG 渲染器
│   └── assets/                      # 字体、背景、示例鱼素材
├── assets/examples/                 # README 展示的两张成品海报
└── scripts/
    ├── extract-fish-clean.swift     # macOS 纯色抠图与边缘清理
    └── create_entry.py              # 去重、版本归档、索引和元数据更新
```

图片生成器由 Codex 会话提供，不随 Skill 打包。浏览器通过本地 HTTP 打开模板，先预览，再把同一背景和排版渲染为标准 PNG。归档脚本只管理项目文件，不负责生成图片或排海报。

## 安装与使用

安装到当前用户：

```sh
npx skills add https://github.com/teo5777/Fish-Atlas --skill Fish-Atlas --global
```

在 Codex 中调用 `$fish-atlas`。生成单张海报时说明鱼种和风格，或提供鱼图；制作系列时再说明主题及范围。先查看项目根目录的 `Fish.md` 与 `catalog.json`，沿用已有鱼种目录。

在已有项目中预览：

```sh
cd /path/to/fish-atlas-project
python3 -m http.server 8765
```

打开 `http://127.0.0.1:8765/template/`。不要通过 `file://` 打开，否则浏览器可能阻止 PNG 导出。Skill 内置模板路径为 `Fish-Atlas/assets/template/`；首次建项目时复制到项目根目录 `template/`，之后原位更新，不按鱼种复制模板。

## 运行要求

- Codex 图片生成工具，或用户提供的鱼图。
- Python 3 和支持本地 HTTP 的现代浏览器。
- 内置 Swift/CoreGraphics 抠图脚本需要 macOS；其他系统可使用兼容抠图工具，并在导出前检查透明边缘。

版式与排版参数固定；图片模型生成的鱼体细节可能随模型版本变化。鱼种补充资料需按当前物种核实，不沿用模板示例内容。
