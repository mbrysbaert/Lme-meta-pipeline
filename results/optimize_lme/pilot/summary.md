# Test of optimize_lme: pilot

31 analyses, 69 models; function: 41802dc55456. Arms and columns: docs/optimize_lme_test.md.

| Arm, model | finished | not singular | singular, harmless (intercept at 0) | singular, slope or correlation | optimum missed (> 0.1) | seconds, median (max) |
|---|---|---|---|---|---|---|
| raw, gaussian | 30 | 17 | 12 | 1 | 1 | 17 (1928) |
| raw, binomial | 15 | 7 | 8 | 0 | 0 | 32 (1928) |
| inverse, gaussian | 8 | 6 | 2 | 0 | 0 | 23 (313) |
| default, default family | 8 | 5 | 3 | 0 | 0 | 209 (922) |
| default, binomial | 7 | 7 | 0 | 0 | 0 | 209 (922) |

## Did not finish

By status: killed or time limit inside optimize_lme 1. Refused as "ambiguous" at first, then run with one limit of 50%: 0 models.

- **killed or time limit inside optimize_lme**: : 1: joc446_e1_acc (raw)

## Finished, but look at (5)

| Analysis | Model | What |
|---|---|---|
| joc101_e2_attrib | raw, binomial | maximal model failed: the zero-correlation variant (same random slopes,  |
| joc101_e2_attrib | raw, gaussian | maximal model failed: the zero-correlation variant (same random slopes,  |
| joc135_e2_looks | raw, gaussian | still singular (slope or correlation); optimum missed by 0.43 |
| joc307_seq | raw, binomial | maximal model failed: the zero-correlation variant (same random slopes,  |
| joc307_seq | raw, gaussian | maximal model failed: the zero-correlation variant (same random slopes,  |

## Focal effects: optimize_lme against the pipeline (same trials, same test)

| Arm, model | effects | median SE ratio | by-participant slope: both / only pipeline / only optimize_lme / neither (within effects) | significant: both / only pipeline / only optimize_lme / neither |
|---|---|---|---|---|
| raw, gaussian | 49 | 1.000 | 15 / 1 / 13 / 12 | 29 / 2 / 0 / 18 |
| raw, binomial | 21 | 1.001 | 6 / 0 / 9 / 2 | 10 / 2 / 0 / 9 |
| inverse, gaussian | 17 | 1.000 | 5 / 1 / 6 / 2 | 9 / 0 / 0 / 8 |

Default settings (own limits and family) against the stored raw-RT analysis: other conclusion for 0 of 17 focal effects; against the stored -1000/RT analysis: 1 of 17.

## Conclusion changes (4)

| Analysis | Arm, model | Effect | estimate, SE, p: pipeline | optimize_lme |
|---|---|---|---|---|
| joc135_e2_looks | raw, gaussian | Object:Colour | 0.0471, 0.0234, 0.0441 | 0.0471, 0.0267, 0.085 |
| joc307_seq | raw, gaussian | Position:Order | , , 0.0467 | , , 0.0864 |
| joc101_e2_attrib | raw, binomial | Judgment | 7.62, 3.82, 0.0458 | -2.86, 3.47, 0.41 |
| joc500_e1_acc | raw, binomial | Congruency | 1.03, 0.38, 0.00651 | 1.03, 0.678, 0.127 |

## Why these analyses

pipeline never converged: joc11_e1_compound_acc, joc11_e2_noncontouter_rt, joc135_e2_looks, joc157_s2_mem, joc196_e2, joc199_e1_acc, joc325_e2_rt, joc342_adult_lab, joc404_e3, joc433_e1, joc466_e1a_i, joc46_guesser_affect, joc494_e1_rt, joc501_e1, joc93_e1_heaviness; empty cells: joc73_e1_expect, joc393_e1; covariate: joc148_e1; factor with many levels: joc307_seq, joc446_e1_acc; four factors: joc284_rt; very large: joc259_disruption, joc182_e1; very large, RT: joc508_e1_rt; very small: joc101_e2_attrib, joc323_meps; accuracy near ceiling: joc456_e1_acc, joc500_e1_acc; easy: joc115_e1c_rt, joc149_adults, joc108_e2b
