# Dry run 2026-12-25 17:45 UTC, 10 experiments

## joc196_e3: ok
rows 7803 -> 7803 -> 7803; participants 65 -> 65; items -; within: Resit,Feedback
cells: 1/1 5.93 | 0/1 6.23 | 1/0 5.95 | 0/0  6.4
  Resit: crude b = 0.375
  Resit:Feedback: crude b = 0.151
  paper: resit effect BF10 = 4.14e5 (single exam M = 6.33, first of two M = 5.97); no support for the interaction with feedback

## joc324_fakenewsdudes: ok
rows 22208 -> 5568 -> 5568; participants 87 -> 87; items 32; within: Time,Truth
cells: Inoculation/post/fake 2.29 | Control/post/fake 2.75 | Inoculation/pre/fake  2.7 | Control/pre/fake 2.83 | Inoculation/post/real 3.61 | Control/post/real 3.93 | Inoculation/pre/real 4.17 | Control/pre/real    4
  Game:Time:Truth: crude b = -0.169 (against the coded prediction)
  paper: F(1, 85) = 2.79, p = .10 (three-way Game x Pre/Post x Truth)

## joc324_phackers: ok
rows 88 -> 5629 -> 5629; participants 88 -> 88; items 32; within: Time,Truth
cells: Inoculation/post/fake 2.45 | Control/post/fake 2.68 | Inoculation/pre/fake 2.74 | Control/pre/fake 2.78 | Inoculation/post/real 2.51 | Control/post/real  2.9 | Inoculation/pre/real 2.93 | Control/pre/real 3.05
  Game:Time:Truth: crude b = -0.0594 (against the coded prediction)
  paper: F < 1 (three-way Game x Pre/Post x Truth)

## joc324_teambikes: ok
rows 88 -> 5632 -> 5632; participants 88 -> 88; items 32; within: Time,Truth
cells: Inoculation/post/fake 2.82 | Control/post/fake 3.59 | Inoculation/pre/fake 3.61 | Control/pre/fake 3.66 | Inoculation/post/real 3.44 | Control/post/real 4.01 | Inoculation/pre/real 3.96 | Control/pre/real 4.07
  Game:Time:Truth: crude b = 0.256
  paper: F(1, 86) = 4.33, p = .04 (three-way Game x Pre/Post x Truth)

## joc448_e1: ok
rows 87426 -> 9278 -> 8981; participants 117 -> 116; items 40; accuracy 0.977; within: TimeDirection,ResponseSide
cells: past/right  608 | future/right  605 | past/left  609 | future/left  610
  TimeDirection:ResponseSide: crude b = 6.14
  paper: Time position x side b = -0.0030 (log RT), t = -1.51, p = .132

## joc448_e2: ok
rows 86652 -> 9080 -> 7007; participants 116 -> 105; items 40; accuracy 0.851; within: TimeDirection,ResponseSide
cells: past/right  792 | future/right  794 | past/left  785 | future/left  807
  TimeDirection:ResponseSide: crude b =   18
  paper: Time position x side b = -0.0062 (log RT), t = -2.70, p = .007

## joc448_e3: ok
rows 51022 -> 9412 -> 8194; participants 120 -> 118; items 40; accuracy 0.886; within: TimeDirection,ResponseSide
cells: past/right  733 | future/right  714 | past/left  723 | future/left  721
  TimeDirection:ResponseSide: crude b = 17.3
  paper: Time position x side b = -0.0054 (log RT), t = -2.30, p = .022

## joc463_e1: ok  !! 80% of trials removed
rows 36172 -> 25170 -> 5156; participants 10 -> 10; items -; within: Condition
cells: active -12.2 | replay 46.5
  Condition: crude b = 7.75
  paper: estimate 11.78 ms, t(7.6) = 1.30, p = .231; BF10 = 0.46

## joc463_exp1_intended: ok  !! 65% of trials removed
rows 24151 -> 6501 -> 2259; participants 10 -> 10; items -; within: Condition
cells: active 77.5 | replay  8.6
  Condition: crude b = 16.9
  paper: estimate 3.34 ms, t(7.8) = 0.20, p = .848; BF10 = 0.07

## joc463_exp1_unintended: ok  !! very unequal cells; 77% of trials removed
rows 24151 -> 10329 -> 2365; participants 10 -> 10; items -; within: Condition
cells: active 24.5 | replay 16.9
  Condition: crude b = 17.3
  paper: estimate -5.04 ms, t(1512.5) = -0.28, p = .776; BF10 = 0.08

TOTAL: 10 ok, 0 with errors
