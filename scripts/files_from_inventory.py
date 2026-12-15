"""Print a spec's `data.files:` block for all inventory files whose path matches
a regular expression (for data shared as one file per participant).

Usage: python scripts/files_from_inventory.py joc.63 'Experiment 1a/Data/.*Behavioural_P\\d+\\.txt$' [prefix]
  prefix: folder name under data/ for the local copies (default: none)
"""
import re
import sys

key, pattern = sys.argv[1], sys.argv[2]
prefix = (sys.argv[3].rstrip("/") + "/") if len(sys.argv) > 3 else ""
path = "data/stage2/inventory/" + ("10.5334/" + key).replace("/", "_").replace(".", "_") + ".md"
text = open(path, encoding="utf-8", errors="replace").read()
seen = {}
for p, u in re.findall(r"^#### `(/[^|`]+?) \| url=(\S+?)`", text, re.M):
    if " :: " in p:  # members of a zip are not separate downloads
        continue
    if re.search(pattern, p) and p not in seen:
        seen[p] = u
for i, (p, u) in enumerate(sorted(seen.items(), key=lambda x: [int(t) if t.isdigit() else t for t in re.split(r"(\d+)", x[0])])):
    name = re.sub(r"[^A-Za-z0-9._-]", "_", p.rsplit("/", 1)[1])
    print(f"    - {{file: data/{prefix}{name}, url: {u}}}")
print(f"# {len(seen)} files", file=sys.stderr)
