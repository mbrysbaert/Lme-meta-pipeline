"""Do r and p of a focal effect describe the same difference? (26 Dec 2026)
Read-only screen on files that are in the repository; no model is fitted.
r (lme_eff_sizes) comes from cell means weighted by the numbers of trials; p tests the +-0.5 coefficient.
The two differ when the other factors are not balanced over the levels of the term.
k = sqrt((e / z^2) / v): e = effect variance behind r, z from p, v = s2 / n_obs + Wid / N + ItW / M, the sampling
variance expected from the stored variance components. k near 1: consistent. APPROXIMATE: k also moves away from 1 with
few participants (z instead of t) and unbalanced cells, so |log k| > log 2 means "look at it", not "wrong".
se_plugin = |r| (1 - r^2) sqrt(v / e): a standard error of r (C3) that does not use r / b.
Needs: pip install rdata pandas scipy pyyaml.  Output: results/adhoc/r_vs_p_screen.csv
"""
import glob, os, warnings
import numpy as np, pandas as pd, rdata, yaml
from scipy.stats import norm
warnings.filterwarnings("ignore")
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
d = pd.read_csv("results/meta_table_studies.csv")
d = d[(d["sample"] == "standard") & (d.analysis == "gaussian") & (d.coefficient == "C3") & d.r.notna()]
foc = [(s["id"], t["term"], t["type"]) for s in (yaml.safe_load(open(f, encoding="utf-8")) for f in glob.glob("studies/*/spec.yaml"))
       if s.get("sample", "standard") == "standard" for t in s.get("focal") or []]
d = pd.DataFrame(foc, columns=["id", "term", "type"]).merge(d, on=["id", "term"])
rows = []
for i in sorted(d.id.unique()):
    o = rdata.read_rds(f"studies/{i}/es_gaussian.rds")
    for t, a in o["parts"].items():
        q = {str(k): float(v) for k, v in zip(a.coords["dim_0"].values, a.values)}
        rows.append([i, str(t), int(o["n_obs"][0])] + [q.get(k) for k in ("e", "s2", "Wid", "ItW", "N", "M")])
d = d.merge(pd.DataFrame(rows, columns=["id", "term", "n_obs", "e", "s2", "Wid", "ItW", "N", "M"]), on=["id", "term"], how="left")
v = d.s2 / d.n_obs + (d.ItW / d.M).fillna(0) + (d.Wid / d.N).fillna(0)
d["k"] = np.sqrt(d.e / norm.isf(d.p.clip(lower=1e-300) / 2) ** 2 / v)
d["se_ci"] = (d.ci_high - d.ci_low) / (2 * 1.96)
d["se_plugin"] = d.r.abs() * (1 - d.r ** 2) * np.sqrt(v / d.e)
d = d.sort_values("k", ascending=False)
d[["id", "term", "type", "dv_type", "n_participants", "r", "p", "se_ci", "se_plugin", "k"]].to_csv(
    "results/adhoc/r_vs_p_screen.csv", index=False, float_format="%.5g")
for c in (1.5, 2, 5):
    print(f"k > {c}: {(d.k > c).sum()} | k < 1/{c}: {(d.k < 1 / c).sum()} | of {len(d)}")
