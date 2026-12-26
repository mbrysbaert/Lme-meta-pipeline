"""Extra counts for docs/audit_report.md (26 Dec 2026): flow per step, years, both models, authors' samples, robustness of the medians, versions."""
import collections, glob, json, os, re
import numpy as np, pandas as pd, yaml
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
C = ["C1", "C2", "C3", "C4", "C4_100"]; O = "results/meta/"
ns = {}; exec(open("scripts/appendix_papers.py", encoding="utf-8").read().split("INTRO = [")[0], ns); Q, ex, ver = ns["Q"], ns["ex"], ns["ver"]
code = {n: (Q[n]["exclusion"] or ex[n][0][0]) for _, n, _, st, _ in ns["rows"] if st == "Not included"}
step = lambda c: "9" + ("a" if "categorical" in c else "b") if c.startswith("E9") else "5" + ("a" if "shared" in c else "b") if c.startswith("E5") else c[1]
k = collections.Counter(step(c) for c in code.values()); left = len(Q); rows = []
for s in ["1", "2", "3", "4", "5a", "5b", "6", "7", "8", "9a", "9b"]: left -= k[s]; rows.append((s, k[s], left))
F = pd.DataFrame(rows, columns=["step", "excluded", "left"]); assert left == len(ver); F.to_csv(O + "audit_flow.csv", index=False); print(len(Q)); print(F.to_string())
print("last publication date", max(r["date"] for r in Q.values()))
t = pd.read_csv(O + "focal_effects.csv"); P = t[t.primary]; z = pd.read_csv(O + "zcurve_input.csv")
fl = (P.r_vs_p_k > 2) | (P.r_vs_p_k < .5)
R = {"All focal effects (Table A2)": P, "Gaussian models": t[t.model == "gaussian"], "Without the 37 flagged effects": P[~fl], "Effects with 1 df": P[P.r_signed_C3.notna()], "RT (−1000/RT)": P[P.dv_type == "rt"], "Accuracy (binomial)": P[P.dv_type == "accuracy"]}
r = pd.concat({n: D.groupby("type")[C].median() for n, D in R.items()}); r2 = P.groupby(["type", "paper"])[C].median().groupby("type").median()
r = pd.concat([r, pd.concat({"Median per article first": r2})]); r.to_csv(O + "audit_robustness.csv", float_format="%.3f"); print(r.round(3).to_string())
a = pd.read_csv("results/meta_table_studies.csv"); a = a[(a.analysis != "gaussian") | ~a.id.isin(a[a.analysis != "gaussian"].id)]; a["key"] = a.term.map(lambda x: ":".join(sorted(x.split(":"))))
m = []
for f in glob.glob("studies/*/spec.yaml"):
    s = yaml.safe_load(open(f, encoding="utf-8"))
    if s.get("sample") == "authors": m += [(s["id"], s.get("variant_of"), ":".join(sorted(x["term"].split(":")))) for x in s.get("focal") or []]
m = pd.DataFrame(m, columns=["id", "std", "key"]); c = a[a.coefficient == "C3"].assign(r_=np.sqrt(a.R2)).set_index(["id", "key"])[["r_", "p"]]; c = c[~c.index.duplicated()]
m = m.join(c, on=["id", "key"]).join(c.rename(columns={"r_": "r_std", "p": "p_std"}), on=["std", "key"]).dropna(); m.to_csv(O + "audit_authors_sample.csv", index=False, float_format="%.4g")
print("authors' samples: effects", len(m), "analyses", m.id.nunique(), "median C3 authors/standard", m.r_.median().round(3), m.r_std.median().round(3), "| sig both/only authors/only standard/none", ((m.p < .05) & (m.p_std < .05)).sum(), ((m.p < .05) & (m.p_std >= .05)).sum(), ((m.p >= .05) & (m.p_std < .05)).sum(), ((m.p >= .05) & (m.p_std >= .05)).sum())
v = collections.Counter(); 
for i in P.id.unique():
    j = json.load(open(f"studies/{i}/run_info.json")); v[(j["R"], j["lme_eff_sizes"], *j["packages"].values())] += 1
print(v)
for ty, g in P[P.C4.notna()].groupby("type"): print(ty, "C4 with slope variance estimated from the data", g.slope_by_moments.mean().round(3), "estimate 0:", g.slope_var_zero.mean().round(3))
print(z.assign(b=pd.cut(z.z, [0, 1, 1.96, 2.576, 3.291, 6, np.inf])).groupby(["type", "b"], observed=True).size().unstack().to_string())
