# Dry run 2026-12-22 17:50 UTC, 6 experiments

## joc380_e1_acc: ERROR
replacement has 5940 rows, data has 8910 [start]
columns: subjNum | condition | searchRT | searchacc | color.w | targloc | .source 
rows read 8910 / prepared - / after filter NA ; dv values:  

## joc380_e1_rt: ERROR
replacement has 5940 rows, data has 8910 [start]
columns: subjNum | condition | searchRT | searchacc | color.w | targloc | .source 
rows read 8910 / prepared - / after filter NA ; dv values:  

## joc483_e1_acc: ok
rows 71000 -> 9513 -> 9513; participants 200 -> 200; items -; within: MovementGoal
cells: imitation/MissMatch/incon 0.974 | JointGoal/MissMatch/incon 0.944 | imitation/Match/incon 0.966 | JointGoal/Match/incon 0.968 | imitation/MissMatch/con 0.951 | JointGoal/MissMatch/con 0.926 | imitation/Match/con 0.967 | JointGoal/Match/con 0.972
  ActionGoal: crude b = 0.0189
  MovementGoal: crude b = -0.00923 (against the coded prediction)
  ActionGoal:TaskGoal: crude b = 0.0332
  ActionGoal:MovementGoal: crude b = 0.0227
  paper: see paper

## joc483_e1_rt: ok
rows 71000 -> 9513 -> 9099; participants 200 -> 199; items -; accuracy 0.961; within: MovementGoal
cells: imitation/Match/con  997 | JointGoal/Match/con 1e+03 | imitation/MissMatch/con 1.17e+03 | JointGoal/MissMatch/con 1.18e+03 | imitation/Match/incon 1.02e+03 | JointGoal/Match/incon 1.02e+03 | imitation/MissMatch/incon 1.15e+03 | JointGoal/MissMatch/incon 1.17e+03
  ActionGoal: crude b =  163
  MovementGoal: crude b = 1.58
  ActionGoal:TaskGoal: crude b =   25
  ActionGoal:MovementGoal: crude b = -36.4 (against the coded prediction)
  paper: Action Goal F(1, 188) = 23.1, p < .001; Action x Movement F(1, 188) = 10.1, p = .002; Action x Task F < 1

## joc483_e2_acc: ok
rows 71000 -> 9481 -> 9481; participants 200 -> 200; items -; within: MovementGoal
cells: imitation/MissMatch/incon 0.958 | JointGoal/MissMatch/incon 0.931 | imitation/Match/incon 0.957 | JointGoal/Match/incon 0.957 | imitation/MissMatch/con 0.933 | JointGoal/MissMatch/con 0.908 | imitation/Match/con 0.971 | JointGoal/Match/con 0.975
  ActionGoal: crude b = 0.034
  MovementGoal: crude b = -0.00492 (against the coded prediction)
  ActionGoal:TaskGoal: crude b = 0.0293
  ActionGoal:MovementGoal: crude b = 0.0416
  paper: see paper

## joc483_e2_rt: ok
rows 71000 -> 9481 -> 8972; participants 200 -> 199; items -; accuracy 0.951; within: MovementGoal
cells: imitation/Match/con  788 | JointGoal/Match/con  781 | imitation/MissMatch/con  935 | JointGoal/MissMatch/con  988 | imitation/Match/incon  840 | JointGoal/Match/incon  830 | imitation/MissMatch/incon  900 | JointGoal/MissMatch/incon  955
  ActionGoal: crude b =  138
  MovementGoal: crude b = 6.13
  ActionGoal:TaskGoal: crude b = 67.9
  ActionGoal:MovementGoal: crude b = -89.4 (against the coded prediction)
  paper: Action Goal F(1, 184) = 33.7, p < .001; Action x Movement F(1, 184) = 76.9, p < .001; Action x Task F(1, 184) = 3.11, p = .08

TOTAL: 4 ok, 2 with errors: joc380_e1_acc, joc380_e1_rt
