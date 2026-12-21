"""Build the PDF guides from docs/guide-fr.md and docs/guide-en.md.

Markdown -> HTML with markdown-it-py (CommonMark + tables), then HTML -> PDF
with Microsoft Edge in headless mode (print to PDF).

Usage:  python tools/build-pdf.py
Needs:  pip install markdown-it-py ; Microsoft Edge installed.
"""
import html
import re
import subprocess
import sys
import tempfile
from pathlib import Path

from markdown_it import MarkdownIt

ROOT = Path(__file__).resolve().parent.parent
EDGE_CANDIDATES = [
    Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"),
    Path(r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"),
]

GUIDES = [
    ("fr", ROOT / "docs" / "guide-fr.md", ROOT / "pdf" / "Guide-LineageOS-14.1-SM-T110-FR.pdf", "Sommaire"),
    ("en", ROOT / "docs" / "guide-en.md", ROOT / "pdf" / "Guide-LineageOS-14.1-SM-T110-EN.pdf", "Contents"),
]

CSS = """
@page {
  size: A4;
  margin: 18mm 16mm 18mm 16mm;
  @bottom-center { content: counter(page) " / " counter(pages); font: 9pt 'Segoe UI', Arial, sans-serif; color: #666; }
}
html { font-family: 'Segoe UI', Calibri, Arial, sans-serif; font-size: 10.5pt; line-height: 1.45; color: #1d1d1f; }
body { margin: 0; }
h1 { font-size: 21pt; line-height: 1.2; color: #0b3d5c; margin: 0 0 6pt 0; }
h2 { font-size: 15pt; color: #0b3d5c; border-bottom: 1.5pt solid #0b3d5c; padding-bottom: 2pt; margin-top: 20pt; break-after: avoid; }
h3 { font-size: 12pt; color: #14507a; margin-top: 14pt; break-after: avoid; }
p, li { orphans: 3; widows: 3; }
hr { border: none; border-top: 0.75pt solid #c8ccd2; margin: 12pt 0; }
code { font-family: Consolas, 'Cascadia Mono', monospace; font-size: 9pt; background: #f1f3f5; padding: 0 2pt; border-radius: 2pt; overflow-wrap: anywhere; }
pre { background: #f6f8fa; border: 0.75pt solid #d8dde3; border-radius: 3pt; padding: 6pt 8pt; white-space: pre-wrap; overflow-wrap: anywhere; break-inside: avoid; }
pre code { background: none; padding: 0; font-size: 8.6pt; }
table { border-collapse: collapse; width: 100%; margin: 8pt 0; font-size: 9.2pt; break-inside: auto; }
th, td { border: 0.75pt solid #c8ccd2; padding: 3pt 5pt; vertical-align: top; text-align: left; }
th { background: #e8eef4; }
thead:not(:has(th:not(:empty))) { display: none; }
tr { break-inside: avoid; }
blockquote { margin: 8pt 0; padding: 5pt 10pt; border-left: 3pt solid #e0a800; background: #fff8e1; }
blockquote p { margin: 2pt 0; }
a { color: #0b5cad; text-decoration: none; overflow-wrap: anywhere; }
nav.toc { border: 0.75pt solid #c8ccd2; background: #fafbfc; padding: 6pt 12pt; margin: 10pt 0; break-inside: avoid; }
nav.toc h2 { border: none; margin: 2pt 0 4pt 0; font-size: 12pt; }
nav.toc ol { margin: 0; padding-left: 4pt; list-style: none; }
nav.toc li { margin: 1pt 0; }
"""


def slugify(text: str) -> str:
    text = re.sub(r"[^\w\s-]", "", text.lower(), flags=re.UNICODE)
    return re.sub(r"[\s_]+", "-", text).strip("-") or "section"


def md_to_html(md_text: str, lang: str, toc_title: str) -> str:
    md = MarkdownIt("commonmark").enable("table").enable("strikethrough")
    tokens = md.parse(md_text)
    toc = []
    used = set()
    for i, tok in enumerate(tokens):
        if tok.type == "heading_open" and tok.tag == "h2":
            title = tokens[i + 1].content
            slug = slugify(title)
            base, n = slug, 2
            while slug in used:
                slug = f"{base}-{n}"
                n += 1
            used.add(slug)
            tok.attrSet("id", slug)
            plain = re.sub(r"[`*]", "", title)
            toc.append((slug, plain))
    body = md.renderer.render(tokens, md.options, {})
    toc_html = (f'<nav class="toc"><h2>{html.escape(toc_title)}</h2><ol>'
                + "".join(f'<li><a href="#{s}">{html.escape(t)}</a></li>' for s, t in toc)
                + "</ol></nav>")
    # Table of contents right after the first horizontal rule (end of the title block).
    body = body.replace("<hr />", "<hr />" + toc_html, 1)
    title = html.escape(md_text.splitlines()[0].lstrip("# ").strip())
    return (f'<!DOCTYPE html><html lang="{lang}"><head><meta charset="utf-8">'
            f"<title>{title}</title><style>{CSS}</style></head><body>{body}</body></html>")


def main() -> int:
    edge = next((p for p in EDGE_CANDIDATES if p.exists()), None)
    if edge is None:
        print("Microsoft Edge not found")
        return 1
    (ROOT / "pdf").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for lang, src, out, toc_title in GUIDES:
            page = Path(tmp) / f"guide-{lang}.html"
            page.write_text(md_to_html(src.read_text(encoding="utf-8"), lang, toc_title), encoding="utf-8")
            cmd = [str(edge), "--headless=new", "--disable-gpu", "--no-first-run",
                   f"--user-data-dir={Path(tmp) / 'edge-profile'}",
                   "--no-pdf-header-footer", "--print-to-pdf-no-header",
                   f"--print-to-pdf={out}", page.as_uri()]
            subprocess.run(cmd, check=True, timeout=180, capture_output=True)
            print(f"{out.name}: {out.stat().st_size // 1024} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
