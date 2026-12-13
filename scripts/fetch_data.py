"""Download the data file of every experiment whose spec.yaml gives a URL and
whose file is not there yet. Runs on GitHub Actions.

Usage: python scripts/fetch_data.py [folder]   (default: studies)
"""
import glob
import os
import sys
import urllib.request

import yaml

UA = "lme-meta-pipeline/0.1 (https://github.com/mbrysbaert/lme-meta-pipeline)"
base = sys.argv[1] if len(sys.argv) > 1 else "studies"
failed = 0
for spec_file in sorted(glob.glob(os.path.join(base, "**", "spec.yaml"), recursive=True)):
    folder = os.path.dirname(spec_file)
    spec = yaml.safe_load(open(spec_file, encoding="utf-8"))
    data = spec.get("data") or {}
    pairs = [(f.get("url"), f.get("file")) for f in data.get("files") or []] or [(data.get("url"), data.get("file"))]
    for url, name in pairs:
        if not url or not name:
            continue
        target = os.path.normpath(os.path.join(folder, name))
        if os.path.exists(target):
            continue
        os.makedirs(os.path.dirname(target), exist_ok=True)
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=300) as r, open(target, "wb") as fh:
                fh.write(r.read())
            print(f"downloaded {target} ({os.path.getsize(target)} bytes)")
        except Exception as e:  # noqa: BLE001
            failed += 1
            print(f"FAILED {spec_file}: {url}: {e}", file=sys.stderr)
print(f"done, {failed} failed")
