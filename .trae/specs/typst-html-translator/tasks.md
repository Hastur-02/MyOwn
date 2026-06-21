# Tasks

- [ ] Task 1: 初始化项目结构与 git 仓库
  - [ ] SubTask 1.1: 在 `MyOwn/` 中 `git init`，创建 `.gitignore`（忽略 `_site/`、`.DS_Store` 等）
  - [ ] SubTask 1.2: 从 Tufte 项目复制 `build.py`、`tufted-lib/`（除 `components.typ` 外）、`assets/`（除 `components.css` 外）到 `MyOwn/`
  - [ ] SubTask 1.3: 创建 `config.typ` 站点配置（标题、导航、作者等）
  - [ ] SubTask 1.4: 创建 `content/index.typ` 首页和 `content/Notes/index.typ` 笔记列表页

- [ ] Task 2: 创建统一组件库 `tufted-lib/components.typ`
  - [ ] SubTask 2.1: 定义块级组件函数（`theo`/`lemma`/`corollary`/`def`/`note`/`sum`/`eg`/`stick`），使用 `target()` 判断输出模式：HTML 模式用 `html.div(class: ...)`，PDF 模式用 `block`/`rect` 实现带样式盒子
  - [ ] SubTask 2.2: 定义伪代码组件函数（`sudo`/`algo`），HTML 模式渲染为 `<div class="callout-algo"><pre>...</pre></div>`，PDF 模式渲染为带边框的代码块
  - [ ] SubTask 2.3: 定义内联彩色函数（`red1`/`blue1`/`green1`/`yellow1`/`redb`/`blueb`/`blkb`），HTML 模式用 `html.span(class: ...)`，PDF 模式用 `underline`/`box`
  - [ ] SubTask 2.4: 在 `tufted-lib/tufted.typ` 中导入并注册组件库

- [ ] Task 3: 添加组件 CSS 样式 `assets/components.css`
  - [ ] SubTask 3.1: 为每种块级组件定义样式（边框颜色、背景、标题样式），使用 CSS 变量支持深色模式
  - [ ] SubTask 3.2: 为内联彩色函数定义样式（下划线颜色、边框颜色）
  - [ ] SubTask 3.3: 在 `tufted-lib/tufted.typ` 的 CSS 加载列表中添加 `components.css`

- [ ] Task 4: 创建非破坏性转换脚本 `transform.py`
  - [ ] SubTask 4.1: 实现括号/方括号匹配解析器（参考现有 `transform_typ.py` 的 `find_matching_paren`/`find_matching_bracket`）
  - [ ] SubTask 4.2: 实现文件头清理：删除 `#import "@preview/showybox"`/`codly`/`colorful-boxes`/`fletcher`/`syntree`/`algo`/`timeliney`/`cuti`/`numbly`/`indenta` 等 PDF 专用包导入，删除所有 `#let theo/lemma/...` 自定义函数定义，删除 `#set page`/`#set par`/`#set heading`/`#set text` 等 PDF 设置
  - [ ] SubTask 4.3: 实现符号别名替换（`#exist` → `#sym.exists` 等，按长度从长到短排序避免前缀冲突）
  - [ ] SubTask 4.4: 实现 `#tree(...)`/`#diagram(...)` 调用替换为图片占位或文本占位
  - [ ] SubTask 4.5: 实现伪代码体清理（`#i`/`#d`/`#comment[...]`/`#math.italic(...)`/`#sym.xxx` 标记转换为纯文本缩进）
  - [ ] SubTask 4.6: 实现文件头注入：添加 `#import "../index.typ": template, tufted` 和 `#show: template.with(...)` 调用
  - [ ] SubTask 4.7: 实现配置驱动的文件映射（`transform.py` 内维护源文件→输出文件→标题→描述的映射表）

- [ ] Task 5: 迁移 Compiler_Principles 笔记
  - [ ] SubTask 5.1: 运行 `transform.py` 转换 `source/Compiler_Principles/LectureNotes.typ` → `content/Notes/Compiler_Principles/index.typ`
  - [ ] SubTask 5.2: 复制 `source/Compiler_Principles/img/` 到 `content/Notes/Compiler_Principles/img/`
  - [ ] SubTask 5.3: 验证转换结果：检查无残留的 `#import "@preview/"`、无 `#let theo` 定义、组件调用完整保留

- [ ] Task 6: 构建与测试
  - [ ] SubTask 6.1: 运行 `python build.py build` 完整构建，确认无编译错误
  - [ ] SubTask 6.2: 运行 `python build.py preview` 本地预览，确认页面正常显示
  - [ ] SubTask 6.3: 验证组件渲染：检查 HTML 中存在 `callout-theo`/`callout-def`/`callout-note` 等 class 的 div 元素
  - [ ] SubTask 6.4: 验证深色模式切换正常

- [ ] Task 7: 配置 GitHub Actions 部署
  - [ ] SubTask 7.1: 创建 `.github/workflows/deploy.yml`，在 push 到 main 时运行构建并部署到 GitHub Pages
  - [ ] SubTask 7.2: 创建 `.nojekyll` 文件（禁用 Jekyll 处理）

- [ ] Task 8: Git 初始提交
  - [ ] SubTask 8.1: `git add` 所有项目文件
  - [ ] SubTask 8.2: 创建初始提交，提交信息描述项目用途

# Task Dependencies
- [Task 2] 依赖 [Task 1]（需要项目结构）
- [Task 3] 依赖 [Task 2]（CSS class 名需与组件库一致）
- [Task 4] 依赖 [Task 2]（转换器输出的文件需使用统一组件库）
- [Task 5] 依赖 [Task 4]（需要转换器才能迁移笔记）
- [Task 6] 依赖 [Task 5] 和 [Task 3]（需要内容和样式才能构建）
- [Task 7] 依赖 [Task 6]（需要构建成功才能配置部署）
- [Task 8] 依赖 [Task 7]（所有文件就绪后提交）
- [Task 1] 和 [Task 4] 的部分子任务可并行（转换器解析器与项目结构搭建无依赖）
