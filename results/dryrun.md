# Dry run 2026-12-23 17:25 UTC, 7 experiments

## joc504_pred_choice: ERROR
non-numeric argument to binary operator [prepare script]
rows read 20736 / prepared - / after filter NA ; dv values:  

## joc504_pred_switch: ERROR
non-numeric argument to binary operator [prepare script]
rows read 20736 / prepared - / after filter NA ; dv values:  

## joc504_react_acc: ERROR
non-numeric argument to binary operator [prepare script]
rows read 20736 / prepared - / after filter NA ; dv values:  

## joc504_react_rt: ERROR
non-numeric argument to binary operator [prepare script]
rows read 20736 / prepared - / after filter NA ; dv values:  

## joc510_e1_goal: ok
rows 20113 -> 1195 -> 1195; participants 40 -> 40; items 32; within: Speed,Scene
cells: fast/D 6.61 | slow/D 6.57 | fast/S 7.03 | slow/S 6.94
  Speed: crude b = -0.0488 (against the coded prediction)
  Speed:Scene: crude b = -0.0749 (against the coded prediction)
  paper: neither speed nor speed x scene significant; slow - fast: single -0.07, double -0.02

## joc510_e2_goal: ok
rows 28297 -> 1244 -> 1244; participants 40 -> 40; items 32; within: Speed,Scene
cells: slow/D 6.83 | fast/D 6.93 | slow/S 7.26 | fast/S 7.13
  Speed: crude b = -0.0176 (against the coded prediction)
  Speed:Scene: crude b = -0.217 (against the coded prediction)
  paper: speed chi2(1) = 2.73, p = .099; speed x scene chi2(1) = 10.03, p = .002

## joc510_e2_path: ok
rows 28297 -> 548 -> 548; participants 40 -> 40; items 32; within: Speed,Scene
cells: fast/D 5.66 | slow/D  5.6 | fast/S 6.27 | slow/S 6.37
  Speed: crude b = -0.0113 (against the coded prediction)
  Speed:Scene: crude b = 0.0602
  paper: speed chi2(1) = 0.89, p = .346; speed x scene chi2(1) = 0.51, p = .473

TOTAL: 3 ok, 4 with errors: joc504_pred_choice, joc504_pred_switch, joc504_react_acc, joc504_react_rt
