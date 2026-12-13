# Progress

Updated by Claude as the work goes on. The newest status is at the top.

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

## Results so far, compared with the papers

C3 r of the Gaussian analysis (R2 for terms with more than one degree of
freedom); p from the same model. "Check" compares direction and
significance with the paper.

| Experiment | Focal effect | C3 | p | Paper | Check |
| --- | --- | --- | --- | --- | --- |
| joc406_e1_ori | Cardinality | .59 | 1e-11 | t(107) = -13.25, p < .001 | match |
| joc406_e1_ori | WordPrompt | -.07 | .46 | p = .52 | match |
| joc406_e1_loc | Cardinality | .34 | 4e-7 | t(104) = -11.83, p < .001 | match |
| joc406_e1_loc | WordPrompt | .12 | .17 | p = .16 | match |
| joc420_e1_acc | Group x Type | R2 .36 | 3e-14 | interaction reported | match |
| joc420_e1_rt | Group x Type | R2 .00 | .55 | F(6, 16178) = 7.31, p < .001 | mismatch: 19 of 112 participants removed by the 70% rule (decision pending) |
| joc423_e1-e4 | Cue, Cue x Novelty | -.04 to .03 | .19 to .99 | no cue effect, no interaction | match |
| joc423_e1-e4 | Novelty | .01 to .10 | 1e-6 to .42 | novelty effect on RT | match (RT); accuracy mixed, as in the paper |
| joc456_e1/e2 rt | Congruency x PartnerTask | .01, .02 | .28, .24 | not significant (failed replication) | match |
| joc458_e1_vision | Group x Posture | -.21 | 3e-4 | chi2(1) = 9.14, p = .003 | match |
| joc458_e1_all | Group x PhraseType x Posture | R2 .01 | .004 | chi2(2) = 6.00, p < .05 | match |
| joc462_e1a | Suffix x SerialPosition | R2 .01 | .023 | Bayesian: no difference for the last item | direction-only (small effect significant here) |
| joc462_e1b | Suffix x SerialPosition | R2 .00 | .28 | Bayesian: no difference | match |
| joc416_e2 | Match (attraction) | .27 | 6e-6 | gender attraction reported | match |
| joc415_e1 rt/acc | Reward, Reward x Difficulty | -.01 to .02 | .32 to .85 | effects defined across experiments (horizon) | not checkable here |

Accuracy specs of joc.446 and joc.456 had their factor levels in the RT
order (sign reversed); corrected 13 Dec and rerun.
