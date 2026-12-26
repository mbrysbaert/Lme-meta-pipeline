"""Text of the supplement 'Audit of the Journal of Cognition': writes docs/audit_report.md and, with a path, a Word file.
All tables come from results/meta/*.csv. Usage: python3 scripts/audit_report.py [out.docx]   (pandas; pandoc, python-docx)"""
import os, subprocess, sys
import numpy as np, pandas as pd
OUT = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else None
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); M = "results/meta/"
f = lambda x, d=3: "–" if pd.isna(x) else (f"{x:.{d}f}".replace("0.", ".", 1) if abs(x) < 1 else f"{x:.{d}f}").replace("-", "−")
pc = lambda x: f"{100 * x:.0f}%"
def tab(head, rows, n=1): return "\n".join(["| " + " | ".join(map(str, head)) + " |", "|" + "|".join([":---"] * n + ["---:"] * (len(head) - n)) + "|"] + ["| " + " | ".join(str(c) for c in r) + " |" for r in rows])
R = lambda n: pd.read_csv(M + n + ".csv")
C = ["C1", "C2", "C3", "C4", "C4_100"]; TY = [("main", "Main effects"), ("interaction", "Interactions")]
t = R("focal_effects"); P = t[t.primary]
yr = pd.Series(open("docs/appendix_papers.md", encoding="utf-8").read().split("\n## ")[1:]).map(lambda s: (s[:4], s.count("\n| ["), s.count("\n| [") - s.count("| Not included |")))
T1 = tab(["Year"] + [y for y, _, _ in yr] + ["All"], [["Published"] + [a for _, a, _ in yr] + [sum(a for _, a, _ in yr)], ["Included"] + [b for _, _, b in yr] + [sum(b for _, _, b in yr)]])
dv = [("rt", "Response time"), ("accuracy", "Accuracy"), ("continuous", "Continuous score"), ("ordinal", "Rating")]
T2 = tab(["Outcome", "Analyses", "Main effects", "Interactions"], [[l, P[P.dv_type == k].id.nunique()] + [((P.dv_type == k) & (P.type == y)).sum() for y, _ in TY] for k, l in dv] + [["All", P.id.nunique()] + [(P.type == y).sum() for y, _ in TY]])
T3 = open(M + "section8_table2.md", encoding="utf-8").read().strip()
B = R("section8_by_design"); DN = {("main", "between"): "Main, between", ("main", "within"): "Main, within", ("interaction", "between"): "Interaction, between", ("interaction", "mixed"): "Interaction, between × within", ("interaction", "within"): "Interaction, within"}
T4 = tab(["Effect", "Coefficient", "Articles", "Effects", ".25", ".50", ".75"], [[l if i == 0 else "", r.coefficient, int(r.papers), int(r.k), f(r.q25), f(r["median"]), f(r.q75)] for (a, b), l in DN.items() for i, (_, r) in enumerate(B[(B.type == a) & (B.design == b)].iterrows())], 2)
ro = pd.read_csv(M + "audit_robustness.csv"); ro.columns = ["set", "type"] + C
T5 = tab(["Selection", "Type"] + C, [[s.replace("Table A2", "Table 3") if y == "main" else "", l] + [f(ro[(ro["set"] == s) & (ro.type == y)][c].iloc[0]) for c in C] for s in ro["set"].drop_duplicates() for y, l in TY], 2)
v = pd.read_csv(M + "section8_variance_shares.csv", index_col=0); VN = {"share_residual": "Residual (trial to trial)", "share_participant_int": "Participant intercepts", "share_participant_slopes": "Participant slopes", "share_item_int": "Item intercepts", "share_item_slopes": "Item slopes"}
T6 = tab(["Source", "Route-specific models", "Gaussian models"], [[l] + [f"{100 * x:.1f}%" for x in v.loc[k]] for k, l in VN.items()])
h = R("section8_c4_100_vs_c4"); T7 = tab(["Trials per condition", "Main: effects", "Main: C4_100 / C4", "Interaction: effects", "Interaction: C4_100 / C4"], [[{"<=50": "50 or fewer", "51-100": "51 to 100", ">100": "more than 100"}[k]] + sum([[int(h[(h.type == y) & (h.trials == k)].k.iloc[0]), f(h[(h.type == y) & (h.trials == k)].median_ratio.iloc[0], 2)] for y, _ in TY], []) for k in ["<=50", "51-100", ">100"]])
g = R("section8_c4_100_missing").set_index("type"); T8 = tab(["Effects with a within-participants part", "Main effects", "Interactions"], [[l, pc(g.loc["main", k]), pc(g.loc["interaction", k])] for k, l in [("no_C4", "No C4 (variation of the effect over participants or items not known)"), ("lt20_trials", "Fewer than 20 observations per participant per condition"), ("gate_fails", "Rule for C4_100 not met (20 per participant and 1,600 in total per condition)"), ("no_C4_100", "No C4_100, for any of these reasons")]])
s = R("section8_power"); q = R("section8_power_vs_zcurve"); L = [DN[(a, b)] for a, b in zip(s.type, s.design)]
T9 = tab(["Effect", "Effects", "N", "Coefficient", "r", "Power for the median effect", "Mean power", "Significant"], [[l, int(a.k), f(a.median_n, 0), a.coefficient, f(a.median_r), f(a.median_power, 2), f(b.mean_power, 2), f(b.observed_significant, 2)] for l, (_, a), (_, b) in zip(L, s.iterrows(), q.iterrows())])
T10 = tab(["Effect", "Median N in the studies", "N for 80% power", "Median r corrected for chance", "N for 80% power, corrected"], [[l, f(a.median_n, 0), int(a.N80), f(a.median_r_adjusted), int(a.N80_adjusted)] for l, (_, a) in zip(L, s.iterrows())])
zc = R("section8_zcurve").set_index("group"); ci = lambda r, k: f"{f(r[k], 2)} [{f(r[k + '_low'], 2)}, {f(r[k + '_high'], 2)}]".replace(" ", "\u00a0")
T11 = tab(["Focal tests", "Articles", "Tests", "Significant", "Observed discovery rate", "Expected discovery rate", "Expected replication rate"], [[l, int(zc.loc[k].articles), int(zc.loc[k].effects), int(zc.loc[k].significant)] + [ci(zc.loc[k], c) for c in ("ODR", "EDR", "ERR")] for k, l in [("main", "Main effects"), ("interaction", "Interactions"), ("interaction_between", "– with a between variable"), ("interaction_within", "– within only")]])
I = R("zcurve_input"); bins = [(0, 1, "0 to 1", "> .32"), (1, 1.95996, "1 to 1.96", ".05 to .32"), (1.95996, 2.5758, "1.96 to 2.58", ".01 to .05"), (2.5758, 3.2905, "2.58 to 3.29", ".001 to .01"), (3.2905, 6, "3.29 to 6", "< .001"), (6, 1e9, "above 6", "< .000000002")]
def cell(y, a, b): z = I[I.type == y].z; n = ((z > a) & (z <= b)).sum(); return f"{n} ({pc(n / len(z))})"
T12 = tab(["z", "p", "Main effects", "Interactions"], [[l, p] + [cell(y, a, b) for y, _ in TY] for a, b, l, p in bins], 2)
zr = R("audit_zcurve_robustness"); T13 = tab(["Selection", "Type", "Tests", "Observed discovery rate", "Expected discovery rate", "Expected replication rate"], [[r["set"] if r.type == "main" else "", dict(TY)[r.type], r.k, f(r.ODR, 2), f(r.EDR, 2), f(r.ERR, 2)] for _, r in zr.iterrows()], 2)
w = R("audit_zcurve_weights"); T14 = tab(["Mean of the component"] + list(range(7)) + ["Share of significant tests with z > 6"], [[l] + [f(x, 2) for x in w[w.type == y].weight] + [f(w[w.type == y].share_over_6.iloc[0], 2)] for y, l in TY])
T15 = tab(["", "Main effects only", "With a focal interaction"], [["Experiments", 124, 219], ["Median participants, all experiments", 40, 59], ["Median participants, focal terms all within participants", 37, 48]])
T17 = tab(["Agreement with the conclusions of the article", "Articles"], [["Agrees", 100], ["Largely agrees: same main conclusion, a secondary effect differs or depends on the scale", 41], ["Partly agrees: at least one main effect is not found, is reversed or depends on the sample", 13], ["Does not agree: the main conclusion is not supported", 0], ["Not comparable", 2], ["Waiting for data", 1]])
rg = R("audit_route_vs_gaussian"); rg = rg[(rg.structure == "all") & (rg.type != "all")]
T16 = tab(["Route", "Effects", "Tests", "Gaussian significant", "Route significant", "Only route", "Only Gaussian", "Difference in z"], [[{"rt": "−1000/RT", "accuracy": "Binomial", "ordinal": "Ordinal"}[x.route] if x.type == "main" else "", dict(TY)[x.type], x.effects, pc(x.sig_g), pc(x.sig_r), x.only_route, x.only_gaussian, f"{f(x.dz, 2)} [{f(x.dz_low, 2)}, {f(x.dz_high, 2)}]".replace(" ", "\u00a0")] for _, x in rg.iterrows()], 2)
md = open("docs/audit_template.md", encoding="utf-8").read()
for i in range(17, 0, -1): md = md.replace("{{T%d}}" % i, globals()["T%d" % i])
assert "{{" not in md; open("docs/audit_report.md", "w", encoding="utf-8").write(md)
if OUT:
    subprocess.run(["pandoc", "audit_report.md", "-o", OUT], check=True, cwd="docs")
    from docx import Document
    from docx.shared import Cm, Pt
    from docx.oxml import OxmlElement
    from docx.oxml.ns import qn
    d = Document(OUT); total = 16.0
    for x in d.sections: x.page_width, x.page_height = Cm(21), Cm(29.7); x.left_margin = x.right_margin = Cm(2.5); x.top_margin = x.bottom_margin = Cm(2.3)
    for tb in d.tables:
        rows = [[c.text for c in r.cells] for r in tb.rows]; n = len(rows[0])
        need = [max(max((len(w_) for w_ in x[j].split(' ')), default=1) for x in rows) for j in range(n)]; full = [max(len(x[j]) for x in rows if x[j] and any(x[1:])) if any(any(x[1:]) for x in rows) else 5 for j in range(n)]
        want = [max(a + 3, min(b, 40) ** .8 * 1.5) for a, b in zip(need, full)]; W = [total * a / sum(want) for a in want]; tb.autofit = False
        for c, a in zip(tb._tbl.tblGrid.gridCol_lst, W): c.w = Cm(a)
        for k, r in enumerate(tb.rows):
            pr = r._tr.get_or_add_trPr(); e = OxmlElement("w:cantSplit"); pr.append(e)
            for c, a in zip(r.cells, W):
                c.width = Cm(a)
                for p in c.paragraphs:
                    p.paragraph_format.space_after = p.paragraph_format.space_before = Pt(1); p.paragraph_format.keep_with_next = k < len(tb.rows) - 1
                    for u in p.runs: u.font.size = Pt(9)
            if k and r.cells[0].text.strip() and not any(c.text.strip() for c in r.cells[1:]):
                m = r.cells[0].merge(r.cells[-1])
                for p in m.paragraphs[1:]: p._p.getparent().remove(p._p)
    for x in d.inline_shapes:
        lim = min(Cm(15.5) / x.width, Cm(17) / x.height); x.width, x.height = int(x.width * lim), int(x.height * lim)
    for p in d.paragraphs:
        if p.text.startswith("Table "): p.paragraph_format.keep_with_next = True
        if p._p.findall(".//" + qn("w:drawing")): p.paragraph_format.keep_with_next = True
    d.save(OUT)
