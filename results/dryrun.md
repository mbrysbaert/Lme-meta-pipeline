# Dry run 2026-12-23 11:11 UTC, 30 experiments

## joc495_e1_afc: ok
rows 4800 -> 4800 -> 4800; participants 80 -> 80; items 80; within: Predictability
cells: Expected 0.594 | Neutral 0.603 | Unexpected 0.616
  Predictability: more than 1 df
  paper: no effect of predictability, see paper

## joc495_e1_pred_acc: ok
rows 6384 -> 4786 -> 4786; participants 80 -> 80; items 80; within: Predictability
cells: Expected 0.859 | Neutral 0.851 | Unexpected 0.857
  Predictability: more than 1 df
  paper: Priming beta = 1.153, z = 1.776, p = .076; expectancy ps > .544

## joc495_e1_pred_rt: ok
rows 6384 -> 4786 -> 3999; participants 80 -> 78; items 80; accuracy 0.859; within: Predictability
cells: Expected  695 | Neutral  695 | Unexpected  693
  Predictability: more than 1 df
  paper: Priming beta = -0.060, z = -1.38, p = .168; expectancy ps > .724

## joc495_e1_prime_acc: ok
rows 6384 -> 6384 -> 6384; participants 80 -> 80; items 80; within: Priming
cells: unprimed 0.814 | primed 0.856
  Priming: crude b = 0.0421
  paper: Priming beta = 1.153, z = 1.776, p = .076; expectancy ps > .544

## joc495_e1_prime_rt: ok
rows 6384 -> 6384 -> 5268; participants 80 -> 78; items 80; accuracy 0.849; within: Priming
cells: primed  694 | unprimed  712
  Priming: crude b = 16.9
  paper: Priming beta = -0.060, z = -1.38, p = .168; expectancy ps > .724

## joc495_e1_recall: ok  !! mean accuracy 0.014: coding or ceiling?
rows 4999 -> 4999 -> 4999; participants 80 -> 80; items 80; within: Predictability
cells: Expected 0.0156 | Neutral 0.0156 | Unexpected 0.0114
  Predictability: more than 1 df
  paper: no effect of predictability, see paper

## joc495_e2_afc: ok
rows 4611 -> 4611 -> 4611; participants 81 -> 81; items 76; within: Predictability
cells: Expected 0.589 | Neutral 0.575 | Unexpected 0.599
  Predictability: more than 1 df
  paper: no effect of predictability, see paper

## joc495_e2_pred_acc: ok
rows 6137 -> 4595 -> 4595; participants 81 -> 81; items 76; within: Predictability
cells: Expected 0.867 | Neutral 0.876 | Unexpected 0.855
  Predictability: more than 1 df
  paper: Priming beta = 1.378, z = 2.22, p = .026; expectancy ps > .447

## joc495_e2_pred_rt: ok
rows 6137 -> 4595 -> 3953; participants 81 -> 81; items 76; accuracy 0.866; within: Predictability
cells: Expected  690 | Neutral  682 | Unexpected  694
  Predictability: more than 1 df
  paper: Priming beta = -0.188, z = -4.05, p < .001; predictability ps > .269

## joc495_e2_prime_acc: ok
rows 6137 -> 6137 -> 6137; participants 81 -> 81; items 76; within: Priming
cells: unprimed 0.815 | primed 0.866
  Priming: crude b = 0.0503
  paper: Priming beta = 1.378, z = 2.22, p = .026; expectancy ps > .447

## joc495_e2_prime_rt: ok
rows 6137 -> 6137 -> 5206; participants 81 -> 81; items 76; accuracy 0.853; within: Priming
cells: primed  689 | unprimed  723
  Priming: crude b = 33.7
  paper: Priming beta = -0.188, z = -4.05, p < .001; predictability ps > .269

## joc495_e3_afc: ERROR
factor Group: values not among the listed levels [exclusions and coding]
columns: ID | RT | Response | Correct | Condition | Item | Answer | Group 
rows read 4756 / prepared - / after filter 4756 ; dv values: 1, 0 

## joc495_e3_pred_acc: ok
rows 6819 -> 4557 -> 4557; participants 120 -> 120; items 76; within: Predictability
cells: Neutral/Wake 0.858 | Unexpected/Wake 0.845 | Neutral/Sleep 0.864 | Unexpected/Sleep 0.873
  Predictability: crude b = -0.00205 (against the coded prediction)
  Predictability:Group: crude b = 0.0202
  paper: see paper

## joc495_e3_pred_rt: ok
rows 6819 -> 4557 -> 3885; participants 120 -> 120; items 76; accuracy 0.86; within: Predictability
cells: Unexpected/Wake  708 | Neutral/Wake  705 | Unexpected/Sleep  721 | Neutral/Sleep  698
  Predictability: crude b = -12.4 (against the coded prediction)
  Predictability:Group: crude b = -18.8 (against the coded prediction)
  paper: Priming beta = 0.013, z = 2.35, p = .018; no other effects

## joc495_e3_prime_acc: ok
rows 6819 -> 6819 -> 6819; participants 120 -> 120; items 76; within: Priming
cells: unprimed/Wake 0.821 | primed/Wake 0.851 | unprimed/Sleep 0.838 | primed/Sleep 0.868
  Priming: crude b = 0.0296
  Priming:Group: crude b = -0.00213 (against the coded prediction)
  paper: see paper

## joc495_e3_prime_rt: ok
rows 6819 -> 6819 -> 5754; participants 120 -> 120; items 76; accuracy 0.85; within: Priming
cells: primed/Wake  706 | unprimed/Wake  721 | primed/Sleep  710 | unprimed/Sleep  723
  Priming: crude b = 13.7
  Priming:Group: crude b = -0.742 (against the coded prediction)
  paper: Priming beta = 0.013, z = 2.35, p = .018; no other effects

## joc495_e4_recall: ok
rows 6156 -> 6156 -> 6156; participants 81 -> 81; items 76; within: Predictability
cells: Incongruent 0.201 | Expected 0.316 | Neutral 0.342 | Unexpected 0.31
  Predictability: more than 1 df
  paper: see paper

## joc495_e4_recog: ok
rows 12331 -> 6156 -> 6156; participants 81 -> 81; items 76; within: Predictability
cells: Incongruent 0.709 | Expected 0.838 | Neutral 0.819 | Unexpected 0.822
  Predictability: more than 1 df
  paper: neutral vs incongruent beta = 0.745, z = 4.88, p < .001; others ps > .258

## joc496_e1_acc: ok
rows 36392 -> 33920 -> 33920; participants 106 -> 106; items 80; within: PrimeTask,PrimeStim,Valence
cells: task_col/sequential/neg 0.895 | task_is_is/sequential/neg 0.88 | task_col/identical/neg 0.902 | task_is_is/identical/neg 0.884 | task_col/sequential/pos 0.905 | task_is_is/sequential/pos  0.9 | task_col/identical/pos 0.906 | task_is_is/identical/pos 0.923
  PrimeStim:Valence: crude b = 0.00578
  PrimeStim:Valence:PrimeTask: crude b = 0.0243
  paper: see paper

## joc496_e1_prime_rt: ok
rows 36392 -> 16960 -> 16240; participants 106 -> 106; items -; accuracy 0.961; within: PrimeStim
cells: identical  694 | sequential  743
  PrimeStim: crude b =   49
  paper: see paper

## joc496_e1_rt: ok
rows 36392 -> 33920 -> 29666; participants 106 -> 103; items 80; accuracy 0.907; within: PrimeTask,PrimeStim,Valence
cells: task_col/identical/pos  832 | task_is_is/identical/pos  830 | task_col/sequential/pos  830 | task_is_is/sequential/pos  847 | task_col/identical/neg  861 | task_is_is/identical/neg  859 | task_col/sequential/neg  862 | task_is_is/sequential/neg  870
  PrimeStim:Valence: crude b =   -3 (against the coded prediction)
  PrimeStim:Valence:PrimeTask: crude b = -7.12 (against the coded prediction)
  paper: PrimeTask x PrimeStim x Valence F(1, 96) = 6.70, p = .011; digit task t(96) = 2.16, p = .017 one-tailed; colour task t(96) = -1.39

## joc496_e2_acc: ok
rows 35260 -> 32320 -> 32320; participants 202 -> 202; items 80; within: PrimeStim,Valence
cells: task_is_s/sequential/neg 0.903 | task_is_i/sequential/neg 0.912 | task_is_s/identical/neg 0.912 | task_is_i/identical/neg  0.9 | task_is_s/sequential/pos 0.922 | task_is_i/sequential/pos  0.9 | task_is_s/identical/pos 0.912 | task_is_i/identical/pos 0.917
  PrimeStim:Valence: crude b = 0.00543
  PrimeStim:Valence:SeekInstruction: crude b = 0.0471
  paper: see paper

## joc496_e2_prime_rt: ok
rows 35260 -> 32320 -> 30888; participants 202 -> 202; items -; accuracy 0.96; within: PrimeStim
cells: task_is_s/identical  695 | task_is_i/identical  694 | task_is_s/sequential  696 | task_is_i/sequential  726
  PrimeStim: crude b = 18.2
  PrimeStim:SeekInstruction: crude b = 32.1
  paper: see paper

## joc496_e2_rt: ok
rows 35260 -> 32320 -> 28735; participants 202 -> 197; items 80; accuracy 0.916; within: PrimeStim,Valence
cells: task_is_s/identical/pos  794 | task_is_i/identical/pos  807 | task_is_s/sequential/pos  783 | task_is_i/sequential/pos  845 | task_is_s/identical/neg  817 | task_is_i/identical/neg  830 | task_is_s/sequential/neg  811 | task_is_i/sequential/neg  841
  PrimeStim:Valence: crude b = -13.2 (against the coded prediction)
  PrimeStim:Valence:SeekInstruction: crude b = -32.8 (against the coded prediction)
  paper: see paper

## joc499_e1_learn: ok
rows 5040 -> 5040 -> 5040; participants 126 -> 126; items 40; within: Congruency,Accuracy
cells: MM/incorrect/Listening 5.22 | MP/incorrect/Listening 4.75 | MM/correct/Listening  4.3 | MP/correct/Listening 5.32 | MM/incorrect/Reading    5 | MP/incorrect/Reading 4.59 | MM/correct/Reading 4.44 | MP/correct/Reading 5.15 | MM/incorrect/Reading and Listening 5.02 | MP/incorrect/Reading and Listening 4.64 | MM/correct/Reading and Listening 4.97 | MP/correct/Reading and Listening 5.51
  Accuracy: crude b = 0.0936
  Congruency:Accuracy: crude b = 0.968
  Congruency:Accuracy:Modality: more than 1 df
  paper: Congruency x Accuracy significant; M+ correct 5.26 highest

## joc499_e1_memory: ok
rows 5040 -> 2285 -> 2285; participants 124 -> 124; items 40; within: Congruency,Memory
cells: MM/forgotten/Listening 4.43 | MP/forgotten/Listening 5.13 | MM/remembered/Listening 4.44 | MP/remembered/Listening 5.57 | MM/forgotten/Reading  4.7 | MP/forgotten/Reading 5.24 | MM/remembered/Reading 4.39 | MP/remembered/Reading 5.39 | MM/forgotten/Reading and Listening 4.96 | MP/forgotten/Reading and Listening 5.61 | MM/remembered/Reading and Listening  5.3 | MP/remembered/Reading and Listening  5.9
  Memory: crude b = 0.113
  Congruency:Memory: crude b = 0.156
  Congruency:Memory:Modality: more than 1 df
  paper: Congruency x Memory significant; M+ remembered 5.46, forgotten 5.25 (z = 3.58, p = .002)

## joc501_e1: ok  !! very unequal cells
rows 21276 -> 4836 -> 4836; participants 806 -> 806; items 6; within: Knowledge
cells: -1/100% 0.631 | 1/100% 0.431 | -1/67% 0.61 | 1/67% 0.602 | -1/33% 0.522 | 1/33% 0.607 | -1/0% 0.47 | 1/0% 0.512
  Group: crude b = -0.00644 (against the coded prediction)
  Group:Knowledge: more than 1 df
  paper: Group x Knowledge: linear z = 7.75, p < .001; quadratic z = 2.04, p = .042

## joc501_e1_authors: ok  !! very unequal cells
rows 21276 -> 2160 -> 2160; participants 360 -> 360; items 6; within: Knowledge
cells: -1/100% 0.496 | 1/100% 0.216 | -1/67% 0.541 | 1/67% 0.581 | -1/33% 0.456 | 1/33% 0.703 | -1/0% 0.405 | 1/0% 0.638
  Group: crude b = 0.0773
  Group:Knowledge: more than 1 df
  paper: Group x Knowledge: linear z = 7.75, p < .001; quadratic z = 2.04, p = .042

## joc501_e2: ok  !! very unequal cells
rows 21931 -> 4848 -> 4848; participants 808 -> 808; items 6; within: Knowledge
cells: -1/100% 0.739 | 1/100% 0.467 | -1/67% 0.748 | 1/67% 0.743 | -1/33% 0.711 | 1/33% 0.757 | -1/0% 0.625 | 1/0% 0.676
  Group: crude b = -0.0354 (against the coded prediction)
  Group:Knowledge: more than 1 df
  paper: Group x Knowledge, see paper

## joc501_e2_authors: ok  !! very unequal cells
rows 21931 -> 2112 -> 2112; participants 352 -> 352; items 6; within: Knowledge
cells: -1/100% 0.531 | 1/100% 0.221 | -1/67% 0.509 | 1/67% 0.733 | -1/33% 0.52 | 1/33% 0.797 | -1/0% 0.544 | 1/0% 0.81
  Group: crude b = 0.142
  Group:Knowledge: more than 1 df
  paper: Group x Knowledge, see paper

TOTAL: 29 ok, 1 with errors: joc495_e3_afc
