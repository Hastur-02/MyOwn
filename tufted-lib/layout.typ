// TODO: figures and figures with captions inside margin notes

#let margin-note(content) = {
  html.span(class: "marginnote", content)
}

// TODO: implement <figure class="fullwidth">
// possible requires introspection or `set html.figure(class: "fullwidth")` support

#let full-width(content) = {
  html.div(class: "fullwidth", content)
}

/// Callout 函数 - 生成带视觉样式的提示框
/// kind: 提示框类型 ("note" | "warning" | "tip" | "info" 等)
/// title: 可选的自定义标题（默认根据 kind 自动生成）
/// content: 提示框内容
#let callout(kind: "note", title: auto, content) = {
  let default-title = (
    note: "注意",
    warning: "警告",
    tip: "提示",
    info: "信息",
  )
  let label = if title == auto {
    default-title.at(kind, default: upper(str(kind).first()))
  } else {
    title
  }
  html.div(class: "callout callout-" + str(kind), {
    html.div(class: "callout-title", label)
    html.div(class: "callout-content", content)
  })
}

/// 预定义的 callout 快捷函数
#let note(content) = callout(kind: "note", content)
#let warning(content) = callout(kind: "warning", content)
#let tip(content) = callout(kind: "tip", content)
