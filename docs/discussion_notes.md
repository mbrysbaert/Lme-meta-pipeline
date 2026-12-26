# Notes for the discussion of the final results

Points raised with the author on 18 Dec 2026 (interim data: 78 articles, 293 analyses),
to be revisited with the final numbers. Numbers below are interim; recompute at the end.

## 1. Interim distribution (Gaussian; r = sqrt(R2); file results/interim_summary_r.csv)

| coefficient | main: N art / k / q25 / q50 / q75 | interaction: N art / k / q25 / q50 / q75 |
|---|---|---|
| C1 | 74 / 335 / .017 / .039 / .086 | 58 / 195 / .007 / .017 / .033 |
| C2 | 73 / 324 / .018 / .043 / .085 | 57 / 193 / .008 / .019 / .037 |
| C3 | 74 / 335 / .048 / .101 / .236 | 58 / 195 / .018 / .046 / .083 |
| C4 | 70 / 315 / .159 / .350 / .583 | 48 / 145 / .082 / .152 / .261 |
| C4_100 | 54 / 223 / .172 / .372 / .592 | 23 / 71 / .082 / .146 / .289 |

Route models give nearly the same C1-C3 medians; C4 main higher (.40). Interaction medians are
about 40-50% of main-effect medians.

## 2. Why interactions are about half the main effect

- With +-0.5 coding a two-way interaction predictor has SD 0.25 vs 0.5 for a main effect: equal b
  gives half the r. But the ratio r_int/r_main = |s1 - s2| / |s1 + s2| (s = simple effects)
  depends on the pattern: attenuation to half .33; to a third .50; knockout 1; crossover: main 0.
- Author's rule of thumb (power planning): a knockout interaction is about half the size of the
  effect *tested on its own* (the simple effect), hence about 4x the observations. Correct; within
  one 2x2 a knockout interaction equals its own main effect in r. The interim medians (ratio
  ~.46 C3, ~.43 C4) fit the rule if main effects here are mostly "full-strength" effects.
- Not paired within experiments; 3-way interactions (SD .125) and contr.sum factors mixed in.
  Author did not want the pattern-coded check (18 Dec).

## 3. Within x within vs within x between interactions (file results/interim_by_design_r.csv)

- C3 hardly differs by design (interaction medians .044 all-within, .052 mixed).
- C4/C3 ratio per effect: 4.35 all-within interactions, 2.20 mixed interactions, 2.72 within main
  effects. C4's denominator is the participants' spread in that term's slope: small and noisy for
  within x within interactions (C4 inflated), larger for the within part of a mixed interaction.
  A single C3 -> C4 multiplier is therefore design dependent. Mixed group small (13 articles, 22
  effects with C4); between-only terms almost absent (C4 undefined there).

## 4. Translating to participants (80% / 90% power, two-sided alpha .05)

- C4 pairs with d_z = r / sqrt(1 - r^2); paired formula N = ((z_a + z_b) / d_z)^2:
  median main C4 .35 -> d_z .37 -> N ~60 / ~80; median interaction C4 .15 -> N ~350 / ~470
  (at the original studies' trial counts; C4_100 is the cleaner planning basis).
- C3 pairs with d_av = 2r / sqrt(1 - r^2); between-participants total N ~ (z_a + z_b)^2 (1 - r^2) / r^2:
  main median .101 -> ~770 / ~1,030; main q75 .236 -> ~130 / ~180; interaction median .046 ->
  ~3,600 / ~4,900; interaction q75 .083 -> ~1,130 / ~1,500. Upper bound for one observation per
  participant per condition.
- Final version: use lme_eff_sizes' own N_80 / N_90 (and Nnew_within / Nnew_between) per effect,
  summarised by main/interaction and design, instead of these approximations.

## 5. Within x between interaction: "between in structure, within in error"

- It compares independent groups on each participant's within-effect score (F1 error term
  within groups): sample splitting as in a between design, but stable level differences cancel.
- lme_eff_sizes new-factor columns (knockout): new within factor ~2x the N of the original within
  effect; new between factor ~4x (e.g. joc.307: 780 / 1,560 / 3,110). With the medians: within x
  within ~120, within x between ~240, full 2x2 between ~3,000.
- How close it comes to a between design depends on individual differences in the effect relative
  to differences in overall level; more trials only reduce the trial-noise part.
- Author's earlier rule: the within x between interaction needs the same N as the between main
  effect. Correct in form (both are two-group tests on one score per participant, same formula):
  equal N for equal standardised effects (group difference in levels / SD of levels vs group
  difference in effects / SD of effect scores, i.e. d vs d_z). Whether they are similar in
  practice is an empirical question the final C3/C4 data can answer.

## 6. Why C2 is hardly larger than C1 (results/varcomp.csv, 293 Gaussian fits)

- Trial noise dominates at the trial level: median residual share .77 (IQR .68-.88); participant
  intercepts .145 (.05-.24; ~.23 for RT analyses, ~.07 for the others); participant slopes .01;
  items ~0. Removing the intercepts raises r by about sqrt(1/(1-.145)) = 1.08, which is what
  C2/C1 shows (main .043/.039, interaction .019/.017, both ~1.10).
- After averaging over trials (cell means) the trial noise shrinks with the number of trials and
  the intercepts become the main noise: hence the small C1 -> C2 step but the large C3 -> C4 step
  (C4/C3 ~3.5 at the medians). Intercepts matter for designs that compare participants (C3), not
  for trial-level noise.

## 7. The power of averaging (C4 vs C4_100)

- Interim medians: C4_100 barely differs from C4 (main .372 vs .350; interaction .146 vs .152;
  sets not identical). Suggests many studies already average out most trial noise, after which
  the participants' true variation in the effect (slope variance) is the ceiling that only more
  participants address. Final analysis: C4 vs C4_100 per effect against the original trials per
  condition (author's point: averaging is relied on but rarely taken into account; the reason
  C4_100 was proposed).

## 8. An error in shared data that changes a reported effect: joc.448 Exp 3 (25 Dec 2026)

Way of reporting (proposed by Claude at the author's request):
- Verdict stays "Agrees": it concerns the effects we analyse, here the congruency effect in RT, which does not depend on the error. The accuracy effect was not among our analyses, so it is not counted as a disagreement.
- The facts are in the appendix line of the paper (docs/verdicts.tsv). In the article one neutral sentence, without judging the paper as a whole, for instance:
  "Reanalysis also brought a scoring error to light: in one experiment (joc.448, Exp 3) the shared data file has the wrong answer key for three words in one block. With the correct key the reported interaction in accuracy is no longer present (OR = 0.99 instead of 1.88), whereas the interaction in reaction times is unaffected."
- The point for the discussion: such errors can be found only because the authors shared trial-level data; it is an argument for sharing, not against these authors.
- Say "shared file": we cannot see whether the experiment program had the same error, but the paper's statistic is reproduced with the wrong key.
Evidence: 350 trials (EHEMALS, EINST, EINSTMALS, block B). Time position x side in accuracy, 113 people, 40 words, 8760 trials (paper 8751), random intercepts, without the paper's covariates: key of the file OR = 1.907, z = 15.37 (paper 1.879, 15.26);
right key OR = 0.992, z = -0.21; key of the file without the 3 words OR = 0.979, z = -0.43. Script and log: check_codes12, check_codes13.

## 9. Why the expected replication rate of interactions is .74 although their power is low (author's question, 26 Dec 2026)

- Power is an average over all interactions tested, the ERR only over the 44% that were significant. Power differs much between interactions, and
  significance selects the well-powered ones. Without differences in power the ERR would equal the mean power (about .42).
- 219 interactions (1 df, C4, not purely between): estimated power < .20 for 47%, .20-.80 for 25%, >= .80 for 28%; mean .42, median .24.
  Significant ones (101): median C4 .42, median N 74; not significant (118): .08, N 66. So it is the size of the effect, not N, that differs.
  The spread of these estimates is too large, because they contain chance.
- All 196 significant interactions: 57% p < .001, 17% p .001-.01, 26% p .01-.05 (main effects, 457: 76%, 12%, 12%).
- Conclusion for the article: the problem of underpowered interactions here is mainly missed or undecided effects, less false significant ones.
  This does not support "the replication crisis is primarily an interaction replication crisis" as strongly as the text says.
- ERR = exact replication: same N, trials, population; the .74 is an average (interval .63 to .86) and is too high for p just below .05.
Sentence (author: yes, 26 Dec; in section8_draft.md, and the sentence on the replication crisis softened): "The expected replication rate is higher than the power, because it concerns only the significant
effects, which tend to be the large ones: 57% of the significant interactions had p < .001. Low power for interactions therefore mainly means that
many of them are missed, rather than that the significant ones do not replicate."

## 10. Do authors test more participants when the interaction matters? (author's question, 26 Dec 2026; scripts/adhoc/n_interactions.py)

- Median N 59 in 219 experiments with a focal interaction, 39.5 in 124 with main effects only: ratio 1.49, 95% CI [1.05, 2.27] (bootstrap over
  articles). Focal terms all within participants: 48 against 36.5, ratio 1.32 [0.92, 1.96]. The 18 articles with both kinds: ratio 1.52 [1.26, 1.85].
- Trials per condition are halved: 35 for within interactions, 75 for within main effects.
- Needed for a median effect: 230 against 37 participants, a factor 6. 4% of the experiments with a within interaction have N >= 230.
- Limits: association, not intention; whether an interaction mattered more to the authors than the main effects is not coded.

## 11. The message (author, 26 Dec 2026)

- The author no longer sees evidence for "low-power interactions fail to replicate". Alternative: without attention to power an interaction is likely to be missed;
  this supposes that the authors wanted to find it, which may not always hold.
- Check: focal interactions by the `predicted` text of the specs. 419 of 449 have an expected pattern (some only "depends on"); 46% of these are significant.
  30 are coded as no interaction or no direction expected; 10% significant. So most were expected, and more than half of those were not found. Whether an
  interaction was the main point of the paper is not coded, and our specs list hypothesised effects only.
- Other journals: paused. If continued, perhaps first the Psychonomic Society journals (CR:PI, APP, M&C, PBR); Journal of Vision no longer.
