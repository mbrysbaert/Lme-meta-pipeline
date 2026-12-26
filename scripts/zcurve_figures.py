"""Figures 14 and 15 of the article from results/meta/section8_zcurve*.csv (made by scripts/zcurve_focal.R)."""
import os, numpy as np, pandas as pd, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
M = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results", "meta", "")
plt.rcParams.update({"font.size": 11, "axes.titlesize": 11, "axes.titlelocation": "left", "xtick.labelsize": 9, "ytick.labelsize": 9, "legend.fontsize": 10,
    "legend.frameon": False, "axes.spines.top": False, "axes.spines.right": False, "savefig.dpi": 400, "savefig.bbox": "tight"})
I = pd.read_csv(M + "zcurve_input.csv"); S = pd.read_csv(M + "section8_zcurve.csv").set_index("group"); K = pd.read_csv(M + "section8_zcurve_curves.csv")
for ty, col, ti, fn in [("main", "#2B6CB0", "Focal tests of main effects", "zcurve_main_effects.png"), ("interaction", "#C05621", "Focal tests of interactions", "zcurve_interaction_effects.png")]:
    z = I.loc[I.type == ty, "z"].values; n = len(z); s = S.loc[ty]; k = K[K.group == ty]; w = .245; b = np.arange(0, 6.01, w)
    d = np.histogram(z, b)[0] / n / w; x = b[:-1]; g = x >= 1.96 - 1e-9; fig, ax = plt.subplots(figsize=(6, 4))
    ax.bar(x[g], d[g], w, align="edge", color=col, alpha=.45, edgecolor="white", lw=.5, label="Significant tests")
    ax.bar(x[~g], d[~g], w, align="edge", color="#BDBDBD", edgecolor="white", lw=.5, label="Non-significant tests")
    ax.fill_between(k.z, k.low, k.high, color="#333333", alpha=.12, lw=0, label="95% interval of the z-curve"); h = k.z >= 1.96
    ax.plot(k.z[h], k.density[h], color="#222222", lw=2, label="z-curve, fitted"); ax.plot(k.z[~h], k.density[~h], color="#222222", lw=2, ls=(0, (2, 1.5)), label="z-curve, predicted")
    ax.set_ylim(0, max(d.max(), k.density.max()) * 1.12); ax.set_xlim(0, 6.05); ax.axvline(1.96, color="#B22222", lw=1, ls="--")
    ax.set_xticks([0, 1, 1.96, 3, 4, 5, 6]); ax.set_xticklabels(["0", "1", "1.96", "3", "4", "5", "6"]); ax.set_title(ti); ax.set_ylabel("Density")
    ax.set_xlabel(f"Absolute z value ({100 * (z > 6).mean():.0f}% of the {n} tests lie beyond 6)"); ax.legend(loc="upper center", bbox_to_anchor=(.5, -.17), ncol=2)
    f = lambda a: f"{s[a]:.2f} [{s[a + '_low']:.2f}, {s[a + '_high']:.2f}]"
    ax.text(.985, .97, f"Observed discovery rate {f('ODR')}\nExpected discovery rate {f('EDR')}\nExpected replication rate {f('ERR')}", transform=ax.transAxes, ha="right", va="top", fontsize=10)
    fig.savefig(M + fn); plt.close(fig)
