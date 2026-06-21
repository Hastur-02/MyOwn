# Typst → HTML 翻译器与网站部署 Spec

## Why

源 Typst 笔记（`source/Compiler_Principles/LectureNotes.typ`）使用基于 PDF 专用包（showybox、colorful-boxes、codly、fletcher、syntree）定义的自定义组件（`#theo`、`#def`、`#note`、`#eg`、`#stick`、`#sudo` 等）。现有 Tufte 项目中的转换脚本（`transform_typ.py`、`transform_compiler.py`、`cleanup_typ.py`）是**破坏性**的——直接覆写源文件、剥离组件语义、把定理/定义坍缩为纯文本标题，丢失了视觉区分度。

需要在 `MyOwn` 项目中建立一套**非破坏性**的 Typst → HTML 翻译管线：统一组件格式、保留语义、在 PDF 和 HTML 两种输出下都能正确渲染，并支持网页部署。

## What Changes

- 在 `MyOwn` 项目中初始化 git 仓库，基于 Tufte 框架搭建网站骨架
- 创建统一组件库 `tufted-lib/components.typ`，定义全部笔记组件（`#theo`/`#lemma`/`#corollary`/`#def`/`#note`/`#sum`/`#eg`/`#stick`/`#sudo`/`#algo`/颜色标记函数），使用 `target()` 判断在 PDF 模式下渲染为带样式盒子、在 HTML 模式下渲染为带 CSS class 的 `<div>`/`<span>`
- 创建**非破坏性**转换脚本 `transform.py`：读取 `source/` 下的原始 `.typ` 文件，输出到 `content/` 下，将原始的 showybox/colorful-boxes 调用替换为统一组件函数调用，不修改源文件
- 添加 CSS 样式（`assets/components.css`）为各组件提供 HTML 视觉样式（定理红边框、定义蓝边框、笔记黄底等）
- 配置 `build.py`（从 Tufte 复制并适配）、`config.typ`（站点配置）
- 迁移 `Compiler_Principles` 笔记作为首个示例
- 配置 GitHub Actions 自动部署工作流

## Impact

- Affected specs: 无（新建项目）
- Affected code:
  - `MyOwn/` 整个项目结构（新建）
  - `MyOwn/tufted-lib/components.typ`（新建——核心组件库）
  - `MyOwn/transform.py`（新建——非破坏性转换器）
  - `MyOwn/assets/components.css`（新建——组件样式）
  - `MyOwn/build.py`（从 Tufte 复制）
  - `MyOwn/config.typ`（新建——站点配置）
  - `MyOwn/content/Notes/Compiler_Principles/index.typ`（由转换器生成）
  - `MyOwn/.github/workflows/deploy.yml`（新建——部署工作流）

## ADDED Requirements

### Requirement: 统一组件库

系统 SHALL 在 `tufted-lib/components.typ` 中定义以下组件函数，每个函数在 PDF 模式下渲染为带样式的盒子，在 HTML 模式下渲染为带语义化 CSS class 的 HTML 元素：

| 函数 | 签名 | HTML class | 语义 |
|------|------|-----------|------|
| `theo(title, body, proof)` | 定理 | `callout-theo` | 红色边框定理盒 |
| `lemma(title, body, proof)` | 引理 | `callout-lemma` | 绿色边框引理盒 |
| `corollary(title, body, proof)` | 推论 | `callout-corollary` | 黄色边框推论盒 |
| `def(title, body)` | 定义 | `callout-def` | 定义盒 |
| `note(content)` | 注意 | `callout-note` | 注意提示框 |
| `sum(content)` | 总结 | `callout-sum` | 总结提示框 |
| `eg(title, content)` | 例子 | `callout-eg` | 蓝色边框例子盒 |
| `stick(content)` | 便签 | `callout-stick` | 便签纸样式 |
| `sudo(title, parameters, code)` | 伪代码 | `callout-algo` | 算法伪代码块 |
| `algo(..kwargs, body)` | 算法 | `callout-algo` | 算法块 |
| `red1/blue1/green1/yellow1(content)` | 彩色下划线 | `inline-color-red` 等 | 内联彩色下划线 |
| `redb/blueb/blkb(content)` | 彩色边框盒 | `inline-box-red` 等 | 内联彩色边框盒 |

#### Scenario: HTML 模式渲染定理
- **WHEN** 调用 `#theo("最大匹配定理", [内容], [证明])` 且 `target() == "html"`
- **THEN** 输出 `<div class="callout callout-theo"><div class="callout-title">最大匹配定理</div><div class="callout-content">内容</div><div class="callout-proof">证明</div></div>`

#### Scenario: PDF 模式渲染定理
- **WHEN** 调用 `#theo("最大匹配定理", [内容], [证明])` 且 `target() != "html"`
- **THEN** 渲染为带红色虚线边框的 showybox 风格盒子（使用 block/rect 实现，不依赖 showybox 包）

#### Scenario: 内联彩色函数
- **WHEN** 调用 `#red1([重点])` 且 `target() == "html"`
- **THEN** 输出 `<span class="inline-color-red">重点</span>`，CSS 提供红色下划线样式

### Requirement: 非破坏性转换器

系统 SHALL 提供 `transform.py` 脚本，将 `source/` 下的原始 Typst 笔记转换为 `content/` 下使用统一组件库的兼容文件，且不修改 `source/` 下的任何文件。

#### Scenario: 转换源文件
- **WHEN** 运行 `python transform.py`
- **THEN** 读取 `source/Compiler_Principles/LectureNotes.typ`，输出 `content/Notes/Compiler_Principles/index.typ`，`source/` 目录保持不变

#### Scenario: 替换 showybox 调用
- **WHEN** 源文件包含 `#theo("标题", [内容], [证明])`（基于 showybox 的原始定义）
- **THEN** 输出文件中保留为 `#theo("标题", [内容], [证明])` 调用（由统一组件库定义），删除文件头部的 `#let theo(...)` 定义和 `#import "@preview/showybox"` 导入

#### Scenario: 替换伪代码调用
- **WHEN** 源文件包含 `#sudo("算法名", "参数", [代码体])`
- **THEN** 输出文件中保留为 `#sudo("算法名", "参数", [代码体])`，伪代码体中的 `#i`/`#d`/`#comment` 标记转换为缩进文本

#### Scenario: 替换图表占位
- **WHEN** 源文件包含 `#tree(...)` 或 `#diagram(...)` 调用
- **THEN** 输出文件中替换为 `#figure(image("img/XXX.png"))` 引用对应图片（如存在），或 `[图表占位]` 文本

#### Scenario: 符号别名保留
- **WHEN** 源文件包含 `#exist`、`#emptyset`、`#alpha` 等符号别名
- **THEN** 输出文件中替换为 `#sym.exists`、`#sym.emptyset`、`#sym.alpha` 等标准形式，删除 `#let exist = sym.exists` 定义

### Requirement: 构建管线

系统 SHALL 提供 `build.py` 脚本（基于 Tufte），支持将 `content/` 下的 `.typ` 文件编译为 HTML 并输出到 `_site/` 目录。

#### Scenario: 完整构建
- **WHEN** 运行 `python build.py build`
- **THEN** 编译所有 `content/` 下的 `.typ` 文件为 HTML，复制静态资源，生成 sitemap 和 RSS

#### Scenario: 本地预览
- **WHEN** 运行 `python build.py preview`
- **THEN** 启动本地 HTTP 服务器（默认端口 8000），自动打开浏览器预览

### Requirement: 组件 CSS 样式

系统 SHALL 在 `assets/components.css` 中为所有组件提供视觉样式，支持浅色/深色模式。

#### Scenario: 定理盒样式
- **WHEN** HTML 中存在 `<div class="callout-theo">`
- **THEN** 渲染为带红色左边框、浅红背景的盒子，标题加粗

#### Scenario: 深色模式适配
- **WHEN** 用户切换到深色模式
- **THEN** 所有组件颜色自动适配深色主题（通过 CSS 变量）

### Requirement: 版本管理

系统 SHALL 使用 git 进行版本管理，在项目根目录初始化 git 仓库。

#### Scenario: 初始提交
- **WHEN** 项目搭建完成
- **THEN** 所有文件已纳入 git 跟踪，初始提交包含完整项目骨架

### Requirement: GitHub Actions 部署

系统 SHALL 提供 GitHub Actions 工作流，在推送到 main 分支时自动构建并部署网站到 GitHub Pages。

#### Scenario: 自动部署
- **WHEN** 推送代码到 GitHub main 分支
- **THEN** GitHub Actions 自动运行 `build.py build`，将 `_site/` 部署到 GitHub Pages
