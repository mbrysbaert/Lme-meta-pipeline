"""Stage 2, steps 5-6: for each screened article, list the files in its data
repositories, download the data-like ones and summarise every table (columns,
size, distinct values, first rows). Runs on GitHub Actions.

Only the summaries are committed (data/stage2/inventory/<key>.md and
manifest.csv); the datasets themselves are not redistributed. The analysis
workflow downloads each data file again from the URL in its spec.yaml.

Usage: python scripts/inventory_data.py [journal substring] [max papers]
"""
import csv
import io
import json
import os
import re
import sys
import tempfile
import time
import urllib.parse
import urllib.error
import urllib.request
import zipfile

import pandas as pd

UA = "lme-meta-pipeline/0.1 (https://github.com/mbrysbaert/lme-meta-pipeline)"
OUT = "data/stage2/inventory"
DATA_EXT = {".csv", ".tsv", ".txt", ".dat", ".xlsx", ".xls", ".sav", ".rds", ".rdata", ".rda", ".json",
            ".zip", ".parquet", ".feather", ".dta"}
DOC_EXT = {".md", ".txt", ".pdf", ".docx", ".rmd", ".qmd"}
MAX_FILE = 80 * 1024 ** 2
MAX_PAPER = 300 * 1024 ** 2
DOC_HINT = re.compile(r"readme|codebook|code_book|data.?dictionary|variables|description|meta", re.I)


def http(url, binary=False, max_bytes=None):
    headers = {"User-Agent": UA}
    if os.environ.get("GITHUB_TOKEN") and "api.github.com" in url:
        headers["Authorization"] = "Bearer " + os.environ["GITHUB_TOKEN"]
    req = urllib.request.Request(url, headers=headers)
    if "api.osf.io" in url:
        time.sleep(0.7)  # OSF allows about 100 API requests a minute without a token
    for k in range(6):
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                data = r.read(max_bytes + 1 if max_bytes else -1)
                if max_bytes and len(data) > max_bytes:
                    return None
                return data if binary else data.decode("utf-8", "replace")
        except urllib.error.HTTPError as e:
            last = e
            if e.code == 429:  # rate limited: wait as asked, or a minute
                wait = int(e.headers.get("Retry-After") or 60)
                time.sleep(min(wait, 300))
                continue
            if e.code in (403, 404, 410):
                break
            time.sleep(2 * (k + 1))
        except Exception as e:  # noqa: BLE001
            last = e
            time.sleep(2 * (k + 1))
    raise RuntimeError(f"{url}: {last}")


# ---- repository listers: each yields dicts {name, path, size, url} ----------
def osf_list(guid, token, seen=None, depth=0):
    seen = seen if seen is not None else set()
    if guid in seen or depth > 3:
        return []
    seen.add(guid)
    q = f"?view_only={token}" if token else ""
    js = json.loads(http(f"https://api.osf.io/v2/guids/{guid}/{q}"))
    typ = js["data"]["type"]
    if typ == "files":
        a = js["data"]["attributes"]
        return [{"name": a["name"], "path": a.get("materialized_path", a["name"]), "size": a.get("size") or 0,
                 "url": js["data"]["links"]["download"] + (q if token else "")}]
    if typ not in ("nodes", "registrations"):
        return []
    base = f"https://api.osf.io/v2/{typ}/{guid}"
    files = []

    def walk(url):
        while url:
            page = json.loads(http(url))
            for it in page["data"]:
                a = it["attributes"]
                if a["kind"] == "folder":
                    walk(it["relationships"]["files"]["links"]["related"]["href"] + (f"&view_only={token}" if token else ""))
                else:
                    wb = it["links"].get("upload")  # WaterButler address: serves the bytes without the web page
                    def tok(u):  # OSF sometimes already puts the token in its links; twice makes it invalid
                        return u + (q if token and "view_only=" not in u else "") if u else None
                    files.append({"name": a["name"], "path": a["materialized_path"], "size": a.get("size") or 0,
                                  "url": tok(it["links"]["download"]), "wb": tok(wb)})
            url = page["links"].get("next")

    try:
        walk(f"{base}/files/osfstorage/{q}")
    except Exception as e:  # noqa: BLE001
        print(f"   osf files {guid}: {e}", file=sys.stderr)
    try:
        kids = json.loads(http(f"{base}/children/{q}"))
        for c in kids["data"]:
            files += osf_list(c["id"], token, seen, depth + 1)
    except Exception:  # noqa: BLE001
        pass
    return files


def github_list(owner, repo):
    js = json.loads(http(f"https://api.github.com/repos/{owner}/{repo}"))
    br = js["default_branch"]
    tree = json.loads(http(f"https://api.github.com/repos/{owner}/{repo}/git/trees/{br}?recursive=1"))
    return [{"name": t["path"].split("/")[-1], "path": "/" + t["path"], "size": t.get("size", 0),
             "url": f"https://raw.githubusercontent.com/{owner}/{repo}/{br}/{urllib.parse.quote(t['path'])}"}
            for t in tree["tree"] if t["type"] == "blob"]


def zenodo_list(rec):
    js = json.loads(http(f"https://zenodo.org/api/records/{rec}"))
    return [{"name": f["key"], "path": "/" + f["key"], "size": f.get("size", 0), "url": f["links"]["self"]}
            for f in js.get("files", [])]


def figshare_list(art):
    js = json.loads(http(f"https://api.figshare.com/v2/articles/{art}"))
    return [{"name": f["name"], "path": "/" + f["name"], "size": f.get("size", 0), "url": f["download_url"]}
            for f in js.get("files", [])]


DATAVERSE = {"10.34894": "https://dataverse.nl", "10.57745": "https://entrepot.recherche.data.gouv.fr",
             "10.7910": "https://dataverse.harvard.edu", "10.18710": "https://dataverse.no",
             "10.11588": "https://heidata.uni-heidelberg.de"}


def dataverse_list(host, doi):
    js = json.loads(http(f"{host}/api/datasets/:persistentId/?persistentId=doi:{doi}"))
    out = []
    for f in js["data"]["latestVersion"]["files"]:
        d = f["dataFile"]
        name = d.get("originalFileName") or d["filename"]  # ingested tables: ask for the original file
        out.append({"name": name, "path": "/" + (f.get("directoryLabel", "") + "/" if f.get("directoryLabel") else "") + name,
                    "size": d.get("originalFileSize") or d.get("filesize", 0),
                    "url": f"{host}/api/access/datafile/{d['id']}" + ("?format=original" if d.get("originalFileName") else "")})
    return out


def mendeley_list(ds, version):
    """Files of a public Mendeley dataset, folder by folder."""
    base = f"https://data.mendeley.com/public-api/datasets/{ds}"
    folders = [("root", "")]
    try:
        fo = json.loads(http(f"{base}/folders/{version}"))
        names = {x["id"]: x for x in fo}
        def full(x):
            par = names.get(x.get("parent_id"))
            return (full(par) if par else "") + "/" + x["name"]
        folders += [(x["id"], full(x)) for x in fo]
    except Exception:  # noqa: BLE001  (datasets without folders)
        pass
    out = []
    for fid, fname in folders:
        for f in json.loads(http(f"{base}/files?folder_id={fid}&version={version}")):
            cd = f.get("content_details") or {}
            out.append({"name": f["filename"], "path": f"{fname}/{f['filename']}", "size": f.get("size") or cd.get("size") or 0,
                        "url": cd.get("download_url") or f"https://data.mendeley.com/public-files/datasets/{ds}/files/{f['id']}/file_downloaded"})
    return out


def repositories(links):
    """Map the article's links onto repositories we can list."""
    out, seen = [], set()
    for u in links.split():
        u = u.strip().rstrip(".,;)")
        m0 = re.match(r"https?://(?:dx\.)?doi\.org/10\.17605/osf\.io/([a-z0-9]{5})", u, re.I)
        if m0:
            u = f"https://osf.io/{m0.group(1).lower()}/"
        m = re.match(r"https?://(?:www\.)?osf\.io/(?:preprints/[^/]+/)?([a-z0-9]{5})\b/?(?:(?:overview|files|files/osfstorage|wiki|wiki/home)/?)?(?:\?view_only=([0-9a-f]{20,}))?", u, re.I)
        if m and "preprints" not in u:
            key = ("osf", m.group(1).lower(), m.group(2))
        elif (m := re.match(r"https?://github\.com/([\w.-]+)/([\w.-]+)", u)):
            key = ("github", m.group(1), m.group(2).removesuffix(".git"))
        elif (m := re.search(r"zenodo\.org/(?:records?|record)/(\d+)|10\.5281/zenodo\.(\d+)", u)):
            key = ("zenodo", m.group(1) or m.group(2), None)
        elif (m := re.search(r"(?:data\.mendeley\.com/datasets|10\.17632)/([a-z0-9]{10})(?:[/.](\d+))?", u)):
            key = ("mendeley", m.group(1), m.group(2) or "1")
        elif (m := re.search(r"10\.6084/m9\.figshare\.(\d+)|figshare\.com/articles/(?:[^/]+/)*(\d{5,})", u)):
            key = ("figshare", m.group(1) or m.group(2), None)
        elif (m := re.search(r"(10\.\d{4,5})/([A-Za-z0-9./_-]+)", u)) and m.group(1) in DATAVERSE:
            key = ("dataverse", f"{m.group(1)}/{m.group(2)}", DATAVERSE[m.group(1)])
        else:
            key = ("other", u, None)
        if key[:2] not in seen:
            seen.add(key[:2])
            out.append(key)
    return out


# ---- summarising a table ---------------------------------------------------
def read_table(name, raw):
    ext = os.path.splitext(name.lower())[1]
    if ext in (".csv", ".tsv", ".txt", ".dat"):
        if raw[:2] in (b"\xff\xfe", b"\xfe\xff"):   # E-Prime exports are UTF-16
            txt = raw.decode("utf-16", "replace")
        else:
            txt = raw.decode("utf-8", "replace")
        sample = txt[:20000]
        sep = "\t" if sample.count("\t") > sample.count(",") and sample.count("\t") > sample.count(";") else (
            ";" if sample.count(";") > sample.count(",") else ",")
        if ext in (".txt", ".dat") and sample.count(sep) < 5:
            sep = r"\s+"
        return pd.read_csv(io.StringIO(txt), sep=sep, engine="python", on_bad_lines="skip")
    if ext in (".xlsx", ".xls"):
        return pd.read_excel(io.BytesIO(raw))
    if ext == ".sav":
        return _via_tmp(raw, ext, pd.read_spss)
    if ext == ".dta":
        return pd.read_stata(io.BytesIO(raw))
    if ext in (".rds", ".rdata", ".rda"):
        import pyreadr
        res = _via_tmp(raw, ext, pyreadr.read_r)
        return next(iter(res.values())) if res else None
    if ext == ".parquet":
        return pd.read_parquet(io.BytesIO(raw))
    if ext == ".feather":
        return pd.read_feather(io.BytesIO(raw))
    return None


def rescue(name, raw):
    """A file whose extension lies: an 'xlsx' that is old-style xls, csv or html,
    or an 'sav' that is zsav/compressed. Returns a data frame or None."""
    tries = []
    if raw[:4] == b"\xd0\xcf\x11\xe0":
        tries.append(("xls", lambda: pd.read_excel(io.BytesIO(raw), engine="xlrd")))
    if raw[:2] == b"PK":
        tries.append(("xlsx", lambda: pd.read_excel(io.BytesIO(raw), engine="openpyxl")))
    if raw.lstrip()[:1] == b"<":
        tries.append(("html", lambda: pd.read_html(io.BytesIO(raw))[0]))
    if raw[:4] == b"$FL2" or raw[:4] == b"$FL3":
        import pyreadstat
        tries.append(("sav", lambda: _via_tmp(raw, ".sav", lambda p: pyreadstat.read_sav(p)[0])))
    tries.append(("text", lambda: read_table(os.path.splitext(name)[0] + ".csv", raw)))
    for how, fn in tries:
        try:
            df = fn()
            if df is not None and df.shape[1] > 1:
                df.attrs["read_as"] = how
                return df
        except Exception:  # noqa: BLE001
            pass
    return None


def _via_tmp(raw, ext, fn):
    with tempfile.NamedTemporaryFile(suffix=ext, delete=False) as fh:
        fh.write(raw)
    try:
        return fn(fh.name)
    finally:
        os.unlink(fh.name)


def summarise(df, label):
    lines = [f"#### `{label}`", f"{len(df)} rows x {df.shape[1]} columns", "", "| column | type | distinct | examples |",
             "| --- | --- | --- | --- |"]
    for c in list(df.columns)[:60]:
        s = df[c]
        ex = ", ".join(map(str, s.dropna().unique()[:6]))[:90].replace("|", "/")
        lines.append(f"| {str(c)[:40]} | {s.dtype} | {s.nunique()} | {ex} |")
    if df.shape[1] > 60:
        lines.append(f"| ... {df.shape[1] - 60} more columns | | | |")
    lines += ["", "First rows:", "```", df.head(6).to_csv(index=False)[:2500], "```", ""]
    return "\n".join(lines)


def main():
    jsub = sys.argv[1] if len(sys.argv) > 1 else ""
    maxn = int(sys.argv[2]) if len(sys.argv) > 2 else 10 ** 6
    os.makedirs(OUT, exist_ok=True)
    scr = list(csv.DictReader(open("data/stage1/screen.csv", encoding="utf-8")))
    stmt = {x["doi"]: x.get("data_statement", "") for x in csv.DictReader(open("data/stage1/records.csv", encoding="utf-8"))}
    for x in scr:
        x["data_statement"] = stmt.get(x["doi"], "")
    todo = [r for r in scr if r["exclusion"] == "" and jsub.lower() in r["journal"].lower()][:maxn]
    man_file = "data/stage2/manifest.csv"
    manifest = list(csv.DictReader(open(man_file, encoding="utf-8"))) if os.path.exists(man_file) else []
    # third argument: DOIs (or key fragments such as joc.408) to inventory again
    redo = [x.strip().lower() for x in (sys.argv[3] if len(sys.argv) > 3 else "").split(",") if x.strip()]
    if redo:
        todo = [r for r in scr if any(x in r["doi"].lower() for x in redo)]
        manifest = [m for m in manifest if not any(x in m["doi"].lower() for x in redo)]
    done = {m["doi"] for m in manifest}
    for i, r in enumerate(todo, 1):
        if r["doi"] in done:
            continue
        key = re.sub(r"[^a-z0-9]+", "_", r["doi"])
        print(f"[{i}/{len(todo)}] {r['doi']}", file=sys.stderr, flush=True)
        md = [f"# {r['title']}", f"DOI: {r['doi']} · {r['journal']}", f"Repository links: {r['repository_links']}", ""]
        files, notes = [], []
        # links in the data statement too (Dataverse DOIs are not in the stage-1 link list)
        extra = " ".join("https://doi.org/" + d for d in re.findall(r"10\.\d{4,5}/[A-Za-z0-9./_-]+[A-Za-z0-9]", r.get("data_statement") or "")
                         if d.split("/")[0] in DATAVERSE)
        for kind, a, b in repositories(r["repository_links"] + " " + extra):
            try:
                if kind == "osf":
                    fl = osf_list(a, b)
                elif kind == "github":
                    fl = github_list(a, b)
                elif kind == "zenodo":
                    fl = zenodo_list(a)
                elif kind == "figshare":
                    fl = figshare_list(a)
                elif kind == "mendeley":
                    fl = mendeley_list(a, b)
                elif kind == "dataverse":
                    fl = dataverse_list(b, a)
                else:
                    notes.append(f"not listed automatically: {a}")
                    continue
                for f in fl:
                    f["repo"] = f"{kind}:{a}"
                files += fl
                notes.append(f"{kind}:{a}: {len(fl)} files")
            except Exception as e:  # noqa: BLE001
                notes.append(f"{kind}:{a}: FAILED ({str(e)[:150]})")
        md += ["## Repositories", *[f"- {n}" for n in notes], "", "## Files", "| repo | path | size (kB) |", "| --- | --- | --- |"]
        md += [f"| {f['repo']} | {f['path'][:100]} | {int(f['size']) // 1024} |" for f in files[:400]]
        if len(files) > 400:
            md.append(f"| ... | {len(files) - 400} more files | |")
        md += ["", "## Tables and documentation", ""]
        used, ntab, ndl = 0, 0, 0
        for f in files:
            ext = os.path.splitext(f["name"].lower())[1]
            is_doc = ext in DOC_EXT and DOC_HINT.search(f["name"])
            if ext not in DATA_EXT and not is_doc:
                continue
            if f["size"] and (f["size"] > MAX_FILE or used + f["size"] > MAX_PAPER):
                md.append(f"- skipped (size): `{f['path']}`")
                continue
            try:
                raw = http(f["url"], binary=True, max_bytes=MAX_FILE)
            except Exception as e:  # noqa: BLE001
                md.append(f"- download failed: `{f['path']}` ({str(e)[:100]})")
                continue
            if raw is None:
                md.append(f"- skipped (size): `{f['path']}`")
                continue
            if raw.lstrip()[:14].lower() == b"<!doctype html" and f.get("wb"):
                # OSF sent its sign-in page: fetch the bytes from the storage server instead
                try:
                    raw2 = http(f["wb"], binary=True, max_bytes=MAX_FILE)
                    if raw2 and raw2.lstrip()[:14].lower() != b"<!doctype html":
                        raw, f["url"] = raw2, f["wb"]
                except Exception as e:  # noqa: BLE001
                    md.append(f"- storage-server download failed: `{f['path']}` ({str(e)[:100]})")
            if raw.lstrip()[:14].lower() == b"<!doctype html":
                md.append(f"- sign-in page instead of the file: `{f['path']}`")
                continue
            used += len(raw); ndl += 1
            if is_doc and ext in (".md", ".txt", ".rmd", ".qmd"):
                md += [f"#### Documentation `{f['path']}`", "```", raw.decode("utf-8", "replace")[:4000], "```", ""]
                continue
            if ext == ".zip":
                try:
                    z = zipfile.ZipFile(io.BytesIO(raw))
                    names = [n for n in z.namelist() if os.path.splitext(n.lower())[1] in DATA_EXT - {".zip"}]
                    md.append(f"Zip `{f['path']}` holds {len(z.namelist())} files, {len(names)} data-like")
                    for n in names[:15]:
                        try:
                            df = read_table(n, z.read(n))
                            if df is not None:
                                md.append(summarise(df, f"{f['path']} :: {n} | url={f['url']}")); ntab += 1
                        except Exception as e:  # noqa: BLE001
                            md.append(f"- unreadable in zip: `{n}` ({str(e)[:80]})")
                except Exception as e:  # noqa: BLE001
                    md.append(f"- bad zip `{f['path']}` ({str(e)[:80]})")
                continue
            try:
                df = read_table(f["name"], raw)
                if df is not None and df.shape[1] > 1:
                    md.append(summarise(df, f"{f['path']} | url={f['url']}")); ntab += 1
            except Exception as e:  # noqa: BLE001
                df = rescue(f["name"], raw)
                if df is not None:
                    md.append(summarise(df, f"{f['path']} | url={f['url']} | read as {df.attrs.get('read_as')}")); ntab += 1
                else:
                    md.append(f"- unreadable: `{f['path']}` ({str(e)[:100]}; {len(raw)} bytes, starts {raw[:40]!r})")
        with open(f"{OUT}/{key}.md", "w", encoding="utf-8") as fh:
            fh.write("\n".join(md))
        manifest.append({"doi": r["doi"], "key": key, "journal": r["journal"], "n_files": len(files),
                         "n_downloaded": ndl, "n_tables": ntab, "mb_downloaded": round(used / 1024 ** 2, 1),
                         "repositories": " ; ".join(notes)})
        with open(man_file, "w", newline="", encoding="utf-8") as fh:
            w = csv.DictWriter(fh, fieldnames=list(manifest[0].keys()))
            w.writeheader(); w.writerows(manifest)


if __name__ == "__main__":
    main()
