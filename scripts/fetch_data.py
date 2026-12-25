"""Download the data file of every experiment whose spec.yaml gives a URL and
whose file is not there yet. Runs on GitHub Actions.

Usage: python scripts/fetch_data.py [folder]   (default: studies)
"""
import glob
import os
import sys
import urllib.request
import urllib.error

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
    import osf_url
    if url not in _osf_cache:
        try:
            _osf_cache[url] = osf_url.resolve(url)
        except SystemExit as e:
            raise RuntimeError(str(e))
    return _osf_cache[url]


UA = "lme-meta-pipeline/0.1 (https://github.com/mbrysbaert/lme-meta-pipeline)"
import time, shutil
fetched = {}   # url -> local path already downloaded in this run (same file used by several specs)
gave_up = set()   # urls that failed in this run: a second spec with the same file does not wait again


def get(url):
    """Download with pacing; on 429 wait Retry-After (or 60 s), up to 6 tries."""
    for attempt in range(6):
        time.sleep(1.0)
        req = urllib.request.Request(resolve(url), headers={"User-Agent": UA})
        try:
            with urllib.request.urlopen(req, timeout=300) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            if e.code == 429 or e.code >= 500:
                wait = min(int(e.headers.get("Retry-After") or 60), 300)
                print(f"  {e.code} on {url}; waiting {wait} s", file=sys.stderr)
                time.sleep(wait)
                continue
            raise
    raise RuntimeError("still rate-limited after 6 tries")


def rar_to_zip(raw):
    """Repack a .rar as .zip, so that the zip reader can be used."""
    import io, subprocess, tempfile, zipfile
    if not shutil.which("bsdtar"):
        subprocess.run("sudo apt-get update -qq; sudo apt-get install -y -qq libarchive-tools", shell=True, check=True)
    with tempfile.TemporaryDirectory() as td:
        open(os.path.join(td, "a.rar"), "wb").write(raw)
        os.mkdir(os.path.join(td, "x"))
        subprocess.run(["bsdtar", "-xf", os.path.join(td, "a.rar"), "-C", os.path.join(td, "x")], check=True)
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
            for d, _, fs in os.walk(os.path.join(td, "x")):
                for f in fs:
                    z.write(os.path.join(d, f), os.path.relpath(os.path.join(d, f), os.path.join(td, "x")))
        return buf.getvalue()


base = sys.argv[1] if len(sys.argv) > 1 else "studies"
only = None   # --only <file>: just the study folders listed there (dry run)
if "--only" in sys.argv:
    only = {os.path.normpath(l.strip()) for l in open(sys.argv[sys.argv.index("--only") + 1]) if l.strip()}
failed = 0
for spec_file in sorted(glob.glob(os.path.join(base, "**", "spec.yaml"), recursive=True)):
    folder = os.path.dirname(spec_file)
    if only is not None and os.path.normpath(folder) not in only:
        continue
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
        if url in fetched and os.path.exists(fetched[url]):
            shutil.copyfile(fetched[url], target)
            print(f"copied {target}")
            continue
        if url in gave_up:
            failed += 1
            print(f"FAILED {spec_file}: {url}: failed before in this run", file=sys.stderr)
            continue
        try:
            raw = get(url)
            if raw.lstrip()[:14].lower() == b"<!doctype html" and not name.lower().endswith((".html", ".htm")):
                raise RuntimeError("got a web page (sign-in?) instead of the file")
            if raw[:4] == b"Rar!":
                raw = rar_to_zip(raw)
            with open(target, "wb") as fh:
                fh.write(raw)
            fetched[url] = target
            print(f"downloaded {target} ({os.path.getsize(target)} bytes)")
        except Exception as e:  # noqa: BLE001
            failed += 1
            gave_up.add(url)
            print(f"FAILED {spec_file}: {url}: {e}", file=sys.stderr)
print(f"done, {failed} failed")
