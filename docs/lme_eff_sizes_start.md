# Start of the work on lme_eff_sizes (written 26 Dec 2026)

Read this file instead of progress.md, protocol.md and the supplement. Goal: a next version (working name 2.1) of the author's R function
`R/lme_eff_sizes.R` (Version 2.0, 2573 lines, unchanged since 13 Dec). The author decides (section 5) before any code is written.

## 1. Never do this by accident
- DO NOT EDIT `R/lme_eff_sizes.R` ON MAIN. The checksum of that file is part of the cache key of every experiment (R/run_experiment.R, line 341):
  any change, even of a comment, makes the next analysis run refit all 637 analyses. Work in `R/dev/lme_eff_sizes_2.1.R`; the runner does not see it.
- All numbers of section 8 and the supplement come from Version 2.0. They stay as they are until the author decides on a rerun.
- No rerun, no data download without his yes. Data hosts are reached only from GitHub Actions.

## 2. Problem A: r and p can describe different differences (found with the JoC data)
- The header (lines 63-65) promises: e on the plane of the design's cells, "every cell weighted equally (so trial imbalance does not change e)".
- The code does this only for the cells of the TERM. In the main loop (about lines 865-883): `cell` = combinations of the term's own columns and margins;
  `cm()` averages X over the TRIALS in such a cell; `mu <- cm(X beta)`; `e <- mu' Q mu`. The other factors of the design are thus averaged by their numbers of
  trials. When they are not balanced over the levels of the term, their effects leak into e, r, d and C1-C4_100.
- p tests the +-0.5 coefficient (lines 1273-1295), i.e. equal weights of the design's cells. So r and p differ.
- The interval is the visible symptom: se_r = se_b * |r / b| * (1 - r^2) (line 1330 and further). With r inflated by leakage and b near 0 the interval explodes,
  up to [-1, 1]. The same idea is in `.es2_pair` (pairwise and simple effects, `cm` at line 479) and in the binomial simulation (`.es2_binsim`): check both.
- To verify first with a small simulation; the cause was derived from the code and from the stored results, not yet proven on a refitted model.
- Size in JoC: results/adhoc/r_vs_p_screen.csv (made by scripts/adhoc/screen_r_vs_p.py). Of 903 focal effects with a signed C3 (Gaussian), 37 (21 papers) are off by more
  than a factor 2, 9 by more than 5. The screen is approximate: small samples are flagged too.
- Test cases: joc62_e2_mt Current:Proportion (r = .11, p = .97), joc62_e1_mt the same term (r = .01, p < .001), joc501_e2 Group (r = .07, p = .93, 511 people; Knowledge
  not balanced over Group), joc59_e1_liking CSType:Contingency, joc143_offline_rt Congruency:PrevCongruency.
- Possible repair: mu on the full design grid with equal weights for the cells of the other factors (estimated marginal means), then Q as now; the same weights for the
  participants' and items' parts (T, W, T3) so that numerator and denominator agree. To settle: incomplete designs (empty cells: equal weights cannot be estimated),
  covariates, C1 and C2 (a trial-level share may keep trial weights), and balanced designs, where the results must not change at all.

## 3. Problem B: no confidence interval for terms with more than 1 df
- 231 of the 1143 focal effects (116 main, 115 interactions) have R2 but no interval, so they cannot enter a meta-analysis or forest plot with weights.
- Possible: interval for R2 from the noncentral F distribution (or chi-square), with the denominator df of the Satterthwaite test and the uncertainty of the variance pools
  as in the Wald intervals now; check against a parametric bootstrap. An interval for sqrt(R2) cannot go below 0: say so in the output.

## 4. Smaller points seen in the JoC analyses (optional)
- Planning: the safeguard r has a floor of .10, so N_80 is about 780 for 61% of the within interactions; and interactions between x within are skipped (line 1520, `mixed`).
- `clmm`: 3 focal effects (joc73_e1_expect, joc73_e2_expect, joc393_e1) got no p value: no standard error returned, no message.
- |r| = sqrt(R2) is too large in small samples (noise of about 1/N in r2/(1-r2) for C4); perhaps an adjusted value beside it, as omega squared beside eta squared.
- C4 when the slope variance is estimated as 0 (15% of the main effects, 22% of the interactions with C4): C4 is then too high; flagged only in the notes.

## 5. Questions for the author, each with a recommendation, BEFORE coding
1. Problem A: equal weights for all cells of the design (recommended: as the header says and as p tests), or keep trial weights and test that weighted contrast instead?
2. For all coefficients, or C1 and C2 with trial weights? (recommended: all the same, so that one effect has one e)
3. Which points of section 4 are included? (recommended: the interval for more df and a warning for the clmm; the others later)
4. Name: 2.1, and is there a master copy of the function outside this repository that must be kept in step (the version that goes with the article)?
5. After the tests: rerun the JoC sample or not? A rerun changes numbers in section 8, the supplement and the registration. If yes, once, together with joc.215 and any
   change of the RT outlier rule (state.yaml, later). Otherwise the article says that the numbers were computed with 2.0.

## 6. Way of working
- R runs in GitHub Actions and, for tests, in the R environment of the compute tool (lme4, lmerTest and ordinal may have to be added). `examples/` has two small data sets
  (toy, sim_2x2: rt, accuracy, rating) with stored results of 2.0. The fitted models of JoC are not in the repository, only the result objects (studies/*/es_*.rds).
- Tests, in this order: (1) balanced data: 2.1 must give the numbers of 2.0; (2) simulated unbalanced data with known effects: 2.0 leaks, 2.1 does not, r and p agree;
  coverage of the intervals; (3) the three routes (Gaussian, binomial, clmm); (4) within, between and mixed terms; (5) after his yes, the test cases of section 2 by a separate workflow.
- Keep the function's style: base R, helpers `.es2_*`, changes listed in the header, arguments unchanged. Save tests as scripts in `R/dev/`.
- Write each decision in this file, push after each step (`scripts/close.sh "message" --model "..."`), do not schedule check-ins.

## 7. After a rerun (only if decided): order of the scripts
meta_focal_table.py, adhoc/screen_r_vs_p.py, meta_focal_table.py again (it reads the screen), zcurve_focal.R, zcurve_robustness.R, power_vs_zcurve.py, zcurve_figures.py,
route_vs_gaussian.py, registration_values.py, audit_extras.py, prisma_figure.py, figure13.py, audit_report.py. Numbers inside running text (section8_draft.md,
audit_template.md, registration) must be changed by hand.

## 8. Results and decisions
### 26 Dec 2026: problem A confirmed by simulation (R/dev/sim_problem_A.R, Version 2.0 unchanged, simulated data only)
2 x 2 within participants, 30 participants, 96 trials each, 200 data sets per condition; term A. "Difference" = the difference between the levels of A that 2.0 uses for e.

| condition | true A | mean coefficient | mean difference in 2.0 | p < .05 | median abs. C4 r in 2.0 | same with equal weights | median CI width |
|---|---|---|---|---|---|---|---|
| balanced, B = 50 | 0 | 0.5 | 0.5 | 7.5% | .13 | .13 | 0.70 |
| 25 against 23 trials, B = 50 | 0 | -0.7 | 1.4 | 4.5% | .12 | .12 | 0.61 (32% of the intervals are wider than 1) |
| 3:1, B = 50 | 0 | -0.4 | 24.9 | 4% | .61 | .14 | 1.42 (76% of the intervals are wider than 1) |
| 3:1, B = -50 | 25 | 24.7 | -0.3 | 96.5% | .12 | .59 | 0.14 |
| 3:1, B = 0 | 25 | 25.5 | 25.4 | 99% | .63 | .62 | 0.41 |

- The leak is (effect of B) x (difference in the share of B2 between the levels of A): 50 x .5 = 25. It creates an r (row 3) and it can hide one (row 4). No leak without an effect of B (row 5).
- r keeps the sign of the coefficient, so the leaked r has a random sign when the coefficient is near 0.
- The intervals are wrong, not only wide: in row 3, 20% exclude 0 while p < .05 in 4%. A slight imbalance (error trials removed) is enough to make single intervals explode.
- Balanced: difference = coefficient, and equal weights give the r of 2.0 (largest deviation 2e-12).
- One data set each: also a between-participants term, the binomial route (.es2_binsim) and clmm leak.
- NEW, not in section 2: in the pairwise comparisons (.es2_pair) the P VALUE leaks too. The contrast L is made of the trial-weighted cell means, so r and p agree with each
  other but both describe the weighted difference: A without effect, level 3 - level 1: r = .72, p = 1e-12; test with equal weights p = .84. The same code makes the simple effects
  (they can leak only when the design has a third factor). The p values of pairwise comparisons in unbalanced designs would therefore change in 2.1, those of the terms not.
- Small side effect: the participants' variation W is also too large (119 to 134 against 105 when balanced), because their slopes for B leak in.

### Decisions of the author
26 Dec 2026, answers to section 5:
1. Equal weights for all cells of the design. With empty cells: the calculation of 2.0 and a warning. The p values of pairwise comparisons and simple effects follow the equal weights too.
2. The same weights for all coefficients (C1-C4_100), for the variance pools and for the trial noise: one effect has one e.
3. All points of sections 3 and 4 are included: interval for terms with more than 1 df, warning for clmm without standard errors, planning, small-sample points for C4.
4. Name 2.1. There is no master copy outside this repository.
5. JoC sample: one rerun, later, together with joc.215 (not before 15 January 2027) and any change of the RT outlier rule. Nothing is rerun now.

### 26 Dec 2026: version 2.1 written and tested (R/dev/lme_eff_sizes_2.1.R)
R/lme_eff_sizes.R is unchanged (md5 300f83f48b7d95730fdb96d73a81c1dd). Only simulated data and the example sets were used; no article was reanalysed. 2.1 has not been
tried on real JoC data: that is test 5 of section 6 and needs his yes.

Tests (run from the root; output in R/dev/out/):
- `test_balanced.R`: 17 designs (Gaussian, binomial on both scales, clmm; within, between, mixed; counterbalanced lists; also single-factor designs with unequal numbers).
  All numbers equal to 2.0, largest deviation 1.4e-12.
- `test_unbalanced.R`: difference behind r = coefficient that p tests, also with covariates; p of pairwise comparisons and simple effects = test with equal weights.
  Simulation with known effects, 200 data sets per condition (coverage of the 95% interval, median width):
  3:1, A = 0, B = 50: 2.0 82%, 1.53; 2.1 93%, 0.70. A = 25, B = -50: 2.0 4%; 2.1 94%. A = 25, B = 50: 2.0 16%; 2.1 96%.
  Binomial A = 0: 2.0 79%, 1.66; 2.1 98%, 0.65; A = .5: 2.0 2%; 2.1 94%. Between participants A = 40: 2.0 19%; 2.1 94%.
- `sim_multidf_ci.R`: interval for R2, 300 data sets in each of 12 conditions: coverage 96-100% (slightly wide). `test_multidf_boot.R`: upper limits as in the bootstrap; the lower limits
  of the bootstrap are higher and never 0, because R2 of simulated data is itself too high. The default interval is the better one here (said in the output).
- `test_extras.R`: planning of mixed interactions (N for 80%: simulated power .82), models without standard errors, empty cells, flag, reports.
- `test_examples.R`: the unchanged runner works with 2.1. The results stored in examples/sim_2x2 are older than the present exclusion rule (n = 1604 and 1776, now 1546 and 1920).

Choices made while coding (tell the author if one must change):
- Noise of an equally weighted cell mean: s2 * sum(1/n) / J^2 over the J design cells of a participant. A participant who misses a design cell: mean corrected for the average difference.
- Covariates are held at their mean, so a covariate that differs between conditions no longer leaks into r.
- The interval for R2 is in ci_low / ci_high (as with the bootstrap) and always contains the printed R2. It is an interval for R2, not for sqrt(R2).
- New columns R2_adj, r_adj (e reduced by e / F) and flag. r and R2 themselves are not changed, and the intervals belong to them.
- Planning: the floor of .10 (argument sesoi) was NOT changed; r_bound gives the safeguard before the floor, and the note says that N then holds for any effect of that size.

Errors of 2.0 repaired on the way:
- clmm with a single predictor: p and interval were lost (a matrix became a number). This explains exactly the 3 effects without p: joc73_e1_expect, joc73_e2_expect, joc393_e1.
- Uncorrelated slopes (||) with more items than participants: "subscript out of bounds". The runner avoids it (items first in the formula): no stored result is affected.

### 26 Dec 2026: further decisions of the author ("yes to all") and their result
A. Empty cells: equal weights from the model when it can estimate all its coefficients; 2.0 with a warning only otherwise. Done: true effect 0, p = .81: 2.0 r = -.55 [-1, 1], 2.1 -.04 [-.38, .29].
   In the binomial route the other factors are then held at their average on the log-odds scale.
B. Method of moments (model without by-participant slope): effects of other factors no longer count as trial noise. True W = 100, effect of B 0 / 100 / 200 ms: 2.0 gave 109 / 57 / 3, 2.1 gives 108 / 108 / 108.
C. Binomial, probability scale: the effect of another between-participants factor no longer enters the pools. r of G with an effect of K of 0 / 1.5 / 3: 2.0 .25 / .20 / .12, 2.1 .25 / .29 / .30.
D. Binomial, probability scale: interval from the standard error of the difference in proportions. Null effects with an interval wider than 1: 14% -> 0% (balanced), 79% -> 0% (3:1).
   r then has the sign of the difference in proportions; a note appears when the log-odds coefficient has the other sign.
B, C and D change results of balanced designs; everything else in balanced designs is still equal to 2.0 (test_balanced.R).
E. Trial on the test cases of section 2 allowed: workflow trial_2_1.yml, output in results/adhoc/trial_2_1/. Nothing in studies/ is changed.

### 26 Dec 2026: trial on the five test cases (results/adhoc/trial_2_1/<study>/terms.csv, workflow trial_2_1.yml)
2.0 reproduces the stored r (largest difference 3e-6); no p of a term changes; no interval wider than 1 is left. C3, Gaussian, 2.0 -> 2.1:
joc62_e2_mt Current:Proportion .11 [-1, 1] -> .00 [-.03, .03] (p .97); joc62_e1_mt the same term .01 -> .04 [.02, .07] (p < .001; C4 .13 -> .43); joc501_e2 Group .07 [-1, 1] -> .00 [-.09, .10];
joc59_e1_liking CSType:Contingency -.01 [-1, 1] -> .00 [-.09, .09]; joc143_offline_rt Congruency:PrevCongruency .00 [-.39, .39] -> .00 [-.02, .02].
The work on 2.1 is finished. Report for the author (Claude doc): https://claude.ai/artifact/GRkN7gFDfgosQcZdtzuMdz

### At the rerun (one time; decision 5)
1. Copy R/dev/lme_eff_sizes_2.1.R over R/lme_eff_sizes.R (this makes all analyses rerun). 2. R/run_experiment.R writes lme_eff_sizes = "Version 2.0" in run_info.json: change to 2.1.
3. New columns in effect_sizes (R2_adj, r_adj, flag) and intervals for R2 in ci_low / ci_high of terms with more than 1 df (r is NA there): check that the scripts of section 7 do not take them for intervals of r.
4. Then section 7.

### 26 Dec 2026: floor of the planning (decision of the author)
The floor (argument sesoi) stays r = .10, also for interactions. Reason: the crud factor. Correlations of exactly zero are rare, even between unrelated variables, so .10 is a fence.
A lower value needs good theoretical reasons to expect a low correlation that cannot be raised by making the variables more reliable. No change in the code.
Practical reason (author): hardly anybody tests the 780 participants needed for r = .10, so a floor of .05 (about 4 x 780) would make no difference. Large differences between people are
better avoided by making the variable within participants; if that is impossible, one needs very good reasons to study such a small effect.

### 27 Dec 2026: review of version 2.2.1 (made by another agent from 2.1; R/dev/review_2.2.1/)
Point estimates, p and Wald intervals are identical to 2.1 (3 models). Verdict per change:
- AGREE: JSON of the expert report was invalid without items ("n_items":{"":}); the bootstrap reported all refits as failed when the first term has more than 1 df. Both were errors in 2.1 and are repaired.
- NOT AS IT IS: flag "participants' variation imprecise" for C4 (nu < 5). It would mark 49% of the 1872 within-participant terms of the stored JoC results. Simulation (6000 data sets): flagged terms
  have hardly a too high C4 (Gaussian .614, true .607; binomial .568, true .550). Reason: the pool W + K4 is well estimated also when W alone is not. More reason for C4_100 in the binomial route (.694, true .658).
- NOT AS IT IS: r left out (NA) when other factors leak (empty cells, model not estimable). Good idea, but the criterion is relative to the effect itself: with the same design r of A was left out in
  97 / 90 / 65 / 29% of the data sets when the true effect of A was 0 / 20 / 60 / 150. In a meta-analysis that removes small effects selectively. The rule must depend on the design only.
- DISAGREE: more advice to bootstrap (binomial, clmm, flagged terms). The bootstrap does not exist for clmm. Coverage of C4 (150 data sets, 99 refits; default / bootstrap): Gaussian, null .92 / .93; Gaussian,
  effect .95 / .93; binomial, null .92 / .88. The low coverage is not a matter of the binomial route but of small N.
BETTER: the interval itself. It is symmetric around r, so it excludes 0 when z / (1 - r^2) > 1.96, more often than p < .05. Computed for t = r / sqrt(1 - r^2), with the df of the test, and converted back to r:
coverage of C4 95-97% in all 12 conditions (now 87-96%), about the same width (sim_flag_interval.R). Not yet tested: C3, items, method of moments, pairwise comparisons.
### OPEN (author): make version 2.3 = 2.2.1 with (1) the two repairs, (2) the interval on the t scale, (3) flag only for variance 0 (and C4_100), (4) design-based rule for empty cells, (5) no advice to bootstrap
for clmm, binomial or flagged terms as such? (2) changes the intervals (not r or p) of all effects, also in balanced designs.

### 27 Dec 2026: decisions of the author on 2.3
OK to all five points above. The JoC rerun is NOT done yet: evidence is collected before one final run, which also waits for the missing data set (joc.215; server not to be tried before 15 January 2027).
R/dev/lme_eff_sizes_2.3.R replaces 2.1 as the working version. Tests: R/dev/test_2.3.R (exact), R/dev/sim_2.3.R (coverage).

### 27 Dec 2026: version 2.3 tested
- test_2.3.R: r, R2, d and p equal to 2.1 in 17 designs (largest difference 0); none of 307 intervals excludes 0 while p > .05; with empty cells r is left out in all or in none of the data sets, whatever the effect.
- sim_2.3.R (8 designs with and without an effect, 400 data sets each, same fits): coverage of the 95% intervals 2.1: 88-96%; 2.3: 93-98%, except models WITHOUT a by-participant slope (91-93%).
  Widths are about the same. The planning (safeguard r) uses the same scale.
- C4_100 needs no flag of its own: coverage 95 and 97% with 20 trials per condition and 80 participants. The flag for an estimate of 0 stays, for C4 and C4_100.
- OPEN (author): models without a by-participant slope: p itself is too small (p < .05 in 10% of the null effects), and the interval follows p. The interval could include the participants' variation that is
  estimated by the method of moments; it would then be wider than p suggests. Not done.
- At the rerun: copy lme_eff_sizes_2.3.R (not 2.1) over R/lme_eff_sizes.R and write "Version 2.3" in R/run_experiment.R. New column df.

### 27 Dec 2026: 2.3, models without a random slope (decision of the author: widen the interval, with a note)
- The variation estimated by the method of moments (participants, items) is added to the standard error of the interval of r and R2, with the df of the participants and items (column ci_df). r and p do not change.
  A note says that p is too small and that the interval is to be trusted more. The planning (safeguard r) uses the wider interval. If the estimate is 0 only the df change. Not possible for clmm and log-odds.
- sim_2.3_noslope.R (9 designs without slopes, 400 data sets each, with and without an effect): coverage 2.1 72-97%, 2.3 91-100%. Null effects: p < .05 in 4-27% of the data sets; the interval excludes 0 in 0-7%.
  Lowest coverage (91-93%): participants AND items without slopes, because the items' variation is only added when it exceeds twice its standard error.
- Repaired: a binomial effect of exactly 0 (equal numbers correct) stopped the function (also in 2.1).
- For the final run: 766 of the 1872 within-participant terms in JoC have no by-participant slope. Their p values are too small; analyses that use p (share of significant effects, z-curve) are affected. Author to decide how to treat them.

### 27 Dec 2026: column p_ci, documents
- Column p_ci: the p value of the wider standard error (= p when the slopes are in the model). Simulated null effects: p_ci < .05 in 2-10%.
- Exact count for the FOCAL effects (primary models): 1106 within participants, 395 without a by-participant slope, estimated variation > 0 for 151, of which 86 with p < .05. (The 766 of 1872 above are all terms of the Gaussian models.)
- Registration (Parts 1, 4, 5, 6, 7), protocol.md and the report on the function updated. **The final run: docs/final_run_start.md** (replaces "At the rerun" above).
