# Stress test of optimize_lme on the JoC sample (set up 27 Dec 2026)

Question: is the author's function `optimize_lme` (now v2.0.5, 28 Dec 2026, sha256 59b5519d12f7...; v2.0.4 = e11f57c69670, pilot results: commit d342dc43; v2.0.3 = 41802dc55456, pilot results: commit 646b5c02; v2.0.2 as sent by the author is the commit before v2.0.3) robust on real data? Separate from
the final JoC run (final_run_start.md): nothing in studies/ or in the results of the pipeline changes, and no result from here
is used for the JoC analyses unless the author decides that before he sees how it changes them.
The function chooses the random structure (maximal, then pruned while singular), the family and shift, and for RT files with an accuracy column also an accuracy model.

## State
- Harness ready and tested on examples/ (R 4.3, lme4 1.1-35). Never run on JoC data yet.
- 27 Dec: the author agreed to everything being public; function pushed as `R/dev/optimize_lme.R`, pilot started.
- Every push of `R/dev/optimize_lme.R` starts the pilot by itself.
- 28 Dec: first pilot read, repairs approved by the author, v2.0.4 pushed = second pilot. Besides summary.md, models.csv and focal.csv of the pilot were read (never the unseen set).
- 28 Dec, evening: second pilot read, repairs approved by the author ("OK, go ahead"), v2.0.5 pushed = third pilot.
- 28 Dec: the spec of joc182_e1 changed during the second pilot (96 people instead of 95). Its pilot rows may still hold the old coding (n_rows is the same: look at the slope of History in re_pipeline).
- Outliers (author, 27 Dec: "the same outlier rules as in our previous analysis"): v2.0.3 applies max(200, median / 6) and max(3000, 2.5 x median) to the correct trials
  and nothing else (outlier_rule = "median", new default; "adjbox" still there). v2.0.2 had 200-3000 only for medians of 450-1000 ms: 78 of our 267 RT analyses would have had no limits.
  New argument dv_is_rt; "auto" needs an RT-like title or an accuracy column outside 450-1000 ms, because scores such as the area under the curve have the same size.
  Checked against the pipeline: scripts/optimize_lme/check_limits.R.

## Steps
1. Pilot: 31 analyses (scripts/optimize_lme/pilot.tsv, made by pick.py with fixed rules). The 39 problem models are in 26 analyses;
   the pilot has one analysis per paper and type of DV (15 analyses, 22 models), the other 11 stay unseen so that the final test has hard cases too.
2. Read ONLY results/optimize_lme/pilot/summary.md. Repair the function; push = new pilot. Repeat until nothing new comes up.
3. Freeze: write the sha here. No changes based on JoC results after this.
4. Once: `gh workflow run optimize_lme_test.yml -f set=unseen` (604 analyses, 48 jobs, 12 at a time). Jobs that ran out of time: start it again, finished analyses are skipped.
5. Simulation with known effects and with none, based on fitted JoC models: the test on JoC data cannot show whether p values are right. To be written after the pilot.
joc.344 (no data on GitHub) and joc.215 (no results) are left out.

## Arms
| Arm | Data | Compared with |
| --- | --- | --- |
| raw | the pipeline's own trials, no trimming, gaussian; accuracy as 0/1 and in the same call the binomial model; ordinal ratings gaussian only | our final model, refitted on the same trials |
| inverse | the same for -1000/RT | idem |
| default | RT only: all trials with errors, the function's own limits, family and shift; participants with low accuracy removed as in the pipeline | stored p values. The trials should be ours (same_n), so a difference comes from the family or the random structure |

Outside the function's defaults in raw / inverse: ceiling skip off, covariates additive, companion model off. Never: Bayesian arbiter.
A design refused as "ambiguous" is recorded (column refused_first) and run again with pair_hi = pair_lo = .5, so that the fitting is tested too.

## Measures (models.csv, focal.csv)
- ll_missed: log-likelihood of the same model fitted from scratch with bobyqa minus that of the function; > 0.1 = it stopped before the optimum.
- singular_cause: a random intercept at 0 is harmless; a slope or correlation is not.
- p_optimize / p_pipeline: the same test for both (Satterthwaite on REML fits; Wald for binomial), so a difference comes from the random structure. p_stored = our published value.
- Estimates have the pipeline's sign (predicted-higher level last). Terms with more than one df: only p.
- slope_optimize / slope_pipeline: by-participant slope of the focal effect in the final model.
- se_returned: SEs that the function returns against those of the check refit, the ratio farthest from 1. acc_start: why the accuracy model started without correlations.
- Limits: 20 minutes per fit in the function, 60 in all for its fitting stage (soft), 25 per comparison fit, 100 per analysis and arm.
- unfinished.md: last stages of runs that did not finish. Console lines with participant ids are never kept (public repository).

## First pilot (v2.0.3) and the repairs in v2.0.4
Of the 4 conclusion changes one came from the test script (joc500: our binomial model was refitted without derivatives, SE .38 instead of .68), two from slopes without
replication (joc307, joc101), one (joc135) from our model without slopes, together with repair 1.
1. An undefined correlation (NaN, an SD of 0 in the block) stopped the pruning without a message (joc135, joc466, joc93; 11 of 30 simulated files). Now a split.
2. No slope with one trial per unit and cell (rule of 18 Dec); lme4 refused only the correlated model, the zero-correlation fallback got through.
3. "Within items" per item over all participants. In joc393, joc259, joc73 and joc149 our model with the item slope fitted better by 180, 146, 20 and 4 log-likelihood units.
4. SEs of the final accuracy model: glmer without derivatives gave SEs up to 40% too small when the slope was correlated. Now with derivatives, checked against glmmTMB.
5. Overall limit 60 minutes (author), also for the likelihood-ratio tests; no stop without a result. If the maximal fits fail: first without item slopes, participant slopes kept.
   item_slopes = FALSE starts that way (used here for specs with random_start: no_item_slopes). A block with more (co)variances than units starts without correlations.
6. A singular lmer fit is continued with bobyqa. 7. A random intercept with variance 0 is reported as harmless.
8. No 10 / 90% limits (author, 28 Dec): a slope as soon as some participants (items) see more than one level, with a NOTE when 10% or fewer of the participants do; the
   factor is DESCRIBED as within participants when at least half of them do. Simulation: sim_partial_crossing.R, results/optimize_lme/sim/partial_crossing.csv.
Test script: derivatives in both binomial refits; accuracy models no longer get the fallback of the RT model; log-likelihood gaps > 3 and wrong SEs are flagged; logs of unfinished runs.
Not solved: joc446_e1_acc (2 x 2 x 9). The nine-level participant slopes take the time, not the item slopes; a simulated copy finished in 13 minutes with a limit of 10.

## Second pilot (v2.0.4, function e11f57c69670, run 52312874105, 28 Dec) and the repairs in v2.0.5
All 31 ran; joc259_disruption did not finish and joc446_e1_acc has no accuracy model. No optimum missed, no factor refused, no silent stop of the pruning. joc307 and joc101 now have our structure.
Conclusion changes: joc135 (our model has no slopes), joc46 (by-item slope for Cue added: p .039 -> .055), joc456 accuracy (only against our refit, .047; our stored p is .066, so no real change).
What was wrong, how it was looked into, and what v2.0.5 does:
1. joc259 did not finish: four likelihood-ratio fits started 45 minutes after the first fits and still ran at 100 minutes. setTimeLimit is checked only between iterations of the optimizer.
   Now a fit in a parallel batch is stopped from outside, 25% after fit_timeout_min, and the likelihood-ratio fits at stage3_deadline_min; Wald tests are then reported.
   Not covered: a single fit that runs in the main process (pruning steps, refits) still has only the soft limit.
2. joc446 had no accuracy model: the accuracy analysis was skipped when its maximal fit failed, and the pruning of the Gaussian model had used the hour. Now fallbacks for the accuracy model
   (no correlations; no item slopes and no correlations, or without item slopes in the design only main-effect slopes; random intercepts, with a warning), and half of the time left is kept for it.
3. joc307 accuracy (SE 1558 x that of the check refit): not a fault of a program. One condition (realistic_first, position 1) has 23 of 23 correct, so the log-odds are infinite in theory. On the real
   data the SEs are 14-255 (glmer), 176-3165 (glmer without Hessian) and 319-5750 (glmmTMB) at the same log-likelihood (results/adhoc/ol_two_models). Now a NOTE in all reports: use the likelihood-ratio test.
4. joc500 accuracy (correlation dropped, log-likelihood 1.6 lower, p .13 -> .57): not reproduced. v2.0.4 and v2.0.3 kept the correlated model in all 7 reruns on the real data (parallel, serial, other
   order of the trials, the test script itself; results/adhoc/ol_joc500). 50 errors in 6144 trials. Cause unknown. As a safeguard an accuracy fit on the boundary gets a second start before anything is
   pruned; the new fit is used only if it is not singular and at least as likely.
5. Self-checks failed in joc11, joc307 and joc284 (default) only because glmmTMB had replaced glmer on purpose. The check now accepts that.
Test script: models.csv now has the pruning log and fallback of the accuracy model, separation, stopped_fits and failed_checks.
Tests before the push: the dispatcher alone (order of results, stopped and never started fits), the joc446 design with limits of 0.5 and 3 minutes (finished in 3.6 minutes, 10 of 10 self-checks),
a condition with 100% correct, the made-up files of v2.0.4 (same results; no silent stop), the examples through the harness (7 models, all self-checks right).

## Found before the pilot (1, 2, 5 and 7 are repaired in v2.0.4; 3, 4 and 6 are still open)
1. **Item slopes in Latin squares are never tried.** "Within items" is judged per participant-item pair. If each participant sees an item in one condition only, the factor
   counts as between items, although items do vary over conditions across participants. Simulation, true effect 0 (scripts/optimize_lme/sim_latin_square.R, 1000 runs, 40 x 40):
   p < .05 in 6 / 10 / 21% without the item slope (item-slope SD 0 / 20 / 40 ms, noise 100 ms), 5 / 5 / 5% with it. Suggestion: judge per item over all participants.
2. **Files without error trials can be refused.** The same check runs on the rows in the file. With errors removed beforehand the simulated RT example had 78% complete pairs
   (limits 90 / 10%) and the function stopped. The suggestion under 1 also solves this.
3. **A binary DV cannot be analysed as the main DV**: the family is set to binomial, then module 2 stops ("Module 2 fits continuous DVs"). Accuracy works only next to a continuous DV.
4. The header says that pruning uses likelihood-ratio tests; the code removes components only while the fit is singular. (LRTs are used for the fixed effects of the accuracy model.)
5. A random intercept with variance 0 is kept and reported as "still singular"; the log blames a non-PD Hessian, also for lmer. Harmless for the tests, misleading for the user.
6. Random slopes stop at two-way interactions: a focal three-way interaction never gets its slope (the function says so).
7. Slopes without replication (one trial per participant and cell) are not excluded beforehand. Pilot case: see pilot.tsv.
