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
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` and the session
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
  - analyse.yml: runs every spec without a valid cache (cache key = spec
    digest + runner settings), commits per experiment; run_all.R only
    rebuilds tables (`--tables-only`). Pushes of specs trigger it; dispatch
    manually if a push did not.
  - probe.yml (inputs url, name, member): member = '' (table summary),
    a regex (zip member), `raw` (text; for a zip: listing + text members such
    as .R/.Rmd), `count:<group>:<id>` and `count:<group>:<id>@<member regex>`
    (distinct ids per group, also inside a zip). Output in
    data/stage2/probe/<name>.txt. Recognises xz/bz2/uncompressed .RData.
  - inventory.yml, harvest.yml: stage-1/2 listings (data/stage2/inventory/).
- Results: studies/<id>/results.csv, run_info.json, results/run_log_studies.csv,
  results/meta_table_studies.csv, results/varcomp.csv.
- Workspace R (Claude Science plugin, `submit` tool) is handy to parse-check
  R and to test prepare.R on mock data; it cannot reach OSF.

## 5. State on 22 Dec 2026

- 339 specs from 96 papers; 95 papers in the exclusion table.
- JoC 2018-2023: essentially done. Open 2023 items: joc.256 H1a/b (liking
  ratings pre/post by go / no-go / untrained food; match pre-training images
  to post-training trial codes), joc.317 (12 Gorilla files), joc.215
  (PsychArchives Level 0, direct link), joc.259 (low priority,
  trial-by-trial re-operationalisation).
- JoC 2024 in progress. Specs written: 386, 397, 350, 353, 357, 360, 332,
  401, 395, 375, 402, 368, 329, 342. Excluded: see the table. Still open:
  382 (E2.csv), 388 (LAB_tbpm1.xlsx), 351 (Gorilla 2AFC zip), 364, 359, 335
  (38 per-participant files), 325 (273 PsychoPy files), 393 (wide ratings to
  reshape), 344 (ResearchBox 1539: public files, find a download endpoint),
  380 (.mat files: needs an R.matlab reader).
- JoC 2025: 24 papers had specs in the earlier phase; check what is left.
  JoC 2026: not started (~41 papers without screening exclusion).
- Last checks: progress.md, section "Check-in 22 Dec, 09:26". Pending run
  results: joc342_* (3 specs).
- Session switch (22 Dec, 09:45): the author closed the old session. Its
  pending check-in was cancelled. The NEW session must (a) check the
  joc342_* results, (b) schedule its own check-ins every 8 hours (each one
  schedules the next, 480 minutes later), (c) continue with the 2024 list
  in batches of 6-8 papers.
- Interim numbers (18 Dec, 78 articles): docs/discussion_notes.md and
  results/interim_summary_r.csv style tables (median |r| main C3 .10, C4 .35;
  interactions C3 .046, C4 .15).

## 6. Working method per check-in (agreed 22 Dec)

1. Pull; check the latest analysis runs against `reported.statistic`; log
   "match / mismatch / partial" lines in progress.md; fix failures.
2. Write specs for 6-8 new papers per check-in (author's decision 22 Dec:
   bigger batches, because GitHub otherwise idles between 8-hourly
   check-ins). Probe data and the authors' scripts first (raw mode) to get
   column codes and the paper's own filters.
3. Dry run (proposed 22 Dec, NOT yet approved: ask the author first): a
   workflow mode that reads, filters and codes new specs without fitting, so
   data errors are fixed within the same check-in instead of costing an
   8-hour cycle.
4. Log exclusions in the table, decisions in progress.md, protocol changes
   also in protocol.md and in the registration's decision log.
5. Commit, push, make sure an analysis run is queued, schedule the next
   check-in, report briefly to the author.

## 7. Lessons learned (avoid repeating)

- Read the paper's analysis script before coding conditions (trial codes,
  practice blocks, column names differ between experiments of one paper).
- Inquisit `values.*` columns may not be reset per trial; prefer trial codes.
- Check column sets of every file before stacking.
- An empty or one-valued DV after filtering usually means a label mismatch.
- A glmer fit can converge with absurd random-slope SDs (> 10 on the logit
  scale) when slopes are unidentifiable; the 18 Dec rule handles this.
- Don't let run_all.R fit anything (it once ran an uncapped 3-hour fit).
