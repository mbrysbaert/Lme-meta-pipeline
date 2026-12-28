# Progress

Updated by Claude as the work goes on. The newest status is at the top.

> New session? Read docs/handover.md first (rules, decisions, mechanics, state).

## Status

- Stage 1 screen of 2025 (four journals): done. 140 of 249 articles pass
  steps 1-4; 17 are pending, without full text (`data/stage1/screen.csv`).
- Runner 0.3.0 (13 Dec): terms dropped by order in the fallback, correlated model skipped for large designs, 20-minute limit per fit; the workflow pushes each experiment's results as soon as it is done.
- Stage 2, Journal of Cognition (42 articles): data inventory done
  (`data/stage2/manifest.csv`, `data/stage2/inventory/`). Specs are being
  written in batches of about 8 articles per usage window.

## Journal of Cognition: specs

| Batch | Articles | State |
| --- | --- | --- |
| 0 | joc.406 | analysed |
| 1 | joc.414, 417, 420, 427, 428, 446, 455, 456, 458, 459, 462, 466 | specs written; analyses running |
| 2 | joc.415, 416, 423 specs written; 453, 461, 467 excluded; 412 and 451 moved to batch 4 | done |
| 3 | joc.448 specs written; 437, 449 excluded; 457, 463, 469 to do; 464 moved to batch 4 | in progress |
| 4 | joc.408, 412, 433, 435, 436, 445, 451, 454, 464 (unusual files, headerless data with a Word codebook, complex designs) | to do |
| 5 | joc.404, 411, 422, 432, 438, 439, 441, 442 (no listing: PsychArchives, GitHub, missing links) | to do |

## Decisions and exclusions at stage 2

| Article | Step | Decision |
| --- | --- | --- |
| joc.414 | E7-unusable | raw Presentation event logs, one file per participant; focal measure is a fitted psychometric PSE |
| joc.417 | E6-aggregated | participant-level summaries only (d', criterion, mean confidence) |
| joc.427 | E9-analysis | focal effects are slopes of ratings over rating positions (continuous predictor) |
| joc.428 | E6-aggregated | participant-level means only |
| joc.437 | E7-unusable | raw lab.js event logs; colour response error must be reconstructed from colour-wheel angles |
| joc.448 E2, E3 | ~~E7-unusable~~ analysed since 25 Dec (coding check) | WRONG REASON, the column TimeType is in the files: the past/future coding of the words is only in Experiment 1's file (could be recovered from its word list); E1 analysed |
| joc.457 | E7-unusable | only pilot data and simulations shared, not the main study's data |
| joc.408 E1 | E7-unusable | between-group design, answer-option columns of the seven problems undocumented |
| joc.408 E2, E3 | E3-repeated | one test score per participant |
| joc.217, 220, 233 (2022), 422, 432, 438 (2025) | E5-request-form | PsychArchives Delivery Assistant request page (Level 0+: intended-use form; Level 1: Scientific Use Licence); not automated (user decision 14 Dec). Only Level 0 (joc.215) downloads directly. Checked 17 Dec |
| joc.22 (2018) | E9-not-categorical | focal analysis is a stepwise regression on continuous magnitude ratios |
| joc.35 (2018) | E9-not-categorical | focal moderator is depressive symptoms as a continuous score (task x CES-D) |
| joc.7 (2018) | E6-aggregated | only error counts per participant and condition (ID.xlsx) |
| joc.4 (2018) | E9-not-categorical | focal effects are temporal-context (central tendency, serial dependence) effects of continuous durations |
| joc.5, 12, 34, 43 (2018) | E6-aggregated | participant-level means per condition only |
| joc.41 (2018) | E7-unusable | no trial-level table in the shared files (pupil traces / scripts) |
| joc.66 (2019) | E9-not-categorical | individual differences (Gf, WMC) as continuous predictors of RT |
| joc.67 (2019) | E9-not-categorical | database of item norms |
| joc.80 (2019) | E9-not-categorical | item-level memorability correlations |
| joc.82, 83 (2019) | E6-aggregated | participant-level scores only |
| joc.33 (2018) | E7-unusable | supplementary zip (doi 10.5334/joc.33.s2) holds a MATLAB .mat file only |
| joc.9 (2018) | E6-aggregated | UCLan file holds solution rates (CRATs) per participant |
| joc.15 (2018) | E6-aggregated | UCLan file holds proportion correct per participant and sound condition |
| joc.92, 98, 104, 130 (2020) | E6-aggregated | participant-level summary tables only (joc.104: pilot summary) |
| joc.119 (2020) | E5-not-shared | no data link; the supplementary DOI resolves to a web page |
| joc.123 (2020) | E6-aggregated | supplement holds summary tables only |
| joc.127 (2020) | E9-not-categorical | psychophysical threshold estimation over a continuous rotation range, 5 observers |
| joc.103 (2020) | E9-not-categorical | focal question is whether the amount of overt rehearsal predicts span (continuous, individual differences) |
| joc.125 (2020) | E3-repeated | between-participant message conditions with one pre/post attitude score per person |
| joc.137 (2021) | E9-not-categorical | voluntary task switching; focal effects are continuous parameters (SOA increase, switch rates) |
| joc.176 (2021) | E9-not-categorical | focal effects are learning curves over miniblocks (continuous progress), fitted as learning parameters |
| joc.183 (2021) | E4-nodata | the only OSF link is a cited reference (Prasad & Linzen), not the idiom study's data |
| joc.200 (2021) | E9-not-categorical | focal effect is the numerical distance effect on log distance (continuous) |
| joc.202 (2021) | E9-not-categorical | focal claim is that subconscious corrections occur at all (an existence claim), not a condition contrast |
| joc.128, 133, 142 (2021) | E5-not-shared | OSF project private (API 401) |
| joc.141, 179 (2021) | E5-not-shared | UK Data Service ReShare (registration and login required) |
| joc.198 (2021) | E4-nodata | "available by email and on OSF" without a link |
| joc.152 (2021) | E6-aggregated | one recall score per participant and session |
| joc.203 (2021) | E6-aggregated | ERP condition means per participant |
| joc.173 (2021) | E3-repeated | the focal choice (own observation vs crowd) is one decision per participant |
| joc.209 (2022) | E9-not-categorical | focal predictors are bigram-frequency measures (ABF, minBF; continuous) |
| joc.222 (2022) | E9-not-categorical | serial dependence: bias as a function of the orientation difference (continuous, DoG fits) |
| joc.206 (2022) | E5-not-shared | SowiDataNet\|datorium (GESIS): download requires a GESIS registration and login (as UK Data Service, joc.141) |
| joc.204, 224, 243 (2022) | E5-not-shared | OSF project private (API 401); joc.224's second link (a6yuw) is the preregistration, no files |
| joc.210 (2022) | E7-unusable | raw Presentation logs (146) and EyeLink .asc files only (as joc.414) |
| joc.226 (2022) | E6-aggregated | figshare xlsx: one row per participant (test scores, ISV summaries) |
| joc.230 (2022) | E6-aggregated | WSU repository (doi 10.7273/000001465): E-DataAid means by subject x session x condition |
| joc.234 (2022) | E7-unusable | 698 MB zip checked (17 Dec): ExperimentalData.csv has per-trial conditions and event times only; the focal kinematic indices (digit separation, object roll) must be computed from raw marker trajectories (MotionData.csv), as joc.225 |
| joc.189 (2022) | E6-aggregated | OSF Data_JoCognition.csv: mean RT per participant and condition (C, NC); the GitHub link (robotology/speech) is the robot's speech software, not data |
| joc.216 (2022) | E6-aggregated | data only inside JASP files: 64 rows x 18 columns, one per subject (scores per list/test) |
| joc.236 (2022) | E7-unusable | raw EyeLink .asc files only for the attention-bias task (as joc.210); other tables per participant |
| joc.247 (2022) | E6-aggregated | one xlsx per experiment, 22 rows x 9 columns (participant x condition means) |
| joc.265 (2023) | E6-aggregated | xlsx files of participant means and RT/PE bin summaries only |
| joc.273 verbal recall (2023) | E6-aggregated | one proportion recalled per participant and block; the other three tasks analysed |
| joc.306 (2023) | E9-analysis | focal measures are mixture-model parameters (capacity, precision) estimated per participant and session (as joc.467) |
| joc.311 (2023) | E9-not-categorical | all experiments test proactive interference as a slope over trial number within mini-blocks (alone or x task) |
| joc.275 (2023) | E9-not-categorical | focal claims are linear trends over trial position 2-10 within sequences (RT, switch cost, Stroop cost) and their differences; switch/Stroop costs only "expected from past studies" |
| joc.314 (2023) | E5-not-shared | "Data will be made available at github.com/dcp-lab"; the organisation has no public repositories (GitHub API, 18 Dec) |
| joc.321 (2023) | E9-not-categorical | focal effect is perspective x OPT spatial-orientation score (continuous individual difference), glmer in the authors' s3_final_analysis.R |
| joc.316 (2023) | E4-nodata | "data will be made available at the Open Science Framework" without a link; the only OSF link (h4tjc) is the stimulus-generation code; the inventory's GitHub hit is papaja (a cited tool) |
| joc.309 (2023) | E6-aggregated | one row per child with condition means (e.g. BSTRTcongruent, BSTACCincongruent) per task; focal claims are skill-mathematics associations (individual differences) |
| joc.254 (2023) | E9-analysis | task development (German Accumulated Clues Task): proximity norming and exploratory item-level correlations; "we held no particular hypotheses" |
| joc.266 (2023) | E9-analysis | focal claims concern how many participants infer each causal structure (one structure choice per participant); per-cue predictions validate the classification |
| joc.339 (2024) | E5-not-shared | the paper's OSF project (3swhx) is private (API 401, 19 Dec) |
| joc.363 (2024) | E9-not-categorical | focal claims are correlations between statistical-learning measures and prediction effects / reading ability (individual differences) |
| joc.328 (2024) | E9-not-categorical | word-level database regressions (image-based frequency predicting concreteness / imageability ratings, sighted vs blind) |
| joc.370 (2024) | E6-aggregated | York University Dataverse (doi:10.5683/SP3/ZK7F38): one row per child with task scores (n-back proportions, spans, efficiency) |
| joc.398 (2024) | E5-not-shared | the stated OSF project (10.17605/OSF.IO/8GDM6) returns "Not found" from the OSF API (20 Dec): not public |
| joc.345 (2024) | E6-aggregated | one row per participant with session scores (beauty, fatigue, symmetry per day and condition) |
| joc.372 (2024) | E6-aggregated | subjectsFinal.csv: one row per participant with condition means |
| joc.367 (2024) | E6-aggregated | one row per participant with accuracy / RT scores; focal analysis is a multinomial processing tree model |
| joc.361 (2024) | E6-aggregated | Stroop.sav: one row per participant with condition RT / error summaries |
| joc.387 (2024) | E6-aggregated | per-participant capacity estimates (k) and proportions; focal claims are model comparisons |
| joc.337 (2024) | E9-analysis | focal claim is the test-retest reliability of participants' mean RTs (individual differences), not an experimental effect |
| joc.384 (2024) | E9-not-categorical | concept norming database; analyses relate similarity and context diversity across items |
| joc.391 (2024) | E9-analysis | vocabulary test development (item analysis, reliability, validity); no categorical experimental effect |
| joc.326 (2024) | E6-aggregated | ERP amplitudes averaged per participant x condition x electrode region (no trials) |
| joc.346 (2024) | E6-aggregated | one row per participant with counts of utilitarian responses and process-dissociation U / D scores |
| joc.347 (2024) | E9-not-categorical | item-pair level: body-map distances related to distributional semantic distances (continuous) |
| joc.338 (2024) | E6-aggregated | one row per participant with hit / false-alarm counts and condition accuracies / RTs |
| joc.349 (2024) | E6-aggregated | Exp1/2_serial.csv: proportions correct per participant x list type x serial position (no trials) |
| joc.369 (2024) | E6-aggregated | OSF.zip Analysis/: per-participant condition means and model parameter estimates |
| joc.373 (2024) | E9-analysis | trial-level data, but the focal claims compare learning-curve models (power vs exponential, BIC) fitted per participant |
| joc.341 (2024) | E6-aggregated | shared EEG and behavioural files are participant x condition means (MNE analysis means) |
| joc.390 (2024) | E9-analysis | focal claims concern hierarchical Bayesian MPT parameters (binding vs item memory), estimated from the three-alternative choices |
| joc.364 (2024) | E7-unusable | only raw eye-tracking archives (results_exp1.zip 3.3 GB, results_exp2.zip 3.0 GB, about 22 GB unpacked); the outcomes (grid inspections, fixations, placements per inspection) must be computed from gaze and event logs with the authors' Python code (as joc.436, joc.449) |
| joc.474 (2026) | E7-unusable | only per-participant MNE .fif files with single-trial pupil epochs are shared; the pupil measures would have to be computed from the raw signal |
| joc.478 (2026) | E6-aggregated | one comprehension score (0-7) per child and condition; no answers per question |
| joc.484 (2026) | E9-not-categorical | the mixed model has only continuous word and person predictors; the trial data are not shared either (norms and script only) |
| joc.476 (2026) | E5-request-form | PsychArchives Level 0+ for both the data and the code record (checked 23 Dec) |
| joc.486 (2026) | E9-analysis | focal claim is the correlation, across participants, between the size and the distance effect; both effects are regressions on continuous numbers |
| joc.489 (2026) | E9-analysis | validation of a working-memory battery: reliability and correlations of span scores |
| joc.492 (2026) | E7-unusable | focal tests are sample-by-sample regressions on gaze and pupil traces; the tables shared hold no eye data per trial, only the behavioural accuracy, for which no effect is predicted |
| joc.497 (2026) | E6-aggregated | only counts of remembered words per participant and condition, and only for Experiment 1 of 6; the other data files named in the scripts are not shared |
| joc.502 (2026) | E6-aggregated | one mean RT and error rate per participant and condition |
| joc.509 (2026) | E9-analysis | picture-naming norms: the comparison of Quebec and France is of H-values and modal name agreement per picture, which are item statistics of a group, not trial scores; no data link in the paper |
| joc.512 (2026) | E5-request-form | PsychArchives Sharing Level 1 (Scientific Use): download only through the request form |
| joc.519 (2026) | E6-aggregated | one mean fixation duration and time to first fixation per participant and emotion |
| joc.521 (2026) | E5-request-form | PsychArchives Sharing Level 1 (Scientific Use), data and code |
| joc.522 (2026) | E6-aggregated | one proportion correct per participant and condition |
| joc.91 (2020) | E6-aggregated | the shared file (figshare, private link) holds one mean per person, manipulation technique and time (3 items each), no item ratings |
| joc.154 (2021) | E9-analysis | simulation study of integrated speed-accuracy measures; no human participants |
| joc.208 (2022) | E7-unusable | focal tests are sample-by-sample regressions on the pupil trace, shared only as raw EyeLink .edf recordings per person; the colour-category bias is a mixture-model parameter tested against zero; data.xlsx is the colour-naming validation study |
| joc.16 (2018) | E9-analysis | focal measure is the phase of the pupil oscillation per presentation cycle, computed by Fourier analysis from raw eye-tracker traces, and its classification score (AUC) per person; perceptual dominance is the predictor, no response trials |
| joc.8 (2018) | E5-request-form | openICPSR E101179: download only after a login |
| joc.90 (2020) | E6-aggregated | per-participant IAT/evaluation scores only |
| joc.122 (2020) | ~~E7-unusable~~ analysed since 25 Dec (coding check) | WRONG REASON, Description.txt gives the codes of the test blocks: per-subject files give the test block, not which stimulus-timing condition it was (order counterbalanced) |
| joc.436 | E7-unusable | data only in one 650 MB zip; left out (user decision 14 Dec) |
| joc.441 | E5-not-shared | Dataverse files restricted (access request); authors not contacted |
| joc.442 | E5-not-shared | only supplementary material and stimulus scripts shared |
| joc.445 | E9-not-categorical | main test is a response bias against chance; the L1-L2 contrast could not be coded (word-louder responses not identifiable on equal-intensity trials) |
| joc.449 | E7-unusable | eye-tracking event files per participant and block (335 files); the focal measures are gaze reactivation indices |
| joc.453 | E9-analysis | focal test is learning of a delayed-reward choice against chance; no categorical contrast |
| joc.461 | E6-aggregated | one row per participant (percent recalled) |
| joc.467 | E9-analysis | focal measures are model fits per participant (power-law exponents, deviation from optimal allocation) |

Exclusion rule settled with the author (13 Dec, runner 0.4.0): accuracy as
the outcome, no participant cut-off; RT as the outcome, participants at or
below chance + 10 points (60% for two-choice tasks) excluded, computed over
all trials of the task, errors and RTs outside 200-3000 ms removed trial by
trial, and the retained participants' accuracy recorded (column
accuracy_retained) as a flag for the meta-analysis. All experiments are rerun.

### 14 Dec, batch 3 and 4 notes
- joc.463: all 56 shared session files are the spontaneous-microsaccade experiment; one spec.
- joc.469: filters taken from the authors' code (lex == 'm' for words; category == 'NONAN').
- joc.451: six specs from the authors' filtered .rds files (LTM benefit; benefit for new words).
- joc.412: E-Prime merged exports (UTF-16, two lines before the header); E1 ear and gender sessions and E2, RT and accuracy.
- joc.464: E3 from the authors' final .rds; E1/E2 are headerless text files, waiting for the codebook.
- joc.408, 433, 435, 445, 454: OSF answered with its sign-in page; the inventory now falls back to the storage server (rerun in progress).
- joc.436: data only in a 650 MB zip (above the download limit); to decide.
- joc.433: coding taken from the authors' SPSS syntax (first occurrences, awareness per word).
- joc.435 (4 specs), joc.445 (2: the categorical effect is L1 vs L2 stimuli; the main test against chance is not a categorical term), joc.454 (3, behavioural outcomes only; pupil data not shared as trials).
- OSF sign-in pages were caused by the view_only token being added twice; fixed.
- Batch 5: Dataverse added to the inventory (joc.404, 441); joc.411, 439, 442 being redone. PsychArchives (joc.422, 432, 438) has no simple file API: open.
- joc.404: three specs from the Dataverse trial files. joc.411: eight specs from the authors' filtered RTs (condition 0/1; 1 taken as incongruent, to check).
- joc.439: raw SRT files on GitHub; trial regularity must be reconstructed from the sequence with the authors' prepare-data.R. Deferred: needs a 'prepare script' option in the runner.
- joc.445: first filter wrong (TypeEssai is the pair type, not intensity); fixed to Intensi1 == Intens2.
- PsychArchives (joc.422, 432, 438): the DataCite record points to a DSpace item whose REST API lists no files (bitstreams empty; dc.relation.uri points to a second handle). Not solved: ask the user.
- joc.464 E1 (headerless MATLAB files, column names from the codebook plus a trial column) and E2 (lab.js rds) specs written.
- JoC 2018 open: joc.49 (finger-number congruency must be rebuilt per participant from counting hand), joc.46 (mouse-tracking .RDS; focal cues partly continuous), joc.16 (raw eye-tracking zip, skipped for size).
  Repositories not yet supported: figshare (added 14 Dec: joc.11, 20, 36, 48), UCLan data repository (joc.9, 15), openICPSR (joc.8, login), journal supplementary files (joc.19, 33).
- Journal supplementary files: the article XML lists <supplementary-material> with DOIs 10.5334/joc.N.sK, which resolve to the files (joc.33 checked). joc.19 being checked.
- joc.93 (2020) deferred: trial-level heaviness ratings in wide format (294 columns), needs a reshape via data.prepare.
- joc.101 (2020) deferred: small raw files per experiment, check design.
- joc.135 (2020) deferred: visual-world eye tracking (fixation reports).
- New tools: probe workflow (describe one file, R object or codebook: data/stage2/probe/), runner reader options skip/header/col_names/encoding, osf:<guid>:<path> addresses in specs.

### At the end of the project (user, 14 Dec)
- Deposit everything on Zenodo: repository snapshot (specs, prepare scripts, runner, results, es_*.rds),
  and the fitted models (fit_*.rds), which are now only GitHub workflow artifacts with limited retention.
  Download those artifacts regularly until then.

### Meta-analysis questions (user, 14 Dec)
1. Distributions of C1-C4 (R2; log scale needed, which can mislead casual readers: report medians and
   also show r for pairwise comparisons on a linear scale).
2. Main effects vs interactions, translated into the number of participants needed for adequate power.
3. How often C4_100 can be computed and how it compares with the study's own C4.
4. Distributions of the r values of C1-C4 for pairwise (one-df) comparisons: needs more data.
5. Presentation rule: show effect sizes as r = sqrt(R2) on a linear axis (unsigned for terms with more
   than one df), not R2 and not on a log scale: readers read squared values between 0 and 1 linearly,
   and R2 on a log axis compresses twice.
6. Trials per participant per cell for each effect (from the saved es_*.rds): main effects pool cells,
   interactions do not, so interactions typically have fewer trials per cell (C4_100/C4 median 1.36 vs 0.94).
7. Interactions in disguise (user, 14 Dec): main effects that are really tests of moderation, i.e. the
   paper tests an effect separately per group, condition, session or experiment and draws its
   conclusion from the difference ("effect in A, not in B"). Coding: in the spec's focal entry add
   `disguised: <name of the moderator>`; where the data allow, also fit the explicit interaction
   (pooled spec with the moderator as a factor). Questions: how often does this happen; does the
   effect appear in each subgroup; and how large is the real interaction compared with the main
   effects. Candidates already in the 2025 set: joc.411 (priming in single vs dual task, analysed
   separately), joc.412 (ear vs gender sessions), joc.451 (new words in LTM vs new lists per experiment).
8. Effect families and variants (user, 14 Dec): many "main effects" are an established effect tested in a
   new population (children, older adults, L2 speakers), a new language or material, or with a new
   tool/paradigm: implicitly a comparison with the original finding. Coding per focal effect:
   `family:` the canonical effect (e.g. semantic priming, switch cost, testing effect, Stroop
   congruency), and `variant:` none / population / language / material / method / moderator.
   Questions: how many distinct effect families does cognitive psychology study, once variants are
   grouped; does the effect replicate in each variant; and how do variant effect sizes compare with
   the family's (and the original's). The 2025 specs are to be coded afterwards from the papers.
9. Variance components (user, 14 Dec): for interpreting C1-C4, the shares of item intercepts, participant
   intercepts, slopes and residual. Collected from the saved es_*.rds into results/varcomp.csv
   (R/collect_varcomp.R, run by the workflow). The fitted structure (fallback_step) is recorded too,
   because a dropped slope leaves its variance in the residual. Note: specs without an item column
   (about half) have no item variance by construction.
10. z-curve (user, 15 Dec): main effects vs interactions. Two versions: (a) on our reanalysis p values
    (all hypothesized effects, unselected; z = qnorm(1 - p/2)); (b) on the authors' reported test
    statistics for the same effects (selected by publication). The difference between the two is
    itself informative. Needs: the reported statistic per focal effect (test, df, value, p), which
    the specs mostly lack ("see paper"); plan a reading pass over the papers' results sections at the
    end, with the list of focal effects per paper as input. Dependence: several effects per paper,
    so bootstrap by paper (or one effect per paper per analysis).
    Priority (user, 15 Dec): version (a), our own consistent reanalysis, and its patterns (main vs
    interaction, families, variants) rather than absolute levels; (b) the comparison with reported
    statistics is secondary, done at the end if at all.
First audit (JoC 2025, 163 effects / 24 papers): see the 14 Dec message; next step is JoC 2018-2026 in full,
then possibly a second journal for comparison.

### Decisions of 14 Dec (user)
- joc.436: left out and documented (data only in a 650 MB zip).
- Authors' condition-allocation code may be reused (runner option `data.prepare`: an R script in the
  study folder, adapted from the authors' code, that rebuilds conditions); the analysis itself stays
  ours and the same for all data sets. First use: joc.439.
- joc.420 RT: keep the standard model (all data sets analysed the same way); the difference from the
  paper (random intercepts only) is documented, not corrected.
- joc.446 accuracy: report both the Gaussian and the glmer result.
- RT upper limit: max(3000 ms, 2.5 x median correct RT of the analysed trials); all RT analyses rerun once under this rule (user, 14 Dec).
- PsychArchives (joc.422, 432, 438): excluded as E5-request-form (data only through a per-file request form). Report this as its own category.

## Journal of Cognition pilot: summary (14 Dec 2026)

**Flow.** 55 JoC 2025 articles harvested; 42 passed stage 1 (empirical, cognitive, trial-level data link).
At stage 2: 23 papers analysed (80 analyses of experiments/outcomes, all run without errors on
runner 0.4.0), 14 excluded, 5 open.

- Excluded (14): E3 one response per participant (joc.408 E2-3); E5 data not openly shared (joc.441, 442);
  E6 aggregated data only (joc.417, 428, 461); E7 data not usable as shared (joc.408 E1, 414, 437, 449, 457);
  E9 focal effect not a categorical contrast (joc.427, 445, 453, 467). joc.448 E2-3 excluded, E1 analysed.
- Resolved 14 Dec: joc.439 analysed (authors' condition code via data.prepare); joc.436 excluded (650 MB zip);
  joc.422, 432, 438 excluded (E5-request-form). Final: 24 papers analysed, 18 excluded.

**Against the papers.** Most focal effects match the papers in direction and significance. Two exceptions:
joc.420 RT (Group x Type interaction p = .37 here; the paper used random intercepts only) and
joc.446 accuracy (Relatedness x Frequency: Gaussian and glmer disagree in sign). joc.411's 0/1
condition coding was inferred from the data (condition 1 faster = congruent).

Full table: results/summary.md (C3 and C4 for each focal effect, both analyses).

## Results so far, compared with the papers

The full table (every focal effect, both analyses, N and retained accuracy)
is generated in results/summary.md by scripts/summarise.py. Checks against
the papers (14 Dec, runner 0.4.0, settled exclusion rule):

| Experiment | Key result | Check |
| --- | --- | --- |
| joc406 (2) | cardinality C3 .59 / .34, p < 1e-6; prompt n.s. | match |
| joc415 E1-E4 | reward effects small (C3 <= .06), mostly n.s. within experiments | not checkable: the paper's test is across experiments |
| joc416 E1, E2 | attraction (Match) C3 .40 and .27, p < 1e-5 | match |
| joc420 acc | group x type R2 .36, p < 1e-13 | match |
| joc420 rt | group x type R2 .003, p = .37 (110 of 112 participants kept) | mismatch: not the exclusion rule; the paper used random intercepts only (F with 16,178 df), the standard model has by-participant slopes for type |
| joc423 E1-E4 | no cue effect, no cue x novelty; novelty effect on RT | match |
| joc446 rt | relatedness C3 .22, p < 1e-12; relatedness x eccentricity p = .004 | match |
| joc446 acc | relatedness x frequency: Gaussian C3 -.11 (p = .006), glmer +.13 (p = .74) | the two analyses disagree in sign: to inspect |
| joc448 E1 | time x side congruency n.s. (low temporal demand) | match (predicted absent) |
| joc455 E1, E2 | pretesting effect C3 .42 / .47; interactions marginal | match |
| joc456 E1, E2 | congruency x partner task n.s. | match (failed replication) |
| joc458 | group x posture (vision phrases) C3 -.21, p < .001 | match |
| joc459 | plausibility x feedback C3 .09, p < 1e-5 | match |
| joc462 E1a/E1b/E2 | suffix effects; E1a suffix x position small but significant | mostly match |
| joc466 E1a, E1b | i-phonemes: valence C3 .15 / .20, p < .01; o-phonemes n.s. | match |

Notes (16 Dec): the sav reader drops SPSS value labels (haven::zap_labels), so
specs map the numeric codes by hand (joc.129, joc.145). New runner option
data.aux: extra tables read only by the prepare script (joc.161). joc.167
deferred: the choice on each trial has to be rebuilt from cumulative counts,
group from the zip folder. joc.121: Compatibility levels swapped after the
first run (coding inferred from the effect direction).

Candidate journal (user, 16 Dec): Journal of Vision (ARVO, open access, ISSN
1534-7362) to screen after JoC is complete. Expect many psychophysics papers
with few observers and continuous predictors (thresholds, psychometric fits),
so a higher E9 rate than JoC.
Harvest filter for JoV: exclude the Vision Sciences Society meeting abstracts
(published as JoV issues, thousands per year, own DOIs).

Stopping rule (user, 16 Dec): track how many papers are needed for stable
estimates. Per journal, after each batch, bootstrap by paper the key
quantities (median r for C3 and C4, main vs interaction, the C4_100/C4
ratio) and plot CI width against the number of papers. Work backwards from
2026 and stop a journal once the CI widths level off (target to be set with
the user, e.g. median r within +/- .02). Caveat: going backwards from 2026
describes recent practice; earlier years are then sampled only if needed.
JoC continues to completion (2018-2026) as decided on 14 Dec, as the
reference journal.
Refinement (user, 16 Dec): precision differs between main effects and
interactions because their numbers differ. The stopping rule is applied to
the scarcer category (per journal, whichever of main / interaction effects
has the wider CI, i.e. usually the one with fewer papers); a journal stops
only when that side meets the target.
joc.129 flag: only 9 of the 16 participants (SNo) remain after the
switch/modality filter; to check which trials carry Switch codes.
joc.153: .dat files are whitespace-separated (reader sep "").
joc.160: guessed coding confirmed by the effect direction (repet = transposed
letters: slower and less accurate); congruency null, as in the paper.
joc.153: reader needs type csv for .dat files.
joc.177 deferred: per-trial rows hold ratingGood/ratingBad (self) and
...Other columns; mapping of the rating columns to focus (self / teammate /
outgroup) differs by experiment and needs the paper's design per experiment
(probe: data/stage2/probe/joc177_exp1.txt).
joc.190 matches the paper (overlap effect in Exp 1-3, none in control Exp 4).
joc.153: all null in our analysis (paper: Exp 1 position-specific suffix
effect, not replicated in Exp 2); levels look right, effect direction n.s.
joc.208 deferred: focal effect is a sample-by-sample pupil trace (raw
eye-tracking files needed; as joc.56).
joc.207: the .txt files keep literal quotes in headers and values; prepare
scripts strip them.
joc.212 matches the paper: subtle target-RD binding (Exp 2 p = .003, Exp 1
n.s.), no distractor-RD binding; distractor-response binding in RT clear.
joc.207: files are space-separated with quoted strings (reader sep "").
joc.219: random block = penultimate block vs adjacent predictable blocks;
accuracy codes guessed.
joc.207: Exp 2 shows a within-category position effect (first better than
second, p = .0001; the paper reports Bayesian evidence against novelty
gating); Exp 1 and 3 n.s.
joc.219: Exp 3 random block much slower (p = 3e-9) with an interaction with
transition; Exp 1 n.s. Exp 2 accuracy code switched to 1 = correct (code 0
removed every trial).
joc.213 deferred: three-trial sequence analyses (n-2 accuracy x n-1/n
target and response sequence) over datasets with different layouts (prime-
probe files in Exp 2/A/B).
joc.218 deferred: lagged prime-probe miniblocks with numeric lag codes
(300000, 180000, ...); needs the authors' coding scheme.
Infrastructure (17 Dec): OSF returned 429 for many downloads in one run
(every run re-downloaded all data). fetch_data.py now paces requests, retries
429/5xx with Retry-After, copies a file already fetched for another spec;
analyse.yml keeps studies/*/data in the Actions cache between runs.
joc.225 deferred: headerless force-sensor files (FB2019/FB2021); column
meanings needed.
joc.221: masked priming clear (RT p = 2e-13), differs by prime type; no
L1/L2 difference in the priming profile (p = .14).
joc.227 Exp 2: selective contingency learning in accuracy (Validity x
Saliency p = 4e-7); RT validity effect in the unexpected direction (valid
slower, p = .03); to watch. Exp 1 now uses the Saliency column (sal held other
values).
joc.232: accuracy spec removed (every remaining trial correct in the posted
file); RT shows the PC effect (Congruency x List p = 5e-12).
joc.227 Exp 1: same pattern as Exp 2 (selective learning in accuracy; RT
validity effect reversed, p = 4e-5). Flag: the RT reversal in both
experiments suggests the Validity label may not mean the same in RT; left as is.
joc.235: Exp 1 variable-FP effect reversed (short FP faster, p = 9e-19) while
Exp 4 (same FPs) shows the usual direction; flag.
joc.229 (17 Dec run): RT Certainty p = 1e-11, Value p = 4e-9 (paper 1e-10,
1e-16): match; Certainty x Value p = .008 here vs p = .08 in the paper
(direction-only; the paper's RT trimming differs). Accuracy shows the inverse
pattern, as in the paper; both accuracy models fell back to random intercepts
only (fallback step 3), hence the extreme p values (1e-25, 1e-98).
joc.244 E1 respecified (17 Dec): the first specs crossed N-2 response x N-2
stimulus transition (the supplement's N-2 contrast, 2 x 2 x 2); the paper's
focal design is the N-X contrast, Task Transition x Episodic Match (full /
task-relevant / mismatch), rebuilt from episodic_match_of_response and
_of_stimulus. The run of the old specs was cancelled before any result.
joc.244 re-analysis (Schuch & Konrad 2017 + Schuch 2016 young adults, N = 56):
two .sav files pooled by prepare.R (aux set2); 2 x 2 N-X contrast, lag > 2
face repetitions removed (as in the paper). Specs joc244_re_rt / _acc.
joc.244 E1 (N-X specs, 17 Dec): RT N-2 repetition cost p = 1e-20, Episodic
p = 4e-15, interaction p = .93 (paper p < .001, < .001, .14): match.
Accuracy: N-2 repetition BENEFIT (ABA more accurate, r = -.05, p = .005;
glmer p = .0006), as in the paper (p = .011; against the prediction);
Episodic p = 1e-34 (match); interaction p = .049 / glmer .007 vs paper .065
(direction-only). Both E1 models fell back to intercepts only (fallback step
6: 3-level factor x crossed faces), so the p values of the main effects are
liberal.
joc.244 re-analysis (N = 56): RT N-2 repetition cost r = .10, p = 4e-8;
Sequence x Episodic p = .74 (paper p < .01, F < 1): match. Errors: repetition
cost p = .003 (glmer p = .08), interaction p = .16 / glmer p = 1.0 (paper
p < .01 and p = .25): match (glmer direction-only for the main effect).
Gaussian models fell back to step 7.
joc.257 (2023): 8 specs (Exp 1-3 RT/accuracy, Exp 3 lag-2 RT/accuracy). Choice
trials without each sequence's first trial; SS2 item-repetition trials only
(paper); lag-2 subset rebuilt in prepare.R (two preceding trials of the same
updating condition). The authors' R scripts could not be read through the probe
(read as a table); filters follow the paper's text.
joc.263 (2023): span scores in the paper; here trial-level recall success
(RepCorrTrial) for Exp 1 (Face x CL) and Exp 2 (Face), and Exp 2 parity RTs
(digit positions >= 2, loads 1-3) reshaped from wide columns in prepare.R.
joc.273 (2023): 5 specs (visual recall error, arithmetic and reading accuracy
and RT); space-separated quoted files (sep ""), reading file latin1.
joc.245 (2023): 14 specs from the authors' wrangled Exp_all_memData.csv:
delayed free recall, overall and conditionalised on correct immediate recall,
Exp 1-4 Load x Distractors, Exp 5 Load x Free time, Exp 6 (one-way, 3 blocks)
as two contrasts (Load at long free time; Free time at high load). Codes from
the authors' 01_wrangling.R (read with the new probe mode member = raw).
joc.259 (2023) DECIDED (user, 17 Dec): analyse trial by trial at LOW priority
(after the other 2023 papers), flagged 'focal claim re-operationalised'.
Original note: the focal tests are Fisher
tests on the proportion of participants per pool (lab students, web students,
Prolific, MTurk) whose data show each benchmark (verbal disruption, RT
primacy): one classification per participant (E3-like). A trial-level
reanalysis (Pool x Trial type; Pool x Serial position) is possible from the
long-format xlsx files but measures the hypothesis differently.
joc.261 (2023): focal measures (saccade-effect congruency, first-saccade
latency) exist only as eye-tracking samples, but the authors' fitted lme4
models (results/*.rds) carry the trial-level model frames. Runner: the rds
reader now takes model.frame() of a fitted merMod; probe.R describes it.
Specs next, once the factor codes are probed. The latency models are afex
mixed objects (x$full_model, needs lmerTest); runner and probe handle both.
Probe workflow: member = raw prints a file as plain text (R scripts); lme4
installed.

### PsychArchives re-checked (17 Dec, user)
Three access levels, checked record by record (17 Dec):
- Level 0 (Public Use): the Download button delivers the file directly
  (pada.psycharchives.org/bitstream/<id>; works from GitHub Actions).
  Only joc.215 (psycharchives.5605, Context_variability.zip,
  https://pada.psycharchives.org/bitstream/78970ddc-7083-4887-b11c-9fe4efccf233).
  To be specified.
- Level 0+ (Public Use, CC-BY/CC-BY-SA): the bitstream address opens the
  PsychArchives Delivery Assistant, a download-request page ("Intended use",
  emailed to the contributor; may be left unspecified) before the download.
  This is the request form of the 14 Dec decision: NOT automated. Papers:
  joc.217 (5364), 220 (5240), 233 (5356), 422 (15927). E5-request-form unless
  the user downloads the files through the page and supplies them (the
  pipeline then needs another way to fetch them; raw data are not committed).
- Level 1 (Scientific Use Licence): joc.432 (16034), 438 (14467).
  E5-request-form.

joc.261 (2023): 4 specs (Exp 1-2 saccade-effect congruency, glmer route; first
effect-congruent saccade latency, continuous, no RT trimming) from the model
frames of the authors' fitted models (reader rds -> model.frame).
joc.246 (2023): 4 specs (Exp 1-2 immediate serial and delayed recall; item
type x load x consolidation / presentations), registered report.
joc.215 (2022, PsychArchives Level 0) to do: 90 online PsychoPy CSVs + 10
offline files in one zip; conditions must be rebuilt following the authors'
dataPreprocessing_online.py (distractor keys from stimulus names); the
result xlsx files are participant-level.

JoC 2023 remaining (triage from inventories, 17 Dec; to confirm per paper):
- likely trial-level: joc.306 (70k rows), 311 (4 tables), 322 (25k rows),
  255 (22k rows x 365 cols, wide), 271 (TouchScope, 45k rows), 284 (62k
  rows), 275 (93 files of 2-2.6k rows), 282, 317 (93-column tables), 264.
- repository not listed: joc.318 (Mendeley Data), 314 (GitHub dcp-lab org:
  find the paper's own repo).
- likely aggregated or not categorical: joc.307 (460 rows), 254 (norms,
  100 rows), 321, 266, 309 (490 rows), 323, 324, 316, 256, 250.
- then joc.259 (low priority, trial-level re-operationalisation) and joc.215.

RT route (user, 17 Dec): every RT analysis is now fitted twice, lmer on raw RT
(ms, 'gaussian') and lmer on -1000/RT ('route: lmer -1000/RT'; responses per
second, sign kept so slower = higher), same trials and fallback sequence.
Rationale: transformed RTs usually give larger standardised effects (less
skew and heteroscedasticity); reporting both pre-empts the criticism of a
suboptimal analysis, and the comparison raw vs inverse is itself reported,
separately for main effects and interactions (removable interactions).
Cache key of RT specs extended, so all RT analyses rerun once (17-18 Dec).

Registration (user, 17 Dec): the project was NOT preregistered (the 13 Dec
protocol planned it but it was never filed). A draft registration following
the OSF Secondary Data Preregistration template is kept as a Claude doc:
https://claude.ai/artifact/1cNiZ1Kig6JLA27JhgJecb . To be submitted on OSF by
the user when JoC is complete, before any other journal is screened. Keep its
decision log (Part 7) up to date with every protocol change. Open: sampling
rule (user leans to a fixed sample per journal matched to JoC, ~100 papers).
joc.322 (2023): 8 specs (Exp 1-2 x words: Distortion x Frequency / nonwords:
Distortion x RT, accuracy). The two data files swap the column names
condition/format; Exp 2 RT in seconds.

Next 2023 steps (17 Dec, late):
- joc.271: DONE (18 Dec), 2 specs (accuracy, RT in s): Procedure (active vs
  passive touch) x Trial type. Experiment code 1 = active, 2 = passive, from
  group sizes (cleaned 88 vs 84; paper 91 active, 86 passive), via the new probe
  mode member = count:Experiment:Subject.
- joc.284: DONE (18 Dec), 2 specs (accuracy, RT): Required x Prime x
  Instructed and the 4-way with Condition; required response derived as in
  the authors' Experiment 2.Rmd (probe with member = raw and the view-only key:
  osf:28m6u?view_only=<token>:/path).
- joc.275: E9-not-categorical (18 Dec).
- joc.282: DONE (18 Dec), 8 specs: Exp 1 Group (sleep/wake) on cued recall and
  multiple choice, Group x Training (x Block) on semantic relatedness RT and
  accuracy (related trials); Exp 2 Group (AM/PM-test) x Delay (12/24 h) on
  recall and multiple choice, Group x Delay (0/12/24) on relatedness.
- joc.317 later: categorical focal (Ambiguous vs Unambiguous item-matched vs
  set-matched, picture-probe accuracy and RT), but 21 raw Gorilla session files
  (93 columns, data.files stacking) from which the conditions must be rebuilt.
- RT route (-1000/RT) reruns are queued behind the long run 50141226920
  (joc.246 Exp 1 fits); check that 'route: lmer -1000/RT' rows appear.

Raw RT vs -1000/RT (18 Dec, all 117 RT specs, 47 papers; signed r taken as |r|,
multi-df terms as sqrt(R2)): median |r| raw vs inverse, C3 main .082 vs .089,
C3 interactions .029 vs .034, C4 main .420 vs .470, C4 interactions .161 vs
.205; median per-effect ratio inverse/raw 1.04 (main) and 1.08-1.09
(interactions); inverse larger for 59-65% of effects. Significant (C3 p < .05)
raw vs inverse: main 70% vs 72%, interactions 39% vs 46%; 18 effects
significant only on inverse, 10 only on raw (of 215).
Checks (18 Dec):
- joc.246: item type, consolidation/presentations, load on immediate recall
  (not on delayed recall): match. Exp 1 ISR item type x load p = .042 Gaussian,
  glmer p = .16 (paper: BFincl = 9 on proportions, not surviving logit): match.
  Exp 2 delayed item type x load p = .004 (paper: inconclusive): mismatch.
- joc.261: Exp 2 compatibility on saccade congruency p = 5e-5 / glmer 1e-6
  (paper z = 7.25): match; Exp 2 compatibility x delay p = .22 vs paper .008:
  mismatch. Exp 1 compatibility p = .065 / glmer .052 vs paper z = 3.51,
  p < .001: direction-only (weaker; model frames from the authors' models).
  Delay strongly shifts first-saccade latency in both experiments.
- joc.322: distortion cost for words and nonwords significant on -1000/RT
  in both experiments (Exp 1 words p = .005, nonwords p = .023; on raw RT
  p = .36 and .18 in Exp 1), as in the paper (ex-Gaussian brms): match on the
  inverse scale. Exp 2 distortion x frequency raw p = .41, inverse p = .077 vs
  paper b = -6.9 (credible): mismatch. No accuracy effects (match).

joc.284 (18 Dec): both specs hit the 100-minute cap per experiment twice
(runs 50244842906, 50273156327) after the Gaussian model (650 participants,
62k trials, 4-way design with a 3-level between factor; R's per-fit time
limit cannot interrupt lme4's compiled code, so the fallback steps never run).
analyse.yml now writes a TIMEOUT marker at the cap and later runs skip that
folder until the marker is removed (or force). DECIDED (user, 18 Dec):
lighter start for joc.284 only: spec option random_start: no_item_slopes (no
item random slopes; participant slopes for the within factors Required, Prime,
Required:Prime kept; then the usual fallback). If it still hits the cap
(TIMEOUT marker again), joc.284 is excluded as a computational limit (code
E9-analysis, note "maximal model too large for the pipeline"); no further
attempts.

joc.271 check (18 Dec): RT procedure effect r = .59, p = 3e-16 (active slower;
paper t = -7.65, p < .001), interaction n.s.: match. Accuracy: procedure n.s.
(match); Procedure x Trial type glmer p = .014 / Gaussian .052 vs paper
z = -6.53, p < .001: same direction, weaker.

## Audit 2 (17 Dec 2026): 63 JoC papers, 380 focal effects (24 from 2025, 39 from 2018-2022)
Files: results/audit_2026-12-17/ (tables and figures; Gaussian-route estimates).
- Median r (paper-bootstrap 95% CI), main (60 papers) / interaction (45):
  C1 .037 / .018; C2 .044 / .020; C3 .094 (.071-.138) / .045 (.025-.062);
  C4 .39 (.27-.49) / .17 (.11-.23). Close to the 2025-only pilot.
- Participants for 80% power from C4 (one-df, approx N = 7.85(1-R2)/R2 + 1):
  main median 52 (IQR 13-323), interactions 482 (149-1500).
- C4_100 computable for 72% of main effects, 42% of interactions; median
  C4_100/C4 = .98 (main), 1.22 (interactions).
- One-df effects (312): quartiles r C3 main .04/.08/.21, int .015/.033/.076;
  C4 main .15/.37/.63, int .07/.13/.23.
- Precision: at 60 papers the CI of median C4 r is .22 wide (main) and .12
  (interactions), relative width ~.6; falls ~1/sqrt(papers); halving needs
  ~250 papers. The interaction side (34 papers with C4) sets the stopping point.
- z-curve 2.0 on our reanalysis p (zcurve 2.6, clustered bootstrap by paper):
  main ODR .62, EDR .43 [.20, 1.00], ERR .89 [.76, .99]; interactions ODR .37,
  EDR .23 [.08, .89], ERR .77 [.59, .92]. Input is unselected, so ODR vs EDR is
  not publication bias.
- Signed z (one-df): against prediction main 20% (3% significant), interactions
  38% (9%); interaction direction not coded in specs (to add: predicted
  direction field for interactions). Some codings were set from the observed
  direction (joc.78, 121, 160, 197, 411): bias towards 'as predicted'.
- Folded-normal mixtures on all |z| (z > 6 censored): main effects best fit by
  one broad curve of true effects (SD 4.4; ~9% near 0, ~2/3 beyond 1.96); null
  spike 8% [0, .26], not needed (bootstrap LR p = .14). Interactions need a
  null spike: 45% [.22, .64] + broad curve (p = .005); 'tiny but non-zero'
  (z ~ .8) fits almost as well. deconvolveR (signed, one-df): mean true z 2.25
  (main) vs 1.01 (interactions).
- Next audit: signed analysis with interaction directions; trials per cell
  from the fitted models; include joc.229, 244 and later papers.

## Check-in 18 Dec, 17:17

- Run 50302578458 sat for three hours without committing anything: after the
  per-experiment loop (which skipped joc.284 by its TIMEOUT markers), the final
  `run_all.R` call refitted every uncached experiment itself, with no cap and
  ignoring TIMEOUT. It fitted joc284_acc with the old (maximal) start in 2 h 06
  ("ok") and was 53 min into joc284_rt when I cancelled it; nothing was
  committed (results are only committed per experiment by the loop). Fix:
  the workflow now calls `run_all.R --tables-only` (no fitting), and `run_all.R`
  skips TIMEOUT folders unless --force. Pending run 50303554720 (old code)
  cancelled; fresh run dispatched with joc282 (8) and joc.284 (lighter start).
- Note for joc.284: the maximal-start accuracy model does converge given ~2 h,
  so the cap, not the model, was the limit. The user's decision (lighter start)
  stands; reported as a deviation.

joc.264 (2023): 6 specs (Exp 1-2 x go RT, go choice accuracy, go omissions;
Frequency high vs low within participants; go trials, practice block removed;
no item factor). The title's focal effect (faster SSRT with frequent stopping)
is a per-participant integration-method estimate, not a trial-level outcome:
that effect is E9-analysis; the go-trial effects of frequency were predicted
and tested in the paper (Table 2) and are analysed. Data: OSF vfm8b
'2. Data.zip' (per-participant jsPsych CSVs).

joc.307 (2023): 1 spec (landmark sequence accuracy, Position 10 levels x
Order realistic-first/abstract-first; Order derived as in the authors' Rmd).
Position as contr.sum omnibus instead of the paper's polynomial trends:
flagged "focal claim re-operationalised" (unlike joc.275/311, position here
is a 10-level factor in the authors' own model, not a slope over trials).
joc.318 (2023): 2 specs (RT, accuracy; Congruency x Instruction x SOA, all
within). Data on Mendeley Data (the paper's own deposit, public API listing;
codebook PDF not read): condition code read as stimulus position, response
side, SOA index; checked against the key column on the first rows (second
pair = key side, accuracy 2 = correct). SOA index 1-5 assumed to be -200 to
+200 ms (labels only; contr.sum omnibus is unaffected).
joc.314: excluded (no public data at the stated GitHub organisation).
joc.321: excluded (continuous focal moderator).
Probe raw mode now also prints the text members of a zip (scripts).

joc.282 check (Exp 1, so far): sleep vs wake, multiple choice p = .018
(Gaussian) / .010 (glmer) vs chi2 p = .008; cued recall p = .049 / .046 vs
p = .042. Match. Remaining joc.282 specs (Exp 1 SR, Exp 2) still running.

## Check-in 18 Dec, 19:30

Runs 50336555378 (dispatch) and 50338081694 (push) completed; no TIMEOUT markers.
- joc.284 with the lighter start (no item slopes) fitted in 7 min (acc) and
  13 min (RT). Accuracy 3-way p = .0002 (Gaussian) / .0003 (glmer) vs
  F(1,633) = 14.1, p < .001; 4-way p = .40 / .34 vs .149. RT 3-way .54 / .83
  vs .266; 4-way .78 / .26 vs .635. Match. Flag: random-effects start
  simplified (decision log 18 Dec).
- joc.282 rest: E1 SR accuracy training .86 / .98, group x training .17 / .24
  vs .972 / .370 (match, n.s.); E1 SR RT training .12 / .17 vs .205,
  interaction .85 / .88 vs n.s. (match); E2 recall group x delay .022 / .028
  vs .029 (match); E2 MC .15 / .11 vs .117 (match); E2 SR accuracy .87 / .81
  vs .816 (match); E2 SR RT group x delay .040 / .055 vs .099 (stronger here).
- joc.264 E1: go RT p = 3e-14 / 4e-16 (match); omissions .010 / 2e-12
  (match); choice accuracy glmer p = 8e-5 (match) but Gaussian p = .91 (errors
  near floor, 1-2%). n = 49-50 vs 41: the authors' exclusions (SSRT
  assumptions) are not applied. E2 failed: Exp 2 has practice blocks 1 and 6
  (frequency 'null'); filter fixed as in the authors' Exp 2 script, rerun.
- joc.307: Gaussian Position p = 3e-22, Position x Order p = .047 (paper:
  trends p < .001; order x linear .007). glmer route: Position p = .38,
  Position x Order p = .99, implausible next to the Gaussian; TO INVESTIGATE
  (probably near-perfect cells at the first positions inflating the Wald SEs,
  Hauck-Donner). Not adjusted for now; flagged.
- joc.318: RT Congruency p = 1e-13 / 5e-14 (match); Instruction x Congruency
  x SOA .0016 / .0005 vs .005 (match). Accuracy: congruent more accurate
  (C3 r = .33), which confirms accuracy 2 = correct; 3-way .006 (Gaussian) /
  .38 (glmer); the paper ran Friedman tests per instruction (not comparable).

Remaining 2023 triage (next check-in): joc.254 (ACT, wide .sav per participant:
check whether columns are item responses), 266 (wide test/training CSVs per
participant: same question), 309 (one row per child: likely E6), 323 (reco
870 rows, freerecall: check), 324 (22,208-row table: trial-level candidate),
256 (per-participant files ~1,160 rows: trial-level candidate), 250 (2,208 /
2,304-row tables: trial-level candidate); then 317, 215, 259.

## Check-in 18 Dec, 21:34

- joc.264 Exp 2 (practice blocks 1 and 6 removed): go RT p = 8e-14 / 6e-19
  vs t(45) = 9.54 (match); choice accuracy 5e-5 / 6e-7 vs t(45) = -3.90
  (match); omissions glmer 3e-13 (match), Gaussian .31 (floor). n = 63-64 vs
  46 (authors' SSRT exclusions not applied).
- joc.307 glmer route explained: every participant contributes exactly one
  trial per landmark position, so participant random slopes for Position are
  not identifiable. lme4 nevertheless returned a non-singular, convergent fit
  with slope SDs up to 37 on the logit scale, which inflated every Wald SE
  (pairwise p .85-.98, omnibus .38 / .99). Not Hauck-Donner. Scan of all 139
  binomial route fits: only joc307_seq has such an SD (next: joc456_e1_acc
  12.6, a near-ceiling slope with plausible p values, left as is; then all
  < 2.4). New runner rule (18 Dec): a random slope enters the maximal
  structure only if some grouping unit has more than one observation in a
  cell of the term's factors; dropped slopes are listed in run_info
  (slopes_unidentified). Gaussian fits with such slopes are singular and were
  already dropped by the fallback, so cached results are unaffected; joc307
  is rerun (run_info removed).

Triage, 18 Dec 21:34:
- joc.250: trial-level RTs (DataAnalysis/data46.csv, view-only token
  854d125c524a4f7b944576c95c655395; also data_fr.csv, data_spanish.csv):
  participant, item (48 pseudowords), training YES/NO, group 1-3, rt; only
  correct trials kept (accuracy all 1). Write specs next: read the paper for
  the focal training x group design.
- joc.324: item-level 7-point ratings (Rescaled Data/451A_mega-data_7pt-item.csv,
  347 participants x 64 headlines, Condition inoculation/control, item names
  carry type and Pre/Post). Candidate for an ordinal spec (Condition x Time x
  real/fake). Write next.

Discussion points for the final results (18 Dec, author): see docs/discussion_notes.md.

## Check-in 18 Dec, 23:37

- joc.307 rerun (identifiability rule): participant slope for Position dropped
  (slopes_unidentified "participant: Position"). glmer Position p = 6e-9
  (Gaussian 3e-22; paper linear z = -7.28): now match. Position x Order glmer
  p = .13, Gaussian .047 vs paper order x linear p = .007 / order x cubic .015:
  weaker with the 9-df omnibus (re-operationalised, flagged).
- joc.324 (2023): 4 specs, one per replication team (Bad News Bears, Fake
  News Dudes, P-Hackers, Team Bikes); ordinal truth ratings from the authors'
  item-level file, Game (BNG vs Tetris, between) x Time (pre/post, from item
  names) x Truth (real/fake); focal: the three-way interaction (improved
  discernment). Item = Tweet (name without Pre/Post).
- joc.250 (2023): 1 spec (French data46.csv; Training x Spelling, group 1-3 =
  consistent / preferred / unpreferred as in the authors' Rmd). Spelling as a
  3-level omnibus instead of the focused contrast: flagged. data_fr and
  data_spanish are the Spanish comparison data of another paper: not analysed.

Triage notes: joc.266 test files are wide (one prediction rating per cue per
participant: TestPredictions_A, _B, _AB, ...), i.e. item-level responses in
wide format; check the focal cue x group contrasts next. joc.254 is a
paradigm-development study (box ratings Schachtel1-N per participant): check
for a hypothesised categorical effect. joc.256: the inventory only reached
the BFDA tool repo; locate the paper's own per-participant files.

## Check-in 19 Dec, 02:11

- joc.250: Training p = .006 (Gaussian) / .12 (-1000/RT) vs t = 2.24, p = .031
  (Gaussian match; the paper used log RT). Training x Spelling omnibus p = .44
  / .63 vs the focused consistent-vs-unpreferred contrast p = .046: mismatch,
  expected dilution of a 1-df effect in a 2-df omnibus (flagged
  re-operationalised).
- joc.324: all 4 specs failed at factor coding. Causes: (1) unquoted YAML
  levels [false, true] parse as booleans (FALSE/TRUE), so no value matched;
  (2) some item names lack the dot before the suffix (e.g. Emo.PetNewsPre_1)
  and capitalisation varies (IMP.ABC / Imp.ABC). Fixed: levels 'fake'/'real',
  Time from the suffix Pre_n / Post_n with or without a dot, Tweet names
  lower-cased; tested on a mock file (coding passes). Scan of all specs: no
  other boolean levels.

- joc.323 (2023): 3 specs (free recall details, MEPS relevant steps,
  AUT creativity score as ordinal; Induction ESI/No-ESI x Time PRE/POST, both
  within; 13-15 older adults). Recognition and associative recognition files
  are d' per condition (aggregated): those outcomes not analysed.

## Check-in 19 Dec, 05:17

- joc.324 (fixed derivations, all ok): three-way Game x Time x Truth:
  Bad News Bears p = .71 / .70 (paper F < 1), P-Hackers .74 / .71 (F < 1),
  Fake News Dudes .21 / .46 (p = .10), Team Bikes .18 / .22 (p = .04).
  Match for 3 teams (n.s.); Team Bikes mismatch (n = 84 here vs 88 in the
  paper's F(1, 86); ANOVA on participant means vs trial-level model).
- joc.323: Time (training) p = 2e-6 recall, 2e-5 MEPS, 3e-20 AUT (paper
  p < .001: match); Induction MEPS p = .001, AUT .0008 / .001 (paper baseline
  p < .01: match); recall Induction p = .12 vs baseline-only p < .001 (paper:
  the induction difference disappears after training, interaction p = .03;
  our main effect averages over both sessions: partial).

- joc.256 (2023): data on OSF 4dqzb (osf_expt1.zip, osf_expt2.zip; one
  Inquisit file per participant). 6 specs: affective priming RTs, Exp 1-2 x
  H2a (Congruence x prime type no-go vs go), H2b (no-go vs untrained), H3
  (congruence for non-food primes). Item = target word. H1a/b (liking ratings
  pre/post by training status) still to do: needs each food image's go/no-go
  set (values.go_set / values.nogo_set and image names).

## Check-in 19 Dec, 08:26

- joc.256 Exp 1 (first run): H2a Congruence x Prime type (no-go vs go)
  p = 7e-6 / 3e-6, H2b (no-go vs untrained) p = .008 / .0007 (paper: both
  supported): match. H3 (non-food primes) p = .98 / .42 vs extreme evidence
  in the paper: mismatch, probably because values.prime_type / values.congruence
  are Inquisit values that are not reset on every trial. Exp 2 failed: its
  files have no 'values.' prefix. All 6 specs now take prime type and
  congruence from the trial codes (go_con, nogo_inc, untr_con, nonfood_inc,
  ...; listed with the new probe mode count:<g>:<id>@<zip member>) and use
  each experiment's own column names; rerun.
- Liking hypotheses H1a/b: post-training ratings carry the type in the trial
  code (go_R_Liking, nogo_R_Liking, untr_R_Liking); pre-training ratings
  (UFS_VAS_Liking) must be matched by image name (stimulusitem1). To do with
  a prepare.R.
- joc.317: 12 Gorilla session files (lists A/B, separate OSF urls); condition
  from the sentence file names (Amb / Unamb / SemUnamb), response rows
  Zone Type response_keyboard. To do.

## Check-in 19 Dec, 11:36

- joc.256 rerun (trial codes), all ok. Exp 1: H2a p = 3e-5 / 5e-6, H2b
  .003 / .0006 (match); H3 (non-food congruence) .12 / .017 vs extreme evidence
  in the paper: weaker (route model significant). Exp 2: H2a 4e-4 / 4e-6
  (match, replicated), H2b .29 / .013 (paper: not replicated for untrained;
  Gaussian matches), H3 .07 / .018 (weaker). The paper used median RTs per
  condition and participant; our trial-level models keep all trials within
  200-3000 ms.

JoC 2024 started (46 papers without screening exclusion). First two:
- joc.386: 2 specs (RT, accuracy; Congruency 4 levels x Colours fewer/more
  than five; focal Congruency and the interaction; practice removed).
- joc.397: 2 specs (RT, accuracy; misspelled items only; Type brand/word x
  Similarity similar/dissimilar; focal Similarity and the interaction).

## Check-in 19 Dec, 14:39

- joc.386: Congruency RT p = 9e-10 / 3e-13, accuracy 9e-13 / 5e-15 (match);
  Congruency x Colours accuracy .30 / .23 vs .31 (match, n.s.); RT .097 / .033
  vs F(3,138) = 12.71, p < .001 (weaker; 54 sessions kept vs 47 after the
  authors' < 75% accuracy exclusion).
- joc.397: Similarity RT p = 6e-5 / 7e-5, Type x Similarity .019 / .012
  (paper b = 15.25 and 24.66, CrIs exclude 0: match); accuracy Similarity
  .029 / 9e-30, interaction .053 / 2e-18.

- joc.350 (2024): 4 specs (Exp 1A L1, Exp 1B L2 x RT, accuracy; word
  trials; Relatedness x Prime type transparent / opaque / form). Web and lab
  samples pooled by prepare.R as in the paper (modality not modelled).
- Next 2024: joc.353 (truth ratings coded A / L / 2-5: read the data
  dictionary before mapping the scale ends), joc.357 (two accuracy columns
  per row, Museo / Frame: reshape by prepare.R; Perspective 1PP / 3PP).

## Check-in 19 Dec, 17:41

- joc.350 (all ok). L2 (Exp 1B): Relatedness RT p = .014 / 6e-4 (paper
  chi2(1) = 88.53), interaction .92 / .92 (n.s. in the paper): match. L1
  (Exp 1A): Relatedness .001 / 2e-7 (match), Relatedness x Prime type .30 /
  .24 vs chi2(2) = 9.83, p < .001: mismatch (the paper also had vocabulary and
  test-score moderators and testing modality in the model). Accuracy: no
  relatedness effects (paper reports RT only for the focal tests).

- joc.353 (2024): 1 ordinal spec (truth ratings 1-6 per the data dictionary;
  encoding rows with A/L key presses removed); Repetition x Accent (accent
  group between participants).
- joc.357 (2024): 1 spec (prepare.R reshapes MuseoAccuracy = allocentric and
  FrameAccuracy = egocentric into rows); Perspective 1PP/3PP x Memory type.

2024 papers without inventory tables (checked 19 Dec): joc.344 ResearchBox
1539 (peer-review passcode in the paper: try the public box), joc.380 OSF
mr85k lists 99 files but no readable table (check formats), joc.398 OSF
8gdm6 shows 0 files at the top level (check components), joc.402 figshare
dataset (list via the figshare API), joc.370 no repository link in the paper
(check the text for a data statement).

## Check-in 19 Dec, 20:43

- joc.353: Repetition p = 1e-6 (Gaussian) / 2e-60 (clmm) vs z = 7.93,
  p < .001; Accent .51 / .65 and Repetition x Accent .80 / .46 (paper: none):
  match. (The clmm p is far smaller than the Gaussian one; check its random
  structure in the final audit.)
- joc.357: Perspective .29 / .27 vs chi2(1) = 1.34, p = .247; interaction
  .79 / .76 vs .758: match.

- joc.360 (2024): 4 specs (Exp 1 online, Exp 2 in person x RT, accuracy;
  target-present trials; predictable = early + late vs random). The paper's
  2 x 2 (predictability x time in trial, random targets binned by onset) is
  not reproduced: flagged re-operationalised.

## Check-in 19 Dec, 23:47

- joc.360: RT Predictability Exp 1 p = 7e-5 / 2e-11 (paper .003), Exp 2
  .004 / 8e-5 (paper .02): match. Accuracy Exp 1 .20 / .038 (paper .38:
  Gaussian match, route significant); Exp 2 .087 / .083 vs p < .05 (weaker).

- joc.332 (2024): 2 specs (RT, accuracy; Switch x Flanker x Language;
  focal Switch, Switch x Flanker and the three-way). Codes 0/1 as in the
  file; flanker sign to be checked against the paper (flankers slower).

## Check-in 20 Dec, 02:49

- joc.332: Switch x Flanker x Language RT p = .007 / .015 vs t = -2.12
  (match); Switch .051 / .014; Switch x Flanker .70 / .52; errors: no
  effects (match). The 0/1 meaning of Flanker does not affect these tests
  (Flanker main effect not focal, so its sign is not reported).

- joc.401 (2024): 1 spec (probe RT, refreshed vs unrefreshed; trials with
  correct responses to both cues, catch trials removed, as preregistered).
- To do (2024): joc.395 (four paradigms, sequential-effect type in column
  sttype 0-7: decode from the paper or scripts; distributional analyses are
  the focus, but mean-RT sequential effects are categorical); joc.375
  (Exp 2 jsPsych batches: trial-level visual search with reward-related
  distractors; Exp 1 eye-tracking shared as means only: E6 for Exp 1).

## Check-in 20 Dec, 05:51

- joc.401: Probe (refreshed vs unrefreshed) p = .005 / 3e-5 vs BF10 = 12.27
  (match). n = 49 of 60 (11 participants with probe accuracy <= .60 removed
  by our RT rule).

- joc.395 (2024): 4 specs, one per paradigm (interference, 2CRT, task
  switching, visual search; between-participant samples). prepare.R codes
  repetition vs alternation of the paper's critical attribute (congruency,
  S-R, task, target dimension with targets present in n-1 and n) within
  participant and block, removing practice, the first two trials per block
  and post-error trials (tested on mock data). Focal: Sequence; StimType in
  the model (2 x 2 as in the paper). Distributional analyses not reproduced.

## Check-in 20 Dec, 08:54

- joc.395: Sequence (repetition faster) p = 8e-12 / 2e-13 (2CRT),
  5e-18 / 1e-23 (task switching), 7e-8 / 1e-11 (interference), 9e-12 / 3e-20
  (visual search); paper: all repetition benefits with CIs above 0, VS
  F(1,55) = 66.45: match for all four.

- joc.375 (2024): Exp 2 spec (three Prolific batches stacked; instructed
  phase; Distractor high/low x Instruction general/informative x Group
  colour/value). Version labels colour_valid / value_valid read as the
  instructed-colour / instructed-value groups (to confirm against the group
  sizes). Exp 1 (eye tracking): shared as participant means only, E6.

Check-in rhythm (author, 20 Dec): one check-in every 8 hours (was 3) to save
usage; each check-in schedules the next 480 minutes later.

## Check-in 20 Dec, 16:58

- joc.375 failed ("undefined columns selected"): the three Prolific batch
  files have different column sets, so file stacking failed. Now one file plus
  two aux files, stacked on the needed columns by prepare.R; rerun.

- joc.402 (2024): figshare 25962127 (Data.zip with E1.csv, E2.csv; R scripts).
  4 specs (Exp 1-2 x RT, accuracy; Congruency x Visibility rating 0-3;
  filters as in the authors' E1.R). The authors model fast and slow RT halves
  separately; one model here (flagged).
- joc.344: ResearchBox 1539 is public and lists trial-level files
  (data_perccorr_RT_rating_all_raw.csv, per-participant data_string files),
  but the page offers no plain download links (JavaScript); find the box's
  download endpoint next.
- joc.380: OSF mr85k holds MATLAB .mat files (per participant): needs a .mat
  reader (R.matlab) in the runner and the probe; to do.

## Check-in 21 Dec, 01:07

- joc.375 Exp 2: Distractor p = 2e-8 / 1e-6 (paper F(1,183) = 35.95),
  Distractor x Instruction 3e-4 / 4e-4 (F = 11.75, p = .001): match;
  three-way .55 / .43. n = 194 (paper 185 after its exclusions).
- joc.402: all 4 failed: the zip member pattern '^E1[.]csv$' is matched
  against the extracted file's full path; now '(^|/)E1[.]csv$'. Rerun.

- joc.393 (2024): per-participant wide files (26 items with time and rating
  columns, condition between participants): reshape candidate for an
  item-level ordinal analysis of the framing effect; to do.

## Check-in 21 Dec, 09:09

- joc.402 Exp 1: Congruency RT p = 7e-6 / 9e-6, Congruency x Visibility
  6e-5 / 7e-6 (paper fast half F = 21.73 and F(3,30) = 7.96, slow half
  F = 9.68 and 8.96, all p < .01): match; accuracy 6e-4 / 8e-5 and 2e-4 / 2e-4.
  Exp 2 failed: no probeTrial column (no probe trials) and an extra SOA factor
  (0 / 150 ms) as in the authors' E2.R; fixed, rerun.

- joc.390 (2024): trial-level binding task (E1-E3 raw files, probe_type,
  binding_type, cultural group): spec next check-in.

## Check-in 21 Dec, 17:13

- joc.402 Exp 2 (SOA factor, no probe trials): Congruency RT p = 1e-4 / 2e-6,
  Congruency x Visibility 4e-6 / 6e-5; accuracy 2e-4 / 7e-6 and 1e-10 / 8e-10.
  The paper reports priming modulated by visibility in Exp 2 as in Exp 1
  (exact Exp 2 statistics not copied into the spec): match in direction and
  significance.

- joc.368 (2024): 2 specs (DataDCR.rda; new pairs only). Exp 1: WM load
  2/4 x LTM load 0/2 interaction; Exp 2: LTM load at WM load 4.
- Next: joc.335 (38 per-participant files, grammaticality decision with
  transposed words), joc.329 (Data_OSF.xlsx + key), joc.325 (273 PsychoPy
  files), 359, 342, 351, 364, 382, 388, 393, 344, 380.

## Check-in 22 Dec, 01:16

- joc.368 Exp 1: WM load x LTM load on new pairs p = .25 / .24, against an
  LTM effect at WM load 2 (BF10 = 1.39e5) and none at WM load 4 (BF10 = 0.75):
  mismatch (the paper's evidence is a simple-effect contrast; our 2 x 2
  interaction is not significant). Exp 2 failed (single DV value after the
  filter): its LTMload column holds long / short, not 0 / 2. LTM pairs now =
  set size - WM load; rerun. Probe now reads uncompressed .RData and latin1
  strings.
- joc.329 (2024): 1 spec (Exp 1 RT, Mapping single/double x Type homograph/
  synonym x language group; errors and outliers removed by the authors).

## Check-in 22 Dec, 09:26

- joc.368 Exp 2: LTM load at WM load 4 p = .98 / .94 vs BF10 = 0.08 (no
  effect): match.
- joc.329: Mapping p = 5e-12 / 2e-13, Mapping x Type .030 / .021 (homograph
  cost larger), Mapping x Group .52 / .69 (no group difference): match.

- joc.342 (2024): 3 specs (children, adults lab, adults online; retention
  accuracy, Prediction pred vs nonpred; authors' compiled retention files).
- Next 2024: joc.382 (E2.csv trial-level visual search, 76k rows), 388
  (LAB_tbpm1.xlsx trial-level clock checks), 351 (Gorilla 2AFC zip), 364
  (check data files beyond code.zip), 359, 335, 325, 393, 344, 380.

## Check-in 22 Dec, 10:10 (new session)

- joc.342: all 3 specs had failed ("column not found: subject_id"): the files
  are quoted and SPACE-separated, and the runner only guesses comma, semicolon
  or tab. Now `reader: {type: txt, sep: ' '}`; rerun.
- All new specs of this check-in were first run through run_experiment.R in the
  workspace on small mock files with the same column layout (reading,
  prepare.R, derive, filter, coding); fits were stubbed. This does not check
  the real data values.

New specs (6 papers, 30 specs):
- joc.335: 2 specs (RT, accuracy; Ungrammaticality TW / control x Presentation
  serial / parallel; grammatical fillers filtered out). File has 37
  participants, paper 34.
- joc.393: 2 ordinal specs (Exp 1 parts / whole; Exp 2 mechanistic / control /
  functional, omnibus), wide ratings reshaped by prepare.R. (The 41 devices are
  the items; the note of 21 Dec said 26.)
- joc.351: 2 accuracy specs (Exp 1 clap / whisper, Exp 2 syllables / tones; motor
  task vs listening, rebuilt from stream order and set as in the authors'
  script). Exp 1's file holds all participants (about 190); the authors kept
  34 + 34 (headphone screening, motor task not done as instructed). Standing
  rule applied (no authors' exclusions), but here it may dilute the
  manipulation: point for the author. Exp 3 is a correlation (E6 / E9).
- joc.382: 10 specs. One planned pairwise comparison per spec: distractor
  interference (low-probability location vs absent) and statistical learning
  (low vs high). Exp 1 RT, learning and test phase; Exp 2 RT and accuracy,
  learning phase (both) and test phase (statistical learning), x cue group.
- joc.388: 6 specs (Exp 1 laboratory, Exp 2 online x timing error of the
  prospective response, response given or not, clock checks per minute).
  Focal: Block x Clock-speed (and x Minute for the checks). Observation =
  one required response, or one one-minute interval. Clock-speed codes from
  the authors' Rmd (lab 1 / 2 / 3 = faster / slower / regular; online
  1 / 2 / 3 / 4 = self-regulated / faster / slower / regular); online group 4
  is read as the paper's control group.
- joc.359: 8 specs (Exp 1 computer, Exp 2 virtual reality x switch / mixing
  costs x RT / accuracy; Language x Trial). Exp 1 from the raw trial file,
  Exp 2 from the authors' compiled files (RT outliers already removed).
- joc.364 excluded (E7, see table).

Still open in 2024: 325 (one PsychoPy csv per participant), 344 (ResearchBox
download), 380 (.mat files).

First results of the same run (p Gaussian / route model), checked 22 Dec, 10:25:
- joc.342: Prediction children p = .66 / .65, adults lab .78 / .77, adults
  online .67 / .67 (paper: no prediction error boost, p = .669 across ages):
  match.
- joc.335: TW x Presentation errors p = 8e-8 / 1e-7, RT .001 / 1.5e-4 (paper
  z = 7.01, t = 5.20): match. TW main effect errors 2e-5 / 5e-4 (z = 4.65,
  match); RT .068 / .023 vs t = 2.66 (Gaussian weaker, route significant).
- joc.351 Exp 1: Condition 1e-6 / 4e-7 (paper chi2 = 15.45: match), but
  Condition x Group .27 / .25 vs p = .003: mismatch. We analyse 186
  participants, the paper 68 (screening not applied): see the point above.
- joc.351 Exp 2: Condition .19 / .21 (p = .12: match); Condition x Group
  .072 / .078 vs p = .05 (borderline, same direction).
- joc.359 Exp 1 mixing RT: Language 2e-5 / 4e-6, Trial 6e-16 / 5e-16,
  interaction .97 / .011 (paper p = .67: Gaussian matches; on -1000/RT the L2
  cost is larger). Mixing errors: Trial 2e-4 / 9e-6, interaction 3e-4 / 7e-8
  (larger cost in L1), Language .042 / .17 (p = .15, route matches): match.
- joc.359 Exp 1 switch errors: Language 2e-4 / 4e-8, Trial 1e-5 / 6e-12,
  interaction .73 / .24 (p = .11): match.
- Still running: joc.359 (rest), 382, 388, 393.

## 22 Dec, 10:35-11:10: author's answers, dry run, joc.351 quality check

Author: (1) analyse joc.351 with and without the dropped participants, note the
discrepancy, check the quality of the dropped ones; choice for the
meta-analysis open. (2) Dry run approved; optimise the work for 8-hour
check-ins (handover, section 6). (3) Model name in the commit line: fine.

joc.351 Exp 1 (results/adhoc/joc351_quality/; joc351_e1_authors). The authors'
criteria rebuilt from the shared files (headphone test >= 5 of 6 AND an analysed
recording) give 73 participants (36 clap, 37 whisper); the paper reports 34 + 34.
- Interaction Condition x Group: everybody (186) p = .27 / .25; authors' sample
  (73) .017 / .013 with our model, .0019 with the paper's random intercepts only
  (paper .003); headphone test passed (155) .12; all dropped (113) b = -0.09,
  p = .46. The interaction differs between kept and dropped (three-way p = .005).
  Main effect of the motor task: p < .05 in every sample.
- Quality: 31 failed the headphone test, 82 passed but have no analysed recording.
  Careless responding is rare everywhere (4 of 73 kept, 4 of 113 dropped).
  Headphone failures do not differ from the kept (accuracy in the listening
  stream .59 vs .61; only more audio errors, p = .01). Those without a recording
  tend to be weaker: listening accuracy .557 vs .606 (p = .06), accuracy when
  confident .55 vs .67 (p = .009; one of 16 uncorrected tests), but still above chance.
- 20,000 random selections of 36 + 37 from everybody: 1.1% give an interaction as
  large as the authors' sample. So chance selection is an unlikely explanation;
  the recording criterion is related to the effect. A possible harmless reason:
  clapping too loudly or background noise masks the stream, so dropping these
  people removes harm done by clapping. Not testable from the shared data, and
  the paper mentions no preregistration of the criteria.

joc.388 Exp 2 corrected: the control group is group 1, not 4 (found in the dry run:
0.77 checks per minute against about 2.4 in the paper). After the correction
checks Block x Clock-speed p = .089 (paper .090) and x Minute 1e-6 (paper < .001);
timing .095 (.053); completion .90 / .99 (.560): match.

Other results of the batch:
- joc.359 Exp 1 switch RT: Language 8e-5 / 2e-6, Trial 3e-6 / 4e-6, interaction .20 /
  .59: match. Exp 2 mixing RT 5e-5, 8e-20, .004 (route .40; paper .01), mixing errors
  .52, .097 / .003, .002 / 5e-5 (route matches); switch RT 3e-6, .092 / .035, .013 /
  .028 (paper .07 and < .001), switch errors .003 / .14, 2e-6 / 5e-4, .50 / .99: match.
- joc.382: all 10 match (Exp 2 test phase, Distractor x Group RT 6e-4 / .007, paper
  < .001; the main effect .017 / .005 vs .085, weaker in the paper).
- joc.388 Exp 1: completion .002 (paper .034) and checks x Minute .020 (.012): match;
  timing .017 vs .065 and checks Block x Clock .47 vs .007: mismatch (80 participants
  here, 65 in the paper after health and awareness exclusions, 19% dropped).
- joc.393: Exp 1 2e-15 (F = 111.7); Exp 2 .036 / .073 (p = .036): match.

Work list (scripts/queue_next.py --list): JoC 2025 is complete, but 29 papers of
2018-2023 have neither specs nor an entry in the exclusion table (deferred, or never logged).

## 22 Dec, 11:00: author's decisions, cheaper handovers

Author agreed to all proposals: (1) everybody is the primary sample, the authors' sample a
sensitivity analysis (joc.351 Exp 1 and later cases); (2) both analyses when the authors dropped
more than 20% and their selection can be rebuilt; (3) the 29 leftovers of 2018-2023 after 2026;
(4) batches of 8-10 papers, 8-hour rhythm, a new chat after 3-4 check-ins.
New sessions made cheap: CLAUDE.md (start page), scripts/status.py (live state), docs/state.yaml,
scripts/close.sh, scripts/specgen.py; the state section left handover.md.

## 22 Dec, 11:15: one new chat per check-in

Author agrees to try it: test at tonight's check-in and switch if it works, without waiting for
him. Criteria, lock and fallback: handover.md, section 6a.

## 22 Dec, 18:06 check-in: batch 325, 380, 471, 472, 474, 475, 478, 481, 483, 484

Coded 7 papers (38 specs, incl. 2 sensitivity analyses); excluded 474, 478, 484 (table above). None failed.
- joc.325 (Exp 1-4, RT): validity and validity x cue format as in the paper in all four (Exp 4 interaction
  .11, paper .28). The folder of Exp 1 holds 147 complete files, the paper reports 119 participants: reason
  unknown. Authors' samples rebuilt for Exp 1 (118 left, paper 100) and Exp 3 (102, paper 101): same conclusions.
- joc.380: cue codes 0 / 1 / 2 are not documented; read as neutral / negative / positive because only that
  order gives the paper's means (1840 / 1600 / 1350 ms; paper 1846 / 1586 / 1317). Both effects match.
- joc.471 (data on Mendeley, not linked in the paper): all RT effects match in Exp 1-3. In Exp 3 (cued) the
  200 ms limit removes 14% of the correct trials, so means are 15-20 ms above the paper's.
- joc.472: feeling of rightness and reversals match; Exp 1 choices: Dilemma ns here (.47, items random; paper
  .002 without items). Decision times: Language .087 (paper .005) in Exp 1 and < .001 in Exp 2 (match);
  -1000/RT points the other way (Exp 1 r = -.27), probably through very fast clicks (not checked).
- joc.475: Exp 1-3 match, incl. slower congruent than neutral in Exp 3. Error rates are higher than in the
  paper (time-outs count as errors here; the authors' outlier rule probably removed them). Exp 4 (12 stimuli, random):
  RT .01, errors .31 (paper < .001 without items); 26-29 participants here, 24 in the paper.
- joc.481 (Exp 1.0, 1.3-1.5): serial position, condition and interaction reliable in all, as in the paper.
- joc.483: Action Goal and Action x Movement Goal match in both experiments; Action x Task Goal ns, as in
  the paper (Exp 2 .18, paper .08).
- joc.351 authors' sample: rerun after an edit of the notes, unchanged.
New in the pipeline: Mendeley listing, OSF folders and whole projects as zip, wildcards, .rar, Matlab reader.
New-chat test (handover 6a): criteria 1, 3, 4 held; 2 failed (up to five dry-run rounds, two allowed).
fresh_chats stays locked; next check-in in the old chat, same test.
Question for the author: the lower RT limit of 200 ms (state.yaml).

## 22 Dec, 19:30: lower RT limit, evidence (scripts/adhoc/joc472_low.R; simple model with random intercepts)

joc.472, Language effect on the first decision time, t for RT / t for -1000/RT, by lower limit:
- Exp 1 (median 23.5 s): 200 ms 1.76 / -3.73; median/10 3.28 / -1.19; median/6 3.89 / 0.48.
- Exp 2 (median 21.6 s): 200 ms 5.60 / -1.30; median/10 7.55 / 1.37; median/6 8.63 / 4.46.
Fast clicks are the cause: in Exp 1 all 76 answers below 1 s are foreign-language ones, from 9 people.
Median/6 removes 5.9% and 5.4% of the trials that pass the present limits.
At the fast end, joc.439 mixed loses 21161 of 76882 correct trials (28%) outside 200-3000 ms, with an RT
deadline below 1 s, so nearly all are < 200 ms: a learned sequence lets people prepare the response.
joc.471 Exp 3 (valid response cues) loses 14%. No rule changed yet.

## 22 Dec, 19:25: lower RT limit settled (author)

Lower limit = max(200 ms, median / 6), mirror of the upper limit; 100 ms instead of 200 where the response
can be known before the stimulus (joc.471 Exp 3, joc.439 mixed). Rerun: the 12 analyses with a median above
1200 ms and these two; the other analyses are unaffected (exclusions$rt_rule only forces the rerun).

Reruns under the new lower limit (22 Dec, 14 analyses): nothing changes for 157, 17, 271, 359, 380 and hardly
for 273, 335. joc.472: Language on decision time Exp 1 .087 -> .0003 (paper .005), Exp 2 < .001 -> < .001; -1000/RT
no longer points the other way (Exp 1 .68, Exp 2 4e-5, same direction as RT); its Exp 1 interaction becomes
.015 (was .74). joc.471 Exp 3: same conclusions. joc.439 mixed: 55721 -> 66933 trials, Context r .41 -> .58, and
Context x Instructions .39 -> .024 (-1000/RT .75 -> .003): a changed conclusion; compare with the paper.
Author's Word copy of the protocol (13 Dec, 09:32) returned with all changes tracked; protocol.md log completed.

## 23 Dec, 03:04 check-in: batch 476, 477, 485, 486, 489-494

Coded 4 papers (8 specs, incl. 1 sensitivity analysis); excluded 476, 486, 489, 492 (table above); open 477, 490 (state.yaml).
- joc.485 (PsychArchives Level 0): RT2 SOA and task switch match; accuracy: task switch matches. SOA x Sequence ns.
- joc.491: contingency, episodic retrieval and CL x PCL reliable as in the paper; the effect of the preceding
  pair is weaker here (p = .066 RT, .015 -1000/RT; paper p < .001 with random intercepts only). Means agree in
  size (-34 vs -32 ms contingency). Accuracy analysis still running at the close.
- joc.493: authors' sample rebuilt exactly (175 of 244). Both samples: absolute and relative prevalence reliable,
  their interaction and dangerousness ns, absolute x dangerousness p = .010 / .023 (paper .043): all match.
- joc.494: replication failure confirmed: binding .082, binding x feedback .075 (paper < 1 and .072); means within
  10 ms of the paper. Negative feedback = "reagiere schneller" and error messages. Accuracy still running at the close.
- joc.439 mixed (question of 22 Dec): the paper reports deterministic and random blocks separately and gives no
  RT test of Context x Instructions, so .024 cannot be checked; its diffusion model concludes that people prepared
  the response before the stimulus, which supports the 100 ms limit.
Repaired: the dry run now covers every spec changed since the last completed one (waiting runs were replaced by
newer pushes) and names a factor with one level instead of crashing.
New-chat test: criteria 1-3 held, 4 not strictly (section 6a). fresh_chats stays locked.

## 23 Dec, 09:10: accuracy limit for RT analyses, evidence (results/accuracy_survey.csv, 172 primary RT analyses)

Participants excluded: now (chance + 10) 2.7%, in 54 analyses; at chance + 40% of the distance to perfect 4.7%, 59 analyses
change; at 50% 7.0%, 83 change; at 60% 11.2%. Losing more than 20% of the people: 2 / 8 / 14 / 25 analyses.
Median participant at or below the 50% point: only joc.464 Exp 1 (.704) and joc.271 (.727). Low accuracy can also be a
minority of careless people in an easy task (joc.325 Exp 3: 22% below 70%, median .98). No rule changed yet.

## 23 Dec, 09:15: accuracy limit for RT analyses settled (author)

Participants need chance + 40% of the distance to perfect; no RT analysis where the median participant is at or
below the 50% point. Removed: joc271_rt, joc464_e1_rt (their accuracy analyses stay). Rerun: the 57 analyses that
lose people (exclusions$acc_rule only forces the rerun); the others are unaffected.

Reruns under the new accuracy limit (23 Dec): 56 of 57 checked (joc494_e1_rt still running: check it at the next check-in).
Participants 5110 -> 4907; 104 focal effects, median |r| (C3) .046 -> .048 for RT, .048 -> .050 for -1000/RT.
Crossing .05, RT: only joc.197 Exp 1 Overlap (.0504 -> 2e-7): one of 61 people was dropped; the raw RT model also lost its
participant slopes (fallback step 5), but -1000/RT keeps them and gives 8e-7. -1000/RT: joc.153 Exp 1 three-way
.046 -> .057; joc.197 Overlap x FeatureType .084 -> .022; joc.257 E3 lag Updating x Lag .098 -> .016.
Registration draft: methods paragraph and decision log updated (rev 18). Word copy of the protocol sent again.


## 23 Dec, 12:00 check-in (Claude Opus 5.6)

Coded: joc.490 (4 analyses), 495, 496, 499, 501 (30 analyses). Excluded: joc.497, 502 (E6-aggregated).
Not yet coded: joc.500 (OSF error 500), 503 and 504 (data found, open; notes in state.yaml), 477.
Leftovers: joc491_e1_acc CL p 1e-7, ER 3e-9, PCL .19, CL x PCL .068. joc494_e1_acc S x R .057 (glmer .024), x Feedback .74.
joc494_e1_rt under the new accuracy limit (n 72): S x R .10, x Feedback .066; conclusions unchanged. All 57 reruns are now checked.
Dry runs, cell means against the papers:
- 490: Exp 1 congruent / incongruent 593-606 / 628-645 ms (paper 597 / 632). Fits still to come.
- 495, 499 match; 495 Exp 1 cued recall is at floor (1.4%, as in the paper).
- 501: >50% dropped by the authors; their samples (360, 352) rebuilt as sensitivity analyses.
Fits: 495: no predictability effect in Exp 1, as in the paper; Exp 2 -1000/RT .005, accuracy .057, where the paper finds none
(RT ps > .269, accuracy ps > .447). Ours is the 2-df test over the three levels (condition means 684 / 680 / 687 ms), the paper tests
two contrasts with neutral; its larger SEs (next point) play a part too.
Priming is much stronger than in the paper (Exp 1 accuracy p 3e-5 against .076; Exp 2 1e-9 against .026). Same data and means
(85.6% primed, 81.4% unprimed). The effect agrees, the SE does not: the paper's contrast has weights 1, 1, 1, -3, so .384 (SE .217)
per unit against our SE of about .09. The script on OSF has random intercepts only, which would not give so large an SE;
cause not found.
496 Exp 2: Seek x Prime x Valence p .0009 (RT), 3e-7 (-1000/RT). Exp 1: PrimeTask x Prime x Valence .68 (RT), .0066 (-1000/RT);
paper F(1, 96) = 6.70, p = .011. The raw RT model misses it, the inverse one finds it.
501 authors' sample Exp 1: Group x Knowledge p 8e-19 (paper z = 7.75).
Pending: joc490 (all), 495_e3_afc (rerun), 496 e1_acc, e2_acc, e2_prime_rt, 499 (both), 501 e1, e2, e2_authors.
Technical: stack_tables drops nameless columns; clmm is refitted with ucminf when nlminb does not converge (same model; the optimizer
is in run_info; found with joc499_e1_learn, not yet confirmed to work); failed probes are repeated.
New-chat test: not all criteria held (section 6a); question to the author.

## 23 Dec, 17:30: every check-in is a new chat from now on (author's yes)

fresh_chats: on; the old chat's reminder is deleted. All pending fits have arrived and are unchecked: joc490 (4), joc495_e3_afc,
496 (one), 499_e1_memory, 501 (two). joc499_e1_learn still fails: ucminf does not converge either.

## 23 Dec, 18:07 check-in (Claude Opus 5.6; first new-chat check-in)

Coded: joc.477 (3 analyses), 500 (2), 503 (3), 504 (4), 507 (7), 508 (4), 510 (3), 511 (8): 34 analyses, 8 papers.
Excluded: joc.509 (E9), 512 and 521 (E5, PsychArchives level 1), 519 and 522 (E6), 8 (E5, login).
Results of the previous batch:
- 490 Exp 1: congruency p 5e-18 (paper F = 171), vibration .17 (.184), interaction .21 (.269); accuracy .0004 (.010), .94 (.744), .81 (.812):
  match. Exp 2 (Bayesian in the paper): congruency only, as in the paper.
- 495 Exp 3 2AFC: predictability .59, x group .49 (paper: all ps > .458): match.
- 496: Exp 2 accuracy Seek x Prime x Valence .0003, in the direction of the RTs. Exp 1 accuracy: nothing.
- 499 memory: congruency x memory .005 (significant in the paper), three-way .56 (ns): match.
- 501: Group x Knowledge p 6e-26 (Exp 1) and 6e-41 (Exp 2) with everybody, 8e-19 and 7e-29 in the authors' samples: match.
- 499 learning: a third optimizer setting does not converge either. The runner now keeps the Gaussian analysis when no optimizer
  converges and reports the ordinal one as missing (run_info: models$route). Provisional: the author
  is asked (questions_open); protocol.md and the registration are not changed until he answers.
Dry runs, cell means against the papers:
- 477 Study 1: 70 people = the paper's number before exclusions; confidence 44.2 / 48.0 (paper 44.6 / 48.7), accuracy .622 / .586 (.63 / .59).
  Both workbooks (2020, 2021) are Study 1. Study 2 crosses two continuous measures (E9).
- 503: matching .74-.84 per cell (paper .75 / .77 per stimulus type). Focus and on-task thought are measured, not manipulated.
- 504: the tasks are told apart by the time from tone to gratings; `ins` = True means true information, checked with the counts of
  unexpected trials per section in the paper (9, 6, 9). Checked in one file only (person 01), where one block has 7 instead of 8
  unexpected trials in its first section; not followed up. Choices .94 (stable, true) to .12-.20 after the reversal, as in the figure.
- 507: Exp 1 has 5280 trials per region, where 216 x 24 = 5184: some people have more than one row per item (cause unknown).
- 508: Exp 1 RT 655 / 690 / 680 / 700 (paper, means of participants, 694 / 744 / 731 / 756): same pattern, slow people give fewer
  responses in a fixed time and weigh less here. Exp 2 638 / 695 / 704 / 712 (paper, trimmed, 625 / 678 / 692 / 696); the file holds 132 of
  the 136 people of the paper.
- 510: 1195, 1244 and 548 trials with a look at the area = exactly the paper's numbers. Exp 2 Goal: the crossover of the paper.
- 511: everybody in the raw file (681; 646 for RT); the authors' six pilot people (preprocessed data only) are not in it.
- 500: the paper reports no means in the text; 508 / 523 ms, 16 ms effect.
Fits so far: 507: garden path after the verb .018 (t = 2.11), gender .00001 (t = 4.99), complementiser x gender .006 (t = -2.38), Exp 2 none,
Exp 3 interaction .005 (t = 2.26) at the verb: match; after the verb .17 / .031 (t = 1.99): partial. 508 Exp 1: RT trial type 2e-18,
presentation 4e-5, interaction 1e-4 (all significant in the paper); accuracy nothing (.038 for the interaction in the logistic model): match.
511: switch cost RT 2e-50, accuracy 7e-8 (RT significant in the paper).
The negative sign of TrialType x Presentation (508) IS the predicted direction: with both factors coded by their main effects, a larger
alternation cost on control trials gives a negative product.
Dry-run rounds: 504 needed five (address, text in time columns, task coding), 510 two, 507 Exp 3 two.
Technical: xlsx reader with `sheets:`; section 4 of the handover. Probes for the next batch are queued.

## 23 Dec, evening: joc.499 settled (author)

The Gaussian analysis of enjoyment by learning success is reported without its ordinal counterpart (no optimizer converges). Logged in
protocol.md, handover.md section 3, the spec's notes and the registration's decision log. The fit itself is still to come.
joc.511: cued RT, free accuracy and free RT hit the 100-minute cap; question to the author (questions_open).

## 23 Dec, evening: joc.511 settled (author)

Cued RT, free accuracy and free RT start without by-item slopes (exception as for joc.284); TIMEOUT markers removed, rerun started.
Logged in protocol.md, handover.md section 3, the three specs and the registration's decision log.


## 24 Dec, 02:09 check-in (Claude Opus 5.6; new chat)

Coded: joc.20 (2 analyses), 46 (4), 49 (1), 514 (1), 517 (2), 518 (3), 520 (2), 523 (6): 21 analyses, 8 papers. Excluded: joc.16 (E9).
Added: joc.511 authors' sample (4), a sensitivity analysis that the 20% rule required and that was missing (412 of 681 kept).
Results of the previous batch against the papers:
- 477: pair accuracy .54 (paper .12, ns): match. Pair confidence .056 (paper .01, 64 people; here 70): partial. Remembering p 2e-21: match;
  accuracy x remembering .083 (paper .002): mismatch (the paper's ANOVA has 2192 error df, it treats trials as independent).
- 499: learning: congruency x accuracy 5e-14 (Gaussian only, now finished); memory: congruency x memory .005: match.
- 500: RT .005 (4.8e-5 for -1000/RT), accuracy ns: match. 503: three effects as in the paper (.63, .067, 2e-5): match.
- 504: prior .003, phase x environment 4e-16, cueing effects 3e-4 (accuracy) and 6e-7 (RT), interactions with prior ns: match;
  switches: environment x prior .060 / .034 (paper .01): partial.
- 510: Exp 1 nothing, Exp 2 goal speed x scene .0015 (paper .002), path nothing: match.
- 511: switch cost match. Reward x interference and reward x group nothing, reward effect on voluntary switching nothing: match with the paper's null
  results; order of rewards in the first half (vts_half1) .58 (paper 95% CI excludes 0): mismatch with everybody, see the authors' sample.
New papers, cell means against the papers:
- 20: Exp 2 .440 / .569 (category) and .496 / .551 (colour), paper .439 / .569 and .494 / .548: equal. Exp 1: T1_ACC in the shared file is reversed
  (1 on 9% of the trials; the paper has 90-92% correct), so 0 = correct; the file holds 17 of the 26 people. Identity .27 / .46 (.278 / .492), colour .51 / .59
  (.393 / .509). A first run with T1_ACC = 1 was wrong and is replaced.
- 46: 1149 utterances, 1101 with video, as in the paper; b signs equal. Cues are measured, not manipulated.
- 49: 675 / 680 (left), 684 / 691 (right), paper 680 / 686 over hands. Raw RT .007 (paper .004), -1000/RT .11: the effect depends on the scale.
- 514: only word type x key is categorical; the interactions with age and activity are continuous (E9). p .15 (raw), .027 (-1000/RT), paper .467
  (log RT, neutral words coded in the middle).
- 517: everybody (71; the authors kept 60). Crowding .701 / .632 / .608 (paper .78 / .70 / .68), path .759 / .730 / .735: same pattern, lower with everybody.
  Item = layout + orientation, which occurs at every level (first run used the 60 single sequences: rerun).
- 518: 1130 / 1180 and 1160 / 1230 (paper 1129 / 1187, 1150 / 1218). Which pictures fit the classifier is not shared; inferred from the
  order of the stimulus columns, confirmed by these means.
- 520: 82.8 and 83.5 ms slower (paper 82.8 and 82.3). 523: number of people as in the paper; pair 3 fastest in Exp 1c. No RT means in the paper's text.
First fits: 20 Exp 2 lag 2e-10, lag x task .011; 46 .003 to .058 (paper < .01 to .04); 518 2e-4 twice, x language .37; 520 9e-4, .001;
523 all < 1e-7: match.
Technical: reader `mat` without `vars` takes the one trial matrix (columns V1, V2, ...); probe.R prints the structure of Matlab files.
Dry-run rounds: 20 Exp 1 two; 517 two (item definition); 511 authors' sample two; all others one.

Reruns, same check-in: 20 Exp 1 (0 = correct): lag 1e-5, lag x task .013: match (paper < .001, .032). 517 with crossed items: crowding 2e-9: match;
path .072 (paper single .031, multiple .076): partial. 511 authors' sample (417 people; 412 in the paper, the 5 too many because the unconfirmed
diagnoses cannot be identified): switch cost RT 5e-39, accuracy .031; reward on voluntary switching .59, x group .50: match (null in the paper).
First half: .57, everybody .58, paper b = -0.192, 95% CI [-.343, -.041]: mismatch in both samples, so the choice of people does not explain it. The paper's
model also has age, gender and ability as covariates and leaves out errors, trials after errors and RT outliers; not followed up.


## 24 Dec, 10:09 check-in (Claude Opus 5.6; new chat)

Coded: joc.56 (2 analyses), 59 (4), 62 (6), 73 (6), 76 (4), 85 (4), 86 (2), 89 (4): 32 analyses, 8 papers. Excluded: joc.91 (E6: the figshare file holds
one mean per person, technique and time), joc.154 (E9: simulation study). No results of earlier batches were waiting.
Dry run, cell means against the papers:
- 56: the authors' trial-level file (acc_pup.csv, 3660 trials, 60 people, 61 of 64 words) replaces the pupil samples; 89.7% correct (paper 90%). Pupil time course left out.
- 59: expectancy CS+ / CS- 5.86 / 1.73 and 6.04 / 2.06 (paper 5.82 / 1.78, 6.03 / 2.07); liking -0.91 / 1.16 and -0.17 / 1.56 (paper -0.90 / 1.08, -0.17 / 1.56).
  Exp 2: the later ratings are stored by word, not by order; the first version had this wrong (visible only in the cell means) and is replaced.
  Liking (21 points) treated as continuous. No item effect (two words). IAT not analysed: the authors say they had no prediction for it.
- 62: the paper analyses the negation effect as a difference score; here it is the factor Current, so the paper's main effects are interactions with Current.
  Initiation times: 19% of the trials (Exp 1; 16% in Exp 2) are below 200 ms and fall out by the standard rule; the paper keeps them.
- 73: expectancy ratings 2.58 / 6.73 and 4.56 / 5.12: equal to the paper. RTs count from word onset.
- 76: paper Exp 1 607 / 667 / 676 ms by block type, 703 / 596 by SOA; here about 654 / 688 / 710 and 728 / 641: same pattern, slower because the authors
  drop trials > 2 s. One person recomputed with their cutoff approximates their own table (block and SOA codes are right). Exp 2: 31 people, paper 30.
- 85: Exp 1 congruity 96 ms (paper 86); Exp 2 congruity 19 ms (paper 21), but it is not larger for digits above 5 (paper 28 vs 17 ms).
- 86: only the complete part of the design (set sizes 4-8, four response sets). 89: Exp 1 172 ms (paper 177), 26 people; Exp 2 SNR 78 ms (77), face 51 ms slower when easy (48);
  Exp 3 recall .61 / .52 by SNR, no effect of the face: equal pattern. Word recognition Exp 2 .40 / .92 audio, .74 / .97 with the face; there a negative
  SNR x Modality IS the predicted direction (benefit larger in noise).
First fits against the papers:
- 59 Exp 1 liking: CS type 9e-8, x contingency 1.0: match. 62 Exp 1: recency 4e-7 (IT), 2e-12 (MT), 1e-10 (AUC) and proportion: match; recency x proportion .35 (IT), .15 (MT)
  (paper about .035): mismatch, AUC .039 (F = 6): match; with order .69 (IT, paper: not reported), .082 / .022 (MT, paper .043), .010 (AUC, .008): match.
  Exp 2: recency < 1e-7 three times: match; x proportion .071 (IT, paper .034): partial, .009 (MT, .005), 2e-5 (AUC): match; with order .68, .004, .071 (paper ns, .001, .065): match.
- 73: expectancy 1e-8 (paper < .001) and .024 (.020): match; Exp 1 RT cue type .26 (.104), interaction .068 (.099), part 8e-8: match.
- 85: Exp 1 congruity 2e-8, x size .0007 (paper .0007): match; numerical distance .16 / .095 (paper .007): mismatch (24 people instead of 23; digit pair as random
  effect, only 8 pairs). Exp 2 comparison distance 2e-9: match. 86: set size and list options < 1e-4 in both, new options .38 and .017 (BF 0.37 and 14.2): match.
Failed and repaired: joc59_e1_expect: the clmm stopped without a covariance matrix. The runner now counts that as not converged and tries the other
optimizers; if none works, only the Gaussian analysis remains and the author has to be asked (section 3, joc.499).
Still running at the close: joc56, 59 (Exp 1 expectancy; both Exp 2 analyses in the corrected version: the results of 09:2x UTC are of the wrong version), 73 (response rates, Exp 2 RT),
76, 85 (Exp 2 priming), 89.
Technical: osf look-ups of a folder's names no longer list the whole project (it blocked the other probes); script figshare_ids; text files with varying header lines
are read as one column (sep '|', header false) and taken apart in prepare.R (joc.76).
Dry-run rounds: 59 Exp 2 two, all others one.

## 24 Dec, after the check-in: joc.511 settled (author)

Cued accuracy without by-item slopes: yes; the four slow analyses also for the authors' sample, same start. TIMEOUT marker removed, 4 specs added
(joc511_e1_cued_rt / cued_acc / free_rt / free_acc _authors). results/summary.md has a Flags column (NIS, authors' sample) and is now rebuilt by the
analyse workflow (it had not been since the early batches); the meta table has a column random_start.
Lower RT limit: the author remembers "whichever is lowest"; everything recorded on 22 Dec says "largest". Asked, not changed (questions_open).
Registration: decision log completed for 24 Dec.

Same day, author on the lower RT limit: "probably whichever is lower", for prepared responses and very simple tasks, which usually stay above 100 ms.
What was proposed and accepted on 22 Dec was the larger one, with 100 ms by hand for prepared responses. Counter-proposal max(100, median / 6): see questions_open.

Why median / 6 (author's question, 24 Dec): only arithmetic, 200 / (3000 / 2.5) = 1/6, so that both limits become relative at a median of 1200 ms; no literature.
joc.472 Exp 2 does not single out a divisor: t for -1000/RT keeps rising (median/10 1.37, /6 4.46, /4 6.32; trials removed 4.3, 5.4, 6.5%), and choosing by the effect would be wrong.
Literature: fixed limits only. 100-200 ms (Berger & Kiefer 2021, PMC8238084, citing Luce and Whelan 2008), 100-150 ms (Miller 2024, PMC11362516, citing Luce 1986); no fraction
of the median found. In testing, rapid guessing = below 10% of the mean item time (Wise & Ma 2012, in PMC8725050). max(100, median/4) runs from 100 to 200 ms for medians of 400-800 ms.

## 24 Dec, lower RT limit settled (author): max(100, median / 4)

Effect on the trials (results/lower_limit_effect.csv, 237 RT analyses): 117 change; 19,207 trials return, 340 drop out, of 4.23 million; 80 of the 117 by less than 0.1%.
Largest: joc62_e1_it +17.6%, joc62_e2_it +12.1%, joc250_rt +6.1%, joc472_e1_dt -2.1%, joc472_e2_dt -1.1%, joc325_e3_rt +1.0%. Reruns started; comparison of the fits: state.yaml, rerun_check.

## 24 Dec, lower RT limit on hold (author)

No reruns now: outlier detection is decided once, when all data are collected; candidate added: adjusted boxplot (Hubert & Vandervieren, 2008). The queued reruns are cancelled, the runner
and the specs are back at the rule of 22 Dec, so existing results stay valid. joc76_e1_srtt, joc76_e2_srtt, joc85_e2_primedist, joc511_e1_cued_rt_authors and joc511_e1_free_rt_authors are fitted (again) under that rule.

## 24 Dec, personal data masked in the listings (author)

100 files in data/stage2 and results: Prolific / MTurk ids, IP addresses, birth dates, coordinates, names and e-mail addresses taken over from the shared data files are masked
(scripts/mask_ids.py; now also in the inventory, probe and adhoc workflows and in close.sh). The old versions are still in the git history.

## 24 Dec, repository security (author)

Ruleset "Protect main" active: no deletion, no force push of main; direct pushes stay allowed (needed by the workflows and Claude; never require pull requests).
Private vulnerability reporting, secret scanning and push protection are on; Dependabot alerts and CodeQL were still off at 12:48 UTC (author's choice).
A history rewrite (old listings with participant ids) needs the ruleset disabled for a moment.

## 24 Dec, 18:09 check-in (Claude Opus 5.6; new chat)

Coded: joc.93 (4 analyses), 101 (5), 135 (3), 147 (6), 167 (1), 177 (6 + 2 authors' sample), 213 (7 + 7 authors' sample): 41 analyses, 7 papers.
Excluded: joc.208 (E7: pupil traces only as raw .edf recordings; colour bias = model parameter against zero).
Results of the previous batch, those that were still running:
- 56: RT strength .013 (paper .004), relation .022 (.015 one-tailed), interaction ns: match; accuracy strength .009 (.003): match, relation .047 (.11): partial (.15 in the glmer).
- 59: Exp 1 expectancy: the clmm converged; contingency .0073 (paper .007): match. Exp 2 (corrected version): 7.5e-61 and .0057 (.006); liking 3.6e-8 and .66 (.66): match.
- 73: response rates Exp 1 cue type .20 (.142), interaction .43 (.336): match; Exp 2 association x part .0008: match. RT Exp 2 nothing: match with the paper's BF for the null.
- 76: Exp 1 block type .002 and SOA 3e-7: match, interaction .77 (paper .03): mismatch for RT, .003 for -1000/RT; second task ns / 1e-10 / .21 (.06): match.
  Exp 2 position 1e-5, timing .004 (.006), SOA: match; second task timing .059 (.009): partial, position .24 (.25): match.
- 85: Exp 2 congruity 1e-5: match, x size .21 (.03): mismatch; prime distance 1e-5: match.
- 89: Exp 1 7e-7: match. Exp 2 SNR 5e-7, modality .008 (< .01): match; SNR x modality .17 (< .001): mismatch. Words: match. Exp 3 SNR 4e-10, modality .91 (.99), interaction .97 (.91): match.
- 511: free-choice RT, accuracy and cued accuracy: reward x interference and x group ns in both samples, as in the paper (90% intervals around zero, RT intervals just excluding it).
Dry run and first fits of this batch against the papers:
- 93: mass is the SECOND letter of the column endings, label the first. Felt heaviness, label .15 (paper .219), expectation 3e-8 (< .001), grip .076 (.076), load .35 (.352): match.
- 101: one answer per person and cell, random intercept only (two or more observations per person, so not E3). Cell means equal to the paper (1.15 / 2.24 difference; 7 / 12%;
  47.5 / 73.2%); Exp 3 57.5% decide. Exp 1 7e-23 and .0004, Exp 3 4e-6, Exp 5 2e-9: match. Exp 2 .058 / .0025 (paper .131 McNemar, .002 in its separated model): match.
  Exp 4 .008 for judgment and the interaction (Gaussian), .14 in the glmer (paper: ns in the glmer, emissions alone p < .001): match in the glmer.
- 135: proportion of looks 200-1050 ms after word onset per trial, recomputed from the fixation reports. The authors' script numbers trials by counting those with a look at the
  object, so its trial and subject labels can shift when an object is never looked at (read from the script, not checked in their files). No time terms.
  Object x type 2e-5, 2e-45, 3e-5: match. Exp 2 competitor: colour .249 vs .151, greyscale .193 vs .184 (pattern of Figure 4); object x colour .044: match, three-way .077 (paper t = 5.28): partial.
  Exp 3 object x colour .66 and three-way .43 (paper t = 2.41 and -2.99): mismatch (the paper's model treats 50-ms bins as observations).
- 147: eight perspectives grouped into orthogonal / diagonal: 2e-12 (error), 6e-13 (RT), not different between environments: match. Preferred = starting: RT .0003, error .20: match.
  Preferred not starting: error .09, x environment .17 (paper: only in the familiar room, .001): partial. 31 + 33 people (paper 32 + 32).
- 167: DV better colour chosen; 33,039 trials as in the paper; group differences .21 (paper < .01 for one contrast): mismatch, recipient and interaction ns: match. The paper's learning
  rates are interactions with log trial number (continuous): not analysed (E9). Its text says 60 people recruited, 51 analysed; the file has 52.
- 177: Exp 2 good: outgroup lose .66 / win .30 (paper .68 / .30); authors dropped 5 of the 42 shared files (12%), so no authors' version. Result x group 2e-10 and 4e-9: match.
  Exp 4 cells equal to Table 3 within .03. Exp 3 first ran on the PILOT component (ftz4k, 10 people): replaced by the main data (2ftrc): 114 people as recruited in the paper,
  authors' selection rebuilt with 92 (paper 87), cells within .04 of Table 2. Result x group < 1e-14 in Exp 3 and 4: match; with type of player: good, Exp 3 .31, authors' sample .19 (paper .044,
  same size .04): partial; bad, Exp 3 authors' sample .27 (.123) and good, Exp 4 .83 (.462): match. Still running at the close: bad, Exp 3 (everybody) and Exp 4.
- 213: three datasets with trial sequences rebuilt from the authors' scripts. Rebuilt authors' samples have exactly the paper's numbers (32, 53, 47; 37 in Reanalysis 3); the RT analyses then lose
  1-6 people by our accuracy limit. Target repetition effect everywhere: match. Interaction with the error two trials back: Reanalysis 1 .96 (F < 1): match;
  Reanalysis 2 .022, authors' sample .044 (paper .004): match; confirmatory .11, authors' sample .058 / .031 for -1000/RT (paper .037): partial.
  Reanalysis 3: median accuracy .62, so no RT analysis (rule of 23 Dec; the paper's F(2, 72) = 27.40 for RT is therefore not tested); errors .0015 with everybody, .088 in the authors' sample (paper .197).
Dry-run rounds: 101 two (a column called y is read as TRUE by YAML), 177 Exp 4 three, Exp 3 four (data in components of components; cached download under the same file name), others one.
Next batch: joc.215: the PsychArchives server answered 504 three times, probe queued again. joc.344: the ResearchBox page does not give a download address to a plain
request (4,901 characters without any file); asked the author.

## 25 Dec, 02:09 check-in (Claude Opus 5.6; new chat)

Coded: joc.218 (3 analyses), 225 (6), 255 (3 + 1 authors' sample), 256 (4: the liking ratings H1a/b, paper now complete), 259 (2), 317 (4), 215 (2, data not read yet): 25 analyses.
Excluded: none. Result still open from the previous batch: joc177_e4_bad, result x group 1e-25, with type of player .79 (paper .417): match. joc.177 complete.
Dry run against the papers (every spec right in the first round, except joc255_e1_switch: two rounds, because both pilot files number their people 1-16):
- 218: 239 / 76 / 243 people (paper 232 / 75 / 243). Probe x Prime crude -1 / 17 / 23 ms (paper: ns / 15 / 28): match in size and direction. Codes: 1 = repeat, 0 = switch (authors' figure labels).
  Delay bins from the authors' script; Exp 3 has no script online, so the cut points of Exp 1 are used there without the 0.5-minute bin.
- 225: absolute force differences 244 / 261 (paper 230 / 249) and 218 / 215 (208 / 207) N*ms, peak 1.34 / 1.38 (1.29 / 1.32) and .97 / .91 (.93 / .84) N, RT 322 / 341 (316 / 332) and
  368 / 370 (368 / 371) ms: match. RT lower limit 100 ms (one response only, known before the signal). Correlations of prime and probe = one value per person: not analysed. Pinch duration was post hoc: not coded.
- 255: switch rates hand / finger .29 / .34 (paper .29 / .33), .17 / .24 (.18 / .24); Exp 3 everybody .26 / .27, authors' sample exactly 52 people, .39 / .40 (.39 / .40): match. The authors dropped 28 of 80
  in Exp 3 (35%), hence the authors' sample. Pilot files: the ReadMe gives the order of the mappings the other way round than the procedure names in the file; the procedure names are used and give the paper's means.
  RT and errors are called exploratory (or carry no prediction): not coded.
- 256: change in liking no-go / go / untrained -18.2 / -10.5 / -11.1 (paper -18.9 / -11.3 / -11.5); Exp 2 -17.6 / -11.6 / -14.8 (-17.9 / -11.6 / -14.97): match.
- 259: flagged re-operationalisation (the paper compares the proportion of people who show an effect). Disruption effect on accuracy smallest on MTurk (.05), .12 / .13 / .14 elsewhere; primacy effect on RT 50 ms on
  MTurk, 150-170 ms elsewhere: same pattern as the paper. 750 people (paper 751).
- 317: cells equal to the paper (.933 / .962 / .972; 879 / 782 / 732 ms).
- 215: the PsychArchives server gave 504 again at every try (probes and data download). Specs written from the authors' script; first thing to do when the server answers: read the dry run
  (contexts per person must be 2 or 8, about 90 online people; are the 10 offline files different?).
First fits: 225 force Exp 1 .27 (paper .336): match; peak Exp 2 .097 (.021): partial, same direction; 255 Exp 3 authors' sample .75 / .56 (.743): match; 256 Exp 2 untrained .033 (.010 one-sided): match.
Other fits were still running at the close (joc.218 has large random structures).
joc.344: the scripts of the ResearchBox page show no download address (requests carry a session token), so it stays a question for the author.
Runner: new reader option `quote` (stray quotation marks in a text file); existing results keep their key.
JoC: with 215 waiting for its server and 344 for the author, no other paper is left to code.
- 215, 25 Dec (author): the download address gives a Gateway Time-out in his browser too: the server is down for everybody. The paper stays open; retried at every check-in.
- Fits finished after the close (25 Dec, checked): 225: Exp 1 peak .40 (paper .466), RT .047 / .036 (.053), Exp 2 AUC .83 (.887), RT .37 / .92 (.505): match.
  255: Exp 1 .041 (.041), Exp 2 2e-11 (< .001): match. Exp 3 everybody Gaussian .40: match with the paper's null; the glmer p = 1e-8 is NOT TRUSTWORTHY: participant variance 18 on the logit scale (28 people hardly
  ever switch), so its standard error is probably degenerate; the glmer of the authors' sample gives .56. Use the Gaussian result.
  256: Exp 1 .0003 and .00006, Exp 2 .0003: match. 317: accuracy .022 / .056 (.02) and .002 / .021 (< .01), RT 7e-10 and 4e-10 (< .001): match (accuracy weaker in the glmer).
  259: disruption 8e-23, x pool 3e-8; primacy .014 / .12, x pool 1e-9 / 5e-5: pattern of the paper, primacy main effect weaker on -1000/RT.
  218: Exp 1-3 all hit the 100-minute cap (TIMEOUT). Asked the author for no_item_slopes.
- 218, 25 Dec (author): start without random slopes for pictures (`random_start: no_item_slopes`), Exp 1-3; TIMEOUT markers removed, rerun started. His message said "joc.215"; read as joc.218, the paper of the question. 215 is unchanged.

## 25 Dec, joc.344 coded from the file the author downloaded

The author downloaded ResearchBox 1539 by hand (zip, sha256 c370d15c...) and gave it to Claude: 2 analyses (RT, accuracy), run in Claude's workspace with the project's runner and the same versions as
GitHub (R 4.6.2, lme4 2.1.0, lmerTest 3.2.1, from conda-forge). New spec entry `data: manual: true`: no download address; the GitHub runs skip such a spec when the file is absent. The raw data are not committed.
Variability of the tone intervals (SD 0, 25, 50, 75, 100, 150 ms) is a factor with six levels (as joc.86; the paper's main test is a continuous predictor, its post-hoc tests use the six levels).
Everybody is used, from the 23 files per person (the paper drops 4: one at chance, three for their rhythm ratings; 17%, so no authors' version). Coding of correct and RT equals the authors' file for their 19 people
in all 12,762 trials. Four people fall out of the RT analysis by the accuracy limit (not the same four as in the paper).
- RT 579 / 577 / 580 / 601 / 604 / 599 ms: the jump of about 21 ms between SD 50 and 75 is that of the paper; p = .007 (-1000/RT .004; paper < .0001 for the linear trend): match.
- Accuracy 78.8 / 78.3 / 78.5 / 76.6 / 77.7 / 75.6%: p = .029 in both models (paper .0001 for the linear trend): match, weaker (omnibus test with 5 df and random slopes).
Not coded: recent intervals (computed continuous predictors, cluster permutation), rhythm ratings (a check of the manipulation, shared for the 19 people only), targets at 500 ms only (control analysis).
Checked independently in the check-in chat from the same zip (same sha256): identical cell means for RT and accuracy; the authors' 19 people give 81.7 to 77.4% (difference 4.3, paper 4.28).
- 215 (author, 25 Dec): PsychArchives is probably closed over the Christmas break, into January; the paper stays open.

## 25 Dec, registration draft brought up to date (author)

Count check: 285 JoC papers passed stage 1 = 156 coded + 129 excluded (joc.273 and 448 are partly excluded, counted as coded; joc.408 has two codes).
587 analyses on the standard sample with 1,105 focal effects (438 interactions) + 24 on the authors' sample in 8 papers; 215 and 218 without results.
Added to the registration: Part 2 (joc.344 by hand), Part 3 (authors' sample), Part 4 (counts), Part 5 (identifiable slopes, 100-minute cap, three papers without item slopes),
Part 6 (size of the JoC sample; outlier rule; joc.215), Part 7 (four rows of 25 Dec). Not changed: predictions of Part 1 (still from audit 2, 63 papers) and the author's open choices in Part 6.

## 25 Dec, appendix of the registration; outlier rule kept (author)

Outlier rule: the current limits stay for JoC; systematic comparison once there are more data.
Appendix: all 472 JoC articles by year and number, with title and reason or finding (docs/appendix_papers.md, second tab of the registration). 316 not included, 156 coded:
90 agree, 37 largely, 23 partly, 2 do not agree (17, 108), 2 not comparable (149, 411), 2 waiting (215, 218). Judged by Claude from the reported statistics (docs/verdicts.tsv);
for 62 older papers whose spec says "see paper", from the abstract. Found on the way: three focal terms without result and six papers whose coding needs a check (state.yaml, later).

## 25 Dec, coding check of the papers with effects against the prediction (author: yes)

Raw counts and means: results/adhoc/check_codes, check_codes2. In 609 analyses only three had terms dropped by the model because of an empty combination of conditions (21 Exp 3a, 3b; 462 Exp 2).
OUR ERRORS, corrected:
- 96 Exp 2: Probability 1 = frequent letter, we had taken it as rare; blocks 2-3 and the irrelevant block 1 had been mixed. Now two analyses, as in the paper.
- 129 Exp 1: Modality is the modality of the stimulus, not compatibility; single-task blocks counted as repetitions; 7 of 16 people lost because the condition columns are empty for them; people 4 and 5 are twice in the
  file. Conditions rebuilt for all 16. Exp 2, never coded, added.
- 227 (4 analyses): the files hold manipulation-check displays (all "valid", target at the place of the cue, slower). Left out.
- 21 Exp 3a, 3b: no new probes in the condition with two probe types; intrusion cost now in condition 1 only, control over familiarity as a condition effect on intrusion probes (4 new analyses).
- 462 Exp 2: with cues only the cued item was probed, baseline = condition NEVER; split into cue and reward (joc462_e2 removed).
NOT OUR ERRORS:
- 108: the paper keeps only trials with perfect performance on the secondary task. With that filter its F values are reproduced (1.04 / .82 / .001 / 2.12, paper 1.16 / .82 / .001 / 2.12); with all trials errors grow with load.
  Authors' sample added for Exp 2a and 2b (40% and 30% of the people dropped); in 1a and 1b 15% and 11% were dropped, below our limit of 20%.
- 182: the paper too finds faster responses with a distractor when colours are constant (Exp 1B, 1D, 2B): match.
- 235 Exp 1: short foreperiods were twice as frequent (non-aging distribution), so the ordinary foreperiod effect is not expected; the asymmetric sequential effect is as reported: match.

Fits after the correction (all checked): 96 Exp 2 rare 8e-5, target 6e-6, rare x target .004; block 1 rare .82: match. 129 Exp 1 switch 1e-8, compatibility .021, interaction .006: match (paper < .001, < .05, < .001);
Exp 2 switch x compatibility 4e-5: match, compatibility x frequency .26 (paper < .05): mismatch, three-way .05 / .002: match in p. 227 validity x saliency RT .011, errors .0002 (paper .006, < .001), Exp 2 .40 / .09 (.074)
and 8e-7: match. 21 control over familiarity: Exp 3A .99 / .76, Exp 3B errors .004, RT .47: match. 462 cue 6e-8, reward .93: match. 108 authors' sample .77 and .25: match with the paper's null.
218 without item slopes: Exp 1 .63 (ns), Exp 2 .035 / .16 (.011), Exp 3 4e-5 (< .001), three-way ns everywhere: match, Exp 2 weaker on -1000/RT.
Appendix and registration updated: 95 agree, 37 largely, 20 partly, 1 does not (17), 2 not comparable, 1 waiting (215). joc.215: downloads paused with `manual: true` (each run lost 15 to 20 minutes on it).

## 25 Dec, 10:07 check-in (Claude Opus 5.6; new chat): last run of the repeating task

Work list empty: no papers coded or excluded, no probes queued. The author's chat was checking the same corrected analyses at the same time; this is a second, independent look.
- Dry run (18 specs, no errors) and all fits compared with the papers' own numbers. Same conclusions for 96, 108, 129, 218, 227, 462. Added detail: 129 Exp 2 three-way interaction (larger influence of
  compatibility on switch costs for the FREQUENT task, crude 147 / 71 ms, paper 121 / 52) has the direction of the paper, which calls it contrary to its own hypothesis: match, not an error.
  227 Exp 1: validity effect salient 17 ms and 5% (paper 17 ms, 5%), non-salient -16 ms and -1% (paper -5 ms, -1%): match.
- 21 Exp 3B: PARTIAL rather than match. The paper finds the control over familiarity in RT (condition x probe BF = 10.6) and only weakly in accuracy (BF = 1.8); we find it in accuracy (.004), not in RT (.47).
  Our test is the condition effect on intrusion probes only, not the paper's interaction. Verdict not changed (it is also in the registration): question to the author.
- fetch_data.py: a file that failed is not tried again for a second spec in the same run (joc.215 cost 18 minutes per run).
- fresh_chats off and the repeating task turned off, as agreed for an empty work list.

## 25 Dec, plan for the coding check (author: OK)

No random sample; docs/coding_check.md holds the plan, the open papers and the known kinds of errors. joc.21: verdict "Largely agrees" (remark of the 10:07 check-in is right). joc.20 Exp 1 (17 of 26 people) was already explained in its spec.

## 25 Dec, coding check, group A part 1 (Claude Opus 5.6): joc.145, 143, 11, 17, 85, 245, 368

Counts and means from the raw data: results/adhoc/check_codes3, check_codes4. Corrected specs rerun, dry run and fits compared with the papers.
CODING CORRECT:
- 11: conditions, targets and people right. Exp 2 edge-aligned primes 562 vs 570 ms unrelated (paper 552 / 564). The paper's model (random intercepts, -1/RT, its exclusions, residuals > 2.5 SD removed) gives t = -1.69 on the
  shared file, paper 2.44: the difference is not our coding. The texts under `predicted` in the Exp 1 specs have the names of the two nonword conditions interchanged (pseudo = compound nonword fruitcycle, noncompound = fraltcycle);
  factor levels are right and the text is not used in the results, so not rerun.
- 85: codes as in the authors' script. Exp 1 distance 598 / 575 ms, paired t-test on participant means p = .024 (paper .007), .088 after their 2 SD trimming. Exp 2 congruity x size: medians 27 ms below, 18 ms above the standard, p = .03;
  the paper reports 17 below and 28 above, F = 4.4, p = .03: most likely the labels are interchanged in the paper's text. Our trial-level p = .21.
- 17 Exp 1: means .67 / .76 older, .73 / .72 young (paper 65.0 / 76.4, 74.4 / 72.2). Half of the targets are neutral (no better strategy) and have no score.
ERRORS, corrected:
- 145: haeufigkeit says whether the transition is the frequent one for the interval, for switches and repetitions alike. The paper's hypothesis is the main effect (its interaction is ns, p = .229). Focal term now Expectancy:
  RT .051 / .0003 (paper < .001), errors .78 / .54 (paper ns).
- 143: Congruency x PrevCongruency x Order (first question of the paper) added as focal: offline .002 / .002 (paper .009), online .10 / .017 (paper not reported as significant). The two-way sequence effect is not reported as significant offline either: match.
- 17 Exp 2: in outliers(3SD) 1 = kept; our filter took the 145 outliers instead of the 7265 kept trials. Filter removed (authors' exclusions are not applied); "Success" with a capital (2 people) added; item 0, an extra first problem
  outside the 64 of the design, left out. n 74 -> 114, Condition x Group .73 / .26 -> .043 / .012 (paper F = 7.71).
- 245, 7 conditional analyses: the authors condition on immediate recall in any order (IFR_input), we on the correct position (ISR). Distractors in Exp 4 .31 -> .048 / .036 (paper BF 8.83). Free time ns in Exp 5 and 6, as in the paper;
  our verdict had counted that as a difference.
- 368, both experiments: DataDCR.rda is the delayed test at the end. The paper's statistics are about the immediate test (dataIR in FreePair5_data.rda), all tested pairs, LTM pairs included (Analysis_Exp1.R). Exp 1 cells WM + LTM load:
  2+0 .98, 2+2 .87, 4+0 .79, 4+2 .82; interaction .25 -> 2e-6 / 9e-13. Exp 2 .814 / .820, p = .71 / .53 (BF10 = 0.08). New pairs only, participant means: Exp 1 .98, .83, .79, .78; Exp 2 .81 / .78.
Verdicts: 17 D -> P, 143 P -> A, 145 P -> L, 245 P -> A, 368 P -> A; 11 and 85 stay P. Totals now: 97 agree, 39 largely, 17 partly, 0 do not agree, 2 not comparable, 1 waiting. Appendix (docs/appendix_papers.md, registration tab) not yet remade: once, at the end of the check.
Found on the way, not changed (question to the author): confidence intervals of r that are far too wide in 8 analyses, see state.yaml.

Author (25 Dec, after the report on group A part 1): keep things as they are for the time being. So the corrections stand (joc.368 with all tested pairs, joc.17 Exp 2 without item 0) and lme_eff_sizes is not changed; he has noted the confidence intervals.

## 25 Dec, coding check, part 2 (Claude Opus 5.6): joc.388, 53, 77, 250, 261, 350, 167

Counts and means from the raw data: results/adhoc/check_codes5, check_codes6. Corrected specs rerun, dry run and fits compared with the papers.
CODING CORRECT:
- 250: the paper's model with its limits (100-2500 ms, residuals < 3) gives its statistics exactly: Training t = 2.24, Training x ConsistentVsUnpreferred t = -2.05. With our limits t = 2.37 and -.97: 130 of the 2208
  self-paced reading times are below 200 ms. An example for the later comparison of outlier rules (state.yaml, later); nothing changed.
- 261: we analyse the model frames of the authors' own fits. Exp 1: their final model has random intercepts only (the text says slopes too), z = 3.51; with slopes .065 / .052. Exp 2: no random slope for the interaction, z = 2.66;
  with it z = -1.30, p = .19. The text gives z = 7.25 for compatibility in Exp 2; that is the intercept, the effect has z = 5.01.
- 167: simon = none, cozmo = one-time, long = repeated; chose.yes.no agrees with the running count of good choices on all trials. In a model with learning rate x group and random intercepts of people only (as far as the paper describes it)
  repeated vs one-time is b = -.39, z = -1.69 (paper -.44, -2.65): the difference on trial 1, not over all trials. Over all trials the repeated group is better than the one-time group (.74 and .71; none .79); participant means F(2, 49) = 1.61, p = .21.
ERRORS, corrected:
- 53, both experiments: correct = 2 is the correct response, 1 the wrong key, 0 a miss (authors' scripts). We had analysed the 1509 and 1532 errors instead of the correct responses. Condition 1 = instructed (label now known, levels turned);
  three-way interaction with distractor, predicted in the paper, added as focal.
- 77: the workbook has two sheets, exp1 and exp2; Exp 2 (36 people, 46656 trials) had never been coded. In Exp 1 the orientation search is called orientation in the control condition and shape in the two others: empty combinations, terms dropped.
  Exp 1 now breathing .25 / .30, x set size .97 / .59, x feature .27 / .036 (paper: ns with target present, p < .05 with target absent). Exp 2 breathing .46 / .49, x set size .25 / .20, x contrast .0007 / .0006 (paper p < .001 and < .01).
- 350, all 4 analyses: itemN 1-96 is another target in the online and in the lab file, so two targets shared every item effect. Item is now the target word. L1 relatedness 6e-9 / 3e-21, x prime type .006 / .0002 (was .29 / .24);
  L2 relatedness 2e-9 / 1e-19, x prime type .45 / .34 (paper ns). The authors dropped 32 of 126 L1 people (25%): authors' sample added (rule of 22 Dec), list of IDs in their script; online ID = subj + 999, which gives
  their 94 people, 17 responses outside 300-3000 ms and 2.5% trimmed. Interaction there .075 / .001. L2: 20 of 125 dropped (16%), below our limit.
- 388 Exp 1, checks: in the raw log of block 1 the checks belong to the wrong person and minute after the first people (59 of the 120 participant totals differ by more than 10 checks from the authors' table; block 2 agrees). We now use the tables LAB_tm1 and LAB_tm2,
  as the authors do: slower clock 1.27 -> 1.57, faster 1.18 -> 1.04 checks per minute (paper slower 1.29 -> 1.60). Block x clock .47 -> .0009, with minute .02 -> .003. The other 5 analyses do not use this log.
Screened in all 620 analyses: accuracy code above 1 (only joc.53). To do in group E: workbooks with more sheets; item numbers across stacked files.
Fits of 53: stop association Exp 1 2e-7 / 4e-8, Exp 2 3e-13 / 4e-13; x instruction .0003 / .0001 and 1e-5 / 5e-5 (paper both < .001); x distractor .59 / .75 and .45 / .26, three-way .92 / .85 and .65 / .73 (paper .349, .447): match.
Verdicts: 53, 77, 350 P -> A, 388 P -> L; 167, 250, 261 stay P. Totals now: 100 agree, 40 largely, 13 partly, 0 do not agree, 2 not comparable, 1 waiting. Appendix not yet remade: once, at the end of the check.
Group A is finished; next: joc.472, then group C.

## 25 Dec, joc.250: lower RT limit 100 ms (author's decision)

Reason (author): articles with many fast outliers are revisited to verify whether the answer required an independent decision, which takes longer than 200 ms. Self-paced reading: always the same key, no decision. Rerun: 2 trials removed instead of 130;
Training .006 / .12 -> .006 / .20, Training x Spelling .44 / .63 -> .30 / .12. Trained words faster by 56 ms (consistent), 34 (preferred), 19 (unpreferred): the pattern of the paper. Verdict stays P. Rows added to protocol.md and the registration (Part 7).
Other RT analyses with many fast responses (more than 2% of the correct trials below the limit; results/lower_limit_effect.csv and run_info.json): joc.439 mixed and 471 Exp 3 (already 100 ms), joc.472 (limit is median / 6, long decisions),
joc.62 initiation times (question to the author). joc.507, also self-paced reading: at most 2 trials per analysis below 200 ms, left as it is.

## 25 Dec, coding check, part 4: joc.472, 135, 351, 415, 420, 477, 153

Counts, means and the papers' own models on the raw data: results/adhoc/check_codes7, check_codes8. Group C is finished; group D: joc.153 done, next joc.196.
CODING CORRECT:
- 472 Exp 1: with random intercepts of people only dilemma b = -.33, z = -4.5 (paper OR = .75, p = .002); + items z = -0.9. The dilemmas differ from .18 to .95 utilitarian. Our 174 people include 17 who did not finish (157 did; standing rule).
- 135: Exp 2 competitor minus distractor .10 in colour, .01 in greyscale; difference by person t = 3.62. Exp 3: few looks; colour effects by person p = .18 (competitors) and .69 (named objects).
- 351: group, order and syllable set right; authors' sample already done on 22 Dec.
- 415: 18050 and 27233 trials, as in the paper. Exp 2 accuracy with the paper's slopes: reward z = 2.43, x difficulty z = 2.56; with all slopes z = 0.16 and 0.54. Exp 4 log RT, random intercepts: reward t = -4.2.
- 477: 70 people, 6 dropped as in the paper leaves 64 and 2195 trials (2194); means equal. Regression without random effects: accuracy x remembering p = .001. The 36 pictures are the same in both years.
- 153: the authors drop people with less than 60% correct over all trials: Exp 2 34 of 131 (26%), exactly the 34 of the paper; cell means equal. joc153_e2_acc_authors added (three-way .40 / .45, all ns, as for everybody).
  No RT analysis for the authors' sample: our accuracy rule leaves the same 94 people and 5132 trials there. Exp 1: 15 of 124 dropped (12%), below our limit.
ERRORS, corrected:
- 420, both analyses. (1) The main file has 112 people; 34 learners collected during the review are in dataL2rev.txt; `reported: n` had been filled in as 112, the paper has 95 + 51 = 146. (2) correct_key is "yes" for the novel derivations, so resp_corr is
  reversed for them; the authors recode it (script, lines 75-78). Now 21892 pseudo-word trials, 21732 up to 10 s, 16815 correct: the paper's numbers. Level order of the RT analysis turned (predicted slowest last; no effect on p values).
Verdicts: 420 P -> L; 472 finding reworded, stays P; 135, 351, 415, 477 stay P; 153 stays A. Totals: 100 agree, 41 largely, 12 partly, 0 do not agree, 2 not comparable, 1 waiting.
Two checks added to group E: papers' numbers of people against the full text, not against `reported: n`; conditions with accuracy below chance in one cell only.

## 25 Dec, coding check, part 5: group D finished (joc.196, 271, 324, 342, 357, 448, 463, 494, 514)

Counts, means and the papers' own models on the raw data: results/adhoc/check_codes9 to check_codes12.
CODING CORRECT: 271 (paper's z = -6.53 reproduced with random intercepts of people only), 342, 357, 494, 514.
ERRORS and OMISSIONS, corrected (10 analyses run, all ok):
- 196: Exp 3 (dataInvestmentTask, 65 people x 120 simulated exams) never coded: joc196_e3, resit p = 5e-8, x feedback .069. The authors' limits (2 to 10 units) are not applied; with them the paper's means are exact (6.33 / 5.97).
- 324: 451A_mega-data_7pt-item.csv is made with slice(-c(1:2)), meant for the two Qualtrics header rows; the raw files of P-Hackers and Team Bikes do not have them. 86 -> 88 and 84 -> 88 people, from the raw files. imo.tomlee = imp.tomlee and
  pol.rapidup = pol.equaliq (same position before and after), emo.masks = emo.mask. Team Bikes .18 / .22 -> .15 / .17; P-Hackers .74 / .71 -> .63 / .64; Fake News Dudes .21 / .46, unchanged.
- 448: Exp 2 and 3 added (reason of exclusion of 14 Dec was wrong). Exp 1: levels of the response side turned, r now +.02 instead of -.02 (p values unchanged). Exp 3: in block B the file's Answer is q instead of p for EHEMALS, EINST, EINSTMALS
  (350 trials), so right answers count as errors and wrong ones as right. We score with the key of the block. RT interaction t = -2.48 with the file's score, -2.53 with ours: no difference. Accuracy interaction (past / future x side): z = 11.2 with the file's
  score, -0.33 with ours; the paper reports OR = 1.88, z = 15.3 and calls it a congruency effect in accuracy. The shared cleaned RT file of Exp 3 has only 28 of the 40 words (those with umlaut or sz are lost); the paper's 7543 trials are of all 40.
- 463: joc463_e1 is Exp 2 of the paper. Replay trials with sacNumber > 0 dropped (authors: df_fin); p .35 -> .23. Exp 1 added from osf t27kb: joc463_exp1_intended (.85), joc463_exp1_unintended (.69; the authors leave out 3 people with few active trials, we do not).
Verdicts: 196, 448, 463 stay A, 271 and 324 stay L (findings reworded). Totals: 100 agree, 41 largely, 12 partly, 0 do not agree, 2 not comparable, 1 waiting.
Two checks added to group E: experiments without a spec; accuracy per item and response key.

Author, 25 Dec: agrees that joc.448 Exp 3 is scored with the right key (a decision for this paper, not a general rule), and leaves the way of reporting to us: discussion_notes.md, section 8. The paper's own accuracy model confirms it (check_codes13): z = 15.4 with the key of the file, -0.2 with the right key.

## 25 Dec, coding check, part 6: group E finished (scripts over all other coded papers)

Screened with scripts (experiments, people, workbooks, scripts/coding_audit.R); only short lists were read. Details per check: docs/coding_check.md, section E.
- ERRORS corrected: joc.78 (filter on DUMMY dropped half of the people; congruent / incongruent partly mixed; practice included), joc.501 (pilots stacked with the experiments), joc.459 (item = slot in the list instead of the statement).
- OMISSIONS, now coded: joc.36 Exp 2 and 3, joc.329 Exp 2 (sheets not read), joc.157 Study 1, joc.375 Exp 1, joc.122 (whole paper, excluded for a wrong reason: codes are in Description.txt). 7 new analyses.
- joc.122 enters the sample: 157 coded papers. Its RT is the raw RT; the paper uses residuals from a learning curve. Accuracy model without random slopes (fallback step 3).
- Not coded: joc.375 Exp 3 (raw file does not match the authors' final table; question to the author).
- Verdicts updated: 36, 78, 122 (new, P), 157, 329, 375, 459, 501. No existing verdict changed category.
- Mistake of this session: a results file with participant ids in file names was committed by the workflow and removed again; the script now keeps that list on the runner.

## 25 Dec, evening: two decisions of the author carried out

- joc.375 Exp 3: coded with only the 30 people who are also in the authors' final table (60 people); the 63 others in the raw file are left out (faulty first version). Three analyses, the ANOVAs of the paper: phase without instructions p = 3e-5 / 3e-5 (high > low > baseline), instructed phase, distractor 6e-9 / 1e-6 (paper p < .001), instructed phase, coloured target .22 / .21 (paper p < .001; same direction, faster for the high-reward colour). 27 people after our exclusions.
- Git history rewritten (force push, 25 Dec 23:00, after the author had lifted the rule on main): results/audit_flags.csv, with participant ids, is out of all commits of main; content otherwise identical. Commits from 25 Dec 18:35 UTC on have new hashes. Do not push from older clones: clone again.

## 25 Dec, late evening: registration brought up to date after the coding check (author)

Part 4: 157 coded, 128 excluded; 608 analyses with results, 1,143 focal effects (449 interactions), 29 analyses on the authors' samples. Part 7: two rows (coding check; joc.375 Exp 3), also in protocol.md.
Appendix tab remade from docs/appendix_papers.md: 100 agree, 41 largely, 13 partly, 2 not comparable, 1 waiting; 315 not included. Not changed: the predictions of Part 1 (audit 2, 63 papers) and the author's open choices in Part 6.

## 25 Dec, late evening: table of corrections in the registration (author: yes)

New tab "Corrections in the coding check" in the registration, text in docs/corrections_coding_check.md: 23 papers, what was wrong, what was done, p before and after, agreement before and after.
Totals before the check corrected in the registration and protocol.md: 94 agree, 38 largely (not 95 and 37; joc.21 had been re-rated before the check). joc463_e1: field experiment set to 2 (it is Exp 2 of the paper); results do not change.

## 26 Dec, start of the meta-analysis: preparation, no model fitted

Read meta_start.md; its section 4 put to the author with recommendations, waiting for the answers. Screen of r against p (meta_start.md,
section 3, last point): the wide intervals come from unbalanced designs, where r and p refer to different differences. No result changed.

## 26 Dec: focal-effects table and numbers for section 8 of the article (no model fitted)

Author sent the text of section 8; answers to the questions in meta_start.md, section 4. scripts/meta_focal_table.py makes results/meta/:
1143 focal effects (694 main, 449 interactions), 156 papers, 343 experiments, 608 analyses. Medians main / interaction: C3 .131 / .048,
C4 .430 / .200. Filled-in text with Table 2 and Figure 13: docs/section8_draft.md. Waiting for the author before the z-curve.

Author, 26 Dec: Table 2 shows .25, .50 and .75 for each coefficient, coefficients in rows, columns for the numbers of studies and effects,
main effects and interactions apart. Made as one table with two panels (suggestion of Claude, to be confirmed); results/meta/section8_table2.md.

Author, 26 Dec: definition of power yes; z-curve later (all p values); the 37 effects stay in; name lme_eff_sizes. New: results/meta/focal_effects_ci.csv,
one row per effect and coefficient with signed r and 95% interval, flags at_limit and r_vs_p_flag. No result changed.

## 26 Dec: z-curves (author: all focal p values, main effects and interactions apart)

scripts/zcurve_focal.R (zcurve 2.6.0, bootstrap over articles). Main: ODR .66, EDR .34 [.20, .85], ERR .88 [.80, .95]; interactions: .44, .48 [.13, .78],
.74 [.63, .86]. No surplus just above 1.96. Mean power from C and N (scripts/power_vs_zcurve.py) .58 / .66 / .40 / .42 against .59 / .68 / .46 / .46
significant. p was missing for 3 ordinal effects (joc.73 twice, joc.393: clmm without standard error); Gaussian p used.

Author, 26 Dec: sentence on replication rate against power added to section 8, sentence on the replication crisis softened. N of experiments with
interactions: discussion_notes.md, section 10.

Author, 26 Dec: OK for two more changes in section 8 (power "considerably better for main effects than for interactions"; participants in experiments
with interactions). Both made.

## 26 Dec: text of the audit (author: text before the registration, with a PRISMA figure and all analyses of today)

docs/audit_template.md + scripts/audit_report.py -> docs/audit_report.md and Word. Flow over the nine steps (results/meta/audit_flow.csv): 472 articles, minus
135, 36, 5, 16, 25, 45, 15, 0, 38 = 157 included. Added: medians for other selections and models, z-curve for other selections (scripts/zcurve_robustness.R),
authors' samples (61 focal effects: 55 same verdict), agreement with the articles, limitations. Not yet inserted in the registration document.

## 26 Dec: route-specific against Gaussian models; supplement put together (author: agrees with all suggestions)

scripts/route_vs_gaussian.py, same focal effects and trials: -1000/RT 497 effects, significant 62% -> 65%, r2/(1-r2) of C4 x 1.13 [1.06, 1.24] (about 12% fewer
participants); binomial 485 effects, 48% -> 49%, C4 equal; ordinal 30 effects of 11 papers, undecided (clmm has no random slopes). New section A12 of the audit text.
Registration updated, in the document and in the author's Word copy (scripts/adhoc/registration_update_26dec.py): predictions of Part 1 from the complete sample
(scripts/registration_values.py), Part 3 (29 analyses in 11 papers), Part 4 (audit of 26 Dec), Part 6 (final predictions done, observed CI widths), Part 7 (two rows).
The spike of null effects in main effects is now 7% [0, 14] with LR 7.1, so "not needed for main effects" is no longer certain: wording of that prediction left to the author.
Section 8 now refers to "Supplementary materials".

## 26 Dec: extension to other journals left open (author)

Registration Part 6 rewritten ("Possible extensions"), with the sentences that depended on it (Status, Parts 1, 2, 4, 7), in the document and in the Word copy.
Corrected: "all other journals are unseen" was wrong: 194 papers of 2025 (Open Mind 89, CR:PI 86, J. of Numerical Cognition 19) went through stage 1 on 13 Dec
(98 passed, 79 excluded, 17 without text); no data opened. The statement of integrity refers to this. Sentence on the route models added to section 8.

## 26 Dec: conclusion of section 8; last decisions (author)

Conclusion added to section 8 (author: OK for the message); support for its numbers in the supplement, A11, and scripts/adhoc/interaction_predictions.py.
Prediction on the null component reworded (author: OK). The registration goes into the supplementary materials, no OSF submission. The supplement goes into this
repository, and later to Zenodo, after the author has read everything: the Word file is not added yet. joc.215: nothing expected before 15 January 2027.

26 Dec: start document for the work on lme_eff_sizes in a new session: docs/lme_eff_sizes_start.md. No code changed. New: the header of the function promises equal
weights for all cells, the code averages the other factors by trials.

26 Dec: lme_eff_sizes, problem A confirmed by simulation (R/dev/sim_problem_A.R; results in docs/lme_eff_sizes_start.md, section 8). New: the p values of pairwise comparisons
leak too. Questions of section 5 put to the author; no code of a new version yet.

26 Dec: author answered the questions on lme_eff_sizes 2.1 (equal weights everywhere, all extra points, one rerun later): docs/lme_eff_sizes_start.md, section 8.

26 Dec: lme_eff_sizes 2.1 written and tested in R/dev/ (balanced designs: same as 2.0; unbalanced: no leak). Cause of the 3 clmm effects without p found (single predictor). Four open points for the author: end of docs/lme_eff_sizes_start.md. Nothing rerun.

26 Dec: author said yes to the four open points and the trial. lme_eff_sizes 2.1 finished: empty cells, moments estimate, binomial pools and intervals repaired; trial on joc62, joc501, joc59, joc143 successful (stored results untouched). Report: Claude doc, link in docs/lme_eff_sizes_start.md.

26 Dec: author: floor of .10 in the planning stays, also for interactions (crud factor); docs/lme_eff_sizes_start.md.

27 Dec: reviewed lme_eff_sizes 2.2.1 of another agent: two repairs accepted, three additions not as they are; proposal for 2.3 in docs/lme_eff_sizes_start.md. Nothing rerun.

27 Dec: author OK to lme_eff_sizes 2.3 (t-scale intervals, design-based rule for empty cells); JoC rerun waits for more evidence and joc.215. Built in R/dev/.

27 Dec: lme_eff_sizes 2.3 tested (coverage 93-98%; models without slope 91-93%). Waiting for more evidence and joc.215 before the final run.

27 Dec: lme_eff_sizes 2.3: interval widened for models without random slopes, with a note (author); effect of exactly 0 repaired. File sent to the author.

27 Dec: registration (Parts 1, 4, 5, 6, 7), protocol.md and the report on lme_eff_sizes brought up to 2.3; column p_ci added; instructions for the final run in docs/final_run_start.md. Nothing rerun.

27 Dec: stress test of the author's function optimize_lme prepared: docs/optimize_lme_test.md, scripts/optimize_lme/, workflow optimize_lme_test.yml. Not run on JoC data yet: the function is not in the repository (public), the author is asked. Nothing in studies/ changed.

27 Dec: author: everything may be public; optimize_lme gets the outlier rule of the pipeline. optimize_lme v2.0.3 in R/dev/ (same trials as the pipeline in the checks), pilot of 31 analyses started. Nothing in studies/ changed.

28 Dec: first pilot of optimize_lme (v2.0.3) read; author approved the repairs, a limit of 60 minutes and the rule for slopes (no minimum percentage of crossed participants or items). v2.0.4 in R/dev/, test script repaired, protocol text on random slopes written out, second pilot started. Participant ids removed from the pilot table (still in the history: state.yaml). Nothing in studies/ changed.

28 Dec: artifacts of the first optimize_lme pilot deleted (participant ids; author). joc.182 Exp 1: shared id = two people, outlier check of all 96 (results/adhoc/joc182_ids, joc182_people), nobody excluded, rerun: same conclusions. Found on the way: ids that change after 48 trials in 7 files of Exp 3 (state.yaml). History rewrite waits for the end of the second pilot and for the author (force-push rule).

28 Dec: joc.182 Exp 3a and 3b: participant = subject (author), rerun, same conclusions.

28 Dec: registration (Claude doc) updated: sentence on within / between in Part 5, four rows of 28 Dec in Part 7, new section at the end of the tab "Corrections in the coding check" (= docs/corrections_coding_check.md). Part A and the counts in Parts 1 and 4 not changed (final run). The author's Word copy does not have these changes.

28 Dec, 17:45: second pilot of optimize_lme (v2.0.4) read; remaining points in docs/optimize_lme_test.md.

28 Dec, 18:00: history rewritten to remove participant ids (one version of results/optimize_lme/pilot/models.csv). Commits after 27 Dec 22:45 have new addresses; older clones must be made again.

28 Dec, evening: the author approved v2.0.5 of optimize_lme and asked for an interim audit report. Causes and repairs in docs/optimize_lme_test.md; pushed = third pilot.
