"""Does the power that follows from the C values and the numbers of participants fit the p values? (26 Dec 2026)
Per 1-df focal effect: observed r (C4; C3 if between participants) minus chance noise (f2 - 1/N, at least 0), power with the study's own N.
mean_power: predicted share of significant tests, to compare with the observed share. implied_ERR = sum(power^2) / sum(power): the
predicted success rate of exact replications of significant tests, to compare with the ERR of the z-curve. Same data on both sides:
a check of consistency between effect sizes and p values, not independent evidence. Output: results/meta/section8_power_vs_zcurve.csv
"""
import os, numpy as np, pandas as pd
from scipy import stats
M = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results", "meta", "")
t = pd.read_csv(M + "focal_effects.csv"); P = t[t.primary].drop(columns="p").merge(pd.read_csv(M + "zcurve_input.csv")[["id", "focal_term", "p"]], on=["id", "focal_term"])
def power(r, N, g):
    N = np.asarray(N, float); df = np.maximum(N - g, 1); tc = stats.t.isf(.025, df); nc = np.sqrt(N) * r / np.sqrt(1 - r ** 2)
    o = stats.nct.sf(tc, df, nc) + stats.nct.cdf(-tc, df, nc); return np.where(np.isnan(o), (nc > tc) * 1., o)
rows = []
for ty, de, co, g in [("main", "between", "C3", 2), ("main", "within", "C4", 1), ("interaction", "mixed", "C4", 2), ("interaction", "within", "C4", 1)]:
    D = P[(P.type == ty) & (P.design == de) & P.r_signed_C3.notna() & P[co].notna()]
    f2 = D[co] ** 2 / (1 - D[co] ** 2); a = (f2 - 1 / D.n_participants).clip(lower=0); w = power(np.sqrt(a / (1 + a)).values, D.n_participants, g)
    rows.append(dict(type=ty, design=de, k=len(D), articles=D.paper.nunique(), observed_significant=(D.p < .05).mean(), mean_power=w.mean(), implied_ERR=(w ** 2).sum() / w.sum(), power_for_median_effect=np.median(power(D[co].median(), D.n_participants, g))))
R = pd.DataFrame(rows); R.to_csv(M + "section8_power_vs_zcurve.csv", index=False, float_format="%.4g"); print(R.round(3).to_string())
