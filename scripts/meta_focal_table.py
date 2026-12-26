"""Focal-effects table of the JoC sample and the descriptive numbers for section 8 of the article (26 Dec 2026).
Reads only files of the repository; fits nothing.
  python3 scripts/meta_focal_table.py          (pip install rdata pandas scipy pyyaml; about 20 s)
Decisions (author, text of section 8, 26 Dec): |r| = sqrt(R2), so terms with more than 1 df count; route-specific model
(-1000/RT lmer, binomial glmer, clmm); all focal effects; main effects apart from interactions; purely descriptive.
Continuous outcomes have only the Gaussian model; joc499_e1_learn too (its clmm never converged): model = gaussian.
Output: results/meta/focal_effects.csv (one row per focal effect), results/meta/section8_*.csv
"""
import glob, os, sys, warnings
import numpy as np, pandas as pd, rdata, yaml
warnings.filterwarnings("ignore")
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
os.makedirs("results/meta", exist_ok=True)
C = ["C1", "C2", "C3", "C4", "C4_100"]
key = lambda t: ":".join(sorted(t.split(":")))          # order of the factors does not matter

# 1. focal terms of the standard analyses
foc = []
for f in sorted(glob.glob("studies/*/spec.yaml")):
    s = yaml.safe_load(open(f, encoding="utf-8"))
    if s.get("sample", "standard") != "standard": continue
    foc += [dict(id=s["id"], key=key(t["term"]), focal_term=t["term"], type=t["type"], family=t.get("family")) for t in s.get("focal") or []]
foc = pd.DataFrame(foc)

# 2. effect sizes: route model where there is one, otherwise Gaussian; both kept
d = pd.read_csv("results/meta_table_studies.csv")
d = d[d["sample"] == "standard"]
d["model"] = np.where(d.analysis == "gaussian", "gaussian", "route"); d["key"] = d.term.map(key); d["abs_r"] = np.sqrt(d.R2)
w = d.pivot_table(index=["id", "key", "model"], columns="coefficient", values="abs_r").reindex(columns=C)
base = d.drop_duplicates(["id", "key", "model"]).set_index(["id", "key", "model"])[
    ["doi", "experiment", "dv_type", "n_participants", "n_items", "term", "p", "analysis", "random_start"]]
sg = d[d.coefficient == "C3"].set_index(["id", "key", "model"]).r.rename("r_signed_C3")
w = base.join(w).join(sg).reset_index()
has = set(w[w.model == "route"].id)
w["primary"] = [(m == "route") == (i in has) for i, m in zip(w.id, w.model)]
t = foc.merge(w, on=["id", "key"], how="left")
none = t[t.model.isna()]

# 3. design, trials, C4_100 gate and required N from the stored lme_eff_sizes objects
txt = lambda v: str(np.asarray(v).ravel()[0])
rows = []
for (i, m), g in t.dropna(subset=["model"]).groupby(["id", "model"]):
    o = rdata.read_rds(f"studies/{i}/es_{m}.rds")
    plan = o.get("plan"); pl = {}
    if hasattr(plan, "iterrows"):
        for _, q in plan.iterrows():
            e = str(q["effect"])
            k = key(e.replace("interaction ", "", 1).replace(" x ", ":")) if e.startswith("interaction ") else e.split(": ")[0]
            pl[k] = q
    for tm, inf in o["info"].items():
        k = key(str(tm))
        if k not in set(g.key): continue
        fl = inf["flags"]; a = o["parts"][tm]
        p = {str(x): float(y) for x, y in zip(a.coords["dim_0"].values, a.values)}
        b = {n: bool(np.asarray(fl[n]).ravel()[0]) for n in ("between", "mixed", "gate", "p_zero", "p_moments")}
        q = pl.get(k)
        rows.append(dict(id=i, key=k, model=m, design="between" if b["between"] else "mixed" if b["mixed"] else "within",
            gate=b["gate"], slope_var_zero=b["p_zero"], slope_by_moments=b["p_moments"], n_obs=int(np.asarray(o["n_obs"]).ravel()[0]),
            trials_min=p["trials_min"], trials_max=p["trials_max"], cell_min=p["cell_min"],
            plan_kind=None if q is None else str(q["kind"]), plan_coef=None if q is None else str(q["coefficient"]),
            safeguard_r=np.nan if q is None else q.get("r_used", np.nan), N_80=np.nan if q is None else q["N_80"], N_90=np.nan if q is None else q["N_90"]))
t = t.merge(pd.DataFrame(rows), on=["id", "key", "model"], how="left")
t["paper"] = t.id.str.extract(r"^(joc\d+)")
scr = pd.read_csv("results/adhoc/r_vs_p_screen.csv"); scr["key"] = scr.term.map(key)
t = t.merge(scr[["id", "key", "k"]].rename(columns={"k": "r_vs_p_k"}), on=["id", "key"], how="left")
cols = ["paper", "doi", "experiment", "id", "focal_term", "type", "design", "family", "dv_type", "model", "analysis", "primary",
        "n_participants", "n_items", "n_obs", "trials_min", "trials_max", "cell_min", "gate"] + C + ["r_signed_C3", "p", "slope_var_zero",
        "slope_by_moments", "plan_kind", "plan_coef", "safeguard_r", "N_80", "N_90", "r_vs_p_k", "random_start"]
t = t.dropna(subset=["model"])[cols].sort_values(["paper", "id", "focal_term", "model"])
t.to_csv("results/meta/focal_effects.csv", index=False, float_format="%.6g")
print("focal terms", len(foc), "| without estimate", len(none), sorted(set(none.id)))
P = t[t.primary]
print("primary rows", len(P), "| papers", P.paper.nunique(), "| experiments", P.groupby(["paper", "experiment"]).ngroups, "| analyses", P.id.nunique())
print(P.groupby("type").agg(papers=("paper", "nunique"), effects=("id", "size")))
print(pd.crosstab(P.type, P.design)); print(pd.crosstab([P.dv_type, P.analysis], P.type))
def qt(x): return pd.Series(dict(papers=x[0].nunique(), k=len(x[1]), q25=x[1].quantile(.25), median=x[1].median(), q75=x[1].quantile(.75)))
def table(D, by):
    return pd.concat({c: D[D[c].notna()].groupby(by).apply(lambda g: qt((g.paper, g[c])), include_groups=False) for c in C}, names=["coefficient"]).reset_index()
A = table(P, "type"); B = table(P, ["type", "design"]); G = table(t[t.model == "gaussian"], "type")
A.to_csv("results/meta/section8_table2.csv", index=False, float_format="%.4g")
B.to_csv("results/meta/section8_by_design.csv", index=False, float_format="%.4g")
G.to_csv("results/meta/section8_table2_gaussian.csv", index=False, float_format="%.4g")
pd.set_option("display.width", 200)
print(A.round(3).to_string()); print(B.round(3).to_string()); print("GAUSSIAN\n", G.round(3).to_string())

# 4. C4 against C4_100, variance shares, power and required N (arithmetic on the observed coefficients, no model)
from scipy import stats
H = P[P.C4.notna() & P.C4_100.notna()]
X = H.assign(ratio=H.C4_100 / H.C4, trials=pd.cut(H.trials_min, [0, 50, 100, np.inf], labels=["<=50", "51-100", ">100"]))
X.groupby(["type", "trials"], observed=True).ratio.agg(k="size", median_ratio="median").reset_index().to_csv("results/meta/section8_c4_100_vs_c4.csv", index=False, float_format="%.4g")
W = P[P.design != "between"]
W.assign(no_C4=W.C4.isna(), no_C4_100=W.C4_100.isna(), lt20_trials=W.trials_min < 20, gate_fails=~W.gate.astype(bool)).groupby("type")[
    ["no_C4", "no_C4_100", "lt20_trials", "gate_fails"]].mean().reset_index().to_csv("results/meta/section8_c4_100_missing.csv", index=False, float_format="%.4g")
v = pd.read_csv("results/varcomp.csv"); v = v[v.study.isin(P.id)]
v["used"] = np.where(v.study.isin(P[P.model == "route"].id), "route", "gaussian")
sh = [c for c in v.columns if c.startswith("share_")]
pd.DataFrame({"route-specific": v[v.analysis == v.used][sh].fillna(0).mean(), "gaussian": v[v.analysis == "gaussian"][sh].fillna(0).mean()}).to_csv(
    "results/meta/section8_variance_shares.csv", float_format="%.4g")

def power(r, N, g):   # two-sided t test, all N participants, g groups; ncp = sqrt(N) r / sqrt(1 - r^2), for C4 (d_z) and C3 (two groups)
    N = np.asarray(N, float); df = np.maximum(N - g, 1); tc = stats.t.isf(.025, df); nc = np.sqrt(N) * r / np.sqrt(1 - r ** 2)
    out = stats.nct.sf(tc, df, nc) + stats.nct.cdf(-tc, df, nc)
    return np.where(np.isnan(out), (nc > tc).astype(float), out)
def need(r, g, target=.80):
    n = g + 2
    while power(r, n, g) < target: n += 1
    return n
rows = []
for ty, de, co, g in [("main", "between", "C3", 2), ("main", "within", "C4", 1), ("interaction", "mixed", "C4", 2), ("interaction", "within", "C4", 1)]:
    D = P[(P.type == ty) & (P.design == de) & P.r_signed_C3.notna() & P[co].notna()]
    f2 = D[co] ** 2 / (1 - D[co] ** 2); a = (f2 - 1 / D.n_participants).clip(lower=0); ra = np.sqrt(a / (1 + a)).median(); r = D[co].median()
    rows.append(dict(type=ty, design=de, coefficient=co, papers=D.paper.nunique(), k=len(D), median_n=D.n_participants.median(), median_r=r,
        median_power=np.median(power(r, D.n_participants, g)), share_power_80=(power(r, D.n_participants, g) >= .8).mean(),
        significant=(D.p < .05).mean(), N80=need(r, g), median_r_adjusted=ra, N80_adjusted=need(ra, g)))
S = pd.DataFrame(rows); S.to_csv("results/meta/section8_power.csv", index=False, float_format="%.4g"); print(S.round(3).to_string())
for f in ("c4_100_vs_c4", "c4_100_missing", "variance_shares"): print(open(f"results/meta/section8_{f}.csv").read())

# 5. Table 2 of the article (layout: author, 26 Dec): coefficients in rows, two panels
rows = []; md = ["| Coefficient | Articles | Experiments | Effects | .25 | .50 | .75 |", "|:---|---:|---:|---:|---:|---:|---:|"]
f3 = lambda x: f"{x:.3f}"[1:]
for ty, lab in [("main", "Main effects"), ("interaction", "Interaction effects")]:
    md.append(f"| **{lab}** | | | | | | |")
    for c in C:
        D = P[(P.type == ty) & P[c].notna()]; q = D[c].quantile([.25, .5, .75]).tolist()
        n = [D.paper.nunique(), D.groupby(["paper", "experiment"], dropna=False).ngroups, len(D)]
        rows.append([ty, c] + n + q); md.append("| " + " | ".join([c] + [str(x) for x in n] + [f3(x) for x in q]) + " |")
pd.DataFrame(rows, columns=["type", "coefficient", "articles", "experiments", "effects", "q25", "q50", "q75"]).to_csv("results/meta/section8_table2.csv", index=False, float_format="%.4g")
open("results/meta/section8_table2.md", "w").write("\n".join(md) + "\n")

# 6. Long table with the 95% confidence intervals, for forest plots and meta-analyses (author, 26 Dec)
# r is signed, terms with 1 df only (more df: abs_r without interval). at_limit: interval cut off at -1 or 1.
# r_vs_p_flag: r and p do not fit by more than a factor 2 in the Gaussian model (scripts/adhoc/screen_r_vs_p.py): do not use the interval as a weight.
L = d[["id", "key", "model", "coefficient", "abs_r", "r", "ci_low", "ci_high"]]
K = P[["paper", "doi", "experiment", "id", "focal_term", "type", "design", "dv_type", "model", "analysis", "n_participants", "n_items", "p", "r_vs_p_k"]].assign(key=P.focal_term.map(key))
L = K.merge(L, on=["id", "key", "model"]).dropna(subset=["abs_r"])
L["at_limit"] = (L.ci_low <= -1) | (L.ci_high >= 1)
L["r_vs_p_flag"] = (L.r_vs_p_k > 2) | (L.r_vs_p_k < .5)
L.drop(columns=["key", "r_vs_p_k"]).to_csv("results/meta/focal_effects_ci.csv", index=False, float_format="%.5g")
