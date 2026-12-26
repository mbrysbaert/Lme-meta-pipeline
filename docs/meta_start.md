# Start of the meta-analysis of the JoC sample (written 25 Dec 2026)

Read this file instead of protocol.md and progress.md. No policy is set here; section 4 lists what the author decides first.

## 1. Input (complete and checked, groups A to E of the coding check)
- `results/meta_table_studies.csv`: one row per analysis (`id`) x `term` x `coefficient` x `analysis`. 156 papers with results
  (joc.215 is set aside, no data). It holds ALL terms of each model, not only the focal ones, and has no focal flag.
- `studies/<id>/spec.yaml`, `focal:`: the terms the paper is about, with `type` (main / interaction), `predicted` and,
  for 661 terms, `family`. 610 standard analyses have 1149 focal terms; 1134 match the table on `id` + `term`.
  The other 15 (joc.215, joc.483, joc.496, ...) must be looked at: different order of the factors, or no estimate.
- `docs/verdicts.tsv`: agreement with the paper (A, L, P, N, W). `results/varcomp.csv`: variance components.
- `docs/discussion_notes.md`: interim distributions of 78 papers and the author's points for the discussion.

## 2. Always
- `sample == "standard"` only; `authors` is a sensitivity analysis. Never count both.
- Primary effect size: C3 (protocol.md, Analysis). One `coefficient` and one `analysis` at a time: every effect is in the table
  for five coefficients and for the Gaussian and the route model (-1000/RT, binomial, clmm).
- Levels are coded so that the predicted-higher level is +0.5: for main effects r > 0 is the predicted direction.
  For interactions check what a positive sign means before pooling signed values.

## 3. Traps
- Terms with more than 1 df have R2 but no signed r: 903 of the 1134 matched focal terms have a C3 r.
- Dependence: papers have several experiments, terms, and often RT and accuracy of the same trials. Papers are the clusters
  (multilevel model or robust variance), or choose one effect per experiment.
- Confidence intervals of r are 15 to 125 times too wide for some terms close to zero, in 8 analyses (state.yaml, open question).
  Weights based on these intervals would be wrong. The p values are right. The author said: change nothing for the time being.
- Flagged analyses: half samples (joc375_e3_*), `random_start` = no item slopes, models without random slopes (run_info.json).
- Focal effects were tested because the authors expected them: averages describe published effects, not all effects.

- FOUND 26 Dec, corrects the point on the intervals: r and p can describe different differences. r is computed from cell means
  weighted by the numbers of trials, p tests the +-0.5 coefficient; in unbalanced designs these differ, and then not only the interval
  but r itself is off (joc62_e2_mt Current:Proportion r = .11, p = .97; joc62_e1_mt the same term r = .01, p < .001). The wide interval
  is the symptom (se x |r / b|), not an effect of t being near 0. Screen: scripts/adhoc/screen_r_vs_p.py, results/adhoc/r_vs_p_screen.csv:
  of the 903 focal effects with a signed C3, 37 (21 papers) are off by more than a factor 2, 9 by more than 5. Approximate: small samples
  are flagged too. Effects with more than 1 df were not screened. Nothing changed in results or in lme_eff_sizes; the author decides.

## 4. Questions for the author before the first model
1. The question: overall distribution (size, main effects against interactions, power, RT against -1000/RT, z-curve; his plan
   of 25 Dec) or pooled effects per `family` (Stroop-like, priming, ...)? The families are free text and need grouping first.
2. Signed r, or |r| / sqrt(R2) so that terms with more than 1 df can be used?
3. One effect per experiment, or all focal effects with a model for the dependence?
4. How to weight, given the intervals in section 3?
5. The registration is not submitted yet: report these analyses as descriptive / pilot, as its Part 1?

### Answers (author, 26 Dec, through his text of section 8 of the article: docs/section8_draft.md)
1. Overall distributions of the C values, main effects apart from interactions. Purely descriptive: the focus is the method, not theory.
2. |r| = sqrt(R2), terms with more than 1 df included. Route-specific models (not the Gaussian ones); Gaussian for continuous outcomes.
3. All focal effects. 4. No pooling, so no weights: quartiles. 5. Descriptive.
Second round (author, 26 Dec): power = power of each study, with its own N, for the median effect of its group, then the median (yes).
The 37 effects where r and p do not fit stay in. The function is called lme_eff_sizes. z-curve (author, 26 Dec): all focal
p values of the reanalysis, separate figures for main effects and interactions; done, results/meta/section8_zcurve.csv. Table 2: coefficients in rows, .25 / .50 / .75.
The N_80 of lme_eff_sizes (plan of 18 Dec) cannot be used: its floor of r = .10 puts 61% of the within interactions at that floor, and
it skips between x within interactions; N follows from the median r instead (end of section8_draft.md).
Confidence intervals: the author asked whether to include them in the csv files. Made results/meta/focal_effects_ci.csv (909 of 1143
effects have an interval for C3; the others are nearly all terms with more than 1 df). Not decided: intervals for terms with more than 1 df and
a correction for unbalanced designs, both changes of lme_eff_sizes.
Match of focal terms: by factors in any order, 1143 of 1149 (the 6 others are joc.215).

## 5. Finished
The closing steps of the coding check (appendix, decision log, counts of the registration) were done on 25 Dec.
