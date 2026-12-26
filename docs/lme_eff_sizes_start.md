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
