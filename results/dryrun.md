# Dry run 2026-12-25 01:19 UTC, 18 experiments

## joc218_e1_rt: ok
rows 668944 -> 14596 -> 13216; participants 271 -> 239; items 512; accuracy 0.944; within: Probe,Prime,Delay
cells Probe: repeat  935 | switch  980
cells Prime: switch  957 | repeat  958
cells Delay: m0.5  927 | m1  951 | m3  962 | m5  973 | m7  974
  Probe:Prime: crude b = -1.34 (against the coded prediction)
  Probe:Prime:Delay: more than 1 df
  paper: Probe x Prime ns at any delay (p = .755 in the model comparison); three-way p = .376; probe task sequence p < .001

## joc218_e2_rt: ok
rows 128373 -> 27476 -> 25383; participants 80 -> 76; items 512; accuracy 0.958; within: Probe,Prime,Delay
cells Probe: repeat  982 | switch 1.01e+03
cells Prime: switch  999 | repeat  989
cells Delay: d1  980 | d2  983 | d3  987 | d4 1.01e+03 | d5 1.02e+03
  Probe:Prime: crude b = 16.6
  Probe:Prime:Delay: more than 1 df
  paper: Probe x Prime b = 14.63, t = 2.54, p = .011; three-way p = .319; probe b = -34.43, p < .001

## joc218_e3_rt: ok
rows 234666 -> 11380 -> 10186; participants 269 -> 243; items 512; accuracy 0.947; within: Probe,Prime,Delay
cells Probe: repeat  910 | switch  947
cells Prime: switch  928 | repeat  930
cells Delay: m1  907 | m3  929 | m5  943 | m7  937
  Probe:Prime: crude b = 23.4
  Probe:Prime:Delay: more than 1 df
  paper: Probe x Prime b = -27.80, t = -4.08, p < .001; three-way p = .376; probe b = -26.33, p < .001

## joc225_e1_auc: ok
rows 3105 -> 3072 -> 3072; participants 19 -> 19; items -; within: Congruency
cells: congruent  244 | incongruent  261
  Congruency: crude b =   18
  paper: t(18) = 0.99, p = .336 (absolute differences 230 / 249 N*ms); correlations p = .110

## joc225_e1_peak: ok
rows 3105 -> 3072 -> 3072; participants 19 -> 19; items -; within: Congruency
cells: congruent 1.34 | incongruent 1.38
  Congruency: crude b = 0.0436
  paper: t(18) = -0.74, p = .466 (1.29 / 1.32 N); correlations p = .426

## joc225_e1_rt: ok
rows 3105 -> 3093 -> 3043; participants 19 -> 19; items -; within: Congruency
cells: congruent  322 | incongruent  341
  Congruency: crude b = 19.5
  paper: t(18) = 2.08, p = .053 (316 / 332 ms)

## joc225_e2_auc: ok
rows 5578 -> 5497 -> 5497; participants 34 -> 34; items -; within: Congruency
cells: congruent  218 | incongruent  215
  Congruency: crude b = -1.5 (against the coded prediction)
  paper: t(33) = 0.143, p = .887 (208 / 207 N*ms); correlations p = .443

## joc225_e2_peak: ok
rows 5578 -> 5497 -> 5497; participants 34 -> 34; items -; within: Congruency
cells: congruent 0.971 | incongruent 0.911
  Congruency: crude b = -0.0569 (against the coded prediction)
  paper: t(33) = -2.43, p = .021 (0.93 / 0.84 N, opposite to the prediction); correlations p = .634

## joc225_e2_rt: ok
rows 5578 -> 5550 -> 5550; participants 34 -> 34; items -; within: Congruency
cells: congruent  368 | incongruent  370
  Congruency: crude b = 4.13
  paper: t(33) = 0.67, p = .505 (368 / 371 ms)

## joc255_e2_switch: ok
rows 94080 -> 30685 -> 30685; participants 80 -> 80; items -; within: Mapping
cells: hand 0.17 | finger 0.235
  Mapping: crude b = 0.0647
  paper: t(69) = 7.22, p < .001 (.18 / .24)

## joc255_e3_switch: ok
rows 94080 -> 61368 -> 61368; participants 80 -> 80; items -; within: Mapping
cells: hand 0.255 | finger 0.266
  Mapping: crude b = 0.0105
  paper: t(51) = 0.33, p = .743 (.39 / .40)

## joc255_e3_switch_authors: ok
rows 94080 -> 39119 -> 39119; participants 52 -> 52; items -; within: Mapping
cells: hand 0.391 | finger 0.396
  Mapping: crude b = 0.00599
  paper: t(51) = 0.33, p = .743 (.39 / .40)

## joc256_e1_h1a: ok
rows 139738 -> 1920 -> 1920; participants 120 -> 120; items 50; within: Training
cells: nogo -18.2 | go -10.5
  Training: crude b = 7.61
  paper: T(112) = -3.68, p < .001 (-18.9 / -11.3)

## joc256_e1_h1b: ok
rows 139738 -> 1920 -> 1920; participants 120 -> 120; items 50; within: Training
cells: nogo -18.2 | untr -11.1
  Training: crude b = 7.08
  paper: T(112) = -4.22, p < .001 (-18.9 / -11.5)

## joc256_e2_h1a: ok
rows 227990 -> 3328 -> 3328; participants 208 -> 208; items 40; within: Training
cells: nogo -17.6 | go -11.6
  Training: crude b = 6.04
  paper: T(189) = -4.70, p < .001 (-17.9 / -11.6)

## joc256_e2_h1b: ok
rows 227990 -> 3328 -> 3328; participants 208 -> 208; items 40; within: Training
cells: nogo -17.6 | untr -14.8
  Training: crude b = 2.84
  paper: T(189) = -2.37, p = .010 (nogo -17.9)

## joc259_disruption: ok  !! very unequal cells
rows 840000 -> 210000 -> 210000; participants 750 -> 750; items 280; within: Instruction
cells: disruption/mturk 0.846 | regular/mturk 0.899 | disruption/prolific 0.795 | regular/prolific 0.913 | disruption/student_web 0.797 | regular/student_web 0.924 | disruption/student_lab 0.81 | regular/student_lab 0.949
  Instruction: crude b = 0.109
  Instruction:Pool: more than 1 df
  paper: effect shown by 100% (lab), 83.8% (web students), 83.1% (Prolific), 58% (MTurk) of participants; MTurk vs Prolific p < .001, lab vs web p < .05

## joc259_primacy: ok  !! very unequal cells
rows 840000 -> 90000 -> 75653; participants 750 -> 708; items 120; accuracy 0.927; within: Position
cells: first/mturk 1.37e+03 | later/mturk 1.42e+03 | first/prolific 1.08e+03 | later/prolific 1.25e+03 | first/student_web 1.11e+03 | later/student_web 1.28e+03 | first/student_lab 1.12e+03 | later/student_lab 1.27e+03
  Position: crude b =  137
  Position:Pool: more than 1 df
  paper: effect shown by 94.6% (lab), 94.5% (web students), 94.7% (Prolific), 72.3% (MTurk) of participants; MTurk p < .001

TOTAL: 18 ok, 0 with errors
