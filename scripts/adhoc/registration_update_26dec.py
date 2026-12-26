"""One-off: brings the author's Word copy of the registration (25 Dec) up to date and puts the audit text in front of it.
Usage: registration_update_26dec.py registration.docx audit.docx out_registration.docx out_supplement.docx"""
import copy, sys, docx
from docx.enum.text import WD_BREAK
from docxcompose.composer import Composer
reg, aud, o1, o2 = sys.argv[1:]; d = docx.Document(reg)
def swap(p, a, b):
    for r in p.runs:
        if a in r.text: r.text = r.text.replace(a, b, 1); return
    raise SystemExit("not found: " + a)
def para(a, b):
    h = [p for p in d.paragraphs if a in p.text]; assert len(h) == 1, (len(h), a); swap(h[0], a, b)
def cell(t, r, c, txt):
    p = d.tables[t].rows[r].cells[c].paragraphs[0]; p.runs[0].text = txt
    for x in p.runs[1:]: x._r.getparent().remove(x._r)
def add(t, after, txts):
    row = d.tables[t].rows[after + 1]; n = copy.deepcopy(row._tr); row._tr.addprevious(n)   # a body row as model, not the heading
    for c, x in enumerate(txts): cell(t, after + 1, c, x)
EDITS = [("Provisional values from the second JoC audit (63 papers, 380 focal effects) are below; the final values are fixed from the complete JoC sample before submission.",
          "The values below come from the complete JoC sample (156 papers, 1,143 focal effects, 26 December 2026; route-specific models), with 95% intervals from a bootstrap that resamples papers. They replace the provisional values of the second audit (63 papers)."),
         ("(26 analyses in 9 JoC papers)", "(29 analyses in 11 JoC papers)"),
         ("Two interim audits of the effect-size distributions were run and read by the author:", "Two interim audits of the effect-size distributions and the audit of the complete sample were run and read by the author:"),
         (" The values in Part 1 are replaced by those from the complete JoC sample, including the raw RT vs −1000/RT comparison.", " Done on 26 December 2026: the values in Part 1 come from the complete JoC sample, including the raw RT vs −1000/RT comparison.")]
PRED = ["Value from the complete JoC sample", ".43 [.37, .49] (main) vs .20 [.16, .24] (interactions)", ".131 [.111, .170] vs .048 [.039, .060]",
        "", "", ""]
PRED[3] = "37 (main) vs 230 (interactions) for an effect of the median size, all factors within participants"
PRED[4] = "median ratio inverse/raw of C4 1.04 (main) and 1.03 (interactions); larger for 63% and 54% of the effects (258 RT analyses, 101 papers)"
PRED[5] = "interactions: 30% near-null spike [19%, 43%]; main: 7% [0%, 14%]"
A4 = ["26 Dec 2026", "complete JoC sample: 156 papers, 1,143 focal effects", "quartiles of C1-C4 and C4_100 by effect type and design; variance shares; C4_100/C4 ratios; power and participants for 80% power; z-curve 2.0; route-specific against Gaussian models; authors' samples"]
W6 = ["complete JoC sample (observed)", "width .12 (127 papers)", "width .08 (87 papers)"]
LOG = [["26 Dec 2026", "Predictions in Part 1 replaced by the values of the complete JoC sample. In the last row, “near-null spike” is now also larger than zero for main effects, but much smaller than for interactions", "Planned in Part 6. The complete sample has more precise values"],
       ["26 Dec 2026", "Audit of the complete JoC sample: purely descriptive; |r| = √R² of all focal effects, unweighted; route-specific models as the main analysis (Gaussian for continuous scores), Gaussian models for comparison; z-curve on all focal p values, main effects and interactions apart. The 37 effects for which r and p do not fit (unbalanced designs) are kept and flagged", "The audit calibrates the coefficients for the description of lme_eff_sizes; the focus is on the method. Decided with the results of the earlier audits known"]]
def one(k):
    h = [p for p in d.paragraphs if p.text.startswith(k)]; assert len(h) == 1, (len(h), k); return h[0]
def text(p, parts):   # parts = run texts; further runs are removed
    for r, x in zip(p.runs, parts): r.text = x
    for r in p.runs[len(parts):]: r._r.getparent().remove(r._r)
def open_future():   # author, 26 Dec: the extension to other journals is left open
    para("It is to be submitted on OSF once the Journal of Cognition (JoC) sample is complete, before any other journal is screened.", "It is to be submitted on OSF now that the Journal of Cognition (JoC) sample is complete, before any extension to other journals.")
    text(one("Plan for what follows"), ["Possible extensions (left open):", " the same analysis can be repeated with other journals. The models and the values in Part 1 are available for that purpose; journals, years and sampling rule have not been chosen (Part 6)."])
    para("its estimates set the predictions for the next journal, which is unseen.", "its estimates can serve as predictions if the analysis is repeated with other journals."); cell(1, 0, 0, "Prediction for other journals")
    p = one("Datasets."); x = [r.text for r in p.runs]; i = x[3].index("The next journal is to be fixed"); text(p, x[:3] + [x[3][:i] + "Other journals can follow (Part 6)."])
    p = one("Unseen at registration"); x = p.runs[1].text; i = x.index("all other journals are unseen."); text(p, [p.runs[0].text, x[:i] + UNSEEN])
    one("Part 6. Decisions to settle").runs[0].text = "Part 6. Possible extensions"
    p = one("Sampling rule per journal.")
    for b, x in PART6:
        q = copy.deepcopy(p._p); p._p.addprevious(q); text(docx.text.paragraph.Paragraph(q, p._parent), [b, x])
    d.tables[4]._tbl.getparent().remove(d.tables[4]._tbl)
    for q in [p, one("Options:"), one("Next journal."), one("Final predictions."), one("Year range per journal.")] + [q for q in d.paragraphs if q.text[:5] in ("☐ A. ", "☐ B. ", "☐ C. ")]: q._p.getparent().remove(q._p)
    para("A systematic comparison of rules follows once more data are available (Part 3).", "A systematic comparison of rules can follow if more data become available (Part 3).")
    para("and that no paper of the next journal was screened before submission.", "and that the screening of papers from other journals before submission is disclosed in Part 4.")
    add(4, 0, LOG3); add(4, 0, LOG4)
    para("It is to be submitted on OSF now that the Journal of Cognition (JoC) sample is complete, before any extension to other journals.", OSF)
    cell(1, 5, 0, "The null component is larger for interactions than for main effects (z mixture)")
OSF = "The Journal of Cognition (JoC) sample is complete. The document is part of the supplementary materials of the article on lme_eff_sizes and is not submitted as a separate preregistration."
LOG4 = ["26 Dec 2026", "Last prediction of Part 1 reworded: “The null component is larger for interactions than for main effects” (was: needed for interactions but not for main effects). This document becomes part of the supplementary materials of the article on lme_eff_sizes and is not submitted to OSF as a preregistration", "In the complete sample a small null component cannot be excluded for main effects. Without a next journal the document is a record of what was done, not a plan"]
UNSEEN = "no data of any other journal have been opened or analysed. On 13 December 2026, when four journals were still planned, 194 papers of 2025 from three other journals went through stage 1 (steps 1-4, on the text of the paper only): Open Mind (89), Cognitive Research: Principles and Implications (86) and Journal of Numerical Cognition (19). Of these, 98 passed, 79 were excluded and 17 had no text available. The other papers of these journals, and all other journals, have not been screened."
PART6 = [("Status.", " The JoC phase is complete, except for joc.215. No further journal is planned at present."),
         ("Other journals.", " This type of analysis can be repeated with other journals, other years or a selected topic, by the author or by others: the rules, the code and the format of the spec files are public. Journals that publish much experimental cognitive psychology are the most obvious choice, for instance those of the Psychonomic Society. No journal, sampling rule, year range or date has been chosen."),
         ("Before an extension starts,", " its journals, years, sampling rule and predictions should be fixed and registered. The values in Part 1 can serve as predictions."),
         ("Precision.", " In the complete JoC sample the 95% CI of the median C4 r is .12 wide for main effects (127 papers) and .08 for interactions (87 papers). Widths fall roughly with 1/√(papers), so that halving them takes about four times as many papers.")]
LOG3 = ["26 Dec 2026", "The extension to other journals is left open: no journal, sampling rule or year range is chosen (Part 6). Journal of Vision is no longer the candidate for a next journal. Part 4 now states that 194 papers of 2025 from three other journals went through stage 1 on 13 December; earlier versions said that all other journals were unseen",
        "The procedure is long and intensive, and the topics of Journal of Vision are too far from the experiments studied here. The statement about the other journals was wrong"]
if __name__ == "__main__":
    for a, b in EDITS: para(a, b)
    for i, x in enumerate(PRED): cell(1, i, 1, x)
    add(2, 0, A4); add(5, 0, LOG[1]); add(5, 0, LOG[0]); [cell(4, 3, c, x) for c, x in enumerate(W6)]
    open_future(); d.save(o1)
    d = docx.Document(o1); a = docx.Document(aud)
    first = d.paragraphs[0]
    q = first.insert_paragraph_before("Part B. Registration of the project", style="Heading 1"); q.paragraph_format.page_break_before = True
    c = Composer(d); c.insert(0, a); c.save(o2)
    d = docx.Document(o2); W = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
    for e in d.element.body.iter(W + "pPr"):
        x = e.find(W + "pStyle")
        if x is not None: e.remove(x); e.insert(0, x)
    for e in d.element.body.iter(W + "tblPr"):
        x, l = e.find(W + "jc"), e.find(W + "tblW")
        if x is not None and l is not None: e.remove(x); l.addnext(x)
    d.save(o2)
    import re, zipfile, shutil   # docxcompose can leave two overrides of one list level: keep the last
    def tidy(m):
        o = {}; [o.__setitem__(re.search(r'w:ilvl="(\d+)"', x)[1], x) for x in re.findall(r"<w:lvlOverride.*?</w:lvlOverride>", m[0], flags=re.S)]
        return re.sub(r"<w:lvlOverride.*</w:lvlOverride>", lambda _: "".join(o[k] for k in sorted(o)), m[0], flags=re.S)
    with zipfile.ZipFile(o2) as a, zipfile.ZipFile(o2 + ".tmp", "w", zipfile.ZIP_DEFLATED) as b:
        for i in a.namelist():
            x = a.read(i)
            if i == "word/numbering.xml": x = re.sub(r"<w:num .*?</w:num>", tidy, x.decode(), flags=re.S).encode()
            b.writestr(i, x)
    shutil.move(o2 + ".tmp", o2)
    from lxml import etree   # children in the order of the Word schema
    ORD = {"style": "name aliases basedOn next link autoRedefine hidden uiPriority semiHidden unhideWhenUsed qFormat locked personal rsid pPr rPr tblPr trPr tcPr tblStylePr",
           "tcPr": "cnfStyle tcW gridSpan hMerge vMerge tcBorders shd noWrap tcMar textDirection tcFitText vAlign hideMark",
           "tblPr": "tblStyle tblpPr tblOverlap bidiVisual tblStyleRowBandSize tblStyleColBandSize tblW jc tblCellSpacing tblInd tblBorders shd tblLayout tblCellMar tblLook tblCaption tblDescription",
           "pPr": "pStyle keepNext keepLines pageBreakBefore framePr widowControl numPr suppressLineNumbers pBdr shd tabs suppressAutoHyphens spacing ind contextualSpacing jc textAlignment outlineLvl rPr sectPr"}
    with zipfile.ZipFile(o2) as a, zipfile.ZipFile(o2 + ".tmp", "w", zipfile.ZIP_DEFLATED) as b:
        for i in a.namelist():
            x = a.read(i)
            if i in ("word/document.xml", "word/styles.xml", "word/numbering.xml"):
                r = etree.fromstring(x)
                for tag, o in ORD.items():
                    o = o.split(); known = lambda c: etree.QName(c).localname in o
                    for e in r.iter(W + tag):
                        c = list(e)
                        if all(map(known, c)): e[:] = sorted(c, key=lambda y: o.index(etree.QName(y).localname))
                x = etree.tostring(r, xml_declaration=True, encoding="UTF-8", standalone=True)
            b.writestr(i, x)
    shutil.move(o2 + ".tmp", o2)
