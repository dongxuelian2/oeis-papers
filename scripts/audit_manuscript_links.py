#!/usr/bin/env python3
"""Audit every published manuscript, repair source links, and validate PDF targets."""
from pathlib import Path
import json
import re
import subprocess
import tempfile
from urllib.parse import unquote, quote, urlsplit
import fitz
from link_manuscript_artifacts import ROOT, BASE, tracked, candidates, uri, patch_tex, patch_pdf

REPO = "https://github.com/dongxuelian2/oeis-papers/"
EXT = r"py|json|csv|tsv|txt|sage|lean|md|sh|jl|gp|ipynb|npz|dat|yaml|yml|tex|pdf"
FILE = re.compile(r"(?<![\w./-])(?:[\w.-]+/)*[\w-][\w.-]*\.(?:" + EXT + r")(?![\w/-]|\.[\w])")
ARTIFACT_BLOCK = "% BEGIN repository artifact links"
def sha_paths():
    return set(subprocess.check_output(["git","ls-files","-z"],cwd=ROOT).decode().split("\0"))
def get_main(pdf):
    return pdf.with_suffix(".tex")
def ensure_source(pdf, names):
    tex = get_main(pdf)
    old = tex.read_text(encoding="utf-8")
    patch_tex(tex, names)
    src = tex.read_text(encoding="utf-8")
    # A direct verification link should survive rebuilding the manuscript.
    scripts = sorted(set(p for p in names.values() if p.suffix == ".py"))
    primary = next((p for p in scripts if p.parent == pdf.parent and p.name == "verify.py"), None)
    if primary is None:
        primary = next((p for p in scripts if p.parent == pdf.parent and p.name.startswith("verify")), None)
    if primary is None:
        primary = next(iter(scripts), None)
    if primary and not any(uri(p) in src for p in scripts):
        if ARTIFACT_BLOCK in src:
            raise RuntimeError(f"Stale generated artifact block: {tex}")
        if not re.search(r"\\(?:usepackage|RequirePackage)(?:\[[^\]]*\])?\{[^}]*\bhyperref\b",src):
            src = src.replace(r"\begin{document}",r"\usepackage{hyperref}"+"\n"+r"\begin{document}",1)
        folder = pdf.parent.relative_to(ROOT).as_posix()
        note = (
            "\n"+ARTIFACT_BLOCK+"\n"
            + r"\par\smallskip\noindent\textbf{Research artifacts.} "
            + r"\href{"+uri(primary)+r"}{Verification script}; "
            + r"\href{"+REPO+"tree/main/"+quote(folder,safe="/")+r"}{supporting files}."+"\n"
            + "% END repository artifact links\n\n"
        )
        # Insert outside any literal code environment, before references.
        match = re.search(r"\\begin\{thebibliography\}|\\bibliography\{|\\end\{document\}",src)
        if not match:
            raise RuntimeError(f"No safe insertion point: {tex}")
        src = src[:match.start()]+note+src[match.start():]
        tex.write_text(src,encoding="utf-8")
    return src != old, primary
def build(pdf):
    tex=get_main(pdf)
    with tempfile.TemporaryDirectory(prefix="oeis-latex-") as tmp:
        result=subprocess.run(["latexmk","-pdf","-interaction=nonstopmode","-halt-on-error","-outdir="+tmp,tex.name],
            cwd=tex.parent,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=180)
        new=Path(tmp)/pdf.name
        if result.returncode or not new.is_file():
            print(result.stdout[-4000:],flush=True)
            raise RuntimeError(f"Compilation failed: {tex.relative_to(ROOT)}")
        pdf.write_bytes(new.read_bytes())
def audit(pdf,names,paths):
    issues=[]
    external=[]
    linked=set()
    unresolved=set()
    hits=0
    with fitz.open(pdf) as doc:
        for page in doc:
            links=page.get_links()
            for link in links:
                u=link.get("uri","")
                if link["kind"] in (fitz.LINK_GOTOR,fitz.LINK_LAUNCH):
                    issues.append(f"page {page.number+1}: external local-file action {link}")
                if not u:
                    continue
                if not urlsplit(u).scheme:
                    issues.append(f"page {page.number+1}: relative URI {u}")
                if u.startswith(REPO+"blob/main/") or u.startswith(REPO+"tree/main/"):
                    path=unquote(urlsplit(u).path.split("/main/",1)[1])
                    if path not in paths and not any(p.startswith(path.rstrip("/")+"/") for p in paths):
                        issues.append(f"page {page.number+1}: missing repository target {u}")
                    linked.add(path)
                else:
                    external.append(u)
            for block in page.get_text("rawdict")["blocks"]:
                for line in block.get("lines",[]):
                    chars=[c for span in line["spans"] for c in span["chars"]]
                    s="".join(c["c"] for c in chars)
                    for m in FILE.finditer(s):
                        name=m.group()
                        rect=fitz.Rect()
                        for c in chars[m.start():m.end()]:
                            rect |= fitz.Rect(c["bbox"])
                        covering=[l for l in links if not rect.is_empty and (rect & l["from"]).get_area() > 0.35*rect.get_area()]
                        if name in names:
                            hits+=1
                            target=uri(names[name])
                            if not any(l.get("uri")==target for l in covering):
                                if not any(l.get("uri","").startswith(("https://oeis.org/","http://oeis.org/")) for l in covering):
                                    issues.append(f"page {page.number+1}: unlinked or incorrect {name}")
                        elif not covering:
                            unresolved.add(name)
        pages=len(doc)
    return dict(paper=pdf.relative_to(ROOT).as_posix(),pages=pages,artifact_mentions=hits,
                repository_targets=sorted(linked),external_uri_count=len(set(external)),
                unmatched_file_like_text=sorted(unresolved),issues=issues)
def main():
    files=tracked()
    paths=sha_paths()
    pdfs=sorted(p for p in files if p.suffix==".pdf" and p.is_relative_to(ROOT/"papers"))
    report=[]
    for pdf in pdfs:
        names=candidates(pdf.parent,files)
        source_changed,primary=ensure_source(pdf,names)
        # Compile updated sources and previously patched sources containing
        # artifact hrefs, then repeat annotation repair for literal code.
        src=get_main(pdf).read_text(encoding="utf-8")
        if source_changed or any(uri(p) in src for p in set(names.values())):
            build(pdf)
        patch_pdf(pdf,names)
        item=audit(pdf,names,paths)
        if primary and not any(p.endswith(".py") for p in item["repository_targets"]):
            item["issues"].append("No direct Python verification link")
        report.append(item)
        print(json.dumps(item,ensure_ascii=False),flush=True)
    out=ROOT/"scripts"/"manuscript-link-audit.json"
    out.write_text(json.dumps(report,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    bad=[r for r in report if r["issues"]]
    print(f"AUDIT: {len(report)} manuscripts, {sum(r['pages'] for r in report)} pages, {sum(r['artifact_mentions'] for r in report)} filename references, {len(bad)} manuscripts with issues",flush=True)
    if bad:
        raise SystemExit(1)
if __name__=="__main__":
    main()
