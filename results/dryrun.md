# Dry run 2026-12-22 17:30 UTC, 12 experiments

## joc325_e1_rt: ok
rows 522606 -> 14994 -> 12491; participants 147 -> 125; items 120; accuracy 0.986; within: TrialType,CueFormat
cells: valid/schema  390 | invalid/schema  405 | valid/word  390 | invalid/word  409 | valid/scene  399 | invalid/scene  398
  TrialType: crude b = 11.2
  CueFormat: more than 1 df
  TrialType:CueFormat: more than 1 df
  paper: Trial type F(1, 99) = 18.73; Trial type x Cue format F(2, 198) = 6.52, p = .002

## joc325_e2_rt: ok
rows 433616 -> 12444 -> 10871; participants 122 -> 109; items 120; accuracy 0.981; within: TrialType,CueFormat
cells: valid/schema  409 | invalid/schema  430 | valid/word  410 | invalid/word  422 | valid/scene  416 | invalid/scene  413
  TrialType: crude b = 12.4
  CueFormat: more than 1 df
  TrialType:CueFormat: more than 1 df
  paper: Trial type F(1, 100) = 40.28; Trial type x Cue format F(2, 200) = 7.07, p = .001

## joc325_e3_rt: ok
rows 1567461 -> 44982 -> 34287; participants 146 -> 118; items 120; accuracy 0.96; within: TrialType,CueFormat
cells: valid/schema  395 | invalid/schema  410 | valid/word  401 | invalid/word  412 | valid/scene  404 | invalid/scene  399
  TrialType: crude b =  8.8
  CueFormat: more than 1 df
  TrialType:CueFormat: more than 1 df
  paper: Trial type F(1, 100) = 27.75; Trial type x Cue format F(2, 200) = 12.32, p < .001

## joc325_e4_rt: ok
rows 2622087 -> 40014 -> 31514; participants 117 -> 105; items 360; accuracy 0.881; within: TrialType,CueFormat
cells: valid/schema  400 | invalid/schema  410 | valid/word  399 | invalid/word  403 | valid/scene  406 | invalid/scene  409
  TrialType: crude b = 6.19
  CueFormat: more than 1 df
  TrialType:CueFormat: more than 1 df
  paper: Trial type F(1, 100) = 17.27; Trial type x Cue format F(2, 200) = 1.28, p = .280

## joc475_e1_rt: ok
rows 20383 -> 18576 -> 15521; participants 43 -> 42; items 320; accuracy 0.856; within: Congruency
cells: cong  606 | neu  619 | incong  679
  Congruency: more than 1 df
  paper: F(2, 82) = 80.93; incongruent > neutral t = 7.87; neutral > congruent t = 4.63

## joc475_e2_rt: ok
rows 18918 -> 17280 -> 13810; participants 40 -> 38; items 320; accuracy 0.843; within: Congruency
cells: cong  614 | neu  610 | incong  660
  Congruency: more than 1 df
  paper: F(2, 68) = 44.66; congruent vs neutral t = 1.18, ns

## joc475_e3_rt: ok
rows 18028 -> 16416 -> 13360; participants 38 -> 36; items 320; accuracy 0.86; within: Congruency
cells: cong  653 | neu  634 | incong  679
  Congruency: more than 1 df
  paper: F(2, 68) = 35.84; incongruent > neutral t = 7.14; congruent > neutral t = 5.49 (reversed facilitation)

## joc475_e4_rt: ok
rows 13828 -> 12528 -> 9516; participants 29 -> 26; items 12; accuracy 0.848; within: StimulusType
cells: digits  559 | texts  605 | revtexts  645
  StimulusType: more than 1 df
  paper: F(2, 46) = 135.56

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

## joc483_e2_acc: ERROR
data file not found: studies/joc483_e2_acc/data/exp2.zip
rows read NA / prepared - / after filter NA ; dv values:  

## joc483_e2_rt: ERROR
data file not found: studies/joc483_e2_rt/data/exp2.zip
rows read NA / prepared - / after filter NA ; dv values:  

TOTAL: 10 ok, 2 with errors: joc483_e2_acc, joc483_e2_rt
FAILED studies/joc483_e2_acc/spec.yaml: osf:wc96q?view_only=dd5091015d744e81a0295afdb0050d49:/Study I - Do Individual and Joint Action Goals Modulate Imitative Response Tendencies/Raw Data/*2*.zip: /Study I - Do Individual and Joint Action Goals Modulate Imitative Response Tendencies/Raw Data/*2*.zip not found in wc96q
FAILED studies/joc483_e2_rt/spec.yaml: osf:wc96q?view_only=dd5091015d744e81a0295afdb0050d49:/Study I - Do Individual and Joint Action Goals Modulate Imitative Response Tendencies/Raw Data/*2*.zip: /Study I - Do Individual and Joint Action Goals Modulate Imitative Response Tendencies/Raw Data/*2*.zip not found in wc96q
