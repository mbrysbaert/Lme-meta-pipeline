# Test of optimize_lme: pilot

31 analyses, 69 models; function: 59b5519d12f7, e11f57c69670. Arms and columns: docs/optimize_lme_test.md.

| Arm, model | finished | not singular | singular, harmless (intercept at 0) | singular, slope or correlation | optimum missed (> 0.1) | seconds, median (max) |
|---|---|---|---|---|---|---|
| raw, gaussian | 30 | 16 | 14 | 0 | 0 | 32 (3649) |
| raw, binomial | 14 | 7 | 7 | 0 | 0 | 37 (1666) |
| inverse, gaussian | 8 | 5 | 3 | 0 | 0 | 78 (694) |
| default, default family | 8 | 5 | 3 | 0 | 0 | 537 (2044) |
| default, binomial | 7 | 7 | 0 | 0 | 0 | 276 (2044) |

## Did not finish

By status: killed or time limit in the comparison 1, killed or time limit inside optimize_lme 1. Refused as "ambiguous" at first, then run with one limit of 50%: 0 models.

Last stages of these runs: unfinished.md.

- **killed or time limit in the comparison**: : 1: joc259_disruption (raw)
- **killed or time limit inside optimize_lme**: : 1: joc446_e1_acc (raw)

## Finished, but look at (7)

| Analysis | Model | What |
|---|---|---|
| joc11_e1_compound_acc | raw, binomial | returned SE is 1.49 x the SE of the check refit |
| joc182_e1 | default, default family | returned SE is 1.26 x the SE of the check refit |
| joc199_e1_acc | raw, gaussian | maximal model failed: the zero-correlation variant (same random slopes,  |
| joc259_disruption | raw, gaussian | maximal model failed: no by-item slopes (all participant slopes kept, un; pipeline model fits better by 208 log-likelihood units (22 against 12 parameters); fits stopped or second start: '1': stopped at the overall time limit (stage3_deadline_min) / '2': stopped at the overall time limit (stage3_deadline_m |
| joc284_rt | default, binomial | self-checks 10 of 11  |
| joc284_rt | default, default family | self-checks 10 of 11  |
| joc307_seq | raw, binomial | conditions with only correct or only wrong answers |

## Focal effects: optimize_lme against the pipeline (same trials, same test)

| Arm, model | effects | median SE ratio | by-participant slope: both / only pipeline / only optimize_lme / neither (within effects) | significant: both / only pipeline / only optimize_lme / neither |
|---|---|---|---|---|
| raw, gaussian | 49 | 1.000 | 14 / 2 / 12 / 13 | 29 / 2 / 0 / 18 |
| raw, binomial | 19 | 1.067 | 5 / 0 / 7 / 4 | 9 / 1 / 0 / 9 |
| inverse, gaussian | 17 | 1.000 | 6 / 0 / 6 / 2 | 9 / 0 / 0 / 8 |

Default settings (own limits and family) against the stored raw-RT analysis: other conclusion for 0 of 17 focal effects; against the stored -1000/RT analysis: 1 of 17.

## Conclusion changes (3)

| Analysis | Arm, model | Effect | estimate, SE, p: pipeline | optimize_lme |
|---|---|---|---|---|
| joc135_e2_looks | raw, gaussian | Object:Colour | 0.0471, 0.0234, 0.0441 | 0.0471, 0.0274, 0.0975 |
| joc46_guesser_affect | raw, gaussian | Cue | 0.0707, 0.0341, 0.0386 | 0.0715, 0.037, 0.0552 |
| joc456_e1_acc | raw, binomial | Congruency:PartnerTask | -5.88, 2.86, 0.0397 | -1.07, 2.84, 0.705 |

## Why these analyses

pipeline never converged: joc11_e1_compound_acc, joc11_e2_noncontouter_rt, joc135_e2_looks, joc157_s2_mem, joc196_e2, joc199_e1_acc, joc325_e2_rt, joc342_adult_lab, joc404_e3, joc433_e1, joc466_e1a_i, joc46_guesser_affect, joc494_e1_rt, joc501_e1, joc93_e1_heaviness; empty cells: joc73_e1_expect, joc393_e1; covariate: joc148_e1; factor with many levels: joc307_seq, joc446_e1_acc; four factors: joc284_rt; very large: joc259_disruption, joc182_e1; very large, RT: joc508_e1_rt; very small: joc101_e2_attrib, joc323_meps; accuracy near ceiling: joc456_e1_acc, joc500_e1_acc; easy: joc115_e1c_rt, joc149_adults, joc108_e2b
