"""Writes spec.yaml (and prepare.R) files; saves typing and quoting errors. In a scratch script run
from the repository root:

    import sys; sys.path.insert(0, "scripts")
    from specgen import write, RT, AC
    H = ["What participants did, one to three lines.", "Which factors are within / between."]
    D = ["file: data/x.csv", "url: https://osf.io/download/abcde/", "filter: 'phase == 2'"]
    write("joc999_e1_rt", H, 999, "Title", 1, D,
          [("participant", "subj"), ("item", "word"), ("dv", "RT"), ("accuracy", "acc")], "rt",
          [("Congruency", "cong_col", ["con", "inc"])],         # name, column, levels: predicted-higher LAST
          [("Congruency", "main", "slower when incongruent", "Stroop effect"),       # term, type, prediction, family
           ("Congruency:Group", "interaction", "larger in older adults", None)],
          RT, "F(1, 35) = 9.8, p = .003", "repeated-measures ANOVA", 36, "Notes.",   # exclusions, statistic, model, n
          authors_ex="RT > 2.5 SD", rt_unit=None, prepare=None)  # rt_unit="s"; prepare = text of prepare.R
    extra=["sample: authors", "variant_of: joc999_e1_rt"]        # second analysis on the authors' sample

Derived columns in the data lines: "derive:", "  - {name: acc, expr: \\"R expression\\"}".
The data lines may hold reader / aux / prepare / derive / filter as in handover.md section 4.
For accuracy, reverse the levels where the predicted-higher level is the slower one."""
import os

RT = "standard: true, rt_min: 200, rt_max: 3000, chance: 0.5"
AC = "standard: true"


def q(s): return '"'+s.replace('\\','\\\\').replace('"','\\"')+'"'
def lev(l): return "["+", ".join("'%s'"%x for x in l)+"]"
def write(id, head, joc, title, exp, data, cols, dvt, factors, focal, excl, stat, model, n, notes, authors_ex=None, rt_unit=None, prepare=None, extra=None):
    d=f"studies/{id}"; os.makedirs(d, exist_ok=True)
    o=["# "+l for l in head]
    o+= [f"id: {id}"]+list(extra or [])+["paper:",f"  doi: 10.5334/joc.{joc}","  journal: Journal of Cognition",f"  title: {q(title)}",f"experiment: '{exp}'","data:"]
    o+= ["  "+l for l in data]
    o+= ["columns:"]+[f"  {k}: {v}" for k,v in cols]+[f"dv_type: {dvt}"]
    if rt_unit: o.append(f"rt_unit: {rt_unit}")
    o+= ["factors:","  # levels: the level predicted to score higher comes LAST (coded +0.5)"]
    o+= [f"  - {{name: {a}, column: {b}, levels: {lev(l)}}}" for a,b,l in factors]
    o+= ["covariates: []","focal:"]
    for t,ty,p,fam in focal:
        o.append(f"  - {{term: '{t}', type: {ty}, predicted: {q(p)}"+(f", family: {fam}" if fam else "")+"}")
    o.append(f"exclusions: {{{excl}}}")
    if authors_ex: o.append(f"authors_exclusions: {q(authors_ex)}")
    o+= ["reported:",f"  model: {q(model)}",f"  statistic: {q(stat)}","  p: null",f"  n: {n}",f"notes: {q(notes)}"]
    open(d+"/spec.yaml","w",encoding="utf-8").write("\n".join(o)+"\n")
    if prepare: open(d+"/prepare.R","w",encoding="utf-8").write(prepare)
