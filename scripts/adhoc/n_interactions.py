"""Do experiments with a focal interaction have more participants? (question of the author, 26 Dec 2026). Reads results/meta/focal_effects.csv."""
import os, numpy as np, pandas as pd
from scipy import stats
t = pd.read_csv(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "results", "meta", "focal_effects.csv")); P = t[t.primary].copy()
P["interaction"] = P.type == "interaction"; P["btw"] = P.design != "within"
E = P.groupby(["paper", "experiment"]).agg(interaction=("interaction", "any"), btw=("btw", "any"), N=("n_participants", "max"), trials=("trials_min", "median")).reset_index()
for l, D in (("all", E), ("focal terms all within participants", E[~E.btw])): print(l); print(D.groupby("interaction").agg(experiments=("N", "size"), N=("N", "median"), trials=("trials", "median")))
w = E.assign(l=np.log(E.N)).groupby(["paper", "interaction"]).l.mean().unstack().dropna(); d = w[True] - w[False]
print("articles with both kinds", len(d), "ratio", np.exp(d.mean()), np.exp(stats.t.interval(.95, len(d) - 1, d.mean(), stats.sem(d))))
print(P[~P.btw].groupby("type")[["n_participants", "trials_min"]].median()); print("interaction, N >= 230:", (E[E.interaction & ~E.btw].N >= 230).mean())
