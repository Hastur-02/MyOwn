"""Adapt the operating systems lecture notes for the course website."""

import re
import shutil
from pathlib import Path


# Reuse the website callouts while keeping the original arguments and all body text.
HEADER = '''#import "/config.typ": template, tufted
#import "/tufted-lib/components.typ": *
#import "@preview/timeliney:0.4.0"
#show: template.with(
  title: "操作系统原理与实践笔记",
  description: "进程与线程、CPU 调度、同步、内存管理及文件系统。",
)

#let stickybox(..args) = stick(args.pos().first())
#let showybox(title: none, ..args) = eg(title, args.pos().first())
#let centered-content(_, body) = body
#let web-grid(..args) = html.elem(
  "div",
  attrs: (style: "display:flex; flex-wrap:wrap; gap:1em; max-width:100%"),
  {
    for item in args.pos() {
      html.elem("div", attrs: (style: "max-width:100%; overflow-x:auto"), item)
    }
  },
)
#let schedule(..args) = html.div(class: "schedule-diagram", html.frame(block(width: 460pt, timeliney.timeline(..args))))

= 操作系统原理与实践笔记
#set heading(offset: 1)

'''


def convert_all(repo: Path) -> None:
    source = repo / "source/Operating_Systems"
    output = repo / "content/Notes/Operating_Systems"
    output.mkdir(parents=True, exist_ok=True)
    draft = (source / "LectureNotes.typ").read_text(encoding="utf-8")
    # The last two sections consist of an empty outline and a package demo.
    body = draft[draft.index("= Intro\n"):].partition("\n= 模板\n")[0]
    body = re.sub(r"\n= OS Security\s+==\s*\Z", "", body)
    body = body.replace("#timeliney.timeline(", "#schedule(")
    body = body.replace("#align(", "#centered-content(")
    body = body.replace("align(center,text(", "centered-content(center,text(")
    body = body.replace("#grid(", "#web-grid(")
    (output / "index.typ").write_text(HEADER + body.rstrip() + "\n", encoding="utf-8")
    references = re.findall(r'^\s*(?!//)image\(\s*"([^"]+)"', body, re.MULTILINE)
    for relative in sorted(set(references)):
        target = output / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source / relative, target)
