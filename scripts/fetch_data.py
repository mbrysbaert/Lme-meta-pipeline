"""Download the data file of every experiment whose spec.yaml gives a URL and
whose file is not there yet. Runs on GitHub Actions.

Usage: python scripts/fetch_data.py [folder]   (default: studies)
"""
import glob
import os
import sys
import urllib.request

import yaml


def _safe_load(fh):
    # a broken spec should not stop the downloads for all others
    try:
        return yaml.safe_load(fh)
    except yaml.YAMLError as e:
        print(f"spec could not be parsed, skipped: {getattr(fh, 'name', '?')}: {e}")
        return {}

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_osf_cache = {}


def resolve(url):
    """osf:<guid>[?view_only=token]:<path> -> a download address (storage server
    first: osf.io/download sometimes answers with its sign-in page)."""
    if not url.startswith("osf:"):
        return url
    from inventory_data import osf_list
    _, guid, path = url.split(":", 2)
    tok = None
    if "?view_only=" in guid:
        guid, tok = guid.split("?view_only=")
    if guid not in _osf_cache:
        _osf_cache[guid] = osf_list(guid, tok)
    for f in _osf_cache[guid]:
        if f["path"] == path:
            return f.get("wb") or f["url"]
    raise RuntimeError(f"{path} not found in OSF project {guid}")

UA = "lme-meta-pipeline/0.1 (https://github.com/mbrysbaert/lme-meta-pipeline)"
base = sys.argv[1] if len(sys.argv) > 1 else "studies"
failed = 0
for spec_file in sorted(glob.glob(os.path.join(base, "**", "spec.yaml"), recursive=True)):
    folder = os.path.dirname(spec_file)
    spec = _safe_load(open(spec_file, encoding="utf-8"))
    data = spec.get("data") or {}
    pairs = [(f.get("url"), f.get("file")) for f in data.get("files") or []] or [(data.get("url"), data.get("file"))]
    pairs += [(f.get("url"), f.get("file")) for f in data.get("aux") or []]
    for url, name in pairs:
        if not url or not name:
            continue
        target = os.path.normpath(os.path.join(folder, name))
        if os.path.exists(target):
            continue
        os.makedirs(os.path.dirname(target), exist_ok=True)
        try:
            req = urllib.request.Request(resolve(url), headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=300) as r:
                raw = r.read()
            if raw.lstrip()[:14].lower() == b"<!doctype html" and not name.lower().endswith((".html", ".htm")):
                raise RuntimeError("got a web page (sign-in?) instead of the file")
            with open(target, "wb") as fh:
                fh.write(raw)
            print(f"downloaded {target} ({os.path.getsize(target)} bytes)")
        except Exception as e:  # noqa: BLE001
            failed += 1
            print(f"FAILED {spec_file}: {url}: {e}", file=sys.stderr)
print(f"done, {failed} failed")
