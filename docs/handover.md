# Handover: lme-meta-pipeline (state 22 Dec 2026)

Paste this whole text into a new session, or tell the new session to read
`docs/handover.md` in the repository first. The repository is the memory;
this file says where everything is and which rules hold.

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
  Read, in this order: `docs/handover.md` (this file), `docs/progress.md`
  (log; Status section at the top, exclusion table, then dated check-ins),
  `docs/protocol.md` (analysis rules), `docs/discussion_notes.md` (points
  for the final discussion with the author).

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
  discrepancy. Working threshold (Claude's proposal): more than 20% dropped.
  meta_table_studies.csv has a `sample` column (standard / authors): never pool
  both. Which one enters the meta-analysis is NOT decided. Where possible also
  compare the quality of kept and dropped participants on indicators that do
  not use the contested effect (example: scripts/adhoc/joc351_quality.R).
- Coding +-0.5 with the level predicted to score higher LAST; contr.sum for
  factors with more than 2 levels (multi-df omnibus tests).
- All hypothesised focal effects, interactions included, each with family /
  variant labels ('disguised' where the effect is a known effect in new
  clothing). Continuous focal predictors -> E9-not-categorical.
- Exclusions: RT outcomes drop participants with accuracy <= chance + .10,
  remove errors, RT < 200 ms and > max(3000, 2.5 x median correct RT);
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
- Re-operationalised focal claims (e.g. omnibus instead of a planned
  contrast, pooled conditions) are analysed and flagged.
- Exclusion codes used in progress.md: E4-nodata, E5-not-shared,
  E5-request-form, E6-aggregated, E7 (dropped by decision), E9-analysis
  (focal claim not a trial-level effect: model parameters, reliability,
  test development), E9-not-categorical.
- The project was not preregistered (only a protocol). A registration draft
  following the OSF Secondary Data Preregistration template exists as a
  Claude doc (id 04f06a48-2954-4ecb-a905-d6b28055819c, node b81cbe3f-d97e,
  https://claude.ai/artifact/1cNiZ1Kig6JLA27JhgJecb). Part 7 is the decision
  log: add a row for every protocol change. It will be submitted on OSF after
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
- URLs: OSF download links, `osf:<guid>:/path`, view-only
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

## 5. State on 22 Dec 2026

- 370 specs from 102 papers (one of them a second analysis, joc351_e1_authors); 96 papers in the exclusion table.
- Work list: `python3 scripts/queue_next.py --list` (papers without specs or
  exclusion). On 22 Dec it shows 74: 29 of 2018-2023 (deferred or never logged,
  e.g. joc.59, 62, 73, 85, 86, 89), 3 of 2024, 41 of 2026, and joc.408 (listed by
  mistake: it is excluded per experiment). JoC 2025 is complete.
- JoC 2018-2023: mostly done; see the work list for what was deferred. Open 2023 items: joc.256 H1a/b (liking
  ratings pre/post by go / no-go / untrained food; match pre-training images
  to post-training trial codes), joc.317 (12 Gorilla files), joc.215
  (PsychArchives Level 0, direct link), joc.259 (low priority,
  trial-by-trial re-operationalisation).
- JoC 2024 nearly done. Specs written: 386, 397, 350, 353, 357, 360, 332,
  401, 395, 375, 402, 368, 329, 342, 335, 351, 359, 382, 388, 393. Excluded:
  see the table. Still open: 325 (one PsychoPy csv per participant), 344
  (ResearchBox 1539: public files, find a download endpoint), 380 (.mat
  files: needs an R.matlab reader).
- JoC 2025: complete. JoC 2026: not started (41 papers).
- Last checks: progress.md, section "Check-in 22 Dec, 10:10". All results of that batch are
  checked. Next: batch joc.325, 380, 471, 472, 474, 475, 478, 481, 483, 484
  (authors' scripts queued in probes/queue.tsv where shared).
- Session switch on 22 Dec, 09:45; the new session took over at 09:48 and
  schedules its own check-ins every 8 hours.
- Interim numbers (18 Dec, 78 articles): docs/discussion_notes.md and
  results/interim_summary_r.csv style tables (median |r| main C3 .10, C4 .35;
  interactions C3 .046, C4 .15).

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

1. `git pull`; `python3 scripts/check_results.py --since <last check-in>`:
   failures, then one line per effect against the paper. Log match / mismatch /
   partial in progress.md; repair failures.
2. Write the specs of batch N: 8-10 papers. Read `scripts/brief.py joc.N`, then
   only the sections needed (`--sec "Results|Procedure" 2500`), then the probe
   outputs that are already there.
3. Validate the YAML, commit, push. This starts the dry run and the full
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
   in protocol.md and in the registration's decision log. Update section 5.
7. Schedule the next check-in (480 minutes), report briefly to the author.

Token rules (reading is the main cost, not writing):
- Never print a whole inventory, probe or paper: use brief.py, grep, `head -c`.
- Several papers per command; no waiting loops that print.
- Set up nothing locally that the dry run does. Mock data only for a long
  prepare.R.
- A long chat re-reads its own history at every check-in. Start a new session
  when a chat has had about 3-4 check-ins (handover first, as now).
- Claude cannot see the author's weekly allowance. The author gives the signal;
  the dial is the batch size (6 papers when tight, 12 when there is room), not
  the check-in rhythm, because GitHub then stays occupied.

## 7. Lessons learned (avoid repeating)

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
