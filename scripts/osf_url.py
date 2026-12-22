"""osf:<guid>[?view_only=token]:<path> -> download address (used by scripts/probe_batch.sh)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))


def resolve(url):
    from inventory_data import osf_list
    _, guid, path = url.split(":", 2)
    tok = None
    if "?view_only=" in guid:
        guid, tok = guid.split("?view_only=")
    for f in osf_list(guid, tok):
        if f["path"] == path:
            return f.get("wb") or f["url"]
    raise SystemExit(f"{path} not found in {guid}")


if __name__ == "__main__":
    print(resolve(sys.argv[1]))
