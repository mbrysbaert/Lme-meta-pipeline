"""The work list, and the probe queue for the next batch (no reading needed: costs no tokens).
Usage: python scripts/queue_next.py --list            papers still to do (JoC, by year)
       python scripts/queue_next.py 10 [--write]      next 10 papers: add their authors' analysis
                                                      scripts and codebooks to probes/queue.tsv
       python scripts/queue_next.py joc.325 joc.380 --write   the same for named papers
The data tables themselves are already described in data/stage2/inventory/<paper>.md."""
import csv, glob, os, re, sys
a = [x for x in sys.argv[1:] if not x.startswith("--")]
done = {"408"} | {re.match(r"joc(\d+)_", os.path.basename(d)).group(1) for d in glob.glob("studies/joc*_*")}
prog = open("docs/progress.md", encoding="utf-8").read()
for l in prog.splitlines():
    c = [x.strip() for x in l.split("|")]
    if len(c) > 3 and re.match(r"E\d", c[2]) and not re.search(r"\bE\d", c[1]) and "verbal" not in c[1]:
        done |= set(re.findall(r"\d+", re.sub(r"\(\d{4}\)", "", c[1])))
todo = []
for r in csv.DictReader(open("data/stage1/screen.csv", encoding="utf-8")):
    m = re.match(r"10\.5334/joc\.(\d+)$", r["doi"])
    if m and not r["exclusion"].strip() and m.group(1) not in done:
        todo.append((r["date"][:4], int(m.group(1)), r["title"], r["to_check"]))
todo.sort(key=lambda x: (x[0] < "2024", x[0], x[1]))   # author, 22 Dec: 2024, 2026, then the leftovers of 2018-2023
if "--list" in sys.argv:
    for y, n, t, c in todo:
        inv = f"data/stage2/inventory/10_5334_joc_{n}.md"
        print(y, f"joc.{n}", t[:75], "" if os.path.exists(inv) else "[NO INVENTORY]", c[:40])
    print(len(todo), "papers"); sys.exit()
pick = [x for x in a if x.startswith("joc.")] or [f"joc.{n}" for _, n, _, _ in todo[:int(a[0])]]
have = open("probes/queue.tsv", encoding="utf-8").read()
new = []
for p in pick:
    n = p.split(".")[1]
    f = f"data/stage2/inventory/10_5334_joc_{n}.md"
    if not os.path.exists(f):
        print(p, "no inventory: run the inventory workflow (redo)"); continue
    t = open(f, encoding="utf-8", errors="replace").read()
    vo = dict(re.findall(r"osf\.io/(\w+)/?\?view_only=(\w+)", t))
    c = []
    for g, path, kb in re.findall(r"^\| osf:(\w+) \| (/.*?) \| (\d+) \|", t, re.M):
        s = path.lower(); kb = int(kb)
        script = re.search(r"\.(r|rmd|qmd|sps|sas|do|jl)$", s) and kb < 300
        code = re.search(r"(codebook|readme|dictionary|variables|legend)[^/]*\.(txt|md|csv|xlsx|docx|pdf|rtf)$", s) and kb < 3000
        zipr = re.search(r"(script|code|analys)[^/]*\.zip$", s) and kb < 50000
        if script or code or zipr:
            rank = (0 if code else 1 if re.search(r"analy|main|lmer|model|exp|prep|clean", s) else 2, kb * -1)
            c.append((rank, g, path, "" if code and not s.endswith(("txt", "md")) else "raw"))
    for k, (_, g, path, mem) in enumerate(sorted(c)[:6], 1):
        q = f"osf:{g}" + (f"?view_only={vo[g]}" if g in vo else "") + f":{path}"
        if q not in have:
            new.append(f"joc{n}_s{k}\t{q}\t{mem}")
    print(p, f"{min(6, len(c))} of {len(c)} scripts/codebooks")
if "--write" in sys.argv:
    open("probes/queue.tsv", "a", encoding="utf-8").write("".join(x + "\n" for x in new))
print(len(new), "new queue entries")
