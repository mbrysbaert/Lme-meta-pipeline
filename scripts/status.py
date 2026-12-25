"""The live state in about 25 lines: all that a new session or check-in needs to begin.
Usage: python3 scripts/status.py"""
import signal; signal.signal(signal.SIGPIPE, signal.SIG_DFL)   # quiet when piped into head
import collections, csv, glob, json, os, re, subprocess
import yaml

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))


def sh(c):
    return subprocess.run(c, shell=True, capture_output=True, text=True).stdout.strip()


sh("git pull -q --rebase --autostash")
s = yaml.safe_load(open("docs/state.yaml", encoding="utf-8"))
print("NOW", sh("date -u '+%Y-%m-%d %H:%M'"), "UTC | last check-in", s["last_checkin"], "| check-ins in this chat",
      s["checkins_in_this_chat"], "| batch size", s["batch_size"], "|", sh("git status -sb | head -1"))
runs = sh("gh run list -R mbrysbaert/lme-meta-pipeline -L 12 --json workflowName,status,conclusion "
          "-q '.[]|[.workflowName,.status,.conclusion]|join(\" \")'").splitlines()
bad = [r for r in runs if "completed" not in r or "failure" in r]
print("FRESH CHATS:", {True: "on", False: "off"}.get(s["fresh_chats"], s["fresh_chats"]),  # YAML reads a bare on/off as true/false
      "(handover.md, section 6a)")
print("GITHUB:", "; ".join(bad) if bad else "nothing running, no recent failure" if runs else "could not be asked (gh)")
new, fail, none = collections.Counter(), [], []
dirs = sorted(glob.glob("studies/*"))
for d in dirs:
    i, f = os.path.basename(d), d + "/run_info.json"
    if os.path.exists(d + "/TIMEOUT"):
        fail.append(i + ": TIMEOUT")
    if not os.path.exists(f):
        none.append(i)
        continue
    r = json.load(open(f, encoding="utf-8"))
    if r["status"] != "ok":
        fail.append(f"{i}: {r.get('error', '')[:140]}")
    elif r["date"] > s["last_checkin"]:
        new[i.split("_")[0]] += 1
papers = {os.path.basename(d).split("_")[0] for d in dirs}
print(f"SPECS: {len(dirs)} from {len(papers)} papers")
print("RESULTS TO CHECK:", ", ".join(f"{k} ({v})" for k, v in new.items()) or "none")
if new:
    print("  python3 scripts/check_results.py", " ".join(k.replace("joc", "joc.") for k in new))
print("FAILED:", "; ".join(fail) or "none", "| NOT RUN YET:", ", ".join(none) or "none")
titles = {r["doi"].split("joc.")[-1]: r["title"] for r in csv.DictReader(open("data/stage1/screen.csv", encoding="utf-8"))
          if "joc." in r["doi"]}
notes = {str(k): v for k, v in (s.get("paper_notes") or {}).items()}
if s.get("next_task"):
    print("NEXT TASK:", s["next_task"])
print("BATCH TO CODE NOW:")
for n in map(str, s["batch"]):
    if f"joc{n}" in papers:
        print(f"  joc.{n} has specs")
        continue
    pr = [os.path.basename(p)[:-4] for p in sorted(glob.glob(f"data/stage2/probe/joc{n}_*.txt"))]
    print(f"  joc.{n} {titles.get(n, '')[:70]} | probes: {' '.join(pr) or '-'}" + (f" | {notes[n]}" if n in notes else ""))
todo = sh("python3 scripts/queue_next.py --list").splitlines()
print("WORK LIST:", todo[-1] if todo else "?", dict(collections.Counter(x[:4] for x in todo[:-1])), "| order:", s["order"])
if s.get("rerun_check"):
    print("RERUN TO COMPARE:", s["rerun_check"])
print("QUESTIONS FOR THE AUTHOR:", "; ".join(s["questions_open"]) or "none")
print("LAST LOG ENTRY:", re.findall(r"^## .*", open("docs/progress.md", encoding="utf-8").read(), re.M)[-1])
