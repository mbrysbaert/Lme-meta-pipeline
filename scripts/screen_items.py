"""Build the stage-1 screening items (one text per article) from the harvest:
title, journal, abstract (first 1500 characters), a methods excerpt (1600
characters from the first Method(s)/Participants heading) and the data
statement (800 characters), plus the repository links found.

Usage: python scripts/screen_items.py OUT.json [journal] [years]
  journal: exact journal name (default: all)
  years:   e.g. 2018-2024,2026 (default: all)
Articles already in data/stage1/screen.csv are skipped.
"""
import csv
import json
import os
import re
import sys

ABS, METH, DATA = 1500, 1600, 800
HEAD = re.compile(r"^#+\s*(?:\d+(?:\.\d+)*\.?\s*)?(methods?|materials and methods?|method and materials?|participants|experiment 1\b|study 1\b)",
                  re.I | re.M)


def years(spec):
    out = set()
    for part in spec.split(","):
        a, _, b = part.strip().partition("-")
        out |= set(range(int(a), int(b or a) + 1))
    return out


def abstract_from_text(text):
    """Europe PMC texts put the abstract in the first heading line, after the
    licence sentence; landing pages after an 'Abstract' heading."""
    m = re.search(r"^#+\s*abstract\s*$\n+(.+)", text, re.I | re.M)
    if m:
        return m.group(1)
    first = re.search(r"^## .+$", text, re.M)
    if first:
        line = first.group(0)
        k = max(line.rfind("licenses/by/4.0/."), line.rfind("licenses/by/4.0/"))
        if k > 0:
            return re.sub(r"^\S*\s*See\s+http\S+\s*", "", line[k + 17:]).strip()
    return ""


def methods_excerpt(text):
    m = HEAD.search(text)
    start = m.start() if m else max(0, len(text) // 4)
    return text[start:start + METH]


def main():
    out = sys.argv[1]
    journal = sys.argv[2] if len(sys.argv) > 2 and sys.argv[2] else None
    yrs = years(sys.argv[3]) if len(sys.argv) > 3 else None
    done = set()
    if os.path.exists("data/stage1/screen.csv"):
        done = {r["doi"] for r in csv.DictReader(open("data/stage1/screen.csv", encoding="utf-8"))}
    items = []
    for r in csv.DictReader(open("data/stage1/records.csv", encoding="utf-8")):
        if journal and r["journal"] != journal:
            continue
        if yrs and int(r["date"][:4]) not in yrs:
            continue
        if r["doi"] in done:
            continue
        p = f"data/stage1/fulltext/{r['key']}.txt"
        text = open(p, encoding="utf-8", errors="replace").read() if os.path.exists(p) else ""
        body = (f"TITLE: {r['title']}\nJOURNAL: {r['journal']}\nABSTRACT: {((r['abstract'] or '').strip() or abstract_from_text(text))[:ABS]}\n\n"
                f"METHODS EXCERPT: \n{methods_excerpt(text)}\n\n"
                f"DATA STATEMENT: {(r['data_statement'] or '(none found)')[:DATA]}\n\n"
                f"REPOSITORY LINKS FOUND: {r['repository_links'] or '(none)'}")
        items.append([r["key"], body])
    json.dump(items, open(out, "w", encoding="utf-8"), ensure_ascii=False)
    n = sum(len(b) for _, b in items)
    print(f"{len(items)} items, {n} characters (about {n // 2500}k tokens)")


if __name__ == "__main__":
    main()
