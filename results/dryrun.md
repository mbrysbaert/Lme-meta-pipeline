# Dry run 2026-12-24 01:19 UTC, 21 experiments

## joc20_e1_acc: ok
rows 8126 -> 651 -> 651; participants 16 -> 16; items -; within: Lag
cells: 3/COLOR 0.503 | 7/COLOR 0.588 | 3/DIGIT 0.279 | 7/DIGIT 0.372
  Lag: crude b = 0.167
  Lag:Task: crude b = 0.135
  paper: lag F(1, 23) = 58.33, p < .001; task x lag F(1, 23) = 5.17, p = .032

## joc20_e2_acc: ok
rows 6900 -> 4421 -> 4421; participants 24 -> 24; items 60; within: Lag,Task
cells: 3/respondCOLOR 0.496 | 7/respondCOLOR 0.551 | 3/respondWORD 0.44 | 7/respondWORD 0.569
  Lag: crude b = 0.0921
  Lag:Task: crude b = 0.0757
  paper: lag F(1, 23) = 48.30, p < .001; task x lag F(1, 23) = 11.30, p = .003

## joc46_guesser_affect: ok
rows 1149 -> 1101 -> 1101; participants 23 -> 23; items 96; within: Cue
cells: 0 0.535 | 1  0.6
  Cue: crude b = 0.0995
  paper: b = 0.29, SE = 0.14, p = .04: more often judged true with an affect display

## joc46_guesser_pause: ok
rows 1149 -> 1149 -> 1149; participants 24 -> 24; items 96; within: Cue
cells: 1 0.515 | 0 0.62
  Cue: crude b = 0.0831
  paper: b = -0.39, SE = 0.13, p < .01: less often judged true with a pause

## joc46_speaker_adaptor: ok
rows 1149 -> 1101 -> 1101; participants 23 -> 23; items 96; within: Cue
cells: 1 0.504 | 0 0.575
  Cue: crude b = 0.0765
  paper: b = -0.29, SE = 0.13, p = .02: less often the truth with an adaptor

## joc46_speaker_pause: ok
rows 1149 -> 1149 -> 1149; participants 24 -> 24; items 96; within: Cue
cells: 0 0.499 | 1 0.566
  Cue: crude b = 0.0601
  paper: b = 0.26, SE = 0.13, p = .04: more often the truth with a pause

## joc49_e1_rt: ok
rows 16713 -> 13134 -> 12972; participants 27 -> 27; items 5; accuracy 0.99; within: Congruency,Hand
cells: con/1  675 | incon/1  680 | con/2  684 | incon/2  691
  Congruency: crude b = 7.25
  Congruency:Hand: crude b = 2.36
  paper: congruency F(1, 26) = 9.80, p = .004; congruency x hand F < 1

## joc514_e1_rt: ok
rows 9024 -> 4512 -> 4180; participants 94 -> 92; items 24; accuracy 0.947; within: WordType,Key
cells: past/right  793 | future/right  781 | past/left  816 | future/left  826
  WordType:Key: crude b = 22.6
  paper: Word type x Response key b = -0.0043 (log10 RT), t = -0.73, p = .467

## joc517_e1_clutter: ok
rows 8520 -> 4260 -> 4260; participants 71 -> 71; items 60; within: Level
cells: multiple 0.735 | single 0.73 | low 0.759
  Level: more than 1 df
  paper: single b = -0.242, p = .031; multiple b = -0.200, p = .076

## joc517_e1_crowding: ok
rows 8520 -> 4260 -> 4260; participants 71 -> 71; items 60; within: Level
cells: multiple 0.608 | single 0.632 | low 0.701
  Level: more than 1 df
  paper: single b = -0.43, multiple b = -0.57, both p < .001; BF10 > 100

## joc518_e12_rt: ok
rows 9360 -> 8280 -> 8189; participants 80 -> 80; items 75; accuracy 0.994; within: Congruency
cells: congruent/within 1.13e+03 | incongruent/within 1.18e+03 | congruent/across 1.16e+03 | incongruent/across 1.23e+03
  Congruency:Language: crude b =   21
  paper: interaction with experiment p > .43

## joc518_e1_rt: ok
rows 9360 -> 4160 -> 4116; participants 40 -> 40; items 66; accuracy 0.995; within: Congruency
cells: congruent 1.13e+03 | incongruent 1.18e+03
  Congruency: crude b = 55.7
  paper: t = -6.44, p < .001 (58 ms)

## joc518_e2_rt: ok
rows 9360 -> 4120 -> 4073; participants 40 -> 40; items 73; accuracy 0.993; within: Congruency
cells: congruent 1.16e+03 | incongruent 1.23e+03
  Congruency: crude b = 76.7
  paper: t = -6.85, p < .001 (68 ms)

## joc520_s1_rt: ok
rows 29753 -> 14787 -> 14787; participants 104 -> 104; items 300; within: 
cells: young  970 | old 1.05e+03
  Group: crude b = 82.8
  paper: Bayesian model: 82.83 ms, 95% CrI [35.43, 131.58]

## joc520_s2_rt: ok
rows 29753 -> 14966 -> 14966; participants 104 -> 104; items 300; within: 
cells: young  978 | old 1.06e+03
  Group: crude b = 83.5
  paper: Bayesian model: 82.26 ms, 95% CrI [31.30, 132.37]

## joc523_e1a_rt: ok
rows 9600 -> 4800 -> 4426; participants 20 -> 20; items -; accuracy 0.929; within: Topology
cells: topological 1.1e+03 | nontopological 1.3e+03
  Topology: crude b =  197
  paper: stimulus pair F(4, 76) = 53.70, p < .001; all contrasts of pairs 2 and 4 with their neighbours p < .001

## joc523_e1b_rt: ok
rows 9600 -> 4800 -> 4577; participants 20 -> 20; items -; accuracy 0.957; within: Topology
cells: topological  968 | nontopological 1.2e+03
  Topology: crude b =  226
  paper: stimulus pair F(4, 76) = 47.31, p < .001; all contrasts of pairs 2 and 4 with their neighbours p < .001

## joc523_e1c_rt: ok
rows 9600 -> 4800 -> 4247; participants 20 -> 20; items -; accuracy 0.903; within: Pair
cells: 1 1.61e+03 | 2 1.32e+03 | 3  936 | 4 1.33e+03 | 5 1.54e+03
  Pair: more than 1 df
  paper: stimulus pair F(4, 76) = 159.29, p < .001

## joc523_e2a_rt: ok
rows 9600 -> 4800 -> 4465; participants 20 -> 20; items -; accuracy 0.935; within: Topology
cells: topological 1.07e+03 | nontopological 1.33e+03
  Topology: crude b =  260
  paper: stimulus pair F(4, 76) = 50.73, p < .001; all contrasts of pairs 2 and 4 with their neighbours p < .001

## joc523_e2b_rt: ok
rows 8640 -> 4320 -> 4047; participants 18 -> 18; items -; accuracy 0.948; within: Topology
cells: topological 1.05e+03 | nontopological 1.34e+03
  Topology: crude b =  287
  paper: stimulus pair F(4, 68) = 53.37, p < .001; all contrasts of pairs 2 and 4 with their neighbours p < .001

## joc523_e2c_rt: ok
rows 8640 -> 4320 -> 4143; participants 18 -> 18; items -; accuracy 0.968; within: Topology
cells: topological 1.02e+03 | nontopological 1.27e+03
  Topology: crude b =  247
  paper: stimulus pair F(4, 68) = 45.17, p < .001; all contrasts of pairs 2 and 4 with their neighbours p < .001

TOTAL: 21 ok, 0 with errors
