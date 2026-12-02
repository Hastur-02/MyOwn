// --- 1. 导入依赖 ---
#import "@preview/cuti:0.2.1": show-cn-fakebold
#import "@preview/codly:1.3.0": *
#import "@preview/showybox:2.0.4": showybox
#import "@preview/colorful-boxes:1.2.0": colorbox, slantedColorbox, outlinebox, stickybox
#import "@preview/syntree:0.2.1": tree
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import fletcher.shapes: pill, parallelogram, diamond, hexagon, brace
#import "@preview/numbly:0.1.0": numbly
#import "@preview/algo:0.3.6": algo, i, d, comment, code
#import "@preview/indenta:0.0.3": fix-indent
#import "@preview/timeliney:0.1.0"

// --- 2. 定义辅助函数 (导出供文档使用) ---

// 希腊字母与符号缩写
#let exist = sym.exists
#let emptyset = sym.emptyset
#let in1 = sym.in
#let omega = sym.omega
#let alpha = sym.alpha
#let beta = sym.beta
#let gamma = sym.gamma
#let delta = sym.delta
#let epsilon = sym.epsilon
#let zeta = sym.zeta
#let eta = sym.eta
#let theta = sym.theta
#let iota = sym.iota
#let kappa = sym.kappa
#let lambda = sym.lambda
#let mu = sym.mu
#let nu = sym.nu
#let xi = sym.xi
#let pi = sym.pi
#let rho = sym.rho
#let sigma = sym.sigma
#let tau = sym.tau
#let upsilon = sym.upsilon
#let phi = sym.phi
#let chi = sym.chi
#let psi = sym.psi

// 颜色高亮辅助
#let red1(content) = underline([#text(fill:red,[#content])])
#let blue1(content) = underline([#text(fill:blue,[#content])])
#let green1(content) = underline([#text(fill:green,[#content])])
#let yellow1(content) = underline([#text(fill:yellow,[#content])])
#let redb(content) = box(stroke:red,outset:0.6pt,content)
#let blueb(content) = box(stroke:blue,outset:0.6pt,content)
#let blkb(content) = box(stroke:black,outset:0.6pt,content)

// 盒子定义
#let theo(title, theo, proof) = showybox(
  title: title,
  breakable: true,
  frame: (
    border-color: red.darken(30%),
    title-color: red.darken(30%),
    radius: 0pt,
    thickness: 2pt,
    body-inset: 2em,
    dash: "densely-dash-dotted"
  ),
  theo,
  proof
)

#let lemma(title, theo, proof) = showybox(
  title: title,
  breakable: true,
  frame: (
    border-color: green.darken(30%),
    title-color: green.darken(30%),
    radius: 0pt,
    thickness: 2pt,
    body-inset: 2em,
    dash: "densely-dash-dotted"
  ),
  theo,
  proof
)

#let corollary(title, theo, proof) = showybox(
  title: title,
  breakable: true,
  frame: (
    border-color: yellow.darken(30%),
    title-color: yellow.darken(30%),
    radius: 0pt,
    thickness: 2pt,
    body-inset: 2em,
    dash: "densely-dash-dotted"
  ),
  theo,
  proof
)

#let def(title, def) = showybox(
  breakable: true,
  footer-style: (
    sep-thickness: 0pt,
    align: right,
    color: black,
  ),
  frame: (radius: 0pt),
  title: title, 
  def
)

#let note(content) = showybox(
  breakable: true,
  title-style: (
    weight: 900,
    color: red.darken(40%),
    sep-thickness: 0pt,
    align: center
  ),
  frame: (
    title-color: red.lighten(80%),
    border-color: red.darken(40%),
    thickness: (left: 1pt),
    radius: 0pt
  ),
  title: "注意", 
  content
)

#let sum(content) = showybox(
  breakable: true,
  title-style: (
    weight: 900,
    color: green.darken(40%),
    sep-thickness: 0pt,
    align: center
  ),
  frame: (
    title-color: green.lighten(80%),
    border-color: green.darken(40%),
    thickness: (left: 1pt),
    radius: 0pt
  ),
  title: "总结", 
  content
)

#let eg(title, content) = showybox(
  breakable: true,
  frame: (
    border-color: blue.darken(30%),
    title-color: blue.darken(30%),
    radius: 0pt,
    thickness: 2pt,
    body-inset: 2em,
    dash: "densely-dash-dotted"
  ),
  title: title,
  content
) 

#let stick(content) = stickybox(
  rotation: 3deg,
  width: 13cm,
  content
)

#let sudo(title, parameters, code) = algo(
  title: [                   
    // note that title and parameters
    #set text(size: 10pt)     // can be content
    #emph(title)
  ],
  parameters: ([#math.italic(parameters)],),
  comment-prefix: [#sym.triangle.stroked.r ],
  comment-styles: (fill: rgb(100%, 0%, 0%)),
  indent-size: 15pt,
  indent-guides: 1pt + gray,
  row-gutter: 5pt,
  column-gutter: 5pt,
  inset: 5pt,
  stroke: 1pt + black,
  fill: none,
  code
)

// --- 3. 主模板函数 ---
#let lecture-note(
  title: "笔记标题",
  author: "作者",
  doc
) = {
  // 字体设置
  show: show-cn-fakebold
  set text(10pt, font: ("Consolas", "STKaiti"))
  
  // 页脚设置
  set page(
    footer: [
      #title
      #h(1fr)
      #context([#counter(page).display(
        "1/1",
        both: true,
      )])
    ]
  )

  // 代码块设置
  show: codly-init.with()
  codly(languages: (
    Tiger: (name: "Tiger",  color: rgb("#CE412B")),
  ))

  // 标题编号设置
  set heading(numbering: numbly(
    "第{1}章",
    "{1}.{2}",
    "{1}.{2}.{3}",
  ))

  // 段落设置
  set par(
    justify: true,
    leading: 1em,
    first-line-indent: 2em
  )
  show: fix-indent()

  // --- 渲染封面和目录 ---
  align(center, text(30pt)[#title])
  align(center, text(15pt)[#author])

  outline(indent: 2em, depth: 2)
  pagebreak()

  // --- 渲染正文 ---
  doc
}