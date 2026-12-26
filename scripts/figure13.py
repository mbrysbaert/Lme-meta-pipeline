"""Figure 13 of the article (Figure A2 of the supplement): distributions of |r| from results/meta/focal_effects.csv.
Usage: python3 scripts/figure13.py [out.png]   default: results/meta/figure13_r_distributions.png"""
import os, sys, numpy as np, pandas as pd, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
M = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results", "meta", ""); out = sys.argv[1] if len(sys.argv) > 1 else M + "figure13_r_distributions.png"
plt.rcParams.update({"font.size": 9, "axes.labelsize": 9, "xtick.labelsize": 7, "ytick.labelsize": 7, "legend.fontsize": 8, "legend.frameon": False, "axes.spines.top": False, "axes.spines.right": False})
t = pd.read_csv(M + "focal_effects.csv"); F = t[t.primary]; C = ["C1", "C2", "C3", "C4", "C4_100"]; ticks = []; fig, ax = plt.subplots(figsize=(7, 3.7))
for i, c in enumerate(C):
    n = []
    for ty, col, lab, off, m in [("main", "#2B6CB0", "Main effects", -.2, "o"), ("interaction", "#C05621", "Interactions", .2, "D")]:
        y = F.loc[(F.type == ty) & F[c].notna(), c].values; n.append(len(y)); a, b, z = np.quantile(y, [.25, .5, .75])
        for q in ax.violinplot(y, [i + off], widths=.36, showextrema=False, points=300)["bodies"]: q.set(facecolor=col, alpha=.28, edgecolor=col, linewidth=.6)
        ax.plot([i + off] * 2, [a, z], color=col, lw=3.5, solid_capstyle="butt", zorder=3)
        ax.plot(i + off, b, marker=m, ms=5.5, mfc="white", mec=col, mew=1.3, ls="none", zorder=4, label=lab if i == 0 else None)
    ticks.append(f"{c.replace('C4_100', 'C4$_{100}$')}\n{n[0]} | {n[1]}")
ax.set_xticks(range(5)); ax.set_xticklabels(ticks); ax.set_ylim(-.03, 1.04); ax.set_yticks(np.arange(0, 1.01, .2)); ax.yaxis.grid(True, color="#E3E3E3", lw=.6); ax.set_axisbelow(True)
ax.set_ylabel("Effect size |r|"); ax.set_xlabel("Coefficient (number of main effects | interactions)"); ax.legend(loc="upper left")
fig.savefig(out, dpi=400, bbox_inches="tight")
