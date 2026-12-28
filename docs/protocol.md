# Protocol: Standardized LME reanalysis of open cognitive psychology data (2025)

Draft · Dec 13, 2026 · @Marc

## Aims

This project reanalyses every eligible 2025 experiment with open trial-level data in four open-access cognitive psychology journals. Each experiment gets the same Gaussian mixed-effects analysis, plus a model suited to its dependent variable where that differs, and standardized effect sizes come from the R function `lme_eff_sizes` (Version 2.0).

The project has three goals:

1. Test whether `lme_eff_sizes` can be applied automatically and uniformly to a realistic sample of published experiments.
2. Produce a table of comparable effect sizes (C1, C2, C3, C4 and C4\_100) for meta-analysis.
3. Document how often published experiments can be reanalysed from their shared data, and why they fail when they cannot.

The unit of analysis is the experiment: a paper can contribute several. Within an experiment, every effect the authors' hypotheses target is a focal effect, interactions included.

## Sources

The sample is every article published in 2025 in four fully open-access journals. All four publish under CC BY, so full texts can be mined without a subscription.

| Journal | Publisher |
| --- | --- |
| Cognitive Research: Principles and Implications | Springer (SpringerOpen) |
| Journal of Cognition | Ubiquity Press (ESCoP) |
| Journal of Numerical Cognition | PsychOpen |
| Open Mind | MIT Press |

- **Publication year:** an article belongs to 2025 when its final version of record appeared online between 1 January and 31 December 2025. Online-first dates count; print issue dates do not.
- **Identification:** article lists come from each journal's website, cross-checked against Crossref by ISSN and date. The search date and the count per journal are recorded.
- **Later extension:** eleven subscription journals with text-mining agreements may be added in a second phase under the same protocol. APA journals are excluded because APA does not permit text mining without separate permission.

## Eligibility and PRISMA flow

Records pass nine steps in a fixed order. Each excluded record is counted once, under the first step it fails, with the reason code given below. The flow follows PRISMA 2020 and counts papers until step 4, then experiments, then focal effects.

**Papers**

1. **Article type.** Empirical research articles, brief reports, registered reports (stage 2) and data reports are kept. Editorials, reviews, meta-analyses, commentaries, theory papers, tutorials and stage 1 registered reports are excluded (`E1-type`).
2. **Experiment with a categorical variable.** At least one study manipulates or compares conditions or groups defined by a categorical variable. Correlational, observational, modelling-only and qualitative studies are excluded (`E2-design`).
3. **Repeated observations.** Each participant contributes several observations of the dependent variable, so a participant random effect can be estimated. Designs with one score per participant are excluded (`E3-repeated`).
4. **Data statement.** The paper links to shared data. Records are coded as no statement, available on request, or linked (`E4-nodata`). Authors of data available on request are not contacted.

**Experiments** (from here on, each experiment of a paper is a record)

5. **Data access.** The link works and the files can be downloaded without registration or a data agreement. Broken links, private repositories and restricted access are excluded (`E5-access`).
6. **Trial-level data.** The files hold one row per trial, or per observation, with a participant identifier. Data aggregated to participant or condition means are excluded (`E6-aggregated`).
7. **Usable data.** The file can be read, its columns can be mapped onto the design, and the data match the paper: participants, conditions and focal variable present. Failures are excluded (`E7-unusable`), with the reason noted.
8. **Duplicate data.** A dataset already analysed for another experiment or paper (reanalyses, pooled replications) is excluded (`E8-duplicate`).
9. **Analysable focal effect.** The dependent variable has a supported route, the focal effect is a categorical term (main effect or two-way interaction), and the model converges under the rule in *Analysis*. Failures are excluded (`E9-analysis`).

*(PRISMA flow diagram: see the live protocol document.)*

The count at each step is filled in as screening proceeds; the dashed line marks where the record changes from paper to experiment.

The reproduction check (*Reproduction check*) is never a reason for exclusion. Every record that reaches the end of step 9 is analysed and enters the table.

## Data extraction

Extraction runs in two stages. Stage 1 screens every paper quickly (steps 1–4). Stage 2 extracts everything an analysis needs, with the data file open, for each experiment that passes, so the paper never has to be read again.

**Stage 1: one row per paper**

| Field | Content |
| --- | --- |
| Identifiers | journal, DOI, title, publication date |
| Topic | research area in a few words (e.g. working memory, visual search) |
| Article type | as in step 1 |
| Experiments | number of experiments reported |
| Categorical design | yes / no (step 2) |
| Repeated observations | yes / no (step 3) |
| Data statement | none / on request / link, with the URL and repository |
| Exclusion | first failed step and reason code, if any |

**Stage 2: one row per experiment**

| Field | Content |
| --- | --- |
| Data access | access, trial-level and usability checks (steps 5–8), with notes |
| Data file | file name, SHA-256 checksum, download date |
| Column mapping | which column holds participant, item, each factor, the dependent variable, trial order |
| Dependent variable | name, type (continuous, response time, binary accuracy, ordinal rating), unit |
| Factors | name, levels, within or between participants, within or between items |
| Focal effect | the model term (e.g. `Congruency` or `Congruency:Load`), main effect or interaction, predicted direction; one entry per hypothesised effect |
| Secondary variables | other factors and covariates in the design |
| Items | item factor present yes / no, number of items |
| Exclusions | the authors' exclusion rules and transformations, as reported |
| Reported result | the authors' model, test statistic, p value, direction and N |
| Notes | anything that needed a judgment call |

Stage 2 fields are written to the experiment's `spec.yaml`, which is also the input that runs its analysis.

## Data preparation

Every experiment is prepared by the same rules, so that differences between effect sizes reflect the data rather than analysis choices.

**Coding**

- Two-level factors are deviation coded, −0.5 and +0.5. The level the authors predict to score higher gets +0.5, so a positive r always means an effect in the predicted direction.
- Where no direction is predicted, the level named first in the paper's hypothesis or figure gets +0.5, and this is noted.
- Factors with three or more levels use `contr.sum`. `lme_eff_sizes` reports R² for these terms, and signed r for the pairwise comparisons.
- Continuous covariates are centred by `lme_eff_sizes` itself (exact reparameterization).

**Exclusions**

- One standard rule for all experiments. When accuracy is the outcome, no participants are excluded. When response time is the outcome, participants at or below an accuracy limit are excluded, computed over all trials of the task. The limit is chance plus 40% of the distance to perfect (70% with two response options, 60% with three, 55% with four). No response-time analysis is run when the median participant is at or below chance plus 50% of that distance (75% with two options): accuracy is then the only outcome; error trials and response times below the lower limit or above the upper limit are removed trial by trial. The upper limit is 3000 ms or 2.5 times the task's median correct RT, whichever is larger (settled 14 December 2026); the lower limit is 200 ms or one sixth of the median correct RT, whichever is larger (settled 22 December 2026), so that both are fixed for fast tasks and become relative at a median of 1200 ms. Where the correct response can be known before the stimulus (a valid response cue, a learned sequence), the fixed lower limit is 100 ms instead of 200 ms. The final outlier rule is chosen once, when all data are collected, and then applied to all RT analyses together. Candidates: (a) fixed and relative limits with a milder lower limit, 100 ms or one quarter of the median, whichever is larger; (b) the fences of the adjusted boxplot for skewed distributions (Hubert & Vandervieren, 2008), with 1.5 or 3 times the interquartile range. The accuracy of the retained participants is recorded as a flag for the meta-analysis (rule settled 13 December 2026).
- The authors' own exclusions are recorded in the extraction but not applied. Where the shared data already lack the participants or trials the authors excluded, the data are analysed as shared, and this is noted.

**Dependent-variable routes**

| Dependent variable | Gaussian analysis (always) | Route-specific analysis | Scale of the effect sizes |
| --- | --- | --- | --- |
| Continuous (scores, ratings treated as interval) | `lmer` on the raw scores | none: the Gaussian analysis is the route | units of the variable |
| Response times | `lmer` on raw RTs | `lmer` on −1000/RT (responses per second, sign kept: slower = higher), same trials and model structure (17 Dec, user); shifted lognormal still deferred | ms (Gaussian); 1/s (route) |
| Binary accuracy | `lmer` on 0/1 (linear probability) | `glmer`, binomial logit | proportion correct (both) |
| Ordinal ratings (few categories) | `lmer` on the rating values | `ordinal::clmm`, logit, random intercepts only | rating points / latent scale |

Response times are analysed for correct trials only.

Every experiment gets the Gaussian analysis, also when another route suits the dependent variable better. The route-specific models often carry less information: `clmm`, for example, fits random intercepts only, so its C4 assumes that participants do not differ in the effect. Running both shows how far the indicated analysis departs from the Gaussian one.

Both RT analyses are always reported (raw RT and −1000/RT; user decision 17 Dec): transformation changes effect sizes, and interactions can appear or vanish with the scale, which the meta-analysis reports for main effects and interactions separately. A random slope is included only when it is identifiable: some participant (item) must have more than one observation in a cell of the term's factors (rule of 18 Dec, after joc.307, where one trial per participant and position gave an exploding glmer slope variance). Per-paper exceptions to the random-effects rule are listed in the decision log; so far joc.284 (18 Dec), joc.511 (23 and 24 Dec) and joc.218 (25 Dec), 13 analyses, which start without item slopes because their maximal models exceeded the 100-minute cap per experiment. The shifted-lognormal route needs an estimate of δ for each experiment, which takes long to compute. It is deferred.

## Analysis

Each experiment gets a Gaussian model, plus a route-specific model where the dependent variable calls for one (*Data preparation*). Each model gets one call to `lme_eff_sizes`, and both follow the rules below.

**Fixed effects.** The fixed part is the full design of the experiment: all factors the authors manipulated, with their interactions. Covariates enter only if the authors included them.

**Random effects.** The model starts maximal: by-participant and by-item intercepts, plus random slopes. A random slope is included for every factor that varies within at least some participants (or items), and for the interactions of such factors, judged per participant (item) over all trials, provided that some cells contain more than one observation. It does not matter whether the same participant sees the same item in more than one condition: in a Latin square no participant-item pair does, but every item appears in all conditions. Slopes are removed only when the data do not support them. Very large designs that exceed the time limit start without by-item slopes and are flagged. If the model fails to converge, or is singular, the structure is simplified in a fixed order:

1. Drop the correlations between random effects (`||`).
2. Drop the by-item slopes, highest-order terms first.
3. Drop the by-participant slopes, highest-order terms first, keeping the slope of the focal term as long as possible.

The first model that converges without a singular fit is used. `lme_eff_sizes` estimates the variation of slopes missing from the final model from the data (method of moments) and flags this.

**Settings of `lme_eff_sizes`.** Version 2.0, with the defaults except `html = FALSE` and `quiet = TRUE` in batch runs:

- confidence intervals: Wald with pool uncertainty (`ci_method = "wald"`), 95%; bootstrap only for experiments where the function recommends it
- p values: Satterthwaite (`lmerTest`)
- binomial models: probability scale
- `ref_trials = 100`, `gate_cell = 1600`, `gate_pp = 20`
- power planning: on, with the defaults (80% safeguard confidence, smallest effect of interest r = .10)

All five coefficients are stored for every effect: C1 and C2 (trial level), C3, C4 and C4\_100 (cell means). The primary effect size for meta-analysis is C3, since it is defined for both within- and between-participants effects. C2, C4 and C4\_100 are not defined for between-participants effects.

All focal effects of an experiment come from the same model and the same call to `lme_eff_sizes`, so an experiment contributes several rows to the table. In the meta-analysis, effects are nested in experiments and experiments in papers (a three-level model).

## Reproduction check

Each analysis is compared with the authors' reported result for the focal effect. The comparison is a flag in the results table, never a reason for exclusion, so that the sample is not filtered on its outcome.

| Code | Meaning |
| --- | --- |
| `match` | same direction, and same side of p = .05 |
| `direction-only` | same direction, different side of p = .05 |
| `mismatch` | opposite direction |
| `n-differs` | the number of participants analysed differs from the paper by more than 5% |
| `not-checkable` | the paper reports no test of the focal effect that can be compared |

The authors' statistics are compared as reported. Differences in model choice (for example ANOVA on participant means versus a mixed model) are expected and noted, not corrected. So are differences in N that follow from the standard exclusion rule.

## Outputs

The project keeps every analysis on disk, so that no model is fitted twice and every number in the table can be traced to its run.

**Per experiment** (one folder each):

| File | Content |
| --- | --- |
| `spec.yaml` | the stage 2 extraction; the input of the analyses |
| `fit_gaussian.rds`, `fit_route.rds` | the fitted models, with their model frames (`fit_route` only where a route-specific model is run) |
| `es_gaussian.rds`, `es_route.rds` | the `lme_eff_sizes` result objects |
| `run_info` | data checksum, `lme_eff_sizes` version, R and package versions, date |

An analysis is rerun only when the data checksum, the spec or the function version changes. The `spec.yaml`, `es.rds` and `run_info` files are kept in the GitHub repository. The `fit.rds` files are stored as release assets (or with Git LFS) because of their size.

**Meta-analysis table: one row per focal effect and analysis (Gaussian or route-specific)**

- identifiers: journal, DOI, experiment, topic
- design: focal term, main effect or interaction, within or between participants, dependent-variable route
- sample: N participants, N items, mean trials per cell
- effect sizes: r for C1, C2, C3, C4 and C4\_100 with 95% CIs, d where it is the classical value, p
- reliability of the participants' effects
- flags: random-effects simplification used, slopes estimated by method of moments, near-singular fit, bootstrap recommended
- reproduction check code

**PRISMA flow diagram** with the counts and reason codes of each step, and the full exclusion log.

## Decisions and deviations

These choices were settled on 13 December 2026.

- **Exclusions:** one standard rule for all experiments (*Data preparation*).
- **Focal effects:** all hypothesised effects of each experiment; the meta-analysis is multilevel.
- **Data available on request:** authors are not contacted; these papers are counted under `E4-nodata`.
- **Interactions:** included as focal effects; they are the main interest of the project.
- **First round:** all 2025 papers in the four journals. The planned preregistration before screening was not carried out; a registration will be submitted when Journal of Cognition is complete, before any other journal is screened. Every change is entered in the deviations log.

**Deviations log**

| Date | Change | Reason |
| --- | --- | --- |
| 13 Dec 2026 | Draft choices settled: all hypothesised focal effects, interactions included; authors not contacted; one standard exclusion rule instead of the authors' own rules | Differences between effect sizes should reflect the data, not analysis choices; interactions are the main interest |
| 13 Dec 2026 | Exclusion rule: no participant cut-off for accuracy; chance + 10 points for RT (first version: 70% accuracy for all). RT limits 200–3000 ms. Accuracy kept as a flag | One rule for all experiments. Why chance + 10 points and not 70% was not recorded; the author recalls (23 Dec) that it was probably because of a study with accuracy as the only outcome and low accuracy levels |
| 14 Dec 2026 | Upper RT limit relative for slow tasks: 3000 ms or 2.5 × the median, whichever is larger. RT analyses rerun | 3000 ms is too strict for tasks with long RTs |
| 14 Dec 2026 | Journal of Cognition analysed in full, 2018–2026, instead of 2025 only | It serves as the reference journal |
| 14 Dec 2026 | Data behind a request form counted separately (E5-request-form). Authors' code that allocates conditions may be reused. Zenodo deposit at the end | Request forms are not automated; some conditions can only be rebuilt with the authors' code; the analysis itself stays the same for all |
| 16 Dec 2026 | Stopping rule for the other journals: work back from 2026 and stop when the CI widths of the key estimates level off. The final sampling rule is still open | Find out how many papers stable estimates need |
| 17 Dec 2026 | RT analysed twice: raw RT and −1000/RT, both always reported. RT analyses rerun | Transformation changes effect sizes and can remove interactions |
| 17 Dec 2026 | No preregistration was filed; a registration will be submitted before other journals are screened | Correct the record of what was planned |
| 18 Dec 2026 | Random slopes only where identifiable. joc.284 starts without by-item slopes | joc.307: one trial per participant and position made the slope variance explode; joc.284: maximal model exceeded 100 minutes |
| 22 Dec 2026 | Authors' sample as a sensitivity analysis when more than 20% were dropped; everybody is the primary sample | In joc.351 the key interaction depends on the selection (73 of 186 participants kept) |
| 22 Dec 2026 | Dry run of coding before results are used | Finds data and coding errors early; the analysis does not change |
| 22 Dec 2026 | Lower RT limit: 200 ms or median / 6, whichever is larger; 100 ms where the response can be known before the stimulus. 14 analyses rerun | Mirrors the upper limit. Decided after seeing results: in joc.472 (decisions of about 20 s) fast clicks made RT and −1000/RT disagree; in joc.471 Exp 3 and joc.439 mixed, 200 ms removed 14% and 28% of the correct trials |
| 23 Dec 2026 | RT analyses: participants need chance + 40% of the distance to perfect (70% for two options) instead of chance + 10 points; no RT analysis where the median participant is at or below 75% (two options; scaled for others). Accuracy analyses still exclude nobody | At 60% correct in a two-choice task, about two thirds of the correct answers may be lucky guesses, so their RTs say little. Decided after seeing results, but based on accuracy levels only. 57 analyses rerun; the RT analyses of joc.271 and joc.464 Exp 1 removed |
| 23 Dec 2026 | joc.499 (enjoyment by learning success): Gaussian analysis only, without the ordinal counterpart | `clmm` converged with none of three optimizer settings (nlminb, ucminf, nlminb with a relative tolerance of 1e-8) |
| 23 Dec 2026 | joc.511 (cued RT, free-choice accuracy, free-choice RT) start without by-item slopes | About 100,000 trials, 681 people and 320 words each: the maximal models exceeded 100 minutes. Same exception as joc.284; the other analyses of joc.511 keep the standard start |
| 24 Dec 2026 | joc.511: cued accuracy, and the authors'-sample versions of cued RT, cued accuracy, free-choice RT and free-choice accuracy, also start without by-item slopes. Analyses with this exception are flagged in the overview (`NIS`) and in the meta table (`random_start`) | Cued accuracy exceeded the 100-minute cap as well; the exception already held for the other large analyses of this paper. Without by-item slopes the standard errors of effects that vary within items may be too small, so readers must see which analyses are concerned |
| 24 Dec 2026 | Ordinal models (`clmm`) that return no covariance matrix of the coefficients count as not converged; the other optimizer settings are then tried | joc.59 Exp 1 (expectancy) stopped with an error at this point |
| 24 Dec 2026 | Coding decisions per paper. joc.62: the paper's difference score (negation minus standard) is analysed as the factor trial type, so its main effects become interactions; trials after an error are left out because the preceding response type is then undefined. joc.86: numeric predictors with a few manipulated levels coded as factors, only the completely crossed part of the design. joc.59: 21-point liking scale treated as continuous; IAT not analysed (no prediction in the paper) | Focal claims have to be tested on single trials with categorical predictors; the design of joc.86 has empty cells |
| 24 Dec 2026 | Excluded: joc.16 (E9, phase of pupil oscillations), joc.91 (E6, only means per person shared), joc.154 (E9, simulations) | No trial-level test of the focal claim possible |
| 24 Dec 2026 | Outlier detection for RTs is to be revisited once all data are collected; until then the limits of 14 and 22 December stay in force for all analyses. Candidates: a lower limit of 100 ms or median / 4, whichever is larger; the fences of the adjusted boxplot for skewed distributions (Hubert & Vandervieren, 2008), with 1.5 or 3 × the interquartile range | One change for all RT analyses together instead of repeated reruns. The first candidate was tried on the trial counts only, no models were compared: 117 of 237 analyses would change, 19,207 trials return and 340 drop out (of 4.2 million). Valid RTs start at 100 to 200 ms (Berger & Kiefer, 2021; Miller, 2024) and RTs are roughly lognormal, so a ratio or a skewness-adjusted fence fits better than a fixed value |
| 24 Dec 2026 | Coding decisions per paper. joc.135: looks per trial in one time window, recomputed from the fixation reports, instead of growth curves. joc.147: eight imagined perspectives grouped into orthogonal and diagonal. joc.167: only the group and recipient effects; learning rates over trials not analysed. joc.177 Exp 2: self and teammate together form the ingroup. joc.213 Reanalysis 3: errors only | Continuous time or trial predictors are outside the scope; the other choices follow the hypotheses of the papers or the accuracy rule of 23 December |
| 24 Dec 2026 | Excluded: joc.208 (E7, pupil traces only as raw eye-tracker recordings) | The trial-level outcome is not shared in usable form |
| 25 Dec 2026 | joc.218 (Exp 1-3): start without by-item slopes, the same exception as joc.284 and joc.511 | Three crossed within-participant factors and 512 pictures: the maximal models of all three experiments exceeded the 100-minute cap |
| 25 Dec 2026 | joc.344: data downloaded by hand by the author and analysed outside GitHub Actions with the same code and package versions | The data are public on ResearchBox, but without an address that a script can use |
| 25 Dec 2026 | joc.215: specs written, no results; set aside until PsychArchives can be reached again | The server has given errors since 24 December, also in the author's browser |
| 25 Dec 2026 | Coding decisions per paper. joc.218: the authors' delay bins; for Exp 3, without a shared script, the cut points of Exp 1. joc.225: absolute difference in force between prime and probe per trial, not their correlation; lower RT limit 100 ms (only one response possible). joc.255: only switch rates; authors' sample added for Exp 3. joc.256: change in liking per image. joc.317: ambiguous words against each of the two control conditions. joc.344: variability of the intervals as a factor with six levels | Focal claims are tested on single trials with categorical predictors; a correlation gives one value per participant. In joc.255 the other outcomes were called exploratory or carried no prediction, and the authors dropped 35% of the participants of Exp 3 |
| 25 Dec 2026 | The RT limits of 14 and 22 December are kept for the Journal of Cognition analyses. Outlier rules are compared systematically once more data are available | A systematic comparison needs more data than one journal; replaces the plan of 24 December to choose the final rule when the JoC data are complete |
| 25 Dec 2026 | Coding check of eight papers with effects against the prediction or without a result. Coding errors corrected in joc.96 Exp 2, 129 Exp 1, 227, 21 Exp 3 and 462 Exp 2; joc.129 Exp 2 added; authors' sample added for joc.108 Exp 2a and 2b; joc.182 and 235 were correct | Decided after seeing results: the papers were chosen because our effects differed from the prediction. Coding errors that agree with the predictions would not be found this way |
| 25 Dec 2026 | joc.250: lower RT limit 100 ms instead of 200 ms; analysis rerun | Articles with many fast outliers are revisited to verify whether the response required an independent decision, which takes longer than 200 ms. In self-paced reading the same key is always pressed, so no decision is needed; 200 ms removed 130 of 2208 reading times (6%). Decided after seeing results |
| 25 Dec 2026 | Coding check of all coded papers. 30 papers one by one: unexplained disagreement (15), disagreement with a logged reason (5), only null results (10). Scripts screened all other coded papers. Coding errors corrected in joc.17, 53, 77, 78, 145, 245, 324, 350, 368, 388, 420, 459, 463 and 501; missing experiments or effects added in joc.36, 77, 143, 157, 196, 329, 375, 448 and 463; joc.122 included (excluded before for a wrong reason); authors' sample added for joc.153 Exp 2 and joc.350. Per paper: docs/corrections_coding_check.md. Agreement before / after: agrees 94 / 100, largely 38 / 41, partly 20 / 13, does not agree 1 / 0, not comparable 2 / 2, waiting 1 / 1 | Decided after seeing results. The 30 papers were not a random sample, and a check of disagreements can only raise the rate of agreement; the scripts did not look at agreement. No analysis rule was changed |
| 25 Dec 2026 | joc.375 Exp 3: only the 30 participants who are also in the authors' final table (60); flagged as half of the sample | The shared raw file lacks the other 30 and holds 63 participants of what was probably a faulty first version (45% correct in the critical trials) |
| 26 Dec 2026 | The extension to other journals is left open: no journal, sampling rule or year range is chosen; Journal of Vision is no longer the candidate. Recorded: 194 papers of 2025 from Open Mind, CR:PI and Journal of Numerical Cognition went through stage 1 on 13 December, no data opened | The procedure is long and intensive; the topics of Journal of Vision are too far from the experiments studied here |
| 26 Dec 2026 | The registration becomes part of the supplementary materials of the article on lme_eff_sizes; it is not submitted to OSF as a preregistration | Without a next journal the document is a record of what was done, not a plan |
| 26 Dec 2026 | New version of lme_eff_sizes: equal weights for all cells of the design (r, variance pools, pairwise comparisons, simple effects); repairs for models without a slope and for accuracy analyses; interval for terms with more than one df; `clmm` with one predictor gets its p value (joc.73 Exp 1 and 2, joc.393 Exp 1) | In 2.0, r averaged the other factors by their numbers of trials while p tests equal weights (37 focal effects did not fit). Decided with the results of 2.0 known; tested on simulated data and, as 2.1, on five experiments |
| 27 Dec 2026 | Designs with empty cells whose model cannot estimate all coefficients: no r for a term when the share of a level of another factor differs by more than .05 between its levels | The rule depends on the design only; a rule based on the effect would leave out small effects more often |
| 27 Dec 2026 | Intervals of r computed for r/sqrt(1 - r^2) with the df of the test, converted back to r | Symmetric intervals excluded 0 more often than p < .05 (57 of 1,469 non-significant C3 and C4 values); coverage in simulations 89-96% before, 93-98% now |
| 27 Dec 2026 | Models without a random slope: the variation estimated from the data is added to the standard error of the interval, with a note; the p value of that standard error (p_ci) is given beside the model's p. Which p enters the z-curve and the share of significant effects is open | Simulated null effects: p < .05 in 4-27%, p_ci in 2-10%. 395 of 1,106 focal effects within participants; estimated variation > 0 for 151, of which 86 with p < .05 |
| 27 Dec 2026 | No rerun yet: one final run with version 2.3, together with joc.215 (not tried before 15 January 2027) | Evidence on the function is collected first |
| 28 Dec 2026 | Rule for random slopes written out: a factor gets a slope as soon as some participants (items) see more than one level; no minimum percentage. No analysis changes: the pipeline already worked this way | Simulation (scripts/optimize_lme/sim_partial_crossing.R, results/optimize_lme/sim/partial_crossing.csv): with 5% of the units crossed and a slope SD of 40 ms, p < .05 in 13% (participants) and 16% (items) without the slope, 8% and 7% with it. For Latin squares: Barr et al. (2013, 10.1016/j.jml.2012.11.001) |
| 28 Dec 2026 | joc.182 Exp 1: a participant id that occurs in two files (Exp 1a and 1b) counts as two people; all 96 kept. Analysis rerun | The two data sets are different. It may be one person who took part twice (same age and gender, as in 10% of the pairs of files). Neither is an outlier, and no conclusion depends on any single person. Because of the shared id, colour history had counted as within participants; same conclusions, but r of Distractor x Shape on -1000/RT (C3) changed from -.31 to -.10 |
| 28 Dec 2026 | joc.182 Exp 3a and 3b: participant = subject number, one per file (24 and 24 people instead of 29 and 25). Analyses rerun | In 7 files the first 48 trials have another id, with the same subject number, age and gender. Same trials and same conclusions; the C4 values are larger (Distractor, raw RT: .66 to .80 and .40 to .72). Found while checking the ids of Exp 1 |
| 28 Dec 2026 | Another function of the author, optimize_lme, is tested on part of the JoC analyses. Its results are not used here, and no model of the reanalysis changes because of it | Separate project (docs/optimize_lme_test.md). The first test led to the slope rule and the corrections of joc.182 above. It also gave an example of the open question on models without a random slope: in joc.135 Exp 2 none of our models converged; the one used has no slopes and gives p = .044 for Object x Colour, against .085 with slopes |
