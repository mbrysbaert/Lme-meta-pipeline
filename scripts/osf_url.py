"""osf:<guid>[?view_only=token]:<path> -> download address (used by scripts/probe_batch.sh and
fetch_data.py). Names may hold * (first match). A path to a folder gives the address of the whole folder as one zip.
Goes down the folders of the path only; the full project listing (minutes for large projects) is
the fallback, for files that sit in a component of the project."""
import fnmatch, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))


HINT = []   # names found in the folder where a lookup failed


def direct(guid, tok, path):
    from inventory_data import http
    amp = f"&view_only={tok}" if tok else ""
    parts = [p for p in path.split("/") if p]
    if not parts:   # "osf:<guid>:/" = everything in the project's storage as one zip
        return f"https://files.osf.io/v1/resources/{guid}/providers/osfstorage/?zip=" + amp
    url = f"https://api.osf.io/v2/nodes/{guid}/files/osfstorage/?page[size]=100{amp}"
    for i, name in enumerate(parts):
        hit, seen = None, []
        while url and hit is None:
            page = json.loads(http(url)); seen += [x["attributes"]["name"] for x in page["data"]]
            hit = next((x for x in page["data"] if x["attributes"]["name"] == name
                        or ("*" in name and fnmatch.fnmatch(x["attributes"]["name"], name))), None)
            url = page["links"].get("next")
        if hit is None:
            print(f"no '{name}' among: {' | '.join(seen[:40])}"[:3000], file=sys.stderr)
            HINT.append(f"folder holds: {' | '.join(seen[:12])}"[:600])
            return None
        if i == len(parts) - 1:
            u = hit["links"].get("upload") or hit["links"]["download"]
            if hit["attributes"]["kind"] == "folder":   # path ends in a folder: the whole folder as one zip
                return u.split("?")[0].rstrip("/") + "/?zip=" + (f"&view_only={tok}" if tok else "")
            return u + (("&" if "?" in u else "?") + f"view_only={tok}" if tok and "view_only=" not in u else "")
        url = hit["relationships"]["files"]["links"]["related"]["href"]
        url += ("&" if "?" in url else "?") + "page[size]=100" + amp


def resolve(url):
    from inventory_data import osf_list
    _, guid, path = url.split(":", 2)
    tok = None
    if "?view_only=" in guid:
        guid, tok = guid.split("?view_only=")
    try:
        u = direct(guid, tok, path)
        if u:
            return u
    except Exception as e:  # noqa: BLE001
        print(f"direct lookup failed: {e}", file=sys.stderr)
    if path.endswith("/nosuchfile"):   # only a look at the names in a folder: no full listing
        raise SystemExit(f"{path} not found in {guid}; {HINT[-1] if HINT else ''}")
    for f in osf_list(guid, tok):
        if f["path"] == path:
            return f.get("wb") or f["url"]
    raise SystemExit(f"{path} not found in {guid}; {HINT[-1] if HINT else ''}")


if __name__ == "__main__":
    print(resolve(sys.argv[1]))
