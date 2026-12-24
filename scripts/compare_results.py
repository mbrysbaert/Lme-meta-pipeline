"""Old against new fits after a change of a rule. Usage: python3 scripts/compare_results.py <old commit> <file with study ids, one per line>
Prints per focal effect p (raw / other scale) and C3 r before and after; * = crosses .05. Only studies rerun since then."""
import csv, io, subprocess, sys
base, ids = sys.argv[1], open(sys.argv[2]).read().split()
def load(t):
    d = {}
    for r in csv.DictReader(io.StringIO(t)):
        if r["coefficient"] == "C3": d[(r["term"], r["analysis"])] = r
    return d
f = lambda x: float(x) if x not in ("", "NA", None) else None
cross = n = 0; dif = []
for i in ids:
    p = f"studies/{i}/results.csv"
    old = subprocess.run(["git", "show", f"{base}:{p}"], capture_output=True, text=True).stdout
    try: new = open(p).read()
    except OSError: new = ""
    if not old or not new or old == new: print(i, "- not rerun" if old == new and old else "- no old or new result"); continue
    a, b = load(old), load(new)
    for k in b:
        if k not in a: continue
        pa, pb = f(a[k]["p"]), f(b[k]["p"]); ra, rb = f(a[k]["r"]), f(b[k]["r"]); n += 1
        if ra is not None and rb is not None: dif.append(abs(ra) - abs(rb) if ra * rb >= 0 else abs(ra - rb))
        x = pa is not None and pb is not None and (pa < .05) != (pb < .05); cross += x
        g = lambda v: "NA" if v is None else f"{v:.2g}"
        print(f"{'*' if x else ' '} {i} {k[0]} [{k[1].replace('route: ', '')}] p {g(pa)} -> {g(pb)}  r {g(ra)} -> {g(rb)}")
s = sorted(abs(x) for x in dif)
print(f"{n} effects, {cross} cross .05; |change in r| median {s[len(s)//2]:.3f}, max {s[-1]:.3f}" if s else "nothing compared")
