"""Mask personal data in listings of other people's data files before they are committed (author, 24 Dec 2026): IP addresses,
Prolific and MTurk ids, e-mail addresses, and the values of columns with names, birth dates, coordinates, phone numbers or such ids.
Usage: python3 scripts/mask_ids.py [--check] <files or folders>   (default data/stage2). Safe to repeat. Prints counts, never values.
Runs in the probe, inventory and adhoc workflows and in close.sh. File ids in OSF download addresses are kept."""
import collections, csv, io, os, re, sys

COL = re.compile(r"ip[_ .]?addr|\bip\b|latitude|longitude|e-?mail|recipient|(first|last|full|sur|family)[_ .]?name|(date|day)[_ .]?of[_ .]?birth|"
                 r"birth[_ .]?(date|day)|\bdob\b|worker[_ .]?id|prolific|mturk|assignment[_ .]?id|phone[_ .]?(num|nr|no\b)|telephone", re.I)
NOT = re.compile(r"prolific[_ .]?score|email[_ .]?(rt|type)", re.I)
sens = lambda c: bool(COL.search(c)) and not NOT.search(c)
OCT = r"(?:25[0-5]|2[0-4]\d|1?\d?\d)"
IP = re.compile(rf"(?<![\d.])(?!0\.|127\.)(?:{OCT}\.){{3}}{OCT}(?![\d.])")
BROWSER = re.compile(r"(chrome|firefox|safari|version|edge?|opera|opr|crios|build|webkit|samsungbrowser)[/ :\"=|a-z]*$", re.I)
HEX = re.compile(r"(?<![0-9a-f])[56][0-9a-f]{23}(?![0-9a-f])")
KEEP = re.compile(r"(download/|files/|osfstorage/|nodes/|resources/)$")
MTURK = re.compile(r"(?<![A-Z0-9])A(?=[0-9A-Z]*\d)(?=[0-9A-Z]*[B-Z])[0-9A-Z]{12,13}(?![A-Z0-9])")
MAIL = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+")
MASK = {"<ip>", "<id>", "<e-mail>", "<masked>"}


def mask(t):
    n, vals = collections.Counter(), set()

    def value(v):
        s = v.strip().strip('"')
        if s in ("", "NA", "nan", "NaN", "NULL") or s in MASK: return v
        n["column values"] += 1
        if len(s) >= 6 and re.search(r"[\d@]", s): vals.add(s)
        return "<masked>"

    def table(lines, sep):
        """lines of a delimited table with its header first: values of sensitive columns masked"""
        if not lines: return lines
        try: head = next(csv.reader([lines[0]], delimiter=sep))
        except Exception: return lines
        bad = [i for i, c in enumerate(head) if sens(c)]
        if not bad: return lines
        out = [lines[0]]
        for l in lines[1:]:
            try: r = next(csv.reader([l], delimiter=sep))
            except Exception: out.append(l); continue
            r2 = [value(x) if i in bad else x for i, x in enumerate(r)]
            if r2 != r:
                b = io.StringIO(); csv.writer(b, delimiter=sep, lineterminator="").writerow(r2); l = b.getvalue()
            out.append(l)
        return out

    L = t.split("\n"); i = 0
    while i < len(L):
        m = re.match(r'(\| *"?([^|]+?)"? *\| *\w+ *\| *\d+ *\|)(.*)\|\s*$', L[i])              # inventory: | column | type | distinct | examples |
        if m and sens(m[2]) and m[3].strip() not in ("", "<masked>"):
            [value(x) for x in m[3].split(",")]; L[i] = m[1] + " <masked> |"
        m = re.match(r"(\s*(\S.*?)\s+(?:character|integer|numeric|logical|factor|Date|POSIXct)\s+\d+ distinct:)(.*)$", L[i])   # probe
        if m and sens(m[2]) and m[3].strip() not in ("", "<masked>"):
            [value(x) for x in m[3].split(",")]; L[i] = m[1] + " <masked>"
        if L[i].startswith("First rows:") and i + 1 < len(L) and L[i + 1].startswith("```"):
            j = i + 2
            while j < len(L) and not L[j].startswith("```"): j += 1
            L[i + 2:j] = table(L[i + 2:j], ","); i = j
        elif L[i].startswith("First lines (raw)") and i + 1 < len(L):
            j = i + 1
            while j < len(L) and j < i + 8 and L[j].strip(): j += 1
            sep = max(",;\t", key=L[i + 1].count); L[i + 1:j] = table(L[i + 1:j], sep); i = j - 1
        i += 1
    t = "\n".join(L)

    def rep(rx, tag, ok=lambda s, m: True):
        nonlocal t
        def f(m):
            if not ok(t, m): return m[0]
            n[tag] += 1; return tag
        t = rx.sub(f, t)
    rep(MAIL, "<e-mail>")
    rep(IP, "<ip>", lambda s, m: not BROWSER.search(s[max(0, m.start() - 24):m.start()]))
    rep(HEX, "<id>", lambda s, m: not KEEP.search(s[max(0, m.start() - 14):m.start()]))
    rep(MTURK, "<id>")
    for v in sorted(vals, key=len, reverse=True):      # the same values in printed tables further on
        t, k = re.subn(r"(?<![\w.-])" + re.escape(v) + r"(?![\w-])", "<masked>", t); n["repeated values"] += k
    return t, n


def main():
    a = [x for x in sys.argv[1:] if x != "--check"] or ["data/stage2"]; check = "--check" in sys.argv
    files = [f for p in a for f in ([p] if os.path.isfile(p) else (os.path.join(d, x) for d, _, fs in os.walk(p) for x in fs))]
    tot, k = collections.Counter(), 0
    for f in files:
        if not f.endswith((".md", ".txt", ".csv", ".log")): continue
        try: t = open(f, encoding="utf-8", newline="").read()
        except (UnicodeDecodeError, OSError): t = open(f, encoding="utf-8", errors="surrogateescape", newline="").read()
        u, n = mask(t)
        if u != t:
            k += 1; tot += n
            if not check: open(f, "w", encoding="utf-8", errors="surrogateescape", newline="").write(u)
    print(f"mask_ids: {k} files {'would change' if check else 'changed'};", dict(tot))


if __name__ == "__main__":
    main()
