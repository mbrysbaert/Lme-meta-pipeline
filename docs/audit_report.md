# Part A. Audit of the Journal of Cognition, 2018–2026

*Supplementary materials to Section 8 of the article on `lme_eff_sizes`. Part A describes the audit and its results. Part B, which follows, is the registration of the project, with the decision log, the list of all 472 articles and the table of corrections.*

## A1. Purpose

The audit calibrates the coefficients of `lme_eff_sizes`: how large are C1, C2, C3, C4 and C4_100 in typical experiments of cognitive psychology? All eligible experiments of one journal were reanalysed from the shared trial-level data, with the same rules for every experiment. The audit is descriptive. It was not preregistered: the rules were written down in a protocol, and some were changed after results had been seen. Every change is in the decision log of Part B, with the date and the reason.

## A2. Selection of the articles

All 472 articles that the Journal of Cognition published between 2018 and the end of September 2026 were considered. Each article passed nine steps in a fixed order and was counted under the first step it failed (Figure A1).

![](../results/meta/prisma_flow.png)

*Figure A1. Flow of the articles through the nine steps. The numbers on the left are the articles left after each step.*

1. **Report of new experiments.** Reviews, tutorials, commentaries, databases, simulations and reanalyses of published data were left out (135 articles).
2. **Categorical variable.** At least one study compares conditions or groups. Purely correlational, psychometric or qualitative studies were left out (36).
3. **Repeated observations.** Each participant gives several observations, so that differences between participants can be separated from noise (5 left out).
4. **Link to shared data.** Articles without shared data, or with data on request only, were left out (16). Authors were not contacted.
5. **Open access to the data.** The files could not be reached (15) or required a request form or licence (10).
6. **Data per trial.** Only means per participant or condition were shared (45).
7. **Usable files.** The files could not be read or could not be matched to the design (15).
8. **No duplicates.** Data already used for another article would be left out; this did not happen.
9. **Focal effect that can be analysed.** The main claim concerned a continuous variable (23) or could not be tested on single trials, for instance because it was about model parameters or reliability (15).

This left 157 articles, a third of all articles and 56% of the 280 articles with a link to data. One of them (joc.215) is still waiting, because the server with its data could not be reached. The results are based on the other 156. Part B lists every article with the decision and its reason.

*Table 1. Articles by year of publication.*

| Year | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | All |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Published | 42 | 36 | 42 | 65 | 44 | 63 | 74 | 55 | 51 | 472 |
| Included | 12 | 13 | 8 | 14 | 16 | 20 | 23 | 24 | 27 | 157 |

## A3. Coding of the experiments

For each experiment, a specification file states which columns hold the participants, the items, the factors and the outcome, which trials are used, and which effects are focal. **Focal effects** are all effects that the authors hypothesised, main effects as well as interactions. Two-level factors are coded −0.5 and +0.5, with +0.5 for the level predicted to be higher; factors with more levels have sum contrasts. Effects of continuous predictors were not included.

The screening of the articles, the coding of the experiments and the comparison with the articles were done by an AI assistant (Claude, Anthropic). The author set the rules and decided in cases of doubt. The coding was not repeated by a second, independent coder.

**Coding check.** When the coding was complete, it was checked. Thirty articles were examined one by one, because the results disagreed with the article (20) or because all effects were null results (10). Scripts screened all other articles for missing experiments, wrong numbers of participants, reversed columns and wrong item codes. In 23 of the 157 articles the analyses were changed: errors were corrected, or missing experiments, effects or sensitivity analyses were added. All changes are listed in Part B. Because disagreements were checked more closely than agreements, the check can only have raised the agreement in Table 17.

## A4. Preparation of the data

The same exclusion rules were used for every experiment; additional exclusions by the authors were not applied.

- **Accuracy as outcome:** no participants or trials were excluded.
- **Response time as outcome, participants:** participants were excluded if their accuracy did not exceed chance plus 40% of the distance to perfect performance (70% with two response options, 60% with three, 55% with four). No response-time analysis was run if the median participant did not exceed chance plus 50% of this distance.
- **Response time as outcome, trials:** errors were removed, as were response times below 200 ms or one sixth of the median correct response time (whichever is larger), and above 3,000 ms or 2.5 times this median (whichever is larger). The lower limit was 100 ms in the few tasks in which the response was known before the stimulus.
- **Authors' samples:** if the authors had excluded more than 20% of the participants and their selection could be rebuilt, the analysis was repeated on their sample. This is a sensitivity analysis (A13) and is not part of the other results.

## A5. Models

The fixed part of each model is the full design of the experiment. The random part starts with intercepts for participants and items and with slopes for all effects that vary within them. If the model does not converge or is singular, it is simplified in a fixed order: first the correlations between random effects are dropped, then the slopes over items, then the slopes over participants, those of the focal effects last. A slope is only included if the data can identify it. Of the 608 analyses, 317 have items as a random factor; in the others, the data have no items or do not identify them.

Every outcome was analysed with a Gaussian model (`lmer`). Three types of outcome also had a model suited to the scale: −1000/RT for response times (`lmer`), a binomial model for accuracy (`glmer`) and a cumulative link model for ratings (`clmm`, random intercepts only). **The results below are based on these route-specific models**, and on the Gaussian model for continuous scores. The two are compared in A12. One analysis of ratings (joc.499) has only a Gaussian model, because the ordinal model did not converge.

Of the 608 Gaussian models, 589 converged without a singular fit; of the 515 route-specific models for response times and accuracy, 499 did. For the others, the last model of the sequence was kept. The analyses were run with R 4.6.2, lme4 2.1.0, lmerTest 3.2.1, ordinal 2026.7.26 and `lme_eff_sizes` Version 2.0.

## A6. Sample

The 156 articles contain 343 analysed experiments (1 to 8 per article, median 2) with a median of 51 participants (middle 50%: 30 to 92; range 10 to 750). An experiment can have several outcomes, for instance response times and accuracy, which gives 608 analyses. Together they contain 1,143 focal effects: 694 main effects from 146 articles and 449 interactions from 117 articles. Of the interactions, 380 are two-way, 59 three-way and 10 four-way. An article contributes 1 to 34 effects (median 6).

*Table 2. Analyses and focal effects by type of outcome.*

| Outcome | Analyses | Main effects | Interactions |
|:---|---:|---:|---:|
| Response time | 258 | 287 | 210 |
| Accuracy | 257 | 312 | 173 |
| Continuous score | 71 | 74 | 51 |
| Rating | 22 | 21 | 15 |
| All | 608 | 694 | 449 |

## A7. Distribution of the coefficients

All coefficients are expressed as |r| = √R², so that effects with more than one degree of freedom can be included (116 main effects and 115 interactions). Effects are not weighted.

![](../results/meta/figure13_r_distributions.png)

*Figure A2 (= Figure 13 of the article). Distributions of |r|. Markers: medians; thick bars: middle 50%.*

*Table 3 (= Table 2 of the article). Quartiles of |r|.*

| Coefficient | Articles | Experiments | Effects | .25 | .50 | .75 |
|:---|---:|---:|---:|---:|---:|---:|
| **Main effects** | | | | | | |
| C1 | 146 | 319 | 694 | .024 | .054 | .120 |
| C2 | 142 | 311 | 663 | .026 | .059 | .135 |
| C3 | 146 | 319 | 694 | .054 | .131 | .285 |
| C4 | 127 | 267 | 525 | .224 | .430 | .684 |
| C4_100 | 101 | 208 | 392 | .248 | .454 | .691 |
| **Interaction effects** | | | | | | |
| C1 | 117 | 219 | 449 | .008 | .021 | .047 |
| C2 | 116 | 217 | 443 | .010 | .024 | .054 |
| C3 | 117 | 219 | 449 | .017 | .048 | .099 |
| C4 | 87 | 152 | 292 | .087 | .200 | .361 |
| C4_100 | 46 | 75 | 139 | .089 | .210 | .425 |

The rows do not contain the same effects. C2, C4 and C4_100 do not exist for effects purely between participants, C4 is missing if the variation of the effect over participants or items is not known, and C4_100 also if there are too few observations (A9). In effects with a C4, the variation over participants was estimated outside the model for 23% of the main effects and 36% of the interactions, because the slope had been dropped. This estimate was zero for 15% and 22%, which makes C4 somewhat too high there.

*Table 4. Quartiles of |r| by design. “Between × within” are interactions of a variable between and a variable within participants. Interactions purely between participants come from only two articles.*

| Effect | Coefficient | Articles | Effects | .25 | .50 | .75 |
|:---|:---|---:|---:|---:|---:|---:|
| Main, between | C1 | 13 | 31 | .035 | .092 | .178 |
|  | C3 | 13 | 31 | .093 | .219 | .344 |
| Main, within | C1 | 142 | 663 | .023 | .052 | .117 |
|  | C2 | 142 | 663 | .026 | .059 | .136 |
|  | C3 | 142 | 663 | .052 | .130 | .285 |
|  | C4 | 127 | 525 | .224 | .430 | .684 |
|  | C4_100 | 101 | 392 | .248 | .454 | .691 |
| Interaction, between | C1 | 2 | 6 | .029 | .041 | .059 |
|  | C3 | 2 | 6 | .083 | .109 | .152 |
| Interaction, between × within | C1 | 36 | 113 | .009 | .023 | .050 |
|  | C2 | 36 | 113 | .012 | .026 | .056 |
|  | C3 | 36 | 113 | .017 | .055 | .105 |
|  | C4 | 25 | 67 | .052 | .196 | .297 |
|  | C4_100 | 12 | 24 | .124 | .288 | .426 |
| Interaction, within | C1 | 92 | 330 | .008 | .020 | .046 |
|  | C2 | 92 | 330 | .009 | .022 | .053 |
|  | C3 | 92 | 330 | .016 | .046 | .097 |
|  | C4 | 68 | 225 | .088 | .204 | .424 |
|  | C4_100 | 37 | 115 | .089 | .185 | .424 |

*Table 5. Medians of |r| for other selections and models.*

| Selection | Type | C1 | C2 | C3 | C4 | C4_100 |
|:---|:---|---:|---:|---:|---:|---:|
| All focal effects (Table 3) | Main effects | .054 | .059 | .131 | .430 | .454 |
|  | Interactions | .021 | .024 | .048 | .200 | .210 |
| Gaussian models | Main effects | .053 | .058 | .126 | .387 | .415 |
|  | Interactions | .020 | .022 | .048 | .188 | .183 |
| Without the 37 flagged effects | Main effects | .052 | .059 | .131 | .425 | .453 |
|  | Interactions | .021 | .024 | .048 | .200 | .213 |
| Effects with 1 df | Main effects | .050 | .057 | .122 | .432 | .470 |
|  | Interactions | .020 | .021 | .046 | .184 | .219 |
| RT (−1000/RT) | Main effects | .070 | .081 | .119 | .526 | .576 |
|  | Interactions | .021 | .024 | .035 | .217 | .239 |
| Accuracy (binomial) | Main effects | .040 | .039 | .132 | .344 | .340 |
|  | Interactions | .019 | .019 | .065 | .142 | .127 |
| Median per article first | Main effects | .066 | .074 | .162 | .432 | .451 |
|  | Interactions | .027 | .030 | .059 | .218 | .224 |

The conclusions do not depend on these choices: in every row main effects are two to three and a half times as large as interactions. C4 is higher for response times than for accuracy. If the median is first taken per article, so that every article counts equally, C1, C2 and C3 are somewhat higher.

## A8. Sources of variance

*Table 6. Mean share of each source in the total variance, over the 608 analyses. Item variance counts as zero in analyses without items. In the binomial and ordinal models the residual is the fixed variance of the logistic distribution.*

| Source | Route-specific models | Gaussian models |
|:---|---:|---:|
| Residual (trial to trial) | 65.7% | 72.5% |
| Participant intercepts | 21.9% | 17.0% |
| Participant slopes | 8.3% | 7.5% |
| Item intercepts | 3.5% | 2.5% |
| Item slopes | 0.6% | 0.5% |

At the level of single trials, trial-to-trial noise dominates. This is why removing the participant intercepts hardly helps (C2 against C1). In means over trials this noise is largely averaged out. The participant intercepts are then the main source of noise, which explains the large step from C3 to C4.

## A9. C4 and C4_100

C4 holds for the number of trials in the study; C4_100 estimates what it would be with 100 trials per condition. The function gives C4_100 only with at least 20 observations per participant per condition and 1,600 observations per condition over all participants.

*Table 7. Median ratio of C4_100 to C4, for effects that have both.*

| Trials per condition | Main: effects | Main: C4_100 / C4 | Interaction: effects | Interaction: C4_100 / C4 |
|:---|---:|---:|---:|---:|
| 50 or fewer | 51 | 1.12 | 38 | 1.31 |
| 51 to 100 | 101 | 1.02 | 63 | 1.05 |
| more than 100 | 240 | .96 | 38 | .94 |

*Table 8. How often C4 and C4_100 are missing.*

| Effects with a within-participants part | Main effects | Interactions |
|:---|---:|---:|
| No C4 (variation of the effect over participants or items not known) | 21% | 34% |
| Fewer than 20 observations per participant per condition | 20% | 36% |
| Rule for C4_100 not met (20 per participant and 1,600 in total per condition) | 32% | 57% |
| No C4_100, for any of these reasons | 41% | 69% |

More trials would have made a clear difference only for studies with at most 50 trials per condition, and more so for interactions. The interactions within participants have a median of 35 trials per condition, the main effects 75.

## A10. Power and required numbers of participants

Power was calculated for the effects with one degree of freedom, from r and the number of participants of the study (two-sided t test, α = .05, noncentrality √N · r / √(1 − r²), N = all participants). C4 was used for effects with a within-participants part and C3 for main effects between participants. The six interactions purely between participants were left out.

- **Power for the median effect:** the power of each study to detect an effect of the median size of its group; the table gives the median over the studies.
- **Mean power:** each effect has its own size, corrected for chance by subtracting 1/N from r²/(1 − r²).

*Table 9. Power and the share of tests that were significant. N and r are medians.*

| Effect | Effects | N | Coefficient | r | Power for the median effect | Mean power | Significant |
|:---|---:|---:|---:|---:|---:|---:|---:|
| Main, between | 29 | 134 | C3 | .219 | .73 | .58 | .59 |
| Main, within | 439 | 48 | C4 | .432 | .90 | .66 | .68 |
| Interaction, between × within | 52 | 90 | C4 | .184 | .42 | .40 | .46 |
| Interaction, within | 167 | 60 | C4 | .183 | .29 | .42 | .46 |

The mean power is close to the share of significant tests. The coefficients and the p values thus fit together, although they do not constitute independent evidence. The power for the median effect shows a larger contrast between main effects and interactions, because the sizes of the effects differ much within each group.

*Table 10. Participants needed for 80% power for an effect of the median size, at the numbers of trials of the original studies.*

| Effect | Median N in the studies | N for 80% power | Median r corrected for chance | N for 80% power, corrected |
|:---|---:|---:|---:|---:|
| Main, between | 134 | 158 | .193 | 206 |
| Main, within | 48 | 37 | .408 | 42 |
| Interaction, between × within | 90 | 226 | .144 | 374 |
| Interaction, within | 60 | 230 | .146 | 363 |

**Do authors test more participants for interactions?** Experiments with a focal interaction had 1.49 times as many participants as experiments with main effects only (95% CI [1.05, 2.27]). In the 18 articles with both kinds of experiment the ratio was 1.52 [1.26, 1.85]. If all focal effects are within participants it was 1.32 [0.92, 1.96]. For an interaction of the median size within participants, about six times as many participants are needed as for a main effect (Table 10). Only 4% of the experiments with a focal interaction within participants had 230 participants or more.

*Table 11. Participants in experiments with and without a focal interaction.*

|  | Main effects only | With a focal interaction |
|:---|---:|---:|
| Experiments | 124 | 219 |
| Median participants, all experiments | 40 | 59 |
| Median participants, focal terms all within participants | 37 | 48 |

## A11. z-curve

z-curve (Brunner & Schimmack, 2020; Bartoš & Schimmack, 2022) models the distribution of the significant z values as a mixture of normal distributions. The *observed discovery rate* is the share of significant tests. The *expected discovery rate* is the share that would be expected from the curve; if it is clearly lower than the observed rate, results have probably been selected for significance. The *expected replication rate* is the chance that an exact replication of a significant test, with the same number of participants and trials, is significant again.

All 1,143 focal p values were used, converted to |z|. They come from our reanalysis, not from the articles. Three ordinal effects without a p value (two in joc.73, one in joc.393) received the p value of the Gaussian model. The curve was fitted with the R package zcurve 2.6.0 (EM method, components at 0 to 6) to the significant tests with z up to 6; larger values count as power 1. The p values of one article are not independent. The 95% intervals therefore come from 1,000 bootstrap samples of whole articles, widened by .03 (replication rate) and .05 (discovery rate) as in the package.

*Table 12. Results of the z-curve, with 95% intervals.*

| Focal tests | Articles | Tests | Significant | Observed discovery rate | Expected discovery rate | Expected replication rate |
|:---|---:|---:|---:|---:|---:|---:|
| Main effects | 146 | 694 | 457 | .66 [.60, .71] | .34 [.20, .85] | .88 [.80, .95] |
| Interactions | 117 | 449 | 196 | .44 [.37, .50] | .48 [.13, .78] | .74 [.63, .86] |
| – with a between variable | 37 | 119 | 47 | .39 [.27, .52] | .73 [.10, .96] | .80 [.56, .95] |
| – within only | 92 | 330 | 149 | .45 [.38, .53] | .30 [.11, .75] | .74 [.62, .85] |

![](../results/meta/zcurve_main_effects.png)

*Figure A3 (= Figure 14 of the article). z-curve of the focal tests of main effects.*

![](../results/meta/zcurve_interaction_effects.png)

*Figure A4 (= Figure 15 of the article). z-curve of the focal tests of interactions.*

*Table 13. Distribution of the z values.*

| z | p | Main effects | Interactions |
|:---|:---|---:|---:|
| 0 to 1 | > .32 | 125 (18%) | 153 (34%) |
| 1 to 1.96 | .05 to .32 | 112 (16%) | 100 (22%) |
| 1.96 to 2.58 | .01 to .05 | 55 (8%) | 51 (11%) |
| 2.58 to 3.29 | .001 to .01 | 53 (8%) | 34 (8%) |
| 3.29 to 6 | < .001 | 179 (26%) | 71 (16%) |
| above 6 | < .000000002 | 170 (24%) | 40 (9%) |

**Selection for significance.** There is no surplus of results just past the criterion: 49 main effects have a z value in the .50 above 1.96 and 59 in the .50 below it; for interactions the numbers are 40 and 48. The expected discovery rate of the main effects (.34) is much lower than the observed rate (.66), but its interval is so wide that it includes the observed rate. The expected discovery rate depends on the few tests just above 1.96, and it changes strongly with the selection of tests (Table 14). The data therefore neither show nor exclude selection.

**Replication rate and power.** The expected replication rate of the interactions (.74) is much higher than their mean power (about .42), because it concerns only the significant interactions. Power differs greatly between interactions: in the 219 interactions with an estimate from C4, it was below .20 for 47% and at least .80 for 28%. The significant ones had a median C4 of .42 and the others of .08, with similar numbers of participants (medians of 74 and 66). Low power for interactions thus mainly means that many of them are missed. The power calculations of A10 predict replication rates of .89 for main effects within participants, .74 for interactions with a between-participants variable and .81 for interactions within participants, in line with Table 12.

**Were the interactions expected?** For each focal effect the coding contains the authors' prediction in words. For 419 of the 449 interactions the authors expected a pattern; 46% of these were significant. For the other 30 they expected no interaction, gave no direction or compared rival accounts; 10% of these were significant. More than half of the expected interactions were thus not found. Some expectations were vague (“depends on”), and we did not code whether the interaction was the main point of the article.

*Table 14. Point estimates of the z-curve for other selections and models.*

| Selection | Type | Tests | Observed discovery rate | Expected discovery rate | Expected replication rate |
|:---|:---|---:|---:|---:|---:|
| All focal effects | Main effects | 694 | .66 | .34 | .88 |
|  | Interactions | 449 | .44 | .48 | .74 |
| Gaussian models | Main effects | 694 | .65 | .37 | .87 |
|  | Interactions | 449 | .41 | .27 | .77 |
| Without flagged effects | Main effects | 669 | .66 | .34 | .88 |
|  | Interactions | 437 | .44 | .50 | .74 |
| RT only | Main effects | 287 | .76 | .44 | .91 |
|  | Interactions | 210 | .50 | .71 | .78 |
| Accuracy only | Main effects | 312 | .57 | .32 | .84 |
|  | Interactions | 173 | .34 | .13 | .65 |

*Table 15. Weights of the components in the fitted curves (significant tests with z up to 6).*

| Mean of the component | 0 | 1 | 2 | 3 | 4 | 5 | 6 | Share of significant tests with z > 6 |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| Main effects | .16 | .00 | .00 | .18 | .48 | .01 | .17 | .37 |
| Interactions | .00 | .23 | .27 | .00 | .48 | .00 | .02 | .20 |

## A12. Does the route-specific model increase power?

Response times, accuracy and ratings were analysed twice, on the same trials: with a Gaussian model on the raw scale and with the route-specific model. All focal effects with a p value in both models are compared here (1,012 effects). As a model is not more powerful simply because it gives more significant results, three measures are used: the share of significant tests, the difference in |z|, and the change in C4, expressed as the number of participants needed.

*Table 16. Route-specific model against Gaussian model, for the same focal effects. “Only route” and “Only Gaussian” are the numbers of effects significant in one model only. Difference in |z|: median of route minus Gaussian, with the 95% interval of a bootstrap over articles.*

| Route | Effects | Tests | Gaussian significant | Route significant | Only route | Only Gaussian | Difference in z |
|:---|:---|---:|---:|---:|---:|---:|---:|
| −1000/RT | Main effects | 287 | 74% | 76% | 17 | 11 | .17 [.04, .28] |
|  | Interactions | 210 | 45% | 50% | 20 | 10 | .14 [.01, .31] |
| Binomial | Main effects | 312 | 56% | 57% | 14 | 11 | .10 [.02, .16] |
|  | Interactions | 173 | 32% | 34% | 14 | 11 | .01 [−.03, .07] |
| Ordinal | Main effects | 17 | 82% | 76% | 0 | 1 | .61 [−.17, 7.52] |
|  | Interactions | 13 | 46% | 46% | 0 | 0 | .02 [−.04, 1.19] |

![](../results/meta/route_vs_gaussian.png)

*Figure A5. |z| of the same focal effects in both models. Points above the diagonal have a larger |z| in the route-specific model. Dotted lines: the criterion of .05.*

- **Response times (−1000/RT): a small gain.** The share of significant tests rises from 62% to 65% (difference 95% CI [0, 6] percentage points), and |z| is larger for 60% of the effects. In the 354 effects with C4 above .10 in both models, r²/(1 − r²) is typically 13% larger [6%, 24%], so that about 12% fewer participants are needed for the same power. The gain is about equal for main effects (14%) and interactions (12%), but uncertain for the latter [−1%, 25%]. It is an average: 21 effects are significant only with raw response times, against 37 only with −1000/RT.
- **Accuracy (binomial): no gain of importance.** The share of significant tests is 48% and 49%, and C4 is the same in both models (ratio of r²/(1 − r²) 1.00 [0.98, 1.01]). |z| is slightly larger in the binomial model, but part of this can come from the way p values are computed: the binomial model uses large-sample z tests, the Gaussian model t tests with estimated degrees of freedom.
- **Ratings (ordinal): cannot be decided.** There are only 30 effects from 11 articles. One is significant only in the Gaussian model and none only in the ordinal model. The much larger |z| of some ordinal effects is no evidence of more power: these models have random intercepts only, and leaving out random slopes makes the tests too optimistic. Only 5 effects come from two models with the same random part, and there |z| is not larger.

The random part of the two models is not always the same, because each model is simplified separately when it does not converge. If only effects from models with the same random part are used, the results are the same: the difference in |z| is 0.15 [0.06, 0.25] for response times (343 effects) and 0.04 [0.01, 0.10] for accuracy (391 effects).

A route-specific model is thus mainly a matter of the right scale, not of power. The choice of scale does affect single effects: 109 of the 1,012 are significant in one model only. This concerns interactions in particular, because an interaction can depend on the scale. Researchers should therefore choose the model before they see the results.

## A13. Agreement with the articles

For each article, the conclusions from our reanalysis were compared with those of the authors.

*Table 17. Agreement with the conclusions of the articles. A null result that the article also reports counts as agreement.*

| Agreement with the conclusions of the article | Articles |
|:---|---:|
| Agrees | 100 |
| Largely agrees: same main conclusion, a secondary effect differs or depends on the scale | 41 |
| Partly agrees: at least one main effect is not found, is reversed or depends on the sample | 13 |
| Does not agree: the main conclusion is not supported | 0 |
| Not comparable | 2 |
| Waiting for data | 1 |

These judgments were made by the AI assistant and not checked by a second person. A difference can come from our exclusion rules, our models or our coding, and does not show that the article is wrong.

**Authors' samples.** In 11 articles the analysis was repeated on the authors' own selection of participants (29 analyses, 61 focal effects). The median C3 was .054 in both samples. The verdict on significance was the same for 55 of the 61 effects; three were significant only in the authors' sample and three only in ours.

## A14. Limitations

- **One journal.** The Journal of Cognition is open access and has many articles with shared data. Other journals may differ.
- **Selection by sharing.** Of the 296 articles with a suitable design, 16 had no link to data, and a further 85 had data that were not accessible, not per trial or not usable.
- **Focal effects were expected effects.** The authors tested them because they expected them. The distributions describe published, hypothesised effects, not all effects.
- **|r| cannot be negative.** Small effects in small samples are therefore overestimated. This matters most for C4 and for interactions (Table 10).
- **Unbalanced designs.** r is based on condition means weighted by the numbers of trials, whereas p tests the balanced coefficient. In 37 of the 903 effects that were screened (21 articles), the two differ by more than a factor of 2. Their confidence intervals can be much too wide and should not be used as weights in a meta-analysis. The effects are flagged in the data file; without them the medians hardly change (Table 5).
- **Dependence.** Effects of the same article, experiment and trials are not independent. The quartiles describe the effects without correcting for this.
- **Coding.** Coding and judgments were made by one AI assistant. The coding check found errors in our coding, and some will have remained.
- **Rules changed during the work.** The limits for response times and the accuracy criterion were changed after the first results had been seen (decision log, Part B).

## A15. Data and code

All specification files, scripts and results are in the repository github.com/mbrysbaert/lme-meta-pipeline. The raw data stay with the original authors; the specification files contain the addresses.

- `results/meta/focal_effects.csv`: one row per focal effect and model, with all coefficients, the design and the numbers of participants, items and trials.
- `results/meta/focal_effects_ci.csv`: the same effects with 95% confidence intervals, for forest plots and meta-analyses. Only effects with one degree of freedom have an interval.
- `results/meta_table_studies.csv`: all effects of all models, focal or not.
- `results/meta/interaction_predictions.csv`: the predictions for the interactions, in words.
- `scripts/`: `meta_focal_table.py`, `zcurve_focal.R`, `zcurve_robustness.R`, `power_vs_zcurve.py` and `audit_extras.py` make the numbers in this text; `audit_report.py` makes the tables.

## References

Bartoš, F., & Schimmack, U. (2022). Z-curve 2.0: Estimating replication rates and discovery rates. *Meta-Psychology, 6*. https://doi.org/10.15626/MP.2021.2720

Brunner, J., & Schimmack, U. (2020). Estimating population mean power under conditions of heterogeneity and selection for significance. *Meta-Psychology, 4*. https://doi.org/10.15626/MP.2018.874
