#!/usr/bin/env bash
# Save work or close a check-in: validate, commit with the standard trailer, push.
# Usage: scripts/close.sh "message" --model "Claude Opus 5.6" [--checkin]
#   --model    the model in use (goes into the commit's co-author line)
#   --checkin  also stamps docs/state.yaml: last_checkin = now, checkins_in_this_chat + 1.
#              Use it only when every result up to now has been checked.
set -euo pipefail
cd "$(dirname "$0")/.."
MSG="$1"; shift; MODEL="Claude"; CHECKIN=0
while [ $# -gt 0 ]; do case "$1" in --checkin) CHECKIN=1 ;; --model) shift; MODEL="$1" ;; esac; shift; done
python3 - "$CHECKIN" <<'EOF'
import glob, re, sys, time, yaml
for f in glob.glob("studies/*/spec.yaml"):
    d = (yaml.safe_load(open(f, encoding="utf-8")).get("data") or {}).get("derive")
    if d is not None and not (isinstance(d, list) and all(isinstance(x, dict) and {"name", "expr"} <= set(x) for x in d)):
        sys.exit(f"{f}: derive must be a list of {{name: x, expr: \"R code\"}}")
p = "docs/state.yaml"; t = open(p, encoding="utf-8").read()
if sys.argv[1] == "1":
    t = re.sub(r'(?m)^last_checkin: "[^"]*"', 'last_checkin: "%s"' % time.strftime("%Y-%m-%d %H:%M", time.gmtime()), t)
    t = re.sub(r"(?m)^(checkins_in_this_chat: )(\d+)", lambda m: m[1] + str(int(m[2]) + 1), t)
    open(p, "w", encoding="utf-8").write(t)
yaml.safe_load(t)
EOF
python3 scripts/mask_ids.py data/stage2 results   # no participant ids, IP or e-mail addresses in a public repository
git add -A
if git diff --cached --name-only | grep -E '^studies/[^/]+/data/|\.(sav|mat)$'; then echo "raw data staged: stopped"; exit 1; fi
if git diff --cached --quiet; then echo "nothing to commit"; exit 0; fi
git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "$MSG" -m "Co-Authored-By: $MODEL <noreply@anthropic.com>
Claude-Session: d186d1bf-3c71-5949-b2cc-f078a425c5b8"
for k in 1 2 3; do
  if git pull -q --rebase && git push -q 2>/dev/null; then echo "pushed: $(git log -1 --format='%h %s')"; exit 0; fi
  sleep $((k * 4))
done
echo "PUSH FAILED"; exit 1
