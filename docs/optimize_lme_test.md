# Stress test of optimize_lme on the JoC sample (set up 27 Dec 2026)

Question: is the author's function `optimize_lme` (v2.0.2, 18 Dec 2026, sha256 ea92b57f88e4...) robust on real data? Separate from
the final JoC run (final_run_start.md): nothing in studies/ or in the results of the pipeline changes, and no result from here
is used for the JoC analyses unless the author decides that before he sees how it changes them.
The function chooses the random structure (maximal, then pruned while singular), the family and shift, and for RT files with an accuracy column also an accuracy model.

## State
- Harness ready and tested on examples/ (R 4.3, lme4 1.1-35). Never run on JoC data yet.
- WAITING: the repository is public, so the author must agree before the function goes into it (`R/dev/optimize_lme.R`).
  He sent the file in the chat of 27 Dec; a new session has to ask for it again.
- Pushing `R/dev/optimize_lme.R` starts the pilot by itself.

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
| default | RT only: all trials with errors, the function's own trimming, family and shift | stored p values (other trials, so only the conclusions) |

Outside the function's defaults in raw / inverse: ceiling skip off, covariates additive, companion model off. Never: Bayesian arbiter.
A design refused as "ambiguous" is recorded (column refused_first) and run again with pair_hi = pair_lo = .5, so that the fitting is tested too.

## Measures (models.csv, focal.csv)
- ll_missed: log-likelihood of the same model fitted from scratch with bobyqa minus that of the function; > 0.1 = it stopped before the optimum.
- singular_cause: a random intercept at 0 is harmless; a slope or correlation is not.
- p_optimize / p_pipeline: the same test for both (Satterthwaite on REML fits; Wald for binomial), so a difference comes from the random structure. p_stored = our published value.
- Estimates have the pipeline's sign (predicted-higher level last). Terms with more than one df: only p.
- slope_optimize / slope_pipeline: by-participant slope of the focal effect in the final model.
- Limits: 20 minutes per fit in the function, 25 per comparison fit, 100 per analysis and arm.

## Found before the pilot (reading the code and examples/; the function was not changed)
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
