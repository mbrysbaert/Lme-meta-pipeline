# Dry run 2026-12-23 17:14 UTC, 19 experiments

## joc507_e1_postverb: ok
rows 86680 -> 5280 -> 4419; participants 216 -> 216; items 24; within: Complementiser,Gender
cells: Unambiguous/Gender match  716 | Ambiguous/Gender match  733 | Unambiguous/Gender mismatch  718 | Ambiguous/Gender mismatch  728
  Complementiser: crude b = 11.9
  paper: complementiser t = 2.11

## joc507_e1_reflexive: ok
rows 86680 -> 5280 -> 4776; participants 216 -> 216; items 24; within: Complementiser,Gender
cells: Unambiguous/Gender match  723 | Ambiguous/Gender match  737 | Unambiguous/Gender mismatch  781 | Ambiguous/Gender mismatch  761
  Gender: crude b = 41.4
  Complementiser:Gender: crude b =  -29 (against the coded prediction)
  paper: gender t = 4.99; complementiser x gender t = -2.38

## joc507_e1_verb: ok
rows 86680 -> 5280 -> 4457; participants 216 -> 216; items 24; within: Complementiser,Gender
cells: Unambiguous/Gender match  833 | Ambiguous/Gender match  835 | Unambiguous/Gender mismatch  822 | Ambiguous/Gender mismatch  841
  Complementiser: crude b = 12.4
  paper: complementiser t = 1.68

## joc507_e2_postverb: ok
rows 33320 -> 3264 -> 2958; participants 136 -> 136; items 24; within: Complementiser
cells: Unambiguous  737 | Ambiguous  731
  Complementiser: crude b = -3.72 (against the coded prediction)
  paper: complementiser t = -0.85

## joc507_e2_verb: ok
rows 33320 -> 3264 -> 2995; participants 136 -> 136; items 24; within: Complementiser
cells: Unambiguous  812 | Ambiguous  809
  Complementiser: crude b = -1.71 (against the coded prediction)
  paper: complementiser t = -0.28

## joc507_e3_postverb: ERROR
replacement has 0 rows, data has 2966 [exclusions and coding]
columns: subject | condition | item | segment | RT | region_g | ambiguity_g | ajunct_g | ambiguity | ajunct 
rows read 43606 / prepared - / after filter 3360 ; dv values: 744, 793, 648, 680, 856, 784 

## joc507_e3_verb: ERROR
replacement has 0 rows, data has 2984 [exclusions and coding]
columns: subject | condition | item | segment | RT | region_g | ambiguity_g | ajunct_g | ambiguity | ajunct 
rows read 43606 / prepared - / after filter 3360 ; dv values: 816, 1184, 951, 768, 2608, 984 

## joc508_e1_acc: ok
rows 172278 -> 124429 -> 124429; participants 136 -> 136; items -; within: TrialType,Presentation
cells: experimental/alternating 0.937 | control/alternating 0.936 | experimental/blocked 0.935 | control/blocked 0.94
  TrialType: crude b = 0.00227
  Presentation: crude b = 0.00115
  TrialType:Presentation: crude b = 0.00514
  paper: main effects and interaction not significant

## joc508_e1_rt: ok
rows 172278 -> 124429 -> 116092; participants 136 -> 136; items -; accuracy 0.937; within: TrialType,Presentation
cells: control/blocked  655 | experimental/blocked  690 | control/alternating  680 | experimental/alternating  700
  TrialType: crude b =   32
  Presentation: crude b = 18.3
  TrialType:Presentation: crude b = -20.9 (against the coded prediction)
  paper: control: blocked < alternating by 40 ms, t(135) = 5.84; experimental 11 ms, t = 1.78; interaction significant

## joc508_e2_acc: ok
rows 63360 -> 62304 -> 62304; participants 132 -> 132; items 478; within: TrialType,Presentation
cells: experimental/alternating 0.933 | control/alternating 0.94 | experimental/blocked 0.934 | control/blocked 0.941
  TrialType: crude b = 0.00714
  Presentation: crude b = 0.00102
  TrialType:Presentation: crude b = 0.000479
  paper: control > experimental; presentation and interaction not significant

## joc508_e2_rt: ok
rows 63360 -> 62304 -> 58238; participants 132 -> 132; items 478; accuracy 0.937; within: TrialType,Presentation
cells: control/blocked  638 | experimental/blocked  695 | control/alternating  704 | experimental/alternating  712
  TrialType: crude b = 32.5
  Presentation: crude b = 42.1
  TrialType:Presentation: crude b = -50.3 (against the coded prediction)
  paper: control: blocked < alternating by 67 ms, t(135) = 6.67; experimental 18 ms, t = 2.33; interaction significant

## joc511_e1_cost_acc: ok
rows 217920 -> 106236 -> 106236; participants 681 -> 681; items 320; within: Transition
cells: switch 0.862 | repeat 0.874
  Transition: crude b = 0.0112
  paper: see paper

## joc511_e1_cost_rt: ok
rows 217920 -> 106236 -> 87854; participants 681 -> 646; items 320; accuracy 0.882; within: Transition
cells: repeat  996 | switch 1.06e+03
  Transition: crude b = 61.1
  paper: slower on switch trials, b = -0.054, 95% CI [-.064, -.044]

## joc511_e1_cued_acc: ok  !! very unequal cells
rows 217920 -> 108960 -> 108960; participants 681 -> 681; items 320; within: Reward,Interference
cells: repeat_reinforced/incongruent/autism 0.87 | switch_reinforced/incongruent/autism 0.868 | repeat_reinforced/congruent/autism 0.872 | switch_reinforced/congruent/autism 0.875 | repeat_reinforced/incongruent/control 0.857 | switch_reinforced/incongruent/control 0.854 | repeat_reinforced/congruent/control 0.873 | switch_reinforced/congruent/control 0.879
  Interference: crude b = 0.0127
  Reward:Interference: crude b = 0.00704
  Reward:Interference:Group: crude b = 0.00417
  paper: Reward x Interference b = -0.013, 90% CI [-.066, .040]; x Group b = -0.011

## joc511_e1_cued_rt: ok  !! very unequal cells
rows 217920 -> 108960 -> 89923; participants 681 -> 646; items 320; accuracy 0.881; within: Reward,Interference
cells: repeat_reinforced/congruent/autism 1.08e+03 | switch_reinforced/congruent/autism 1.09e+03 | repeat_reinforced/incongruent/autism 1.09e+03 | switch_reinforced/incongruent/autism 1.09e+03 | repeat_reinforced/congruent/control 1.01e+03 | switch_reinforced/congruent/control 1.02e+03 | repeat_reinforced/incongruent/control 1.02e+03 | switch_reinforced/incongruent/control 1.03e+03
  Interference: crude b = 2.54
  Reward:Interference: crude b = -2.92 (against the coded prediction)
  Reward:Interference:Group: crude b = 4.91
  paper: Reward x Interference b = -0.007, 90% CI [-.013, -.000]; x Group b = 0.002

## joc511_e1_free_acc: ok  !! very unequal cells
rows 217920 -> 108960 -> 108960; participants 681 -> 681; items 320; within: Reward,Interference
cells: repeat_reinforced/incongruent/autism 0.897 | switch_reinforced/incongruent/autism 0.892 | repeat_reinforced/congruent/autism 0.912 | switch_reinforced/congruent/autism 0.906 | repeat_reinforced/incongruent/control 0.907 | switch_reinforced/incongruent/control 0.908 | repeat_reinforced/congruent/control 0.917 | switch_reinforced/congruent/control 0.919
  Interference: crude b = 0.0124
  Reward:Interference: crude b = -0.000334 (against the coded prediction)
  Reward:Interference:Group: crude b = 0.00339
  paper: Reward x Interference b = 0.039, 90% CI [-.031, .109]; x Group b = 0.025

## joc511_e1_free_rt: ok  !! very unequal cells
rows 217920 -> 108960 -> 94893; participants 681 -> 646; items 320; accuracy 0.928; within: Reward,Interference
cells: repeat_reinforced/congruent/autism 1.12e+03 | switch_reinforced/congruent/autism 1.16e+03 | repeat_reinforced/incongruent/autism 1.13e+03 | switch_reinforced/incongruent/autism 1.16e+03 | repeat_reinforced/congruent/control 1.04e+03 | switch_reinforced/congruent/control 1.05e+03 | repeat_reinforced/incongruent/control 1.05e+03 | switch_reinforced/incongruent/control 1.06e+03
  Interference: crude b = 6.68
  Reward:Interference: crude b = -11.7 (against the coded prediction)
  Reward:Interference:Group: crude b = 15.2
  paper: Reward x Interference b = -0.006, 90% CI [-.010, -.001]; x Group b = -0.003

## joc511_e1_vts: ok  !! very unequal cells
rows 217920 -> 105539 -> 105539; participants 681 -> 681; items -; within: Reward
cells: repeat_reinforced/autism 0.443 | switch_reinforced/autism 0.45 | repeat_reinforced/control 0.388 | switch_reinforced/control 0.382
  Reward: crude b = 0.000569
  Reward:Group: crude b = -0.0117 (against the coded prediction)
  paper: Reward b = -0.007, 90% CI [-.054, .038]; Reward x Group b = -0.011, [-.047, .025]

## joc511_e1_vts_half1: ok
rows 217920 -> 52767 -> 52767; participants 681 -> 681; items -; within: 
cells: repeat_reinforced 0.403 | switch_reinforced 0.412
  Reward: crude b = 0.0093
  paper: Reward order b = -0.192, 95% CI [-.343, -.041]

TOTAL: 17 ok, 2 with errors: joc507_e3_postverb, joc507_e3_verb
