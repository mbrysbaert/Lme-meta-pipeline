"""Compact comparison of our results with the papers, for the log in docs/progress.md.
One line per focal effect: p of the Gaussian / route model, r (C3), and the paper's statistic.
Usage: python scripts/check_results.py joc.382 joc.388 ...   (papers)
       python scripts/check_results.py --since 2026-12-22     (runs dated on or after; also lists failures)"""
import signal; signal.signal(signal.SIGPIPE, signal.SIG_DFL)   # quiet when piped into head
import csv, glob, json, os, sys
import yaml
a = sys.argv[1:]
since = a[1] if a[:1] == ["--since"] else None
keys = tuple(x.replace(".", "") + "_" for x in a) if not since else None
g = lambda x: "NA" if x in ("", "NA", None) else f"{float(x):.2g}"
for d in sorted(glob.glob("studies/*")):
    i = os.path.basename(d)
    if keys and not (i + "_").startswith(keys):
        continue
    if not os.path.exists(d + "/run_info.json"):
        print(f"{i}: NOT RUN YET" + (" (TIMEOUT)" if os.path.exists(d + "/TIMEOUT") else "")); continue
    info = json.load(open(d + "/run_info.json"))
    if since and info.get("date", "") < since:
        continue
    if info["status"] != "ok":
        print(f"{i}: FAILED {info.get('error', '')[:200]}"); continue
    rep = yaml.safe_load(open(d + "/spec.yaml", encoding="utf-8")).get("reported") or {}
    print(f"{i} [n {info['exclusions'].get('participants_out')} / paper {rep.get('n')}] paper: {str(rep.get('statistic'))[:260]}")
    t = {}
    for r in csv.DictReader(open(d + "/results.csv")):
        if r["coefficient"] == "C3":
            t.setdefault(r["term"], []).append((r["p"], r["r"]))
    for k, v in t.items():
        print(f"   {k}: p {' / '.join(g(p) for p, _ in v)}   r {' / '.join(g(r) for _, r in v)}")
