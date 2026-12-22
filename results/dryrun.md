# Dry run 2026-12-22 09:41 UTC, 29 experiments

## joc351_e1: ok
rows 40750 -> 6696 -> 6696; participants 186 -> 186; items 6; within: Condition
cells: motor/clap 0.502 | listen/clap 0.559 | motor/whisper 0.517 | listen/whisper 0.605
  Condition: crude b = 0.0724
  Condition:Group: crude b = 0.0313
  paper: Condition Z = 3.93, chi2(1) = 15.45, p < .001; Group x Condition Z = -2.91, chi2(1) = 8.48, p = .003

## joc351_e1_authors: ok
rows 40750 -> 2628 -> 2628; participants 73 -> 73; items 6; within: Condition
cells: motor/clap 0.542 | listen/clap 0.563 | motor/whisper 0.512 | listen/whisper 0.647
  Condition: crude b = 0.0784
  Condition:Group: crude b = 0.114
  paper: Condition Z = 3.93, chi2(1) = 15.45, p < .001; Group x Condition Z = -2.91, chi2(1) = 8.48, p = .003

## joc351_e2: ok
rows 19938 -> 3276 -> 3276; participants 91 -> 91; items 12; within: Condition
cells: motor/tone 0.735 | listen/tone 0.726 | motor/speech 0.55 | listen/speech 0.604
  Condition: crude b = 0.0229
  Condition:Group: crude b = 0.0623
  paper: Condition beta = 0.07, p = .12; Group x Condition Z = -1.93, chi2(1) = 3.73, p = .05

## joc359_e1_mixing_acc: ok
rows 18432 -> 12186 -> 12186; participants 48 -> 48; items 16; within: Language,Trial
cells: Dutch/repeat 0.924 | English/repeat 0.965 | Dutch/single 0.978 | English/single 0.963
  Trial: crude b = 0.026
  Language: crude b = 0.0129
  Language:Trial: crude b = -0.0546 (against the coded prediction)
  paper: errors: Language z = -1.44, p = .15; TrialType z = -3.48, p = .0005; interaction z = 6.41, p < .001

## joc359_e1_mixing_rt: ok
rows 18432 -> 12186 -> 11120; participants 48 -> 48; items 16; accuracy 0.958; within: Language,Trial
cells: English/single  897 | Dutch/single  996 | English/repeat 1.21e+03 | Dutch/repeat 1.3e+03
  Trial: crude b =  313
  Language: crude b = 87.7
  Language:Trial: crude b = -1.41 (against the coded prediction)
  paper: Language t = -5.32, TrialType t = -12.17, both p < .001; interaction t = 0.43, p = .67

## joc359_e1_switch_acc: ok
rows 18432 -> 12178 -> 12178; participants 48 -> 48; items 16; within: Language,Trial
cells: Dutch/switch 0.89 | English/switch 0.933 | Dutch/repeat 0.924 | English/repeat 0.965
  Trial: crude b = 0.0334
  Language: crude b = 0.0416
  Language:Trial: crude b = -0.00286 (against the coded prediction)
  paper: errors: Language z = -5.92, TrialType z = 5.69, both p < .001; interaction z = 1.61, p = .11

## joc359_e1_switch_rt: ok
rows 18432 -> 12178 -> 10828; participants 48 -> 48; items 16; accuracy 0.928; within: Language,Trial
cells: English/repeat 1.22e+03 | Dutch/repeat 1.31e+03 | English/switch 1.29e+03 | Dutch/switch 1.36e+03
  Trial: crude b = 58.1
  Language: crude b = 85.4
  Language:Trial: crude b = -7.07 (against the coded prediction)
  paper: Language t = -5.80, TrialType t = 7.12, both p < .001; interaction t = 1.34, p = .19

## joc359_e2_mixing_acc: ok
rows 11714 -> 11714 -> 11714; participants 48 -> 48; items 16; within: Language,Trial
cells: Dutch/repeat 0.95 | English/repeat 0.958 | Dutch/single 0.974 | English/single 0.955
  Trial: crude b = 0.0106
  Language: crude b = -0.00559 (against the coded prediction)
  Language:Trial: crude b = -0.0288 (against the coded prediction)
  paper: errors: Language z = -.59, p = .55; TrialType z = -3.46, p = .001; interaction z = 4.33, p < .001

## joc359_e2_mixing_rt: ok
rows 11714 -> 11714 -> 11214; participants 48 -> 48; items 16; accuracy 0.959; within: Language,Trial
cells: English/single 1.13e+03 | Dutch/single 1.19e+03 | English/repeat 1.39e+03 | Dutch/repeat 1.5e+03
  Trial: crude b =  279
  Language: crude b = 80.6
  Language:Trial: crude b = 59.2
  paper: Language t = -4.61, TrialType t = -14.57, both p < .001; interaction t = 2.76, p = .01

## joc359_e2_switch_acc: ok
rows 11665 -> 11665 -> 11665; participants 48 -> 48; items 16; within: Language,Trial
cells: Dutch/switch 0.925 | English/switch 0.939 | Dutch/repeat 0.947 | English/repeat 0.958
  Trial: crude b = 0.0203
  Language: crude b = 0.0127
  Language:Trial: crude b = -0.00372 (against the coded prediction)
  paper: errors: Language z = -1.51, p = .13; TrialType z = 4.96, p < .001; interaction z = -0.29, p = .77

## joc359_e2_switch_rt: ok
rows 11665 -> 11665 -> 10991; participants 48 -> 48; items 16; accuracy 0.942; within: Language,Trial
cells: English/repeat 1.4e+03 | Dutch/repeat 1.51e+03 | English/switch 1.44e+03 | Dutch/switch 1.5e+03
  Trial: crude b = 16.3
  Language: crude b = 87.6
  Language:Trial: crude b = -53.5 (against the coded prediction)
  paper: Language t = -5.55, p < .001; TrialType t = 1.90, p = .07; interaction t = 3.95, p < .001

## joc382_e1_learn_di_rt: ok
rows 24960 -> 7344 -> 6657; participants 36 -> 36; items -; accuracy 0.907; within: Distractor
cells: absent  874 | inLowProbLoc  984
  Distractor: crude b =  109
  paper: distractor interference 108 ms, t(35) = 9.8, p < .001

## joc382_e1_learn_sl_rt: ok
rows 24960 -> 8640 -> 7693; participants 36 -> 36; items -; accuracy 0.89; within: Distractor
cells: inhighProbLoc  926 | inLowProbLoc  984
  Distractor: crude b = 54.9
  paper: statistical learning 56 ms, t(35) = 5.4, p < .001

## joc382_e1_test_di_rt: ok
rows 24960 -> 7920 -> 7356; participants 36 -> 36; items -; accuracy 0.929; within: Distractor
cells: absent  813 | inLowProbLoc  901
  Distractor: crude b = 87.3
  paper: distractor interference 83 ms, t(35) = 11.74, p < .001

## joc382_e1_test_sl_rt: ok  !! very unequal cells
rows 24960 -> 5760 -> 5314; participants 36 -> 36; items -; accuracy 0.923; within: Distractor
cells: inhighProbLoc  863 | inLowProbLoc  901
  Distractor: crude b = 36.2
  paper: statistical learning 39 ms, t(35) = 4.04, p < .001

## joc382_e2_learn_di_acc: ok
rows 76608 -> 23256 -> 23256; participants 114 -> 114; items -; within: Distractor
cells: inLowProbLoc/cue 0.942 | absent/cue 0.944 | inLowProbLoc/no_cue 0.865 | absent/no_cue 0.916
  Distractor: crude b = 0.0264
  Distractor:Group: crude b = 0.0503
  paper: Distractor F(1,110) = 37.45; Distractor x Group F(1,110) = 34.04, both p < .001

## joc382_e2_learn_di_rt: ok
rows 76608 -> 23256 -> 21359; participants 114 -> 114; items -; accuracy 0.919; within: Distractor
cells: absent/cue  590 | inLowProbLoc/cue  595 | absent/no_cue  915 | inLowProbLoc/no_cue 1.02e+03
  Distractor: crude b = 52.9
  Distractor:Group: crude b =   94
  paper: Distractor F(1,110) = 206.79; Distractor x Group F(1,110) = 164.76, both p < .001 (108 vs 6 ms)

## joc382_e2_learn_sl_acc: ok
rows 76608 -> 27360 -> 27360; participants 114 -> 114; items -; within: Distractor
cells: inLowProbLoc/cue 0.942 | inhighProbLoc/cue 0.94 | inLowProbLoc/no_cue 0.865 | inhighProbLoc/no_cue  0.9
  Distractor: crude b = 0.0167
  Distractor:Group: crude b = 0.0384
  paper: Distractor F(1,110) = 21.44; Distractor x Group F(1,110) = 28.16, both p < .001

## joc382_e2_learn_sl_rt: ok
rows 76608 -> 27360 -> 25001; participants 114 -> 114; items -; accuracy 0.914; within: Distractor
cells: inhighProbLoc/cue  590 | inLowProbLoc/cue  595 | inhighProbLoc/no_cue  952 | inLowProbLoc/no_cue 1.02e+03
  Distractor: crude b = 33.7
  Distractor:Group: crude b = 56.9
  paper: Distractor F(1,110) = 86.64; Distractor x Group F(1,110) = 63.85, both p < .001 (68 vs 5 ms)

## joc382_e2_test_sl_acc: ok  !! very unequal cells
rows 76608 -> 18240 -> 18240; participants 114 -> 114; items -; within: Distractor
cells: inLowProbLoc/cue 0.805 | inhighProbLoc/cue 0.814 | inLowProbLoc/no_cue 0.899 | inhighProbLoc/no_cue 0.914
  Distractor: crude b = 0.0119
  Distractor:Group: crude b = 0.00535
  paper: Distractor F(1,110) = 2.00, p = .16; Distractor x Group F < 1

## joc382_e2_test_sl_rt: ok  !! very unequal cells
rows 76608 -> 18240 -> 15528; participants 114 -> 114; items -; accuracy 0.855; within: Distractor
cells: inhighProbLoc/cue 1.01e+03 | inLowProbLoc/cue 1e+03 | inhighProbLoc/no_cue  922 | inLowProbLoc/no_cue  955
  Distractor: crude b = 13.3
  Distractor:Group: crude b = 41.2
  paper: Distractor F(1,110) = 3.03, p = .085; Distractor x Group F(1,110) = 12.31, p < .001, BF10 = 52.38 (35.5 vs -12 ms)

## joc388_e1_checks: ok
rows 34867 -> 3200 -> 3200; participants 80 -> 80; items -; within: Block,Minute
cells Block: first 1.15 | second 1.34
cells Clock: faster 1.02 | slower 1.47
cells Minute: m1 0.839 | m2    1 | m3 1.14 | m4    2
  Block:Clock: crude b = 0.331
  Block:Clock:Minute: more than 1 df
  paper: checks: Block x Clock-speed F(1,63) = 7.86, p = .007; Time x Block x Clock-speed F(2.41,152.02) = 4.15, p = .012

## joc388_e1_done: ok
rows 120 -> 800 -> 800; participants 80 -> 80; items -; within: Block
cells: first/faster 0.93 | second/faster 0.85 | first/slower 0.855 | second/slower 0.91
  Block:Clock: crude b = 0.135
  paper: completion rate: Block x Clock-speed F(1,63) = 4.70, p = .034

## joc388_e1_timing: ok
rows 120 -> 709 -> 709; participants 80 -> 80; items -; within: Block
cells: first/slower 3.27 | second/slower -3.78 | first/faster 6.79 | second/faster 11.1
  Block:Clock: crude b = 11.6
  paper: timing error: Block x Clock-speed p = .065; Clock-speed F(1,63) = 9.09, p = .004

## joc388_e2_checks: ok
rows 100440 -> 2880 -> 2880; participants 120 -> 120; items -; within: Block,Minute
cells Block: first 2.41 | second 1.72
cells Clock: faster 2.03 | control 0.766 | slower 3.06
cells Minute: m1 1.01 | m2 1.35 | m3 1.63 | m4 3.82
  Block:Clock: more than 1 df
  Block:Clock:Minute: more than 1 df
  paper: checks: Block x Clock-speed p = .090; Time x Block x Clock-speed F(5.45,305.32) = 7.42, p < .001

## joc388_e2_done: ok
rows 160 -> 720 -> 720; participants 120 -> 120; items -; within: Block
cells: first/faster 0.963 | second/faster 0.944 | first/control    1 | second/control 0.981 | first/slower 0.988 | second/slower 0.988
  Block:Clock: more than 1 df
  paper: completion rate: Block x Clock-speed p = .560

## joc388_e2_timing: ok
rows 160 -> 702 -> 702; participants 120 -> 120; items -; within: Block
cells: first/slower 2.51 | second/slower 1.62 | first/control  2.5 | second/control 1.97 | first/faster 1.56 | second/faster 5.07
  Block:Clock: more than 1 df
  paper: timing error: Block x Clock-speed p = .053; Clock-speed p = .477

## joc393_e1: ok
rows 329 -> 13489 -> 13489; participants 329 -> 329; items 41; within: 
cells: part 4.22 | whole 5.37
  Framing: crude b = 1.15
  paper: task condition F(1, 327) = 111.7, p < .001; M whole = 5.37, parts = 4.22

## joc393_e2: ok
rows 381 -> 15621 -> 15621; participants 381 -> 381; items 41; within: 
cells: mechanistic 4.84 | control 5.11 | functional  5.1
  Framing: more than 1 df
  paper: task condition F(2, 378) = 3.36, p = .036; functional vs mechanistic F(1, 244) = 4.81, p = .03; mechanistic vs control F(1, 254) = 5.27, p = .023; control vs functional p = .96

TOTAL: 29 ok, 0 with errors
