# dsh-MC-ZDY-ALL · 界面工坊

![dsh-MC-ZDY-ALL](docs/preview.jpg)

> 把整个 DeepSeek Harness 换一层皮肤：壁纸、主题配色、字体、侧栏与产品图标、文字旁装饰、品牌位与布局，全部即时生效。

![界面工坊 · 品牌页](docs/screenshot-studio.jpg)

从左侧栏的一个新入口接管整个 DeepSeek Harness 界面：**壁纸、完整主题配色、字体、布局与特效**，全部即时生效，并随浏览器记住。

参考 `dsh-plugin-mc-harness-ui@0.3.33` 的插件骨架（bundle 补丁 + Client 半部 + 内联字体/样式），但目标不是某一套主题，而是「界面本身可换」的工作台。

## 在哪

左侧栏面板图标行最后多一个调色板图标「界面工坊」。点开后中间主区域换成工坊页面，**对话不受影响**，随时点回对话即可。

## 能改什么

| 分区 | 内容 |
| --- | --- |
| 主题 | 10 套内置主题（深海、午夜、石墨、森林、暖砂、极简白、奶油、樱雾、复古终端、晴空），每套自带深/浅两套配色；也可逐项自定义底色、面板、侧栏、正文、次要文字、描边、强调色、主按钮、按钮文字、对话气泡 |
| 壁纸 | 纯色 / 极光 / 晨雾 / 网格 / 噪点 / 砖墙 / 光束 / 图片；图片可本地上传（自动缩到最长边 2560、转 JPEG）或填地址，支持填满 / 完整 / 平铺、九宫格定位、透明度、模糊、压暗、面板玻璃 |
| 字体 | 界面字体与代码字体分开选（系统、像素方块 Ark Pixel、像素街机 Press Start 2P、衬线、无衬线、Montserrat），带实时样张；可填自定义字体栈；字号缩放 |
| 图标 | 侧栏每个面板行的图标都能换：保持默认 / 宿主图标（约 120 个可搜索的 DSH 产品图标，两档字重）/ 上传 PNG·SVG / 文字或表情；配颜色、底衬（无·圆角块·圆形）与显示名称 |
| 部件 | 按 glyph id 改宿主产品图标（侧栏文件夹、搜索/筛选/新建按钮、分组排序菜单行、对话框）：染色 / 换图片 / 缩放 / 隐藏，所有出现位置一起生效 |
| 装饰 | 给宿主文字旁放自定义图标：目标可选会话行 / 工作区行 / 「展开其余会话」/ 菜单项 / 分组标题 / 任意选择器，可按文字过滤；图标用表情或上传图片（可染色），方位左·右、大小 8–48px、间距可调。CSS 伪元素绘制，不插 DOM 节点 |
| 品牌 | 侧栏标识、侧栏名称（自定义文字 + 徽标：文字·颜色·胶囊或圆角块）、新会话页标识；类型含**内置字标**（随包打包，如 MINECRAFT 字标，按高度自适应）/ 宿主图标 / 图片 / 文字。另有「新会话页文案（实验性）」可整句替换标题与预览徽标或隐藏徽标——走一层依赖宿主类名的 CSS，升级可能失效 |
| 布局 | 圆角 0–26px、阴影（默认 / 柔和 / 扁平 / 硬边）、密度、颗粒噪点、标题光晕、侧栏模糊 |
| 高级 | 自定义 CSS（最后加载）、设置 JSON 导出 / 导入 |

改一个颜色，背后是**整套 `--dsw-*` 语义 token 重新推导**（背景三层、遮罩、描边层级、hover、菜单、tooltip、hovercard、toast、代码块、diff、滚动条、状态色、图表、JSON 树…共 170+ 项），所以不会出现「只改了一半」的花界面。

## 实现要点

- 颜色层：`ctx.theme.overrideTokens('@local/dsh-ui-studio', tokens)`，一个 source 一层，改一次重贴一次；不写死组件类名，Harness 升级后最坏是配色退化成默认可读，不会崩布局。
- 字体：`@font-face` 与样式表由 `node build.mjs` **内联进 `client.js`**（Host 的资源路由只发图片），字体走 `--dsh-font-family-text` / `--dsh-font-family-code`。
- 壁纸：挂在 `html::before` / `html::after`（固定定位、`z-index:0`），面板颜色按「玻璃」参数降到半透明，应用外壳在壁纸开启时让出底色。结构层只依赖稳定的 `html[data-platform]`、`body[data-ds-dark-theme]` 与本插件自己的 `body[data-dshui-*]` 标记。
- 入口：`sidebar.panellist`（id `dsh-ui-studio`，order 26）+ `main`（key 与入口 id 相同），与官方面板同一套机制。
- 状态：当前浏览器 `localStorage` 的 `dsh-ui-studio.v1`；跨标签页同步（`storage` 事件）；重载后由插件装载阶段直接挂载，不会先闪一下原界面；卸载插件即移除全部注入层。

## 改完重新构建

```powershell
cd "D:\deepseek harness workspeace\dsh-ui-studio"
node build.mjs          # 改了 assets/core.css、assets/fonts 或 client.js 的构建标记之后必须跑
node test/smoke.mjs     # 离线自检：装载、token 层、样式表、两个 slot、五个页签渲染
```

DSH 升级后刷新 token 快照：

```powershell
$env:ELECTRON_RUN_AS_NODE='1'; & $env:DSH_NODE_EXECUTABLE scripts/snapshot-tokens.mjs
```

## 已知边界

- 设置只存在当前浏览器，不跨设备。
- 换的是**外观**，不替换 Harness 的组件实现（侧栏会话列表、输入框、工具卡片仍是原组件）——这样会话、审批、文件、终端这些功能不会被换掉。
- 若未来 DSH 重命名 token，未覆盖项会回落到主题默认值。

## 授权

代码 MIT。内置字体 Ark Pixel、Press Start 2P、Montserrat 均为 SIL OFL 1.1，全文见 `LICENSES/`。
