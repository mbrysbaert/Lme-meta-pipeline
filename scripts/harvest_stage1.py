"""Stage 1 harvest: list every 2025 article of the four journals and collect
what the screen needs (title, abstract, article type, full text, data
statement, repository links).

Runs on GitHub Actions (the analysis workspace cannot reach these sites).
Writes:
  data/stage1/records.csv          one row per article
  data/stage1/fulltext/<key>.txt   plain full text (all four journals are CC BY)

Sources, in order of preference for the full text:
  1. Europe PMC full-text XML (via the article's PMCID)
  2. the publisher's landing page (HTML), reduced to text
"""
import csv
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request
from html.parser import HTMLParser

def _years(spec):
    """'2025', '2018-2024' or '2018-2024,2026'."""
    out = []
    for part in spec.split(","):
        a, _, b = part.strip().partition("-")
        out += list(range(int(a), int(b or a) + 1))
    return out


YEARS = _years(os.environ.get("YEAR", "2025"))
JOURNALS = {
    "2365-7464": "Cognitive Research: Principles and Implications",
    "2514-4820": "Journal of Cognition",
    "2363-8761": "Journal of Numerical Cognition",
    "2470-2986": "Open Mind",
}
# ISSNS: limit the harvest to some journals (comma-separated ISSNs)
if os.environ.get("ISSNS"):
    JOURNALS = {k: v for k, v in JOURNALS.items() if k in os.environ["ISSNS"].split(",")}
OUT = "data/stage1"
UA = "lme-meta-pipeline/0.1 (https://github.com/mbrysbaert/lme-meta-pipeline; mailto:marc.brysbaert@ugent.be)"
REPO_PAT = re.compile(
    r"https?://(?:www\.)?(?:osf\.io|doi\.org/10\.17605|github\.com|zenodo\.org|doi\.org/10\.5281|"
    r"dataverse\.[a-z.]+|doi\.org/10\.7910|figshare\.com|doi\.org/10\.6084|psycharchives\.org|"
    r"doi\.org/10\.23668|datadryad\.org|doi\.org/10\.5061|data\.mendeley\.com|openneuro\.org|"
    r"researchbox\.org|gitlab\.com|bitbucket\.org)[^\s\"'<>)\]]*",
    re.I)
DATA_HEAD = re.compile(
    r"(data (and (materials|code) )?(availability|accessibility)|availability of data|open (practices|science|data)|"
    r"data,? (code|materials)|transparency|research materials|data sharing)", re.I)


def get(url, accept=None, tries=2, max_time=120):
    """Fetch a URL with curl: redirects followed, hard time limit per try."""
    import subprocess
    last = ""
    for k in range(tries):
        cmd = ["curl", "-sSL", "--compressed", "--max-time", str(max_time), "-A", UA,
               "-w", "\n%{http_code}", url]
        if accept:
            cmd[1:1] = ["-H", f"Accept: {accept}"]
        r = subprocess.run(cmd, capture_output=True)
        body, _, code = r.stdout.decode("utf-8", "replace").rpartition("\n")
        if r.returncode == 0 and code.startswith("2"):
            return body
        last = f"curl exit {r.returncode}, HTTP {code}: {r.stderr.decode()[:120]}"
        time.sleep(2 * (k + 1))
    print(f"  failed: {url}: {last}", file=sys.stderr, flush=True)
    return None


def crossref_items(issn):
    return [it for y in YEARS for it in crossref_items_year(issn, y)]


def crossref_items_year(issn, year):
    items, cursor = [], "*"
    filt = f"from-pub-date:{year}-01-01,until-pub-date:{year}-12-31,type:journal-article"
    while True:
        url = (f"https://api.crossref.org/journals/{issn}/works?filter={filt}&rows=200"
               f"&cursor={urllib.parse.quote(cursor)}&mailto=marc.brysbaert@ugent.be")
        js = get(url)
        if not js:
            break
        msg = json.loads(js)["message"]
        items += msg["items"]
        if not msg["items"] or len(items) >= msg["total-results"]:
            break
        cursor = msg["next-cursor"]
    return items


def first_date(it):
    for k in ("published-online", "published", "issued", "published-print"):
        dp = it.get(k, {}).get("date-parts", [[None]])[0]
        if dp and dp[0]:
            return "-".join(f"{x:02d}" if i else str(x) for i, x in enumerate(dp))
    return ""


class Text(HTMLParser):
    SKIP = {"script", "style", "nav", "header", "footer", "noscript"}

    def __init__(self):
        super().__init__()
        self.out, self.links, self.skip = [], [], 0

    def handle_starttag(self, tag, attrs):
        if tag in self.SKIP:
            self.skip += 1
        if tag == "a":
            h = dict(attrs).get("href")
            if h:
                self.links.append(h)
        if tag in ("p", "h1", "h2", "h3", "h4", "li", "section", "div", "br", "tr"):
            self.out.append("\n")

    def handle_endtag(self, tag):
        if tag in self.SKIP and self.skip:
            self.skip -= 1

    def handle_data(self, data):
        if not self.skip:
            self.out.append(data)


def html_text(html):
    p = Text()
    p.feed(html)
    t = re.sub(r"[ \t]+", " ", "".join(p.out))
    t = re.sub(r"\n\s*\n+", "\n\n", t)
    return t.strip(), p.links


def xml_text(xml):
    t = re.sub(r"<(title|sec-title)[^>]*>", "\n\n## ", xml)
    t = re.sub(r"</(p|title|sec|ref)>", "\n", t)
    links = re.findall(r'xlink:href="([^"]+)"', xml)
    t = re.sub(r"<[^>]+>", "", t)
    import html as h
    t = h.unescape(re.sub(r"\n\s*\n+", "\n\n", t))
    return t.strip(), links


def europepmc_fulltext(doi):
    js = get("https://www.ebi.ac.uk/europepmc/webservices/rest/search?format=json&resultType=lite&query="
             + urllib.parse.quote(f'DOI:"{doi}"'))
    if not js:
        return None, None
    res = json.loads(js).get("resultList", {}).get("result", [])
    pmcid = next((r.get("pmcid") for r in res if r.get("pmcid")), None)
    if not pmcid:
        return None, None
    xml = get(f"https://www.ebi.ac.uk/europepmc/webservices/rest/{pmcid}/fullTextXML")
    return (xml, pmcid) if xml and "<body" in xml else (None, pmcid)


def data_statement(text):
    """Paragraphs under or containing a data-availability heading."""
    paras = [p.strip() for p in re.split(r"\n\s*\n", text) if p.strip()]
    hits = []
    for i, p in enumerate(paras):
        if DATA_HEAD.search(p[:120]):
            block = p if len(p) > 60 else " ".join(paras[i:i + 2])
            hits.append(block[:1500])
    return " | ".join(dict.fromkeys(hits))[:4000]


def harvest_one(it, jname):
    doi = it["DOI"].lower()
    key = re.sub(r"[^a-z0-9]+", "_", doi)
    title = " ".join(it.get("title", [""]))
    abstract = re.sub(r"<[^>]+>", " ", it.get("abstract", "") or "")
    abstract = re.sub(r"\s+", " ", abstract).strip()
    text, links, source = "", [], ""
    xml, pmcid = europepmc_fulltext(doi)
    if xml:
        text, links = xml_text(xml)
        source = "europepmc"
    else:
        html = get(f"https://doi.org/{doi}")
        if html:
            text, links = html_text(html)
            source = "landing_page"
    if text:
        with open(f"{OUT}/fulltext/{key}.txt", "w", encoding="utf-8") as fh:
            fh.write(f"DOI: {doi}\nJournal: {jname}\nTitle: {title}\nLicense: CC BY (see the article)\n\n{text}")
    repo = sorted({m.group(0).rstrip(".,;") for m in REPO_PAT.finditer(text + " " + " ".join(links))})
    return {
        "key": key, "doi": doi, "journal": jname, "date": first_date(it), "title": title,
        "crossref_type": it.get("type", ""), "subtype": it.get("subtype", ""),
        "abstract": abstract, "fulltext_source": source, "pmcid": pmcid or "",
        "fulltext_chars": len(text), "data_statement": data_statement(text),
        "repository_links": " ".join(repo),
    }


def main():
    from concurrent.futures import ThreadPoolExecutor, as_completed
    os.makedirs(f"{OUT}/fulltext", exist_ok=True)
    done_file = f"{OUT}/records.jsonl"
    done = {}
    if os.path.exists(done_file):
        for line in open(done_file, encoding="utf-8"):
            r = json.loads(line)
            # records without full text are tried again on each run
            if r.get("fulltext_source") or os.environ.get("RETRY_MISSING") == "0":
                done[r["doi"]] = r
    jobs = []
    for issn, jname in JOURNALS.items():
        items = crossref_items(issn)
        print(f"{jname}: {len(items)} Crossref records", file=sys.stderr, flush=True)
        jobs += [(it, jname) for it in items if it["DOI"].lower() not in done]
    print(f"{len(done)} already harvested, {len(jobs)} to go", file=sys.stderr, flush=True)
    keep = list(done.values())
    with open(done_file, "w", encoding="utf-8") as out:
        for r in keep:
            out.write(json.dumps(r, ensure_ascii=False) + "\n")
    with open(done_file, "a", encoding="utf-8") as out, ThreadPoolExecutor(max_workers=8) as ex:
        futs = {ex.submit(harvest_one, it, jn): it["DOI"] for it, jn in jobs}
        for n, f in enumerate(as_completed(futs), 1):
            try:
                r = f.result()
            except Exception as e:  # noqa: BLE001
                print(f"  error {futs[f]}: {e}", file=sys.stderr, flush=True)
                continue
            done[r["doi"]] = r
            out.write(json.dumps(r, ensure_ascii=False) + "\n")
            out.flush()
            print(f"[{n}/{len(jobs)}] {r['journal'][:20]} {r['doi']} {r['fulltext_source'] or 'NO TEXT'}",
                  file=sys.stderr, flush=True)
    rows = sorted(done.values(), key=lambda r: (r["journal"], r["date"], r["doi"]))
    with open(f"{OUT}/records.csv", "w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)
    print(f"{len(rows)} records written", file=sys.stderr, flush=True)


if __name__ == "__main__":
    main()
