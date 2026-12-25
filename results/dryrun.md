# Dry run 2026-12-25 09:04 UTC, 18 experiments

## joc108_e2a_authors: ok
rows 4070 -> 1434 -> 1434; participants 22 -> 22; items -; within: Load
cells: 1 45.4 | 2 44.2 | 3 42.5
  Load: more than 1 df
  paper: evidence for no load effect

## joc108_e2b_authors: ok
rows 6360 -> 2429 -> 2429; participants 37 -> 37; items -; within: Load
cells: 1 37.5 | 2 35.7 | 3 34.6
  Load: more than 1 df
  paper: evidence for no load effect

## joc129_e1_rt: ok
rows 8640 -> 5056 -> 4698; participants 16 -> 16; items -; accuracy 0.931; within: Switch,Compat
cells: repeat/compatible  470 | switch/compatible  563 | repeat/incompatible  486 | switch/incompatible  608
  Switch: crude b =  109
  Compat: crude b =   31
  Switch:Compat: crude b = 26.5
  paper: switch F(1, 15) = 126.93 (560 / 463 ms); compatibility F(1, 15) = 6.42, p < .05 (523 / 500); interaction F(1, 15) = 19.68, p < .001 (112 / 81 ms)

## joc129_e2_rt: ok  !! very unequal cells
rows 12800 -> 10176 -> 9705; participants 16 -> 16; items -; accuracy 0.961; within: Switch,Compat,Frequency
cells: repeat/compatible/frequent  530 | switch/compatible/frequent  680 | repeat/incompatible/frequent  491 | switch/incompatible/frequent  788 | repeat/compatible/infrequent  632 | switch/compatible/infrequent  787 | repeat/incompatible/infrequent  647 | switch/incompatible/infrequent  873
  Switch: crude b =  207
  Compat: crude b = 42.3
  Switch:Compat: crude b =  107
  Compat:Frequency: crude b = 17.5
  Switch:Compat:Frequency: crude b = -74.4 (against the coded prediction)
  paper: switch F = 259.17; compatibility F = 8.26, p < .05; switch x compatibility F = 40.60, p < .001 (222 / 136 ms); frequency x compatibility F = 5.09, p < .05; three-way F = 6.45, p < .05

## joc21_e3a: ok
rows 6913 -> 2304 -> 2019; participants 24 -> 23; items -; accuracy 0.923; within: Probe,SOA
cells: 2/1.2  831 | 3/1.2 1.01e+03 | 2/0.6  904 | 3/0.6 1.08e+03 | 2/0.3 1.08e+03 | 3/0.3 1.25e+03 | 2/0.1 1.26e+03 | 3/0.1 1.4e+03
  Probe: crude b =  176
  Probe:SOA: more than 1 df
  paper: see paper

## joc21_e3a_control_acc: ok
rows 6913 -> 3456 -> 3456; participants 24 -> 24; items -; within: Context,SOA
cells: 1/1.2 0.878 | 2/1.2 0.896 | 1/0.6 0.861 | 2/0.6 0.854 | 1/0.3 0.865 | 2/0.3 0.837 | 1/0.1 0.833 | 2/0.1 0.849
  Context: crude b = -0.000434 (against the coded prediction)
  paper: control over familiarity not shown (abstract)

## joc21_e3a_control_rt: ok
rows 6913 -> 3456 -> 2868; participants 24 -> 23; items -; accuracy 0.876; within: Context,SOA
cells: 2/1.2  965 | 1/1.2 1.01e+03 | 2/0.6 1.06e+03 | 1/0.6 1.08e+03 | 2/0.3 1.26e+03 | 1/0.3 1.25e+03 | 2/0.1 1.45e+03 | 1/0.1 1.4e+03
  Context: crude b = 10.7
  paper: control over familiarity not shown (abstract)

## joc21_e3b: ok
rows 6913 -> 2304 -> 1965; participants 24 -> 23; items -; accuracy 0.901; within: Probe,SOA
cells: 2/1.2  910 | 3/1.2 1.11e+03 | 2/0.6  969 | 3/0.6 1.12e+03 | 2/0.3 1.08e+03 | 3/0.3 1.26e+03 | 2/0.1 1.27e+03 | 3/0.1 1.44e+03
  Probe: crude b =  191
  Probe:SOA: more than 1 df
  paper: see paper

## joc21_e3b_control_acc: ok
rows 6913 -> 3456 -> 3456; participants 24 -> 24; items -; within: Context,SOA
cells: 1/1.2 0.812 | 2/1.2 0.872 | 1/0.6 0.792 | 2/0.6 0.873 | 1/0.3 0.802 | 2/0.3 0.842 | 1/0.1 0.799 | 2/0.1 0.839
  Context: crude b = 0.0551
  paper: control over familiarity shown (abstract)

## joc21_e3b_control_rt: ok
rows 6913 -> 3456 -> 2770; participants 24 -> 23; items -; accuracy 0.851; within: Context,SOA
cells: 2/1.2 1.05e+03 | 1/1.2 1.11e+03 | 2/0.6 1.13e+03 | 1/0.6 1.12e+03 | 2/0.3 1.27e+03 | 1/0.3 1.26e+03 | 2/0.1 1.41e+03 | 1/0.1 1.44e+03
  Context: crude b = 18.5
  paper: control over familiarity shown (abstract)

## joc227_e1_acc: ok
rows 29120 -> 5600 -> 5600; participants 70 -> 70; items 8; within: Validity,Saliency
cells: invalid/NonSalient 0.929 | valid/NonSalient 0.919 | invalid/Salient 0.891 | valid/Salient 0.942
  Validity: crude b = 0.02
  Validity:Saliency: crude b = 0.0614
  paper: see paper

## joc227_e1_rt: ok
rows 29120 -> 5600 -> 5138; participants 70 -> 70; items 8; accuracy 0.92; within: Validity,Saliency
cells: valid/NonSalient  633 | invalid/NonSalient  617 | valid/Salient  595 | invalid/Salient  612
  Validity: crude b = 1.16
  Validity:Saliency: crude b = 31.4
  paper: see paper

## joc227_e2_acc: ok  !! very unequal cells
rows 30552 -> 13400 -> 13400; participants 67 -> 67; items 8; within: Validity,Saliency
cells: invalid/NonSalient 0.966 | valid/NonSalient 0.942 | invalid/Salient 0.896 | valid/Salient 0.95
  Validity: crude b = 0.0157
  Validity:Saliency: crude b = 0.0778
  paper: see paper

## joc227_e2_rt: ok  !! very unequal cells
rows 30552 -> 13400 -> 12599; participants 67 -> 67; items 8; accuracy 0.945; within: Validity,Saliency
cells: valid/NonSalient  606 | invalid/NonSalient  593 | valid/Salient  586 | invalid/Salient  589
  Validity: crude b = -5.52 (against the coded prediction)
  Validity:Saliency: crude b = 12.7
  paper: see paper

## joc462_e2_cue: ok
rows 16384 -> 8192 -> 8192; participants 32 -> 32; items -; within: Suffix,Status
cells: YES/P 0.92 | NO/P 0.929 | YES/UP 0.459 | NO/UP 0.56
  Suffix: crude b = 0.0547
  Suffix:Status: crude b = 0.0918
  paper: reduced distractor susceptibility for the cued item

## joc462_e2_reward: ok
rows 16384 -> 6144 -> 6144; participants 32 -> 32; items -; within: Suffix,Status
cells: YES/P 0.543 | NO/P 0.603 | YES/UP 0.395 | NO/UP 0.457
  Suffix: crude b = 0.0612
  Suffix:Status: crude b = 0.0026
  paper: no effect of reward-based prioritization

## joc96_e2_block1: ok
rows 7052 -> 1552 -> 1552; participants 25 -> 25; items -; within: Rare,Go
cells: 1/0 0.0553 | 0/0 0.0583 | 1/1 0.183 | 0/1 0.165
  Rare: crude b = 0.00109
  paper: almost identical dilation for rare and frequent letters

## joc96_e2_pupil: ok  !! very unequal cells
rows 7052 -> 5500 -> 5500; participants 25 -> 25; items -; within: Rare,Target,Go
cells: 1/2/0 0.0682 | 0/2/0 0.0625 | 1/1/0 0.105 | 0/1/0 0.159 | 1/2/1 0.185 | 0/2/1 0.201 | 1/1/1 0.202 | 0/1/1 0.291
  Rare: crude b = 0.0286
  Target: crude b = 0.0647
  Rare:Target: crude b = 0.0819
  Go: crude b = 0.126
  paper: target F(1, 24) = 41.014, p < .001; rare > frequent significant; interaction F(1, 24) = 20.657, p < .001

TOTAL: 18 ok, 0 with errors
