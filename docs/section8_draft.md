# 8. Calibrating the coefficients

*Working draft, 26 Dec 2026: the author's text with the numbers filled in. **Bold** = number filled in or wording changed because of the data.*

The best way to understand the new coefficients is to calibrate them and observe how the values are distributed in typical research. There are various possible ways of doing so. Ultimately, a simple and straightforward test was chosen. All articles in the Journal of Cognition from 2018 to 2026 were automatically screened and analyzed if they investigated categorical variables and provided open access to behavioral data that could be processed with the **lme_eff_sizes** function (Version 2; Brysbaert, 2026). A full audit is provided in the **Supplementary materials**.

A total of **156** articles containing **1,143** focal tests, which the authors defined as the target of their study, could be analyzed **(343 experiments)**. A distinction was made between focal tests of main effects **(694 tests, 146 articles)** and focal tests of interaction effects **(449 tests, 117 articles)**. Figure 13 shows the distributions of the absolute r indices derived from the R² indices, which could be calculated for all effects, including main effects with more than two levels and interaction effects. C-values are based on the route-specific tests (lmer for symmetric distributions and -1000/RT, glmer for accuracy, and clmm for Likert ratings).

![](../results/meta/figure13_r_distributions.png)

*Figure 13. Distributions of the absolute effect sizes |r| of the focal tests, for the five coefficients. Markers: medians; thick bars: middle 50% of the effects; numbers below the coefficients: main effects | interactions. Effects are not weighted; articles contribute 1 to 34 effects (median 6).*

*Table 2. Observed effect sizes |r| of the focal tests: first quartile (.25), median (.50) and third quartile (.75). C2, C4 and C4_100 are not defined for effects purely between participants; C4 and C4_100 are also missing when the variation of the effect over participants or items could not be estimated, and C4_100 when there were too few observations (see text).*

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

Table 2 summarizes the findings and provides the quartiles of the observed coefficients. Coefficients C1 and C2 are very small, confirming that the investigated effects are minute relative to the total variance present in each study. The fact that C2 is not much larger than C1 shows that differences in participant intercepts are not the primary source of **trial-level** variability. The residual variance due to trial-by-trial variation accounted for **66%** of the total variance **on average**. The next main contribution was participant intercepts (**22%**), followed by **participant slopes (8%), item intercepts (3%)** and item slopes (**1%**).

Researchers addressed trial-by-trial noise in three ways: (1) increasing the number of observations (items) per participant, (2) increasing the number of participants, and (3) counterbalancing nuisance variables (e.g., counterbalancing the distribution of items across conditions). Figure 13 and Table 2 show the success of these methods. Indeed, the C4 indices based on differences between condition means are more impressive. **The C3 indices are larger than C1 and C2, but remain far below C4. Once the trial-by-trial noise has been averaged out, the differences between the participants' intercepts become the main source of noise, which C4 removes and C3 does not.**

Figure 13 and Table 2 reveal a further feature of current research in cognitive psychology. **Statistical power is considerably better for main effects than for interactions.** Most studies that report interaction effects are powered for main effects but not for the specific interaction effect under investigation. **Consequently, many interactions are likely to be missed or to remain undecided, which may be one of the reasons why interactions are difficult to replicate (Altmejd et al., 2019; Brederoo et al., 2019).** There are four factors contributing to this problem. First, interactions require more observations due to greater variability in differences of differences (Gelman, 2018; Langenberg et al., 2023; Perugini et al., 2019; Sommet et al., 2023). Second, authors tend to present fewer stimuli per condition in interaction studies because items are difficult to find and experiments are limited in time, so that a fixed number of items tends to be distributed over an increasing number of conditions. Third, studies with interactions involve more tests. If no correction for multiple comparison is made, there is a higher chance of a false positive among the effects. Fourth, interaction effects are particularly vulnerable to false positives due to the smaller number of observations per cell and the non-linear dynamics (e.g., floor or ceiling effects, logarithmic effects). **Authors seem to compensate only partly: experiments with a focal interaction had a median of 59 participants, against 40 for experiments with main effects only, whereas about six times as many participants are needed for an interaction of the median size within participants.**

The fact that not enough items were presented per condition can be seen **in the studies with few trials: for interactions with at most 50 trials per condition, C4_100 was typically 31% higher than the observed C4 (k = 38), against 5% with 51 to 100 trials (k = 63) and no gain with more than 100 trials (k = 38). For main effects the corresponding value with at most 50 trials was 12% (k = 51).** Furthermore, **36% of the interactions with a within-participants variable had fewer than 20 observations per participant per condition, against 20% of the main effects. Because lme_eff_sizes also requires 1,600 observations per condition over all participants, C4_100 was out of reach for 57% of these interactions and 32% of the main effects.**

The power to find **an effect of the median size was .73 for main effects between participants (C3) and .90 for main effects within participants (C4). It was only .42 for interactions of a between- and a within-participants variable and .29 for interactions of within-participants variables (both C4). Effects differ much in size, however. If each effect gets its own size (corrected for chance), the mean power is .58, .66, .40 and .42, respectively. This is close to the percentages of tests that were significant: 59%, 68%, 46% and 46%. Compared with a Gaussian analysis, the route-specific models gave a small gain in power for response times (about 12% fewer participants needed) and none of importance for accuracy; there were too few studies with ratings to decide.**

**We also ran z-curve analyses on the p values of all focal tests (Brunner & Schimmack, 2020; Bartoš & Schimmack, 2022), separately for main effects (Figure 14) and interactions (Figure 15). Of the main effects, 66% were significant, against 44% of the interactions. There was no surplus of p values just below .05: 49 main effects had a z value in the .50 above 1.96 and 59 in the .50 below it; for interactions, the numbers were 40 and 48. The expected discovery rate was .34, 95% CI [.20, .85], for main effects and .48 [.13, .78] for interactions. These intervals include the observed rates, but they are too wide to exclude a bias.** The expected replication rate, **the chance that an exact replication of a significant effect is significant again, was .88 [.80, .95]** for main effects, **.80 [.56, .95]** for interactions involving a between-participants variable, and **.74 [.62, .85]** for interactions of within-participants variables. **These rates are higher than the power, because they concern only the significant effects, which tend to be the large ones: 57% of the significant interactions had p < .001. Low power for interactions therefore mainly means that many of them are missed, rather than that the significant ones do not replicate.** **The power calculations predict replication rates of .89 for main effects within participants, .74 for interactions with a between-participants variable and .81 for interactions of within-participants variables.**

![](../results/meta/zcurve_main_effects.png)

*Figure 14. z-curve of the 694 focal tests of main effects. The curve is fitted to the significant tests with z between 1.96 and 6; the dashed part is its prediction for the non-significant tests. Values between brackets: 95% intervals from a bootstrap over articles.*

![](../results/meta/zcurve_interaction_effects.png)

*Figure 15. z-curve of the 449 focal tests of interactions. See Figure 14.*

The required numbers of participants for 80% power are **158** for main effects between participants, **37** for main effects within participants, **226** for interactions with a between-participants variable, and **230** for interactions of within-participants variables, **for an effect of the median size and at the numbers of trials of the original studies. The studies had medians of 134, 48, 90 and 60 participants.**

**In conclusion, interactions in cognitive psychology are typically less than half the size of main effects (median C3 of .048 against .131, median C4 of .200 against .430). The authors expected a pattern for 419 of the 449 interactions they tested, but only 46% of these were significant. The interactions that were found were mostly large, with a median C4 of .42, against .08 for the interactions that were not significant. Researchers who care about an interaction should therefore plan for its likely size, and C3 and C4 give them the values to do so.**

---
**How power and N were computed.** Tests with 1 df only (29, 439, 52 and 167 effects). Median |r| of the group (.219, .432, .184, .183); two-sided t test, alpha .05, ncp = sqrt(N) r / sqrt(1 - r²), N = all participants; power = median over the studies, each with its own N.
Item variation is taken as part of the noise over participants. The six interactions purely between participants (2 articles) are left out. Observed |r| is too large in small samples; after subtracting the noise expected by chance (1/N from r²/(1-r²)) the four Ns are 206, 42, 374 and 363.
z-curve: package zcurve 2.6.0, all p values, route-specific models (Gaussian p for 3 ordinal effects without a standard error), 1,000 bootstrap samples of articles.
**Files:** results/meta/focal_effects.csv (one row per effect), section8_*.csv, scripts/meta_focal_table.py, zcurve_focal.R, zcurve_figures.py, power_vs_zcurve.py.
