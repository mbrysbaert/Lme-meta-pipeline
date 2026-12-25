"""Appendix of the registration: every Journal of Cognition article 2018-2026 with the decision or the finding.
Sources: data/stage1/screen.csv (stage 1), the exclusion table of docs/progress.md (stage 2), docs/verdicts.tsv
(agreement with the paper, one line per coded paper). Writes docs/appendix_papers.md and, with a path as
argument, the same as a Word file (python-docx) for import into the registration document.
Usage: python3 scripts/appendix_papers.py [out.docx]"""
import collections, csv, glob, html, re, sys
num = lambda d: int(re.search(r"joc\.(\d+)", d)[1])
Q = {num(r["doi"]): r for r in csv.DictReader(open("data/stage1/screen.csv", encoding="utf-8")) if "joc." in r["doi"]}
S1 = {"E1-type": "not a report of new experiments (review, tutorial, commentary, database or similar)",
      "E2-design": "no experiment with a categorical variable", "E3-repeated": "one observation per participant",
      "E4-nodata": "no link to shared data"}
S2 = {"E3": "one observation per participant", "E4": "no link to shared data", "E5-not-shared": "data not publicly accessible",
      "E5-request-form": "data only through a request form or licence", "E6": "no data per trial", "E7": "data files not usable",
      "E9-not-categorical": "main claim about a continuous variable", "E9-analysis": "main claim cannot be tested on single trials"}
V = {"A": "Agrees", "L": "Largely agrees", "P": "Partly agrees", "D": "Does not agree", "N": "Not comparable", "W": "Waiting"}
ex = {}
for l in open("docs/progress.md", encoding="utf-8"):
    c = [x.strip() for x in re.split(r"(?<!\\)\|", l)]
    if len(c) > 4 and c[1].startswith("joc.") and re.match(r"E\d", c[2]):
        t = c[3].replace("\\|", " / ")
        t = re.sub(r"\s*\((as (UK|joc)[^)]*|user decision[^)]*|API 401[^)]*|GitHub API[^)]*|checked[^)]*)\)", "", t)
        t = re.sub(r"\s*[;.]?\s*(not automated.*|authors not contacted.*|Only Level 0.*|Checked 1.*)$", "", t)
        t = re.sub(r", as joc\.\d+", "", t)
        t = t.replace("698 MB zip checked (17 Dec): ", "").replace(", 19 Dec)", ")").replace("(20 Dec)", "").replace("`", "")
        code = c[2] if c[2] in S2 else c[2].split("-")[0]
        for n in re.findall(r"\b\d{1,3}\b", re.sub(r"\(\d{4}\)|E\d", "", c[1])):
            u = t   # remarks about one paper of a group stay with that paper only
            for m in re.findall(r"joc\.(\d+)", t):
                if m != n: u = re.sub(rf"\s*\(joc\.{m}:[^)]*\)|; joc\.{m}'s [^;]*", "", u)
            ex.setdefault(int(n), []).append((code, u))
ver = {int(l.split("\t")[0]): l.rstrip("\n").split("\t")[1:] for l in open("docs/verdicts.tsv", encoding="utf-8") if l[0] != "#"}
rows = []
for n, r in Q.items():
    if n in ver: st, tx = V[ver[n][0]], ver[n][1]
    elif r["exclusion"]: st, tx = "Not included", S1[r["exclusion"]].capitalize() + "."
    elif n in ex: st, tx = "Not included", S2[ex[n][0][0]].capitalize() + ": " + "; ".join(t for _, t in ex[n]).rstrip(".") + "."
    else: sys.exit(f"joc.{n}: no decision found")
    rows.append((r["date"][:4], n, html.unescape(r["title"]).strip(), st, tx))
rows.sort()
C = collections.Counter(x[3] for x in rows); s1 = sum(bool(r["exclusion"]) for r in Q.values())
inc = len(ver); assert C["Not included"] + inc == len(rows)
why = collections.Counter(Q[n]["exclusion"] and S1[Q[n]["exclusion"]] or S2[ex[n][0][0]] for _, n, _, st, _ in rows if st == "Not included")
YEARS = sorted({r[0] for r in rows})
INTRO = [
 f"This appendix lists all {len(rows)} articles that the Journal of Cognition published from 2018 to 2026, by year and article number (the number is the last part of the DOI, 10.5334/joc.<number>). {len(rows) - inc} were not included: {s1} after reading the article, {len(rows) - inc - s1} after inspecting the shared data. {inc} were included because they report an experiment with a categorical variable, several observations per participant, and usable public data per trial.",
 "Findings compare our reanalysis with the conclusions of the paper: Agrees = the main effects tested lead to the same conclusion; Largely agrees = the main conclusion is the same, a secondary effect differs or depends on the scale (RT or −1000/RT); Partly agrees = at least one main effect is not found, is reversed or depends on the sample; Does not agree = the main conclusion is not supported. A null result that the paper also reports counts as agreement.",
 "Three cautions. The judgments were made by the AI assistant from the logged results; they were not checked by a second person. For about 60 papers analysed first, the comparison is with the conclusions in the abstract, not with each reported statistic. Differences can follow from our standard exclusions and models, or from our coding, and do not show that the paper is wrong."]
def link(n): return f"https://doi.org/10.5334/joc.{n}"
md = ["# Appendix: the articles of the Journal of Cognition, 2018-2026", "", *sum(([p, ""] for p in INTRO), []),
      "| Outcome | Articles |", "| --- | --- |", *[f"| {v} | {C[v]} |" for v in V.values()], *[f"| Not included: {k} | {c} |" for k, c in why.most_common()], ""]
for y in YEARS:
    md += [f"## {y}", "", "| Number | Title | Outcome | Reason or finding |", "| --- | --- | --- | --- |"]
    md += [f"| [{n}]({link(n)}) | {t.replace('|', '/')} | {st} | {tx.replace('|', '/')} |" for yy, n, t, st, tx in rows if yy == y] + [""]
open("docs/appendix_papers.md", "w", encoding="utf-8").write("\n".join(md))
print(C, dict(why))
if len(sys.argv) > 1:
    import docx
    from docx.shared import Pt, Cm
    from docx.enum.section import WD_ORIENT
    from docx.oxml.ns import qn
    from docx.oxml import OxmlElement
    d = docx.Document(); s = d.sections[0]; s.orientation = WD_ORIENT.LANDSCAPE
    s.page_width, s.page_height = Cm(29.7), Cm(21); s.left_margin = s.right_margin = Cm(1.8)
    d.styles["Normal"].font.name = "Calibri"; d.styles["Normal"].font.size = Pt(10)
    def hyper(p, text, url):
        h = OxmlElement("w:hyperlink"); h.set(qn("r:id"), p.part.relate_to(url, docx.opc.constants.RELATIONSHIP_TYPE.HYPERLINK, is_external=True))
        r = OxmlElement("w:r"); t = OxmlElement("w:t"); t.text = text; r.append(t); h.append(r); p._p.append(h)
    def table(head, body, widths):
        t = d.add_table(rows=1, cols=len(head)); t.style = "Table Grid"; t.autofit = False
        trp = t.rows[0]._tr.get_or_add_trPr(); e = OxmlElement("w:tblHeader"); e.set(qn("w:val"), "true"); trp.append(e)
        for c, h in zip(t.rows[0].cells, head): c.paragraphs[0].add_run(h).bold = True
        for b in body:
            cs = t.add_row().cells
            for c, x in zip(cs, b):
                if isinstance(x, tuple): hyper(c.paragraphs[0], *x)
                else: c.paragraphs[0].add_run(x)
        for col, w in zip(t.columns, widths): col.width = Cm(w)
        for row in t.rows:
            row._tr.get_or_add_trPr().append(OxmlElement("w:cantSplit"))
            for c, w in zip(row.cells, widths): c.width = Cm(w)
    d.add_heading("Appendix: the articles of the Journal of Cognition, 2018–2026", 1)
    for p in INTRO: d.add_paragraph(p)
    table(["Outcome", "Articles"], [(v, str(C[v])) for v in V.values()] + [("Not included: " + k, str(c)) for k, c in why.most_common()], [16, 3])
    for y in YEARS:
        d.add_heading(y, 2)
        table(["Number", "Title", "Outcome", "Reason or finding"], [((str(n), link(n)), t, st, tx) for yy, n, t, st, tx in rows if yy == y], [1.8, 9, 3, 12.2])
    d.save(sys.argv[1])
