"""Build the three course pages from the Typst manuscripts in source/."""

from pathlib import Path
from textwrap import dedent
import filecmp
import json
import re
import shutil


COURSES = {
    "Data_Mining": ("数据挖掘导论", "数据预处理、分类与频繁模式"),
    "Numerical_Analysis": ("数值分析", "数值误差、方程求根、线性方程组与矩阵范数"),
    "Assembly_IO": ("汇编与接口", "指令速查、x86 寄存器、分段、分页与寻址方式"),
}
IMAGE = re.compile(r'image\("(img/[^"]+)"\)')
ALGORITHM = re.compile(
    r'#sudo\(\s*"([^"]+)",\s*"([^"]+)",\s*\[\n(.*?)\n[ \t]*\]\s*\)', re.S
)
NUMERICAL_FIGURES = {
    "aitken": "Aitken Δ² 加速过程的几何解释",
    "conv": "向量序列的收敛与范数的等价性",
    "eigen": "矩阵的谱半径与特征值在复平面上的位置",
    "lu": "以消元矩阵推导 LU 分解",
    "newtown": "利用高阶导数确定不动点迭代的收敛阶",
    "norm": "矩阵范数的定义及其四条性质",
    "normeg": "Frobenius 范数与向量范数诱导的矩阵范数",
    "normeg1": "计算矩阵范数的例题",
    "pos": "对称正定矩阵的三角分解",
    "tri": "三对角线性系统的递推求解步骤",
    "vectornorm": "向量范数的性质与常用 p 范数",
}
ASSEMBLY_FIGURES = (
    "传统模式与 64 位模式的寄存器对照", "通用寄存器名称与用途",
    "部分寄存器写入对流水线依赖的影响", "标志寄存器的位布局",
    "各操作模式的地址宽度与操作数宽度", "传统模式内存管理流程",
    "64 位模式与兼容模式的地址转换", "段选择子与段描述符寻址",
    "不同架构的段描述符布局", "段描述符访问权限字段",
    "段选择子的索引、表指示位与权限位", "三种特权级 DPL、RPL 和 CPL",
    "访问数据段的权限检查", "访问栈段的权限检查", "段选择子到线性地址的转换",
    "多段内存模型与平坦内存模型", "实模式与保护模式的地址转换",
    "有效地址的基址、索引和位移", "由选择子和偏移组成的逻辑地址",
    "段基址与有效地址相加得到线性地址", "物理地址与物理内存",
    "逐级查询页表", "稀疏虚拟地址空间中的多级页表", "32 位虚拟地址到 44 位物理地址的例题",
    "页目录项中的保护位", "32 位地址的两级分页", "PSE 与页大小标志",
    "4 MB 大页的寻址", "4 KB 和 4 MB 页混用", "物理地址扩展与控制寄存器",
    "PAE 页帧号与偏移量", "PAE 模式下的分级地址转换", "PAE 下的 2 MB 大页",
    "TLB 与 CPU 缓存的职责", "分页控制寄存器字段", "大页映射与页表自身的粒度",
    "自引用页目录的地址关系", "自引用映射中的页表项寻址", "自引用映射中的页目录项寻址",
    "分段与分页结合的地址转换", "MOV 指令中的地址宽度与操作数宽度", "MOV 指令源操作数与目的操作数",
)


def quoted(value):
    return json.dumps(value, ensure_ascii=False)


def algorithm(match):
    """Render physical code lines, including the manuscript's inline comments."""
    title, parameters, lines = match.groups()
    code = dedent(lines).strip("\n")
    code = re.sub(r"#comment\(\[([^\]]*)\]\)", r"  // \1", code)
    code = re.sub(r"#[id]\b", "", code)
    code = code.replace("#sym.lt", "<").replace("#sym.times", "×").replace(r"\_", "_")
    code = "\n".join(line.rstrip().removesuffix("\\").rstrip() for line in code.splitlines())
    return f"#sudo({quoted(title)}, {quoted(parameters)}, {quoted(code.strip())})"


def numerical_body(text):
    # These originals use the same print preamble and define aliases for symbols.
    start = re.search(r"(?m)^= ", text).start()
    body = text[start:]
    for name, symbol in re.findall(r"#let (\w+) = (sym\.\w+)", text[:start]):
        body = re.sub(rf"#{name}(?![\w-])", f"#{symbol}", body)
    # Legacy Symbol-font code points and an ASCII grave used as a math prime.
    body = body.translate(str.maketrans({"": "∈", "": "≤", "": "≥"}))
    body = body.replace("g`(zeta_n)", "g'(zeta_n)")
    return ALGORITHM.sub(algorithm, body)


def assembly_body(text):
    # The instruction reference precedes the first chapter in this manuscript.
    body = text[text.index("#align(center,"):]
    body = body.replace("#pagebreak()", "")
    # Preserve both columns in source order on narrow screens; Typst's print
    # grid has no HTML counterpart. Discard the print-only type size/alignment.
    body = body.replace("#grid(", "#flow-columns(")
    body = body.replace("#align(center,", "#print-align(center,")
    body = re.sub(r'(#?)text\((?:7|13)pt', r'\1print-size(0pt', body)
    body = body.replace("[LOOPZ/LOOPE],[],[CX为0时循环跳转],",
                        "[LOOPZ/LOOPE],[],[CX为0时循环跳转],[],[],[],[],")
    body = body.replace("[LOOPNZ/LOOPNE],[],[CX不为0时循环跳转],",
                        "[LOOPNZ/LOOPNE],[],[CX不为0时循环跳转],[],[],[],[],")
    # The first eight source tables have explicit column names.
    body = re.sub(r"(?m)^(\s*)(\[(?:指令|名称|数量)\],\[[^\n]+),$", r"\1table.header(\2),", body)
    return "= 指令速查\n\n" + body


ASSEMBLY_LAYOUT = """\
#let print-align(position, body) = body
#let print-size(size, body) = body
#let flow-columns(..cells) = {
  for cell in cells.pos() { html.div(cell) }
}
#show table: it => html.div(style: "max-width:100%;overflow-x:auto", it)

"""

NUMERICAL_LAYOUT = """\
// The original slides have transparent backgrounds and black lettering.
#let note-slide(path, alt: none) = context {
  let size = measure(image(path))
  html.img(src: path, alt: alt, loading: "lazy", decoding: "async",
    width: int(size.width.pt()), height: int(size.height.pt()), style: "background:white")
}

"""


def convert_all(repo: Path):
    for slug, (title, description) in COURSES.items():
        source = repo / "source" / slug
        out = repo / "content" / "Notes" / slug
        out.mkdir(parents=True, exist_ok=True)
        text = (source / "LectureNotes.typ").read_text(encoding="utf-8")
        if slug == "Assembly_IO":
            body = assembly_body(text)
        else:
            body = numerical_body(text)

        # Resolve using actual names so links also work on case-sensitive hosts.
        images = {p.name.casefold(): p for p in (source / "img").glob("*")}

        def copy_image(match):
            image = images[Path(match[1]).name.casefold()]
            dest = out / "img" / image.name
            dest.parent.mkdir(exist_ok=True)
            if not dest.exists() or not filecmp.cmp(image, dest, shallow=False):
                shutil.copyfile(image, dest)
            if slug == "Assembly_IO":
                alt = ASSEMBLY_FIGURES[int(image.stem) - 1]
                return f'image("img/{image.name}", alt: {quoted(alt)})'
            alt = NUMERICAL_FIGURES[image.stem.casefold()]
            return f'note-slide("img/{image.name}", alt: {quoted(alt)})'

        body = IMAGE.sub(copy_image, body)
        body = re.sub(r"(?m)^([ \t]*)(=+)(?= )", r"\1=\2", body)
        header = (
            '#import "/config.typ": template\n'
            '#import "/tufted-lib/components.typ": *\n'
            f'#show: template.with(title: {quoted(title)}, description: {quoted(description)})\n\n'
        )
        if slug == "Assembly_IO":
            header += ASSEMBLY_LAYOUT
        if slug == "Numerical_Analysis":
            header += NUMERICAL_LAYOUT
        result = f"{header}= {title}\n\n{body.rstrip()}\n"
        page = out / "index.typ"
        if not page.exists() or page.read_text(encoding="utf-8") != result:
            page.write_text(result, encoding="utf-8")


if __name__ == "__main__":
    convert_all(Path(__file__).resolve().parents[1])
