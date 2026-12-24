# Dry run 2026-12-24 01:23 UTC, 4 experiments

## joc511_e1_cost_acc_authors: ok
rows 217920 -> 65052 -> 65052; participants 417 -> 417; items 320; within: Transition
cells: switch 0.888 | repeat 0.894
  Transition: crude b = 0.00569
  paper: see paper

## joc511_e1_cost_rt_authors: ok
rows 217920 -> 65052 -> 56636; participants 417 -> 412; items 320; accuracy 0.892; within: Transition
cells: repeat 1.01e+03 | switch 1.07e+03
  Transition: crude b = 64.9
  paper: slower on switch trials, b = -0.054, 95% CI [-.064, -.044]

## joc511_e1_vts_authors: ok
rows 217920 -> 64831 -> 64831; participants 417 -> 417; items -; within: Reward
cells: repeat_reinforced/autism 0.542 | switch_reinforced/autism 0.543 | repeat_reinforced/control 0.498 | switch_reinforced/control 0.489
  Reward: crude b = -0.0041 (against the coded prediction)
  Reward:Group: crude b = -0.0104 (against the coded prediction)
  paper: Reward b = -0.007, 90% CI [-.054, .038]; Reward x Group b = -0.011, [-.047, .025]

## joc511_e1_vts_half1_authors: ok
rows 217920 -> 32389 -> 32389; participants 417 -> 417; items -; within: 
cells: repeat_reinforced 0.505 | switch_reinforced 0.513
  Reward: crude b = 0.00849
  paper: Reward order b = -0.192, 95% CI [-.343, -.041]

TOTAL: 4 ok, 0 with errors
