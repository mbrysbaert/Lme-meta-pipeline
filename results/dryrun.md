# Dry run 2026-12-24 09:22 UTC, 7 experiments

## joc59_e1_expect: ok
rows 182 -> 728 -> 728; participants 182 -> 182; items -; within: CSType,Time
cells CSType: CSmin 1.73 | CSplus 5.86
cells Contingency: low 3.41 | high 4.08
cells Cooccurrence: four 3.83 | eight 3.77
cells Time: 1 3.76 | 2 3.83
  CSType: crude b = 4.05
  CSType:Contingency: crude b = 1.11
  paper: CS type F(1, 177) = 387.78, p < .001; x contingency F(1, 177) = 7.37, p = .007

## joc59_e1_liking: ok
rows 182 -> 728 -> 728; participants 182 -> 182; items -; within: CSType,Time
cells CSType: CSplus -0.909 | CSmin 1.16
cells Contingency: low 0.269 | high 0.0168
cells Cooccurrence: four -0.0872 | eight 0.315
cells Time: 1 -0.146 | 2 0.396
  CSType: crude b = 2.04
  CSType:Contingency: crude b = -0.000234 (against the coded prediction)
  CSType:Cooccurrence: crude b = 1.15
  paper: CS type F(1, 177) = 29.31, p < .001; x contingency F = 0.02, p = .88

## joc59_e2_expect: ok
rows 208 -> 1248 -> 1248; participants 208 -> 208; items -; within: CSType,Time
cells CSType: CSmin 2.06 | CSplus 6.04
cells Contingency: low 3.62 | high 4.46
cells Cooccurrence: four 4.17 | eight 3.94
cells Time: 1 3.95 | 2 3.99 | 3 4.22
  CSType: crude b = 3.96
  CSType:Contingency: crude b = 0.93
  paper: CS type F(1, 204) = 567.71, p < .001; x contingency F(1, 204) = 7.82, p = .006

## joc59_e2_liking: ok
rows 208 -> 1248 -> 1248; participants 208 -> 208; items -; within: CSType,Time
cells CSType: CSplus -0.165 | CSmin 1.56
cells Contingency: low 0.52 | high 0.864
cells Cooccurrence: four 1.01 | eight 0.389
cells Time: 1 0.204 | 2 0.925 | 3 0.966
  CSType: crude b = 1.73
  CSType:Contingency: crude b = -0.266 (against the coded prediction)
  CSType:Cooccurrence: crude b = 0.257
  paper: CS type F(1, 204) = 32.81, p < .001; x contingency F = 0.19, p = .66

## joc62_e2_auc: ok  !! very unequal cells
rows 98312 -> 59712 -> 59712; participants 77 -> 77; items -; within: Current,Previous,Proportion
cells Current: standard 4.56e+04 | negation 5.31e+04
cells Previous: negation 4.85e+04 | standard 5.01e+04
cells Proportion: low 4.87e+04 | high 4.99e+04
cells Order: HighFirst 5.05e+04 | LowFirst 4.82e+04
  Current: crude b = 1.13e+04
  Current:Previous: crude b = 2.76e+04
  Current:Proportion: crude b = -4.44e+03 (against the coded prediction)
  Current:Previous:Proportion: crude b = 1.51e+04
  Current:Previous:Proportion:Order: crude b = 1.12e+04
  paper: Previous on the negation effect F(1,75) = 124.53, p < .001; x proportion F = 20.28, p < .001; proportion F = 8.06, p = .006; x order F = 3.50, p = .065

## joc62_e2_it: ok  !! very unequal cells
rows 98312 -> 59712 -> 50067; participants 77 -> 77; items -; accuracy    1; within: Current,Previous,Proportion
cells Current: standard  438 | negation  483
cells Previous: negation  472 | standard  449
cells Proportion: low  441 | high  480
cells Order: HighFirst  465 | LowFirst  456
  Current: crude b = 33.6
  Current:Previous: crude b = 42.1
  Current:Proportion: crude b = 17.6
  Current:Previous:Proportion: crude b = 15.5
  Current:Previous:Proportion:Order: crude b =  6.4
  paper: Previous on the negation effect F(1,75) = 42.05, p < .001; x proportion F = 4.68, p = .034; proportion F < 1; four-way F < 1

## joc62_e2_mt: ok  !! very unequal cells
rows 98312 -> 59712 -> 59681; participants 77 -> 77; items -; accuracy    1; within: Current,Previous,Proportion
cells Current: standard  643 | negation  692
cells Previous: negation  675 | standard  660
cells Proportion: low  651 | high  684
cells Order: HighFirst  669 | LowFirst  666
  Current: crude b = 45.9
  Current:Previous: crude b =  118
  Current:Proportion: crude b = 0.26
  Current:Previous:Proportion: crude b = 31.5
  Current:Previous:Proportion:Order: crude b = 76.7
  paper: Previous on the negation effect F(1,75) = 102.42, p < .001; x proportion F = 8.36, p = .005; proportion F < 1; x order F = 12.95, p = .001

TOTAL: 7 ok, 0 with errors
