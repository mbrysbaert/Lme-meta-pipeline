"""Does the route-specific model find more than the Gaussian model? (author, 26 Dec 2026). Same focal effects and trials, per route.
Reads results/meta/focal_effects.csv and run_info.json; fits nothing. 95% intervals: bootstrap over articles.
gain = median of f2(route) / f2(Gaussian), f2 = r2 / (1 - r2) of C4: the factor by which the needed number of participants falls.
Output: results/meta/audit_route_vs_gaussian.csv and route_vs_gaussian.png"""
import json, os, numpy as np, pandas as pd, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from scipy import stats
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); M = "results/meta/"; rng = np.random.default_rng(26)
t = pd.read_csv(M + "focal_effects.csv"); t = t[t.dv_type.isin(["rt", "accuracy", "ordinal"])]; k = ["id", "focal_term"]; c = ["p", "C3", "C4"]
W = t[t.model == "route"].set_index(k)[["paper", "type", "dv_type"] + c].join(t[t.model == "gaussian"].set_index(k)[c], rsuffix="_g", how="inner").reset_index()
W = W[W.p.notna()].copy(); zf = lambda p: stats.norm.isf(p.clip(lower=1e-300) / 2); W["z"], W["zg"] = zf(W.p), zf(W.p_g)
fm = lambda i, m: json.load(open(f"studies/{i}/run_info.json"))["models"][m]["formula"].split("~")[1].replace(" ", "")
same = {i: fm(i, "gaussian") == fm(i, "route") for i in W.id.unique()}; W["same"] = W.id.map(same)
f2 = lambda r: r ** 2 / (1 - r ** 2)
S = {"sig_g": lambda D: (D.p_g < .05).mean(), "sig_r": lambda D: (D.p < .05).mean(), "diff": lambda D: (D.p < .05).mean() - (D.p_g < .05).mean(),
     "dz": lambda D: (D.z - D.zg).median(), "gain": lambda D: (f2(D.C4) / f2(D.C4_g))[(D[["C4", "C4_g"]].min(axis=1) > .1)].median()}
def ci(D, fn, B=2000):
    ix = list(D.groupby("paper").indices.values()); return np.nanquantile([fn(D.iloc[np.concatenate([ix[i] for i in rng.integers(len(ix), size=len(ix))])]) for _ in range(B)], [.025, .975])
rows = []
for dv in ("rt", "accuracy", "ordinal"):
    for ty in ("all", "main", "interaction"):
        for sel in ("all", "same"):
            D = W[(W.dv_type == dv) & ((W.type == ty) | (ty == "all")) & (W.same | (sel == "all"))]
            if len(D) < 5: continue
            a, b = ((D.p < .05) & (D.p_g >= .05)).sum(), ((D.p >= .05) & (D.p_g < .05)).sum(); r = dict(route=dv, type=ty, structure=sel, articles=D.paper.nunique(), effects=len(D), only_route=a, only_gaussian=b)
            for n, fn in S.items(): r[n] = fn(D)
            for n in ("diff", "dz", "gain"): r[n + "_low"], r[n + "_high"] = ci(D, S[n]) if np.isfinite(r[n]) else (np.nan, np.nan)
            r["share_z_larger"] = (D.z > D.zg).mean(); r["k_gain"] = (D[["C4", "C4_g"]].min(axis=1) > .1).sum(); rows.append(r)
R = pd.DataFrame(rows); R.to_csv(M + "audit_route_vs_gaussian.csv", index=False, float_format="%.4g"); pd.set_option("display.width", 250); print(R.round(3).to_string())
plt.rcParams.update({"font.size": 9, "axes.titlesize": 9, "axes.titlelocation": "left", "xtick.labelsize": 8, "ytick.labelsize": 8, "legend.fontsize": 8, "legend.frameon": False, "axes.spines.top": False, "axes.spines.right": False})
fig, ax = plt.subplots(1, 3, figsize=(7.2, 2.9), sharex=True, sharey=True); L = 8.0
for a, (dv, ti) in zip(ax, [("rt", "Response time: −1000/RT"), ("accuracy", "Accuracy: binomial"), ("ordinal", "Ratings: ordinal")]):
    a.plot([0, L], [0, L], color="#999999", lw=.9, zorder=1); a.axvline(1.96, color="#B22222", lw=.7, ls=":"); a.axhline(1.96, color="#B22222", lw=.7, ls=":")
    for ty, col, m, l in [("main", "#2B6CB0", "o", "Main effects"), ("interaction", "#C05621", "D", "Interactions")]:
        D = W[(W.dv_type == dv) & (W.type == ty)]; a.scatter(D.zg.clip(upper=L), D.z.clip(upper=L), s=9, marker=m, facecolor=col, edgecolor="white", lw=.25, alpha=.65, label=l, zorder=2, clip_on=False)
    a.set_title(f"{ti} (n = {(W.dv_type == dv).sum()})"); a.set_xlim(0, L * 1.02); a.set_ylim(0, L * 1.02); a.set_aspect("equal"); a.set_xticks([0, 1.96, 4, 6, 8]); a.set_yticks([0, 1.96, 4, 6, 8]); a.set_xticklabels(["0", "1.96", "4", "6", "≥8"]); a.set_yticklabels(["0", "1.96", "4", "6", "≥8"]); a.set_xlabel("|z| in the Gaussian model")
ax[0].set_ylabel("|z| in the route-specific model"); fig.legend(*ax[0].get_legend_handles_labels(), loc="lower center", ncol=2, bbox_to_anchor=(.5, -.06), markerscale=1.8); fig.tight_layout(w_pad=1.2)
fig.savefig(M + "route_vs_gaussian.png", dpi=400, bbox_inches="tight")
