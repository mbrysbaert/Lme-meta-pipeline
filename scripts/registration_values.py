"""Values for Part 1 and Part 6 of the registration from the complete JoC sample (26 Dec 2026). Output: results/meta/registration_values.csv
Null component: |z| = spike N(0, 1) with weight w + effects N(0, 1 + tau^2), z above 6 censored (as in audit 2); bootstrap over articles."""
import os, numpy as np, pandas as pd
from scipy import optimize, stats
M = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results", "meta", ""); rng = np.random.default_rng(26)
t = pd.read_csv(M + "focal_effects.csv"); P = t[t.primary]; Z = pd.read_csv(M + "zcurve_input.csv")
def boot(D, fn, B): ix = list(D.groupby("paper").indices.values()); return np.nanquantile([fn(D.iloc[np.concatenate([ix[i] for i in rng.integers(len(ix), size=len(ix))])]) for _ in range(B)], [.025, .975])
def nll(q, z, null):
    w = 1 / (1 + np.exp(-q[1])) if null else 0; s = np.sqrt(1 + np.exp(2 * q[0])); lo, hi = z[z <= 6], (z > 6).sum()
    return -np.log(np.maximum(w * 2 * stats.norm.pdf(lo) + (1 - w) * 2 * stats.norm.pdf(lo, scale=s), 1e-300)).sum() - hi * np.log(w * 2 * stats.norm.sf(6) + (1 - w) * 2 * stats.norm.sf(6, scale=s))
def fit(z): return min((optimize.minimize(nll, x0, (z, True), method="Nelder-Mead", options=dict(maxiter=600)) for x0 in ([1.2, -.5], [1.2, -3])), key=lambda o: o.fun)
spike = lambda D: 1 / (1 + np.exp(-fit(D.z.values).x[1])); rows = []
for ty in ("main", "interaction"):
    for c in ("C3", "C4"):
        D = P[(P.type == ty) & P[c].notna()]; lo, hi = boot(D, lambda x: x[c].median(), 4000); rows.append((ty, "median " + c, D[c].median(), lo, hi, D.paper.nunique()))
    D = Z[Z.type == ty]; o = fit(D.z.values); lr = 2 * (optimize.minimize_scalar(lambda a: nll([a], D.z.values, False), bounds=(-3, 4), method="bounded").fun - o.fun)
    lo, hi = boot(D, spike, 400); rows += [(ty, "null spike", spike(D), lo, hi, D.paper.nunique()), (ty, "SD of true z", np.exp(o.x[0]), np.nan, np.nan, np.nan), (ty, "LR for the spike", lr, np.nan, np.nan, np.nan)]
R = pd.DataFrame(rows, columns=["type", "quantity", "value", "low", "high", "articles"]); R["width"] = R.high - R.low; R.to_csv(M + "registration_values.csv", index=False, float_format="%.4g"); print(R.round(3).to_string())
