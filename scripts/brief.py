"""Print a compact brief of one article for writing its spec: abstract,
design/analysis sentences and the data inventory (tables only).
Usage: python scripts/brief.py joc.414 [max_inventory_chars]"""
import re
import sys

doi_tail = sys.argv[1]
maxinv = int(sys.argv[2]) if len(sys.argv) > 2 else 6000
key = "10_5334_" + doi_tail.replace(".", "_")
t = open(f"data/stage1/fulltext/{key}.txt", encoding="utf-8").read()
paras = [p.strip() for p in re.split(r"\n+", t) if p.strip()]
print(paras[2][:200] if len(paras) > 2 else "")
abs_ = next((p for p in paras if len(p) > 600), "")
print("ABSTRACT:", abs_[-900:])
pat = re.compile(r"hypothes|predict|within-(subject|participant)|between-(subject|participant)|"
                 r"\bdesign\b|counterbalanc|trials?\b.*\b(per|each)\b|mixed[- ]effects?|lmer|glmer|"
                 r"\bANOVA\b|excluded|t\(\d+\)|F\(\d", re.I)
heads = [p for p in paras if p.startswith("## ")]
print("SECTIONS:", " | ".join(h[3:60] for h in heads[1:40]))
seen = 0
for p in paras:
    if p.startswith("## ") or len(p) < 80:
        continue
    for s in re.split(r"(?<=[.!?])\s+", p):
        if pat.search(s) and seen < 30 and not re.search(r"\(\d{4}\)\.|doi:|https?://", s):
            print("-", s[:330])
            seen += 1
inv = open(f"data/stage2/inventory/{key}.md", encoding="utf-8").read()
print("\nINVENTORY files:", re.findall(r"\| (?:osf|github|zenodo):\S+ \| ([^|]+)\|", inv)[:30])
blocks = re.split(r"\n(?=#### `)", inv)
shown = 0
for b in blocks[1:]:
    m = re.match(r"#### `([^`]*)`\n(\d+) rows", b)
    if b.startswith("#### Documentation"):
        print(b[:1200]); continue
    if not m or int(m.group(2)) < 200:
        continue
    if shown + len(b) > maxinv:
        print("(more tables:", m.group(1)[:80], m.group(2), "rows)"); continue
    print(b.split("First rows:")[0]); shown += len(b)
