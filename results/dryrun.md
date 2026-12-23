# Dry run 2026-12-23 17:41 UTC, 7 experiments

## joc503_e1_interv: ok
rows 10440 -> 10440 -> 10440; participants 58 -> 58; items 90; within: Block
cells: NEU/1 0.74 | FAM/1 0.681 | LKM/1 0.697 | NEU/2 0.839 | FAM/2 0.771 | LKM/2 0.831
  Intervention:Block: more than 1 df
  paper: intervention on pre-post change F = 0.61, p = .55, BF10 = 0.22

## joc503_e1_ontask: ok  !! very unequal cells
rows 10440 -> 1740 -> 1740; participants 58 -> 58; items 48; within: OnTask,Block
cells: one off task/1 0.664 | both on task/1 0.721 | one off task/2 0.806 | both on task/2 0.81
  OnTask: crude b = 0.0625
  paper: chi2(1) = 1.00, p = .32

## joc503_e1_other: ok
rows 10440 -> 1495 -> 1495; participants 58 -> 58; items 48; within: Focus,Block
cells: a self/1 0.597 | both other/1 0.755 | a self/2 0.686 | both other/2 0.842
  Focus: crude b = 0.214
  paper: chi2(1) = 27.04, p < .001

## joc504_pred_choice: ok
rows 20736 -> 10240 -> 10120; participants 32 -> 32; items -; within: Phase,Environment,Prior
cells: initial/reversal/false 0.888 | middle/reversal/false 0.73 | last/reversal/false 0.198 | initial/stable/false 0.874 | middle/stable/false 0.841 | last/stable/false 0.887 | initial/reversal/true 0.879 | middle/reversal/true 0.803 | last/reversal/true 0.119 | initial/stable/true 0.928 | middle/stable/true 0.977 | last/stable/true 0.954
  Prior: crude b = 0.0401
  Phase:Environment: more than 1 df
  Phase:Environment:Prior: more than 1 df
  paper: prior F(1, 31) = 11.29, p = .002; phase x environment F(2, 62) = 184.33, p < .001

## joc504_pred_switch: ok  !! mean accuracy 0.038: coding or ceiling?
rows 20736 -> 10240 -> 9276; participants 32 -> 32; items -; within: Environment,Prior
cells: stable/true 0.0258 | reversal/true 0.0408 | stable/false 0.0424 | reversal/false 0.0425
  Environment:Prior: crude b = -0.015 (against the coded prediction)
  Prior: crude b = 0.00938
  paper: prior F = 8.47, p = .007; environment x prior F = 7.34, p = .01

## joc504_react_acc: ok
rows 20736 -> 10240 -> 10238; participants 32 -> 32; items -; within: Expectancy,Phase,Environment,Prior
cells Expectancy: unexpected 0.905 | expected 0.951
cells Phase: initial 0.924 | middle 0.935 | last 0.94
cells Environment: reversal 0.936 | stable 0.93
cells Prior: false 0.933 | true 0.933
  Expectancy:Phase:Environment: more than 1 df
  Expectancy:Phase:Environment:Prior: more than 1 df
  paper: cueing effect: phase x environment F(1.5, 46.45) = 16.66, p < .001; x prior not significant

## joc504_react_rt: ok
rows 20736 -> 10240 -> 9505; participants 32 -> 32; items -; accuracy 0.933; within: Expectancy,Phase,Environment,Prior
cells Expectancy: expected  497 | unexpected  541
cells Phase: initial  513 | middle  518 | last  511
cells Environment: reversal  515 | stable  513
cells Prior: false  514 | true  514
  Expectancy:Phase:Environment: more than 1 df
  Expectancy:Phase:Environment:Prior: more than 1 df
  paper: cueing effect: phase x environment F(2, 62) = 17.1, p < .001; x prior not significant

TOTAL: 7 ok, 0 with errors
