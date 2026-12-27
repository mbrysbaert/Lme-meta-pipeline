# Handover: lme-meta-pipeline (state 22 Dec 2026)

To start a new session, paste only this:

> Work on github.com/mbrysbaert/lme-meta-pipeline (push access). Clone it, follow CLAUDE.md, continue.

CLAUDE.md is the start page and `scripts/status.py` gives the live state. This file is the reference:
read a section when you need it, e.g. `sed -n '/^## 4/,/^## 5/p' docs/handover.md`.

## 1. Project and people

- Author: Marc Brysbaert (Ghent University; time zone Europe/Berlin). He sets
  the policies; Claude makes the per-paper decisions and logs them; GitHub
  Actions downloads data and runs every analysis.
- Aim: test the R function `lme_eff_sizes` (v2.0) on open trial-level data
  from cognitive-psychology articles: effect sizes C1-C4 and C4_100 for the
  focal effects of mixed models, main effects vs interactions; build a
  meta-analysis table. Long-term ~1000 articles; first complete Journal of
  Cognition (JoC) 2018-2026 (current phase), then other journals with a
  sample matched to JoC (author leans to ~100 papers / ~1000 effects per
  journal rather than a precision stopping rule).
- Repository: github.com/mbrysbaert/lme-meta-pipeline, branch main. Clone to
  /home/claude/lme-meta-pipeline (`gh` is authenticated in the workspace).
  Reference: `docs/progress.md` (log, exclusion table), `docs/protocol.md` (analysis
  rules), `docs/discussion_notes.md` (points for the final discussion).

## 2. Hard rules (from the author)

- All network work (OSF, figshare, Dataverse, Mendeley, journal files) runs
  in GitHub Actions, not in the workspace (its network is blocked for those
  hosts). Probe with the probe workflow (section 5).
- Commits: `git -c user.name="Claude" -c user.email="noreply@anthropic.com"`,
  message ending with
  `Co-Authored-By: Claude <model actually in use> <noreply@anthropic.com>`
  (author, 22 Dec: fine that the model changes between sessions) and the session
  line `Claude-Session: d186d1bf-3c71-5949-b2cc-f078a425c5b8` (keep using
  this ID; author's decision).
- Push with a retry loop: `git pull --rebase`, then push; up to 3 tries.
- Before committing, check that every spec parses:
  `python3 -c "import yaml,glob;[yaml.safe_load(open(f)) for f in glob.glob('studies/*/spec.yaml')]"`
  Never chain a commit after a failing check with `;` (a broken spec was
  pushed once that way).
- Write multi-line R/YAML files with Python or the Write tool, not nested
  shell heredocs.
- The repository is public: no IP addresses, participant ids (Prolific, MTurk), birth dates, names or e-mail addresses of other
  people's data (author, 24 Dec). scripts/mask_ids.py masks them in listings; it runs in the workflows and in close.sh. File names
  with ids show `<id>`: use the folder address or a member pattern.
- Commit only summaries, never raw data. Never contact authors. Never
  automate download-request forms (PsychArchives "Delivery Assistant" pages,
  Level 0+ and Level 1 = excluded, E5-request-form). Data only "on request"
  is excluded and documented.
- Check that a data link is the paper's own deposit.
- The SPSS reader drops value labels: probe the labels, then map codes.
- Reusing the authors' condition-allocation code is fine.
- At the end, everything (including the fitted models) goes on Zenodo.
- Check-ins: one every 8 hours (author, 20 Dec); each check-in schedules the
  next one 480 minutes later. Use send_later (this session) or a scheduled
  task; never local cron.

## 3. Analysis decisions (standing)

- Each experiment: Gaussian lmer + a route-specific model: glmer binomial for
  accuracy, clmm for ordinal ratings, lmer on -1000/RT for RTs (author,
  17 Dec: report both raw and -1000/RT, for future studies too). Shifted
  lognormal deferred.
- Authors' sample as a second analysis (author, 22 Dec, for joc.351): where the
  authors dropped so many participants that the result may depend on it, and
  their selection can be rebuilt from the shared files, run BOTH: the standard
  spec and `<id>_authors` (`sample: authors`, `variant_of: <id>`), and note the
  discrepancy. Threshold: more than 20% dropped. Decided (author, 22 Dec):
  everybody is the primary sample and enters the meta-analysis; the authors'
  sample is a sensitivity analysis. meta_table_studies.csv has a `sample` column
  (standard / authors): pool only "standard". Where possible also
  compare the quality of kept and dropped participants on indicators that do
  not use the contested effect (example: scripts/adhoc/joc351_quality.R).
- Coding +-0.5 with the level predicted to score higher LAST; contr.sum for
  factors with more than 2 levels (multi-df omnibus tests).
- All hypothesised focal effects, interactions included, each with family /
  variant labels ('disguised' where the effect is a known effect in new
  clothing). Continuous focal predictors -> E9-not-categorical.
- Exclusions: RT outcomes drop participants with accuracy <= chance + 40% of the distance to
  perfect (70 / 60 / 55% for 2 / 3 / 4 options; author, 23 Dec); no RT analysis where the median
  participant is at or below the 50% point (75% for 2 options): the runner stops, code accuracy only;
  remove errors, RT < max(200, median / 6) and > max(3000, 2.5 x median correct RT)
  (author, 22 Dec); `rt_min: 100` only where the response is known before the stimulus
  (valid response cue, learned sequence, always the same key: joc.471 Exp 3, joc.439 mixed, joc.225, joc.250). Articles with many
  fast outliers are revisited to verify whether the response required an independent decision, which takes longer than 200 ms (author, 25 Dec). Kept for JoC (author, 25 Dec); rules are
  compared systematically once there are more data; do not change limits or rerun before (state.yaml, later);
  accuracy: no cutoff. Authors' extra exclusions are not applied (noted in
  `authors_exclusions`); deviations are flagged, not adjusted.
- Random effects: start maximal, then the fallback sequence (correlated ->
  uncorrelated -> drop item slopes -> drop participant non-focal slopes ->
  focal slopes), 20-min limit per fit, 100-min cap per experiment
  (TIMEOUT marker; later runs skip it until the marker is removed).
  18 Dec rule: a random slope enters only if it is identifiable (some
  participant / item has >1 observation in a cell of that term).
  Per-paper exception: joc.284 starts without item slopes
  (`random_start: no_item_slopes`).
  Same for joc.511: cued and free, RT and accuracy, for everybody and for the authors' sample (author, 23 and 24 Dec);
  joc.218, Exp 1-3 (author, 25 Dec);
  any other paper: ask. Flagged NIS in results/summary.md and as `random_start` in the meta table.
- joc.499 learning: Gaussian analysis only, the clmm converges with no optimizer (author, 23 Dec). The runner does the same for any
  ordinal analysis whose clmm fails three times (run_info: models$route, converged false): the yes was for joc.499, so ask for others.
- Re-operationalised focal claims (e.g. omnibus instead of a planned
  contrast, pooled conditions) are analysed and flagged.
- Exclusion codes used in progress.md: E4-nodata, E5-not-shared,
  E5-request-form, E6-aggregated, E7 (dropped by decision), E9-analysis
  (focal claim not a trial-level effect: model parameters, reliability,
  test development), E9-not-categorical.
- Final run of JoC with lme_eff_sizes 2.3: docs/final_run_start.md (only when the author says so).
- The project was not preregistered (only a protocol). A registration draft
  following the OSF Secondary Data Preregistration template exists as a
  Claude doc (id 04f06a48-2954-4ecb-a905-d6b28055819c, node b81cbe3f-d97e,
  https://claude.ai/artifact/1cNiZ1Kig6JLA27JhgJecb). Part 7 is the decision
  log: add a row for every protocol change. Do it WITHOUT
  reading the doc or its guides (about 40,000 tokens): one Claude_Docs `update` on
  node b81cbe3f-d97e, engine prose, container project 04f06a48-..., op `insert`, side
  after, target block mnz8w57b8c3.12548 (header row), `payload {ops: [{op: insert, side: after,
  target: {kind: blocks, ids: [<that block>]}, source: {as: blocks, from: {kind: inline, content: [row]}}}]}`
  (worked 22 Dec), row = three `cell`s (date | decision | reason), each a paragraph with a text. Add the
  same row to the deviations log in protocol.md. It will be submitted on OSF after
  JoC is complete. It states the roles (author policies, Claude per-paper
  decisions, GitHub Actions analyses) and that verification is by open data,
  not by human recoding.

## 4. Pipeline mechanics

- `studies/<id>/spec.yaml` per analysis: `data` (file, url, aux, prepare,
  derive, filter, reader, files), `columns` (participant, item, dv, accuracy),
  `dv_type` (rt / accuracy / ordinal / continuous), `rt_unit: s` when RTs are
  in seconds, `factors` (levels; predicted-higher last), `focal`,
  `exclusions`, `authors_exclusions`, `reported` (statistic of the paper, for
  checking), `notes`. Optional `prepare.R` (runs after reading; gets `raw`
  and `aux`, must create `data`).
- Order inside the runner: read -> prepare.R -> derive -> filter -> coding ->
  exclusions -> fits. Filters drop NA.
- Readers: csv (sep, encoding), xlsx, sav, rds (also afex / merMod model
  frames), rdata, zip (member regex matched against the FULL extracted path:
  use `'(^|/)name[.]csv$'`, not `'^name'`; member_type), several files via
  `files:` only when all files have the same columns (otherwise main file +
  `aux` + prepare.R).
- `derive:` is a LIST: `- {name: acc, expr: "R code"}` (close.sh refuses anything else).
- Reader `mat` (Matlab): `vars: [subjNum, searchRT, ...]`, one vector per variable; `_` becomes `.`. Without `vars`: the one trial matrix of the file,
  columns V1, V2, ... (joc.523); inside a zip `member_type: mat`, participant from `.source`.
- PsychArchives: probe the DOI with member `raw` and grep the output for "Level". Level 0 downloads directly from
  https://pada.psycharchives.org/bitstream/<id> (ids are in the page); 0+ and 1 are E5-request-form.
- Any workbook: `adhoc.yml` with script `xlsx_sheets` lists sheets, sizes and columns.
- A probe that comes back with an nginx error (500 / 502) or "rate-limited" means that the host was down: delete the output
  and touch probes/queue.tsv to repeat it. Do not push several times in a row: a waiting run is replaced
  by the newest one (the dry run catches up by itself since 23 Dec).
- Tab-separated: `sep: "\t"` with DOUBLE quotes (single quotes keep the backslash). Failed probes are repeated by the
  next push of probes/queue.tsv. Commit the queue before pulling.
- To see the names in a folder: probe `osf:<guid>:/folder/nosuchfile` (answers at once since 24 Dec; before, it listed the whole project for minutes
  and held up the other probes). Script `figshare_ids` (adhoc.yml) finds the file address on a figshare page, private links included.
- `.rar` files are repacked as zip by fetch_data.py: use the zip reader.
- Files with loading or instruction screens next to the trials (PsychoPy, jsPsych, minno): add
  `accuracy_over: analysed` to the exclusions, otherwise everybody falls below the accuracy limit.
- Dataverse `api/access/datafile/<id>`: add nothing after the id; `?format=original` gives 404 for plain csv files (joc.504).
- Text file with stray quotation marks (E-Prime clock column): reader option `quote: ''` (joc.255 pilot).
- One sheet per participant: `reader: {type: xlsx, sheets: '<regex>'}` stacks the matching sheets as text; the sheet name is in
  `.sheet`, nameless columns are `...3` (joc.477). Script `xlsx_sheets` shows whether all sheets match the pattern.
- After changing a `url`, give `file` another name: the downloaded data folders are cached between runs, so the old file
  stays in use under the old name (joc.177, 24 Dec).
- `osf:<guid>:/` does not include the components of a project. Their ids: probe
  `https://api.osf.io/v2/nodes/<guid>/children/?page%5Bsize%5D=100` with member raw (components can have components).
- `data: manual: true` instead of a `url` (joc.344): a file the author downloaded by hand. The GitHub runs skip the spec when the file is absent. To run it: copy the file to
  studies/<id>/data/ (ignored by git), get R from conda-forge with micromamba (CRAN is blocked in the workspace; take the versions in a recent run_info.json), then
  `Rscript scripts/dryrun.R <list>` and `Rscript -e "source('R/run_experiment.R'); run_experiment('studies/<id>')"`; commit the results.
- URLs: `osf:<guid>:/folder` (a folder) and `osf:<guid>:/` (everything) come as one zip; a name may hold
  `*`; a failed lookup prints what the folder holds. OSF download links, `osf:<guid>:/path`, view-only
  `osf:<guid>?view_only=<token>:/path`, figshare `ndownloader` links,
  Dataverse `api/access/datafile/<id>`, Mendeley public-files links.
- YAML pitfalls: unquoted true/false/yes/no levels become booleans (quote
  them); in R expressions inside YAML avoid backslash escapes (use [.],
  fixed = TRUE, ifelse instead of backreferences).
- Workflows (dispatch with
  `gh api -X POST repos/mbrysbaert/lme-meta-pipeline/actions/workflows/<wf>/dispatches -f ref=main -f "inputs[...]=..."`):
  - analyse.yml (parallel since 22 Dec): lists the specs without a valid result
    (scripts/stale.R; cache key = spec digest + runner settings), divides them over
    up to 4 jobs, commits per experiment, then rebuilds the tables. Starts on
    every push of a spec.yaml or prepare.R. One new spec: about 4 minutes.
  - dryrun.yml: starts on the same push; reads, filters and codes the changed
    specs without fitting; report in results/dryrun.md after 2-3 minutes. By
    hand: `-f "inputs[pattern]=^joc(382|388)_"`.
  - probe_batch.yml: starts on a push of probes/queue.tsv (name TAB url TAB
    member, same member codes as probe.yml); all entries in one run; finished
    ones are skipped. Fill it with `python3 scripts/queue_next.py 10 --write`
    (authors' scripts and codebooks) plus lines of your own.
  - probe.yml: one file (inputs url, name, member): member = '' (table summary),
    a regex (zip member), `raw` (text; for a zip: listing + text members such
    as .R/.Rmd), `count:<group>:<id>` and `count:<group>:<id>@<member regex>`
    (distinct ids per group, also inside a zip). Output in
    data/stage2/probe/<name>.txt. Recognises xz/bz2/uncompressed .RData.
  - adhoc.yml (inputs script, url): runs scripts/adhoc/<script>.R on one
    downloaded file, commits results/adhoc/<script>/ (summaries only).
  - inventory.yml, harvest.yml: stage-1/2 listings (data/stage2/inventory/).
- Results: studies/<id>/results.csv, run_info.json, results/run_log_studies.csv,
  results/meta_table_studies.csv, results/varcomp.csv.
- Workspace R (Claude Science plugin, `submit` tool) is handy to parse-check
  R and to test prepare.R on mock data; it cannot reach OSF.

## 5. State

Not kept here: `python3 scripts/status.py` reads it from the repository, docs/state.yaml
(batch, order, notes on open papers, open questions) and GitHub. Interim numbers (18 Dec,
78 articles): docs/discussion_notes.md (median |r| main C3 .10, C4 .35; interactions .046, .15).

## 6. Working method: specification for 8-hour check-ins (22 Dec 2026)

Why: check-ins went from every 3 to every 8 hours to stay within the author's
weekly Claude allowance. GitHub time is free (public repository) and was idle
for most of the 8 hours, because every step waited for Claude: one file per
probe run, data errors found one check-in later, analyses one at a time.
Principle: Claude's tokens are the scarce resource, GitHub's minutes are not.
Whatever a script can do runs on GitHub, before Claude needs it.

Three batches overlap at every check-in N:

| Batch | Work at check-in N | GitHub between N and N+1 |
| --- | --- | --- |
| N-1 (analysed) | compare with the papers, log | - |
| N (probes ready) | write specs, dry run, repair | full analyses |
| N+1 (next) | fill the probe queue | probes |

Steps:

1. `python3 scripts/status.py`, then the check_results.py line it prints: one
   line per effect against the paper. Log match / mismatch /
   partial in progress.md; repair failures.
2. Write the specs of batch N: 8-10 papers. Read `scripts/brief.py joc.N`, then
   only the sections needed (`--sec "Results|Procedure" 2500`), then the probe
   outputs that are already there. Write the specs with `scripts/specgen.py`.
3. `scripts/close.sh "message"` (validates, commits, pushes). This starts the dry run and the full
   analysis together. Use the waiting time for steps 5 and 6.
4. Read results/dryrun.md (2-3 minutes later). For every spec: no error; n close
   to the paper's; no empty cells; plausible units; CELL MEANS EQUAL TO THE
   PAPER'S TABLE where it has one; sign of the crude effect. "ok" only means
   that the data could be coded: on 22 Dec joc.388 Exp 2 was "ok" with the wrong
   control group, visible only in the cell means. Repair and push again, at most
   two rounds; what still fails goes back to the open list with a note.
5. `python3 scripts/queue_next.py 10 --write` for batch N+1; read the inventory of
   those papers only as far as needed to add data files that need a probe
   (value labels, zip members, `count:`). Commit and push: the probes run at once.
6. Log exclusions in the table, decisions in progress.md, protocol changes also
   in protocol.md and in the registration's decision log (recipe in section 3).
7. docs/state.yaml: `batch` = the papers of N+1, notes on papers left open, questions
   for the author. `scripts/close.sh "message" --model "<yours>" --checkin`, schedule
   the next check-in (480 minutes; not when fresh_chats is on), report briefly.

Token rules (reading is the main cost, not writing):
- Never print a whole inventory, probe or paper: use brief.py, grep, `head -c`.
- Several papers per command; no waiting loops that print.
- Set up nothing locally that the dry run does. Mock data only for a long
  prepare.R.
- A long chat re-reads its own history at every check-in; a new chat costs one short
  page and one command. Start one after 3-4 check-ins (checkins_in_this_chat = 0).
  Helper scripts, decisions and half-finished papers go into the repository before a
  reply ends.
- Claude cannot see the author's weekly allowance. The author gives the signal;
  the dial is the batch size (6 papers when tight, 12 when there is room), not
  the check-in rhythm, because GitHub then stays occupied.

## 6a. One new chat per check-in (author, 22 Dec: "look tonight whether it would work and then implement it")

The repeating scheduled task "lme-meta-pipeline check-in (new chat)" (trig_013anx56nPzFy1a1HajGX86i,
02:07, 10:07, 18:07 Berlin, runs without asking for approval, created 22 Dec) starts a new chat for each check-in. It is
unlocked from 23 to 25 Dec (now OFF: work list empty, task disabled; to resume, enable the task and set `fresh_chats: on`) by `fresh_chats: on` in docs/state.yaml: a run that finds "locked" or "off", or a
last check-in less than 5 hours ago, stops at once and changes nothing.

Decision at the check-in of 22 Dec, 18:06 (old chat; the author may be away, so decide without him).
Work that check-in ONLY from CLAUDE.md, status.py and section 6, as a new chat would. Unlock if all hold:
1. nothing was needed that stands only in the chat (what was missing is added to the repository);
2. at least 6 papers were coded or excluded, and every new spec passed the dry run within two rounds;
3. cell means agree with the papers where they report them, or the difference is explained in the log;
4. commit, push, dry run, analysis and probe queue all worked without help.
All hold: set `fresh_chats: on`, log the reasons, set a reminder in the old chat for 23 Dec, 03:30, to see
whether the first new chat (02:07) really did its check-in (last_checkin moved, new commits). If it did,
the old chat is finished. If not: `fresh_chats: off`, continue 8-hourly in the old chat, tell the author why.
Not all hold: leave it locked, continue in the old chat, log what failed, try again next check-in.
In a new chat, a policy question goes to questions_open in state.yaml with the papers it blocks; go on with
other papers; never wait for an answer. Every report repeats the open questions. When the JoC work list is
empty, set `fresh_chats: off`, turn the repeating task off and tell the author: other journals start only
after the registration is submitted.

**Outcome, 22 Dec 18:06 check-in: NOT unlocked.** Criteria 1, 3 and 4 held (what was missing was added to
section 4 and to specgen.py), 10 papers were dealt with, but criterion 2 failed: the specs needed up to five
dry-run rounds (derive written as a mapping; accuracy over non-trial rows; a .rar; cue codes of joc.380).
Most of these cannot recur now. Test again at the next check-in with the same criteria.

**Outcome, 23 Dec 03:04 check-in: NOT unlocked yet.** Criteria 1-3 held (8 papers dealt with, every new spec
passed within two rounds, cell means agree). Criterion 4 did not hold strictly: the dry run skipped a pushed fix
and had to be repaired and started by hand, and an OSF outage left probes unfinished. Both causes are dealt
with; test again at the next check-in.

**Outcome, 23 Dec 12:00 check-in: NOT unlocked.** Criteria 1 and 3 held. Criterion 2 failed: joc495_e3_afc needed three
dry-run rounds and joc.490 four (escape in `sep`, folder of a component, nameless last column). Criterion 4: OSF outage again (joc.500).
All were ordinary repairs that a new chat can make the same way. The two-round criterion is not a good test of new
chats, so the author is asked for a plain yes (questions_open); do not unlock without it.

**SWITCHED ON, 23 Dec 17:30: the author said yes.** The old chat is closed: its reminder is deleted and it does no more
check-ins, so that two chats never work at the same time. First new chat: 23 Dec, 18:07 Berlin. The chat of a
check-in never schedules another one. The planned verification from the old chat is dropped.

## 7. Lessons learned (avoid repeating)

- A script started through dryrun.yml (input script) commits everything it writes in results/ WITHOUT mask_ids.py: write no column values that can hold
  file names or participant ids (25 Dec, audit_flags.csv).
- Read the paper's analysis script before coding conditions (trial codes,
  practice blocks, column names differ between experiments of one paper).
- Inquisit `values.*` columns may not be reset per trial; prefer trial codes.
- Check column sets of every file before stacking.
- A run that ends "ok" can still be miscoded: compare cell means with the paper.
- One wide column named after the whole header = wrong separator: the runner
  guesses only comma, semicolon and tab; set `sep: ' '` for space-separated files.
- An empty or one-valued DV after filtering usually means a label mismatch.
- A glmer fit can converge with absurd random-slope SDs (> 10 on the logit
  scale) when slopes are unidentifiable; the 18 Dec rule handles this.
- Don't let run_all.R fit anything (it once ran an uncapped 3-hour fit).
