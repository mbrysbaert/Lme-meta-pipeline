"""How many focal interactions did the authors expect? (26 Dec 2026) From the text `predicted` in the specs; p from results/meta/zcurve_input.csv.
"Not expected" = the text says no interaction, no effect or no direction, or names rival accounts; listed in the output for checking."""
import glob, os, re, pandas as pd, yaml
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
NONE = r"^no interaction|no prediction|^no effect|no direction|^no difference|symmetrical switch costs, i\.e\. no|tested in both env|^additive|additive vs|integrated or independent|three competing|expected absent"
z = pd.read_csv("results/meta/zcurve_input.csv"); p = {(i, t): x for i, t, x in zip(z.id, z.focal_term, z.p)}; r = []
for f in sorted(glob.glob("studies/*/spec.yaml")):
    s = yaml.safe_load(open(f, encoding="utf-8"))
    for t in (s.get("focal") or []) if s.get("sample", "standard") == "standard" else []:
        k = (s["id"], t["term"])
        if t["type"] == "interaction" and k in p: r.append((*k, str(t.get("predicted")), not re.search(NONE, str(t.get("predicted"))), p[k]))
d = pd.DataFrame(r, columns=["id", "focal_term", "predicted", "expected", "p"]); d.to_csv("results/meta/interaction_predictions.csv", index=False, float_format="%.4g")
print(d.assign(sig=d.p < .05).groupby("expected").sig.agg(["size", "sum", "mean"]).round(3))
