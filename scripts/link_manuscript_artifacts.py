#!/usr/bin/env python3
"""Link existing research artifacts in canonical manuscripts and their PDFs."""
from pathlib import Path
from urllib.parse import quote, urlsplit
import argparse
import re
import subprocess
import fitz

ROOT = Path(__file__).resolve().parents[1]
BASE = "https://github.com/dongxuelian2/oeis-papers/blob/main/"
SUFFIXES = {".py", ".json", ".csv", ".tsv", ".txt", ".sage", ".lean", ".md", ".sh", ".jl", ".gp", ".ipynb", ".npz", ".gz", ".zip", ".log", ".dat", ".toml", ".yaml", ".yml", ".tex", ".pdf"}
MACRO = re.compile(r"\\(?:texttt|path|nolinkurl)\{([^{}]+)\}|\\verb\*?([^a-zA-Z\s])([^\n]*?)\2")
def tracked():
    return [ROOT / p for p in subprocess.check_output(
        ["git", "ls-files", "-z"], cwd=ROOT).decode().split("\0") if p]

def candidates(folder, files):
    names = {}
    ambiguous = set()
    for p in files:
        if not p.is_relative_to(folder) or p.suffix.lower() not in SUFFIXES:
            continue
        if p.suffix.lower() in {".tex", ".pdf"}:
            continue
        rel = p.relative_to(folder).as_posix()
        for name in {rel, p.name}:
            if name in names and names[name] != p:
                ambiguous.add(name)
            else:
                names[name] = p
    return {k: v for k, v in names.items() if k not in ambiguous and v.is_file()}

def uri(p):
    return BASE + quote(p.relative_to(ROOT).as_posix(), safe="/")

def patch_tex(path, names):
    old = path.read_text(encoding="utf-8")
    def line_patch(line):
        # Leave existing links, comments, and literal code environments alone.
        if r"\href" in line or r"\url" in line or line.lstrip().startswith("%"):
            return line
        def replace(m):
            name = (m.group(1) or m.group(3)).replace(r"\_", "_")
            p = names.get(name)
            if p is None:
                return m.group(0)
            label = m.group(0) if m.group(0).startswith(r"\texttt") else r"\nolinkurl{" + name + "}"
            return r"\href{" + uri(p) + "}{" + label + "}"
        return MACRO.sub(replace, line)
    lines = []
    literal = False
    for line in old.splitlines(keepends=True):
        if re.search(r"\\begin\{(?:verbatim\*?|lstlisting|minted)\}", line):
            literal = True
        lines.append(line if literal else line_patch(line))
        if re.search(r"\\end\{(?:verbatim\*?|lstlisting|minted)\}", line):
            literal = False
    new = "".join(lines)
    if new == old:
        return False
    if "hyperref" not in old:
        # Do not introduce a package into included fragments automatically.
        if r"\begin{document}" not in old:
            return False
        new = new.replace(r"\begin{document}", r"\usepackage{hyperref}" + "\n" + r"\begin{document}", 1)
    path.write_text(new, encoding="utf-8")
    return True

def overlap(a, b):
    return (a & b).get_area() > 0.35 * a.get_area()

def patch_pdf(path, names):
    if not names:
        return 0
    pattern = re.compile(r"(?<![\w./-])(?:" + "|".join(
        re.escape(s) for s in sorted(names, key=len, reverse=True)) + r")(?![\w/-]|\.[\w])")
    doc = fitz.open(path)
    before = [p.get_text() for p in doc]
    expected = []
    for page in doc:
        existing = page.get_links()
        for block in page.get_text("rawdict")["blocks"]:
            for line in block.get("lines", []):
                chars = [c for span in line["spans"] for c in span["chars"]]
                text = "".join(c["c"] for c in chars)
                for m in pattern.finditer(text):
                    rect = fitz.Rect()
                    for c in chars[m.start():m.end()]:
                        rect |= fitz.Rect(c["bbox"])
                    if rect.is_empty:
                        continue
                    target = uri(names[m.group()])
                    intersect = [l for l in existing if overlap(rect, l["from"])]
                    if intersect:
                        # Preserve established external citations and internal cross-references.
                        if any(l.get("uri") == target for l in intersect):
                            continue
                        local = [l for l in intersect if l.get("uri") and not urlsplit(l["uri"]).scheme in {"http", "https", "mailto"}]
                        if len(local) != len(intersect):
                            continue
                        for l in local:
                            page.delete_link(l)
                            existing.remove(l)
                    page.insert_link({"kind": fitz.LINK_URI, "from": rect, "uri": target})
                    expected.append((page.number, rect, target))
                    existing.append({"from": rect, "uri": target})
    if not expected:
        doc.close()
        return 0
    tmp = path.with_name(path.stem + ".links-tmp.pdf")
    doc.save(tmp, garbage=3, deflate=True)
    doc.close()
    with fitz.open(tmp) as check:
        assert before == [p.get_text() for p in check], path
        for n, rect, target in expected:
            assert any(l.get("uri") == target and overlap(rect, l["from"])
                       for l in check[n].get_links()), (path, n, target)
    tmp.replace(path)
    return len(expected)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--pdf-only", action="store_true")
    args = parser.parse_args()
    files = tracked()
    papers = ROOT / "papers"
    total = 0
    for folder in sorted(p for p in papers.iterdir() if p.is_dir()):
        names = candidates(folder, files)
        for path in sorted(p for p in files if p.is_relative_to(folder) and p.suffix == ".tex" and p.parent == folder):
            if not args.pdf_only and patch_tex(path, names):
                print("SOURCE", path.relative_to(ROOT))
        for path in sorted(p for p in files if p.is_relative_to(folder) and p.suffix == ".pdf"):
            n = patch_pdf(path, names)
            if n:
                print("PDF", path.relative_to(ROOT), n)
                total += n
    print("Verified newly added PDF links:", total)

if __name__ == "__main__":
    main()
