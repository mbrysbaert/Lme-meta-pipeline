"""docs/section8_draft.md -> Word file. Usage: python3 scripts/section8_docx.py out.docx   (pandoc, python-docx)"""
import os, subprocess, sys
from docx import Document
from docx.shared import Cm
out = os.path.abspath(sys.argv[1]); os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs"))
subprocess.run(["pandoc", "section8_draft.md", "-o", out], check=True)
d = Document(out); t = d.tables[0]; t.autofit = False; W = [3.4, 2, 3, 2, 1.6, 1.6, 1.6]
for c, w in zip(t._tbl.tblGrid.gridCol_lst, W): c.w = Cm(w)
for r in t.rows:
    for c, w in zip(r.cells, W): c.width = Cm(w)
    if "effects" in r.cells[0].text and not r.cells[1].text.strip():
        m = r.cells[0].merge(r.cells[-1])
        for p in m.paragraphs[1:]: p._p.getparent().remove(p._p)
for s in d.inline_shapes:
    if s.width > Cm(14): s.height = int(s.height * Cm(14) / s.width); s.width = Cm(14)
d.save(out)
