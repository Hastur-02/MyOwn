#!/usr/bin/env python3
"""
非破坏性 Typst 笔记转换脚本

读取 source/ 下的原始 .typ 笔记文件，输出转换后的 .typ 文件到 content/ 目录。
转换过程中不修改 source/ 下的任何文件。

转换内容：
1. 删除 PDF 专用包导入 (showybox, codly, colorful-boxes, fletcher, syntree, algo 等)
2. 删除自定义函数定义 (#let theo(...) = ... 等)
3. 删除 PDF 设置 (#set page/par/heading/text/table 等)
4. 替换符号别名 (#exist -> #sym.exists 等)
5. 替换图表调用 (#tree(...) / #diagram(...) -> [图表占位])
6. 清理伪代码体中的标记 (#i / #d / #comment[...] 等)
7. 注入 Tufted 模板头部
"""

import re
import sys
from pathlib import Path


# ============================================================================
# 文件映射配置
# ============================================================================

FILES = [
    {
        "source": "source/Compiler_Principles/LectureNotes.typ",
        "output": "content/Notes/Compiler_Principles/index.typ",
        "title": "2024 ZJU 编译原理课程笔记",
        "description": "浙江大学 2024 编译原理课程笔记",
        "date": "2024",
    },
]


# ============================================================================
# 括号/方括号匹配辅助函数
# ============================================================================


def find_matching_paren(text: str, start: int) -> int:
    """从位置 start (应为 '(' 的位置) 开始查找匹配的 ')'。
    返回匹配 ')' 的下标 + 1（即整个调用片段的结束位置）。"""
    i = start
    assert text[i] == "("
    depth = 1
    i += 1
    in_backtick = False
    in_str_double = False
    in_str_single = False
    n = len(text)
    while i < n and depth > 0:
        ch = text[i]
        # 代码块处理 ```
        if text[i : i + 3] == "```":
            in_backtick = not in_backtick
            i += 3
            continue
        if in_backtick:
            i += 1
            continue
        # 字符串
        if ch == '"' and not in_str_single:
            if i > 0 and text[i - 1] == "\\":
                i += 1
                continue
            in_str_double = not in_str_double
            i += 1
            continue
        if ch == "'" and not in_str_double:
            if i > 0 and text[i - 1] == "\\":
                i += 1
                continue
            in_str_single = not in_str_single
            i += 1
            continue
        if in_str_double or in_str_single:
            i += 1
            continue
        # 普通字符
        if ch in "([{":
            depth += 1
            i += 1
        elif ch in ")]}":
            depth -= 1
            if depth == 0:
                return i + 1
            i += 1
        else:
            i += 1
    return i


def find_matching_bracket(text: str, start: int) -> int:
    """从位置 start (应为 '[' 的位置) 开始查找匹配的 ']'。"""
    i = start
    assert text[i] == "["
    depth = 1
    i += 1
    in_backtick = False
    in_str_double = False
    in_str_single = False
    n = len(text)
    while i < n and depth > 0:
        ch = text[i]
        if text[i : i + 3] == "```":
            in_backtick = not in_backtick
            i += 3
            continue
        if in_backtick:
            i += 1
            continue
        if ch == '"' and not in_str_single:
            if i > 0 and text[i - 1] == "\\":
                i += 1
                continue
            in_str_double = not in_str_double
            i += 1
            continue
        if ch == "'" and not in_str_double:
            if i > 0 and text[i - 1] == "\\":
                i += 1
                continue
            in_str_single = not in_str_single
            i += 1
            continue
        if in_str_double or in_str_single:
            i += 1
            continue
        if ch in "([{":
            depth += 1
            i += 1
        elif ch in ")]}":
            depth -= 1
            if depth == 0:
                return i + 1
            i += 1
        else:
            i += 1
    return i


# ============================================================================
# 阶段 A: 找到内容起始位置
# ============================================================================


def find_content_start(text: str) -> int:
    """找到第一个顶级标题行（以 `= ` 开头但不是 `== `）的下标。
    如果找不到，返回 0。"""
    lines = text.split("\n")
    for i, ln in enumerate(lines):
        stripped = ln.lstrip()
        if (
            stripped.startswith("=")
            and not stripped.startswith("==")
            and len(stripped) > 1
            and stripped[1] != "="
        ):
            # 返回该行在原 text 中的起始位置
            pos = 0
            for j in range(i):
                pos += len(lines[j]) + 1  # +1 for newline
            return pos
    return 0


# ============================================================================
# 阶段 B: 逐行删除 PDF 专用代码
# ============================================================================

# 需要删除的 #let 自定义函数名
LET_NAMES_TO_REMOVE = [
    "theo", "lemma", "corollary", "def", "note", "sum", "eg", "stick",
    "red1", "blue1", "green1", "yellow1", "redb", "blueb", "blkb",
    "sudo", "algo", "showybox", "colorbox", "slantedColorbox",
    "outlinebox", "stickybox", "tree", "diagram", "node", "edge",
    "pill", "parallelogram", "diamond", "hexagon", "brace",
    "exist", "emptyset", "in1", "omega", "alpha", "beta", "gamma",
    "delta", "epsilon", "zeta", "eta", "theta", "iota", "kappa",
    "lambda", "mu", "nu", "xi", "pi", "rho", "sigma", "tau",
    "upsilon", "phi", "chi", "psi",
]

# 需要删除的 #import @preview 包名
PDF_PACKAGES = [
    "showybox", "codly", "colorful-boxes", "fletcher", "syntree",
    "algo", "timeliney", "cuti", "numbly", "indenta",
]


def _line_balance(line: str) -> tuple[int, int, int]:
    """计算一行中括号的平衡度（忽略字符串和代码块内）。
    返回 (paren_diff, bracket_diff, brace_diff)。"""
    paren = 0
    bracket = 0
    brace = 0
    in_backtick = False
    in_str_double = False
    in_str_single = False
    i = 0
    n = len(line)
    while i < n:
        ch = line[i]
        if line[i : i + 3] == "```":
            in_backtick = not in_backtick
            i += 3
            continue
        if in_backtick:
            i += 1
            continue
        if ch == '"' and not in_str_single:
            if i > 0 and line[i - 1] == "\\":
                i += 1
                continue
            in_str_double = not in_str_double
            i += 1
            continue
        if ch == "'" and not in_str_double:
            if i > 0 and line[i - 1] == "\\":
                i += 1
                continue
            in_str_single = not in_str_single
            i += 1
            continue
        if in_str_double or in_str_single:
            i += 1
            continue
        if ch == "(":
            paren += 1
        elif ch == ")":
            paren -= 1
        elif ch == "[":
            bracket += 1
        elif ch == "]":
            bracket -= 1
        elif ch == "{":
            brace += 1
        elif ch == "}":
            brace -= 1
        i += 1
    return paren, bracket, brace


def remove_pdf_lines(body: str) -> str:
    """逐行扫描，删除 PDF 专用的导入、定义、设置等行。
    支持跨多行的表达式（通过括号深度判断）。"""
    lines = body.split("\n")
    new_lines = []
    i = 0
    n = len(lines)
    while i < n:
        ln = lines[i]
        stripped = ln.strip()

        # 判断是否需要跳过当前行（可能跨多行）
        should_skip = False
        skip_lines = 1

        # 1. 删除 #import "@preview/..." 行
        if stripped.startswith("#import \"@preview/"):
            should_skip = True
        # 也删除 #import "fletcher..." 等
        elif stripped.startswith("#import \"fletcher"):
            should_skip = True
        # 删除 #import fletcher.shapes: ... 等（无引号形式）
        elif re.match(r"^#import\s+fletcher\b", stripped):
            should_skip = True

        # 2. 删除 #let <name>(...) = ... 自定义函数定义
        elif stripped.startswith("#let "):
            # 提取 let 后的标识符
            m = re.match(r"^#let\s+([A-Za-z_][A-Za-z0-9_-]*)\s*[\(\[:=]", stripped)
            if m:
                name = m.group(1)
                if name in LET_NAMES_TO_REMOVE:
                    should_skip = True

        # 3. 删除 #set heading/par/page/text/table 等
        elif re.match(r"^#set\s+(heading|par|page|text|table)\s*\(", stripped):
            should_skip = True

        # 4. 删除 #show: codly-init / fix-indent / show-cn-fakebold
        elif (
            stripped.startswith("#show: codly-init")
            or stripped.startswith("#show:fix-indent")
            or stripped.startswith("#show: fix-indent")
            or stripped.startswith("#show: show-cn-fakebold")
        ):
            should_skip = True

        # 5. 删除 #show outline.entry: ...
        elif stripped.startswith("#show outline.entry"):
            should_skip = True

        # 6. 删除 #outline(...)
        elif stripped.startswith("#outline("):
            should_skip = True

        # 7. 删除 #codly(...)
        elif stripped.startswith("#codly("):
            should_skip = True

        # 8. 删除 #pagebreak()
        elif stripped.startswith("#pagebreak("):
            should_skip = True

        # 9. 删除 #align(right, text()[ ... 最后编辑于 ... ]) 行
        elif "最后编辑于" in stripped and "#align" in stripped:
            should_skip = True

        # 10. 删除标题块 #align(center, text(30pt)[ 编译原理笔记 ]) 等
        elif re.match(r"^#align\(center,\s*text\(\d+pt\)\[", stripped):
            should_skip = True

        if should_skip:
            # 消耗跨多行的表达式，直到括号平衡
            total = ln
            p, b, br = _line_balance(total)
            while (p > 0 or b > 0 or br > 0) and i + 1 < n:
                i += 1
                total += "\n" + lines[i]
                p, b, br = _line_balance(total)
            i += 1
            continue

        new_lines.append(ln)
        i += 1

    return "\n".join(new_lines)


# ============================================================================
# 阶段 C: 替换符号别名
# ============================================================================

SYM_ALIASES = {
    "exist": "sym.exists",
    "emptyset": "sym.emptyset",
    "in1": "sym.in",
    "omega": "sym.omega",
    "alpha": "sym.alpha",
    "beta": "sym.beta",
    "gamma": "sym.gamma",
    "delta": "sym.delta",
    "epsilon": "sym.epsilon",
    "zeta": "sym.zeta",
    "eta": "sym.eta",
    "theta": "sym.theta",
    "iota": "sym.iota",
    "kappa": "sym.kappa",
    "lambda": "sym.lambda",
    "mu": "sym.mu",
    "nu": "sym.nu",
    "xi": "sym.xi",
    "pi": "sym.pi",
    "rho": "sym.rho",
    "sigma": "sym.sigma",
    "tau": "sym.tau",
    "upsilon": "sym.upsilon",
    "phi": "sym.phi",
    "chi": "sym.chi",
    "psi": "sym.psi",
}


def replace_sym_aliases(body: str) -> str:
    """将符号别名 (#exist, #alpha 等) 替换为标准形式 (#sym.exists, #sym.alpha 等)。
    按别名长度从长到短排序，避免前缀冲突。"""
    for alias in sorted(SYM_ALIASES.keys(), key=len, reverse=True):
        full = SYM_ALIASES[alias]
        # 只替换 #alias 后面不是字母数字/下划线的情况
        # 注意：不排除 '.'，因为 #alpha. 可能是 #sym.alpha 加句号
        pattern = re.compile(r"#" + re.escape(alias) + r"(?![A-Za-z0-9_])")
        body = pattern.sub("#" + full, body)
    return body


# ============================================================================
# 阶段 D: 替换 tree/diagram 调用
# ============================================================================


def replace_func_call(text: str, func_name: str, replacement_fn) -> str:
    """在 text 中替换所有 `#func_name(...)` 形式的调用。
    replacement_fn(arg_text) -> replacement_text"""
    pattern = re.compile(r"#" + re.escape(func_name) + r"\s*\(")
    result = []
    pos = 0
    while True:
        m = pattern.search(text, pos)
        if not m:
            result.append(text[pos:])
            break
        result.append(text[pos : m.start()])
        paren_open = m.end() - 1
        paren_close_excl = find_matching_paren(text, paren_open)
        arg_text = text[paren_open + 1 : paren_close_excl - 1]
        replacement = replacement_fn(arg_text)
        result.append(replacement)
        pos = paren_close_excl
    return "".join(result)


def replace_tree_diagram(body: str) -> str:
    """替换 #tree(...) 和 #diagram(...) 为 [图表占位]。"""
    body = replace_func_call(body, "tree", lambda args: "[图表占位]")
    body = replace_func_call(body, "diagram", lambda args: "[图表占位]")
    return body


# ============================================================================
# 阶段 D2: 替换 showybox/colorbox/stickybox 等直接调用
# ============================================================================


def _split_top_level_args(args_text: str) -> list:
    """按顶层逗号分割参数字符串，返回列表。"""
    args = []
    current = []
    depth_paren = depth_bracket = depth_brace = 0
    in_str_double = in_str_single = in_backtick = False
    i = 0
    n = len(args_text)
    while i < n:
        ch = args_text[i]
        if args_text[i : i + 3] == "```":
            in_backtick = not in_backtick
            current.append(ch)
            i += 1
            continue
        if in_backtick:
            current.append(ch)
            i += 1
            continue
        if ch == '"' and not in_str_single:
            if i > 0 and args_text[i - 1] == "\\":
                current.append(ch)
                i += 1
                continue
            in_str_double = not in_str_double
            current.append(ch)
            i += 1
            continue
        if ch == "'" and not in_str_double:
            if i > 0 and args_text[i - 1] == "\\":
                current.append(ch)
                i += 1
                continue
            in_str_single = not in_str_single
            current.append(ch)
            i += 1
            continue
        if in_str_double or in_str_single:
            current.append(ch)
            i += 1
            continue
        if ch == "(":
            depth_paren += 1
            current.append(ch)
        elif ch == ")":
            depth_paren -= 1
            current.append(ch)
        elif ch == "[":
            depth_bracket += 1
            current.append(ch)
        elif ch == "]":
            depth_bracket -= 1
            current.append(ch)
        elif ch == "{":
            depth_brace += 1
            current.append(ch)
        elif ch == "}":
            depth_brace -= 1
            current.append(ch)
        elif ch == "," and depth_paren == 0 and depth_bracket == 0 and depth_brace == 0:
            args.append("".join(current).strip())
            current = []
            i += 1
            continue
        else:
            current.append(ch)
        i += 1
    last = "".join(current).strip()
    if last:
        args.append(last)
    return args


def _extract_showybox_args(args_text: str) -> tuple:
    """从 showybox 参数中提取 title 和 body。
    showybox(title: "...", footer: [...], frame: (...), [body])
    返回 (title, body_text)。"""
    args = _split_top_level_args(args_text)
    title = None
    body_parts = []
    style_keys = {
        "footer-style", "header-style", "frame", "title-style", "breakable",
        "body-inset", "sep-thickness", "radius", "thickness", "dash",
        "border-color", "title-color", "rotation", "width", "inset",
        "outset", "columns", "spacing", "align", "stroke", "fill",
        "comment-styles", "comment-prefix", "parameters", "indent-size",
        "indent-guides", "row-gutter", "column-gutter",
    }
    for a in args:
        stripped = a.strip()
        if not stripped:
            continue
        # 关键字参数 key: value
        m = re.match(r"^(\w[\w-]*)\s*[:=]\s*(.+)$", stripped, re.DOTALL)
        if m:
            key = m.group(1).lower()
            value = m.group(2).strip()
            if key == "title":
                # 提取标题文本
                if value.startswith('"') and value.endswith('"') and len(value) >= 2:
                    title = value[1:-1]
                elif value.startswith("[") and value.endswith("]"):
                    inner = value[1:-1].strip()
                    # 移除 #emph(...) 等标记
                    title = re.sub(r"#\w+(?:\([^\)]*\))?", "", inner).strip()
                else:
                    title = value
            elif key in style_keys:
                # 样式参数，忽略
                pass
            elif key in ("footer", "header", "body", "proof"):
                # 内容参数
                if value.startswith("[") and value.endswith("]"):
                    body_parts.append(value[1:-1].strip())
                elif value.startswith('"') and value.endswith('"') and len(value) >= 2:
                    body_parts.append(value[1:-1])
            else:
                # 未知关键字，若 value 含 [...] 则提取内容
                if value.startswith("[") and value.endswith("]"):
                    body_parts.append(value[1:-1].strip())
        elif stripped.startswith("[") and stripped.endswith("]"):
            # 位置参数内容块
            body_parts.append(stripped[1:-1].strip())
        elif stripped.startswith('"') and stripped.endswith('"') and len(stripped) >= 2:
            if title is None:
                title = stripped[1:-1]
            else:
                body_parts.append(stripped[1:-1])

    body = "\n\n".join(p for p in body_parts if p and p.strip())
    return title, body


def _clean_pseudocode_markers(content: str) -> str:
    """从内容中清理伪代码标记：#i, #d, #comment[...]。"""
    content = re.sub(r"#i(?![A-Za-z0-9_])", "", content)
    content = re.sub(r"#d(?![A-Za-z0-9_])", "", content)
    content = re.sub(r"#comment\[[^\]]*\]", "", content)
    return content


def replace_showybox_calls(body: str) -> str:
    """替换 #showybox(...) / #colorbox(...) / #stickybox(...) 等直接调用
    为 #eg(title, body) 组件调用。"""

    def builder(arg_text: str) -> str:
        title, content = _extract_showybox_args(arg_text)
        # 清理伪代码标记（showybox 内可能嵌套 algo/sudo 内容）
        content = _clean_pseudocode_markers(content)
        if title and content:
            return f'\n#eg("{title}", [\n{content}\n])\n'
        elif title:
            return f'\n#eg("{title}", [])\n'
        elif content:
            return f"\n[\n{content}\n]\n"
        return ""

    for fn_name in ["showybox", "colorbox", "slantedColorbox", "outlinebox"]:
        body = replace_func_call(body, fn_name, builder)

    # stickybox -> stick
    def sticky_builder(arg_text: str) -> str:
        title, content = _extract_showybox_args(arg_text)
        content = _clean_pseudocode_markers(content)
        if content:
            return f"\n#stick([\n{content}\n])\n"
        return ""

    body = replace_func_call(body, "stickybox", sticky_builder)
    return body


# ============================================================================
# 阶段 E: 清理伪代码体
# ============================================================================


def _clean_pseudocode_markers(content: str) -> str:
    """从内容中清理伪代码标记：#i, #d, #comment[...]。"""
    content = re.sub(r"#i(?![A-Za-z0-9_])", "", content)
    content = re.sub(r"#d(?![A-Za-z0-9_])", "", content)
    content = re.sub(r"#comment\[[^\]]*\]", "", content)
    return content


def _convert_sudo_call(arg_text: str) -> str:
    """转换 #sudo("title", "params", [body]) 调用。
    清理 body 中的伪代码标记，保留为 #sudo(title, params, [cleaned body])。"""
    args = _split_top_level_args(arg_text)
    if len(args) < 3:
        # 参数不足，直接清理整个文本
        return _clean_pseudocode_markers(arg_text)
    title = args[0]
    params = args[1]
    # 第 3 个参数是 body，可能是 [body] 或其他形式
    body_raw = ", ".join(args[2:])
    # 如果 body 是 [content] 形式，提取并清理
    body_match = re.match(r"^\[(.*)\]$", body_raw, re.DOTALL)
    if body_match:
        body_content = _clean_pseudocode_markers(body_match.group(1))
        return f'#sudo({title}, {params}, [\n{body_content}\n])'
    else:
        body_cleaned = _clean_pseudocode_markers(body_raw)
        return f'#sudo({title}, {params}, {body_cleaned})'


def _convert_algo_call(text: str, start: int) -> tuple:
    """转换 #algo(args)[body] 调用。
    返回 (replacement_text, end_position)。
    end_position 是整个 #algo(args)[body] 结束后的下一个位置。"""
    # 找到 #algo( 的位置
    paren_open = text.index("(", start)
    paren_close_excl = find_matching_paren(text, paren_open)
    args_text = text[paren_open + 1 : paren_close_excl - 1]

    # 检查 ) 后面是否紧跟 [ (可能跨空白)
    after_paren = paren_close_excl
    while after_paren < len(text) and text[after_paren] in " \t\r\n":
        after_paren += 1

    if after_paren < len(text) and text[after_paren] == "[":
        # 有 trailing [body]
        bracket_close_excl = find_matching_bracket(text, after_paren)
        body_content = text[after_paren + 1 : bracket_close_excl - 1]
        body_cleaned = _clean_pseudocode_markers(body_content)
        end_pos = bracket_close_excl
    else:
        # 没有 trailing body，body 可能在 args 内部
        body_cleaned = ""
        end_pos = paren_close_excl

    # 从 args 中提取 title
    title_value = None
    for a in _split_top_level_args(args_text):
        stripped = a.strip()
        m = re.match(r"^title\s*:\s*(.+)$", stripped, re.DOTALL)
        if m:
            title_value = m.group(1).strip()
            break

    # 构建替换文本
    if title_value is not None:
        replacement = f"#algo(title: {title_value}, [\n{body_cleaned}\n])"
    else:
        replacement = f"#algo([\n{body_cleaned}\n])"
    return replacement, end_pos


def clean_pseudocode(body: str) -> str:
    """转换 #sudo(...) 和 #algo(...)[...] 调用为组件调用，
    并清理伪代码标记 (#i, #d, #comment[...])。"""
    # 1. 转换 #sudo(...) - body 在 () 内部
    body = replace_func_call(body, "sudo", _convert_sudo_call)

    # 2. 转换 #algo(...)[...] - body 在 () 外部
    result = []
    pos = 0
    pattern = re.compile(r"#algo\s*\(")
    while True:
        m = pattern.search(body, pos)
        if not m:
            result.append(body[pos:])
            break
        result.append(body[pos : m.start()])
        replacement, end_pos = _convert_algo_call(body, m.start())
        result.append(replacement)
        pos = end_pos
    body = "".join(result)

    return body


# ============================================================================
# 阶段 F: 注入文件头
# ============================================================================


def inject_header(title: str, description: str, date: str, body: str) -> str:
    """在 body 前注入 Tufted 模板头部。"""
    header = (
        f'#import "../index.typ": template, tufted\n'
        f'#import "/tufted-lib/components.typ": *\n'
        f"#show: template.with(\n"
        f'  title: "{title}",\n'
        f'  description: "{description}",\n'
        f'  date: "{date}",\n'
        f")\n\n"
    )
    return header + body


# ============================================================================
# 阶段 G: 清理空白
# ============================================================================


def cleanup_whitespace(text: str) -> str:
    """清理多余空白：3+ 换行变 2 个，每行去除尾部空白。"""
    text = re.sub(r"\n{3,}", "\n\n", text)
    lines = [ln.rstrip() for ln in text.split("\n")]
    return "\n".join(lines).strip() + "\n"


# ============================================================================
# 主转换函数
# ============================================================================


def transform(text: str, title: str, description: str, date: str) -> str:
    """完整转换管线。"""
    # A: 找到内容起始
    start = find_content_start(text)
    body = text[start:]

    # B: 删除 PDF 专用行
    body = remove_pdf_lines(body)

    # C: 替换符号别名
    body = replace_sym_aliases(body)

    # C2: 替换已移除的数学符号 (sect -> inter, Typst 0.15+ 已移除 sect)
    body = re.sub(r"\bsect\b", "inter", body)

    # D: 替换 tree/diagram
    body = replace_tree_diagram(body)

    # D2: 替换 showybox/colorbox/stickybox 等直接调用
    body = replace_showybox_calls(body)

    # E: 清理伪代码体
    body = clean_pseudocode(body)

    # F: 注入文件头
    body = inject_header(title, description, date, body)

    # G: 清理空白
    body = cleanup_whitespace(body)

    return body


# ============================================================================
# 主入口
# ============================================================================


def main() -> int:
    base_dir = Path(__file__).parent
    for f in FILES:
        src = base_dir / f["source"]
        out = base_dir / f["output"]
        if not src.exists():
            print(f"❌ 源文件不存在: {src}", file=sys.stderr)
            return 1
        out.parent.mkdir(parents=True, exist_ok=True)
        text = src.read_text(encoding="utf-8")
        result = transform(text, f["title"], f["description"], f["date"])
        out.write_text(result, encoding="utf-8")
        print(f"✅ 转换完成: {src.name} -> {out} ({len(result)} chars)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
