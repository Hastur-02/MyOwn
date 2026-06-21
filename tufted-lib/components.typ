/// Components library for Tufted Blog Template.
///
/// Provides note-taking components that render differently based on target():
/// - HTML target: semantic HTML elements with CSS classes
/// - PDF target: styled blocks with colored borders (no external package deps)

/// Internal helper for block-level components.
///
/// class-name: CSS class suffix (e.g. "callout-theo")
/// title: optional title displayed at top
/// proof: optional proof displayed at bottom
/// stroke-color: PDF mode left border color
/// content: main body content
#let _block-component(class-name, title: none, proof: none, stroke-color: red, content) = context {
  if target() == "html" {
    html.div(class: "callout " + class-name, {
      if title != none {
        html.div(class: "callout-title", title)
      }
      html.div(class: "callout-content", content)
      if proof != none {
        html.div(class: "callout-proof", proof)
      }
    })
  } else {
    block(
      width: 100%,
      inset: 0.8em,
      stroke: (left: 3pt + stroke-color),
      [
        #if title != none {
          [*#title*]
          linebreak()
        }
        #content
        #if proof != none {
          linebreak()
          linebreak()
          [*证明:* #proof]
        }
      ],
    )
  }
}

/// 定理 - red border
#let theo(..args) = {
  let pos = args.pos()
  _block-component(
    "callout-theo",
    title: pos.at(0, default: none),
    proof: pos.at(2, default: none),
    stroke-color: red.darken(30%),
    pos.at(1, default: []),
  )
}

/// 引理 - green border
#let lemma(..args) = {
  let pos = args.pos()
  _block-component(
    "callout-lemma",
    title: pos.at(0, default: none),
    proof: pos.at(2, default: none),
    stroke-color: green.darken(30%),
    pos.at(1, default: []),
  )
}

/// 推论 - yellow border
#let corollary(..args) = {
  let pos = args.pos()
  _block-component(
    "callout-corollary",
    title: pos.at(0, default: none),
    proof: pos.at(2, default: none),
    stroke-color: yellow.darken(30%),
    pos.at(1, default: []),
  )
}

/// 定义 - blue border
#let def(title, body) = _block-component(
  "callout-def",
  title: title,
  stroke-color: blue.darken(30%),
  body,
)

/// 注意 - red border, auto title "注意"
#let note(content) = _block-component(
  "callout-note",
  title: "注意",
  stroke-color: red.darken(40%),
  content,
)

/// 总结 - green border, auto title "总结"
#let sum(content) = _block-component(
  "callout-sum",
  title: "总结",
  stroke-color: green.darken(40%),
  content,
)

/// 例子 - blue border
#let eg(title, content) = _block-component(
  "callout-eg",
  title: title,
  stroke-color: blue.darken(30%),
  content,
)

/// 便签 - sticky note style, no title
#let stick(content) = context {
  if target() == "html" {
    html.div(class: "callout callout-stick", content)
  } else {
    block(width: 100%, inset: 0.8em, content)
  }
}

/// 伪代码 - with title and parameters
#let sudo(title, parameters, code) = context {
  if target() == "html" {
    html.div(class: "callout callout-algo", {
      html.div(
        class: "callout-title",
        if parameters != "" { [#title (#parameters)] } else { title },
      )
      html.pre(class: "algo-code", code)
    })
  } else {
    block(
      width: 100%,
      inset: 0.8em,
      stroke: 1pt + black,
      [
        #if parameters != "" { [*#title* (#parameters)] } else { [*#title*] }
        #linebreak() #linebreak() #raw(code)
      ],
    )
  }
}

/// 算法 - with optional title
#let algo(title: none, body) = context {
  if target() == "html" {
    html.div(class: "callout callout-algo", {
      if title != none { html.div(class: "callout-title", title) }
      html.pre(class: "algo-code", body)
    })
  } else {
    block(
      width: 100%,
      inset: 0.8em,
      stroke: 1pt + black,
      [
        #if title != none {
          [*#title*]
          linebreak()
        }
        #raw(body)
      ],
    )
  }
}

/// Internal helper for inline color components.
///
/// class-name: CSS class for HTML mode
/// content: inline content
/// pdf-fn: function rendering the content in PDF mode
#let _inline-color(class-name, content, pdf-fn) = context {
  if target() == "html" {
    html.span(class: class-name, content)
  } else {
    pdf-fn(content)
  }
}

/// Inline color - red underline
#let red1(content) = _inline-color(
  "inline-color-red",
  content,
  c => underline(text(fill: red, c)),
)

/// Inline color - blue underline
#let blue1(content) = _inline-color(
  "inline-color-blue",
  content,
  c => underline(text(fill: blue, c)),
)

/// Inline color - green underline
#let green1(content) = _inline-color(
  "inline-color-green",
  content,
  c => underline(text(fill: green, c)),
)

/// Inline color - yellow underline
#let yellow1(content) = _inline-color(
  "inline-color-yellow",
  content,
  c => underline(text(fill: yellow, c)),
)

/// Inline box - red border
#let redb(content) = _inline-color(
  "inline-box-red",
  content,
  c => box(stroke: red, outset: 0.6pt, c),
)

/// Inline box - blue border
#let blueb(content) = _inline-color(
  "inline-box-blue",
  content,
  c => box(stroke: blue, outset: 0.6pt, c),
)

/// Inline box - black border
#let blkb(content) = _inline-color(
  "inline-box-black",
  content,
  c => box(stroke: black, outset: 0.6pt, c),
)
