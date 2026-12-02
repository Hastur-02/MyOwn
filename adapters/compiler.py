"""Render the compiler manuscript's print layouts as navigable HTML."""

import re
import shutil
from pathlib import Path


HEADER = '''#import "/config.typ": template
#import "/tufted-lib/components.typ": *
#show: template.with(title: "2024 ZJU 编译原理课程笔记", description: "浙江大学 2024 编译原理课程笔记", date: "2024")
'''

WEB_LAYOUT = '''
// Syntree measures its children in paged layout inside the outer HTML frame.
#let syntax-tree = tree
#let tree(..args) = context {
  let drawing = syntax-tree(..args)
  if target() == "html" {
    html.div(class: "compiler-tree", html.frame(drawing))
  } else {
    drawing
  }
}
#let draw-diagram = diagram
#let diagram(..args) = html.div(class: "compiler-diagram", html.frame(draw-diagram(..args)))

#let align(position, body) = html.elem("div", attrs: (
  style: "text-align:" + repr(position),
), body)
#let grid(columns: 1, ..args) = {
  let tracks = if type(columns) == int { (1fr,) * columns } else { columns }
  let css-columns = tracks.map(track => "minmax(11em," + repr(track) + ")").join(" ")
  html.elem("div", attrs: (
    class: "compiler-grid",
    style: "display:grid; gap:1em; overflow-x:auto; grid-template-columns:" + css-columns,
  ), {
    for cell in args.pos() {
      html.elem("div", attrs: (style: "min-width:0; overflow-x:auto"), cell)
    }
  })
}
#let block(..args) = html.div(args.pos().last())
#let showybox(title: none, header: none, footer: none, ..args) = eg(title, {
  header
  for body in args.pos() { body }
  footer
})
#let stickybox(..args) = stick(args.pos().last())
#let pagebreak() = none

// Interpret the source algorithm's indent and dedent tokens after each line.
#let i = metadata("compiler-indent")
#let d = metadata("compiler-dedent")
#let comment(body) = html.span(class: "compiler-algo-comment", [ ▷ #body])
#let algo(title: none, parameters: (), ..args) = {
  let body = args.pos().last()
  let lines = ((),)
  for token in body.at("children", default: (body,)) {
    if token == linebreak() { lines.push(()) } else { lines.last().push(token) }
  }
  let depth = 0
  html.div(class: "callout callout-algo", {
    html.div(class: "callout-title", {
      title
      if parameters.len() > 0 { [ (#parameters.join([, ]))] }
    })
    html.ol(class: "compiler-algo-lines", {
      for tokens in lines {
        if tokens.all(t => t == [ ] or t == parbreak()) { continue }
        let indent = depth
        let line = {
          for token in tokens {
            if token == i { depth += 1 }
            else if token == d { depth = calc.max(0, depth - 1) }
            else { token }
          }
        }
        html.elem("li", attrs: (style: "padding-inline-start:" + str(indent) + "em"), line)
      }
    })
  })
}
#let sudo(title, parameters, code) = algo(title: title, parameters: if parameters == "" { () } else { (parameters,) }, code)
'''


def convert_all(repo: Path) -> None:
    source = repo / "source/Compiler_Principles"
    output = repo / "content/Notes/Compiler_Principles"
    output.mkdir(parents=True, exist_ok=True)
    manuscript = (source / "LectureNotes.typ").read_text(encoding="utf-8")
    preamble, body = manuscript.split("\n= Intro\n", 1)
    # Retain the source's symbol aliases, drawing package versions and brace shape.
    drawings = preamble[preamble.index("  #let exist ="):preamble.index("//标题")]
    body = "= Intro\n" + body
    assets = {path.name.casefold(): path for path in (source / "img").iterdir() if path.is_file()}

    def copy_image(match):
        image = assets[match[1].casefold()]
        target = output / "img" / image.name
        target.parent.mkdir(exist_ok=True)
        shutil.copy2(image, target)
        return f'image("img/{image.name}"'

    body = re.sub(r'image\("img/([^"]+)"', copy_image, body)
    page = HEADER + drawings + WEB_LAYOUT + "\n= 2024 ZJU 编译原理课程笔记\n#set heading(offset: 1)\n\n" + body
    (output / "index.typ").write_text(page, encoding="utf-8")
