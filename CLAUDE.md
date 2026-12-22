# Start here (every new session, every check-in)

Reanalysis of open trial-level data from cognitive-psychology papers with `lme_eff_sizes`.
Author: Marc Brysbaert (Ghent; Europe/Berlin). He sets policies; you code papers and log decisions;
GitHub Actions downloads the data and runs all analyses.

1. Push access: `add_repo` (mbrysbaert/lme-meta-pipeline, access push), one clone to
   /home/claude/lme-meta-pipeline, then `git fetch -q --unshallow origin main`. Nothing to install
   (at most `pip install pyyaml`).
2. `python3 scripts/status.py` prints the live state: results to check, failures, the batch to code,
   open questions. It replaces reading docs. Do NOT read progress.md, protocol.md, the registration
   or inventories at the start.
3. Work the check-in: `sed -n '/^## 6/,/^## 7/p' docs/handover.md`.
4. Close it: `scripts/close.sh "message" --checkin`. If status says FRESH CHATS: on, schedule nothing
   (the repeating task does it); otherwise schedule the next check-in (480 minutes).

Look up only when needed, in docs/handover.md: section 2 hard rules, 3 analysis decisions, 4 spec
format, readers and workflows, 7 lessons. Per paper: `scripts/brief.py`. Writing specs:
`scripts/specgen.py`. Log: `tail -60 docs/progress.md`; one paper: `grep -n "joc.N" docs/progress.md`.

## Rules that must never be missed

- Data hosts are reached only from GitHub Actions. Commit summaries, never raw data.
- Never contact authors; never automate request forms or logins.
- One exclusion rule for all papers; the authors' extra exclusions are not applied: everybody is the
  primary sample. If the authors dropped more than 20% and their selection can be rebuilt, add
  `<id>_authors` (`sample: authors`) as a sensitivity analysis. Pool only `sample == "standard"`.
- Factor levels: the predicted-higher level LAST. Continuous focal predictors are excluded (E9).
- "ok" is not "right": compare the dry run's cell means with the paper's table.
- Policies are the author's: ask, do not change them. Record each decision where the next session
  finds it: docs/state.yaml (open questions), handover.md (rules), progress.md (log).
- Nothing may live only in a chat or outside the repository when a reply ends.
- Tokens are scarce, GitHub minutes are free: never print whole papers, inventories or probes.
