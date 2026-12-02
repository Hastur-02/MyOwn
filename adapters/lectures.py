"""Publish the software engineering and machine learning manuscripts."""

import re
import shutil
from pathlib import Path


def convert_all(repo: Path):
    for slug, title in (
        ("Software_Engineering", "软件工程笔记"),
        ("Machine_Learning", "李宏毅机器学习笔记"),
    ):
        source = repo / "source" / slug
        output = repo / "content" / "Notes" / slug
        output.mkdir(parents=True, exist_ok=True)
        manuscript = (source / "LectureNotes.typ").read_text(encoding="utf-8")
        first_heading = re.search(r"^= ", manuscript, re.MULTILINE).start()
        preamble, body = manuscript[:first_heading], manuscript[first_heading:]
        intro = "内容整理自课程 PPT。"
        if slug == "Machine_Learning":
            url = re.search(r"^Website:(https?://\S+)", preamble, re.MULTILINE)[1]
            intro = f'#link("{url}")[原稿所列课程参考笔记]'
            # Retain the original symbols and formulas in the two algorithms.
            for alias, symbol in re.findall(r"#let (\w+) = (sym\.\w+)", preamble):
                body = re.sub(rf"#{alias}\b", "#" + symbol, body)
            body = re.sub(r"#[id]\b", "", body)

        header = (
            '#import "/config.typ": template\n'
            '#import "/tufted-lib/components.typ": *\n'
            f'#show: template.with(title: "{title}", description: "{title}")\n\n'
            f'= {title}\n{intro}\n\n#set heading(offset: 1)\n'
        )
        (output / "index.typ").write_text(header + body, encoding="utf-8")
        for rel in set(re.findall(r'image\(\s*"([^"\n]+)"', body)):
            (output / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source / rel, output / rel)
