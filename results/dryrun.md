# Dry run 2026-12-24 17:17 UTC, 45 experiments

## joc101_e1_agree: ERROR
column not found in the data: TRUE [prepare script]
columns: Order | intend | decide | hope | care | excited | happy | comp | sex | age | lang | id | judgment | y 
rows read 209 / prepared 418 / after filter 418 ; dv values:  

## joc101_e2_attrib: ERROR
column not found in the data: TRUE [prepare script]
columns: intend | decide | sex | age | lang | comp | id | judgment | y 
rows read 104 / prepared 208 / after filter 208 ; dv values:  

## joc101_e3_attrib: ERROR
column not found in the data: TRUE [prepare script]
columns: decide | intend | responsible | want | know | hired | comp | sex | age | lang | id | judgment | y 
rows read 106 / prepared 212 / after filter 212 ; dv values:  

## joc101_e4_attrib: ERROR
column not found in the data: TRUE [prepare script]
columns: id | judgment | focus | y 
rows read 105 / prepared 420 / after filter 420 ; dv values:  

## joc101_e5_attrib: ERROR
column not found in the data: TRUE [prepare script]
columns: Condition | decide | intend | sex | age | lang | id | judgment | y 
rows read 261 / prepared 522 / after filter 522 ; dv values:  

## joc135_e1_looks: ok
rows 28037 -> 2510 -> 2510; participants 30 -> 30; items 42; within: Object,Type
cells: dist/competitor 0.121 | targ/competitor 0.135 | dist/referent 0.0752 | targ/referent 0.316
  Object: crude b = 0.127
  Object:Type: crude b = 0.225
  paper: object t = -39.21; object x type t = -37.59 (growth-curve model, |t| > 2)

## joc135_e2_looks: ok
rows 34616 -> 2352 -> 2352; participants 28 -> 28; items 42; within: Object,Type,Colour
cells: dist/competitor/line 0.184 | targ/competitor/line 0.193 | dist/referent/line 0.0984 | targ/referent/line 0.487 | dist/competitor/color 0.151 | targ/competitor/color 0.249 | dist/referent/color 0.0878 | targ/referent/color 0.482
  Object: crude b = 0.222
  Object:Type: crude b = 0.338
  Object:Colour: crude b = 0.0471
  Object:Type:Colour: crude b = -0.0829 (against the coded prediction)
  paper: object t = -53.21; object x type t = -44.20; object x colour t = -5.59; three-way t = 5.28

## joc135_e3_looks: ok
rows 32336 -> 2520 -> 2520; participants 30 -> 30; items 42; within: Object,Type,Colour
cells: dist/competitor/line 0.0173 | targ/competitor/line 0.0205 | dist/referent/line 0.0173 | targ/referent/line 0.0522 | dist/competitor/color 0.0256 | targ/competitor/color 0.0174 | dist/referent/color 0.02 | targ/referent/color 0.0583
  Object: crude b = 0.0171
  Object:Type: crude b = 0.0391
  Object:Colour: crude b = -0.00404 (against the coded prediction)
  Object:Type:Colour: crude b = 0.0148
  paper: object t = -42.34; object x type t = -12.17; object x colour t = 2.41; three-way t = -2.99

## joc147_e1_align_error: ok
rows 5825 -> 5825 -> 5825; participants 64 -> 64; items -; within: Alignment
cells: orthogonal/familiar 18.4 | diagonal/familiar 32.8 | orthogonal/unfamiliar 18.5 | diagonal/unfamiliar 28.9
  Alignment: crude b = 12.7
  Alignment:Environment: crude b = -4.28 (against the coded prediction)
  paper: perspective chi2(39) = 668.25, p < .001; 0 vs diagonal t = 8.63, 8.18, 7.59; environment p = .82; interactions with the diagonals ns

## joc147_e1_align_rt: ok  !! median RT 7336 ms: unit?
rows 5825 -> 5825 -> 5329; participants 64 -> 64; items -; within: Alignment
cells: orthogonal/familiar 6.78e+03 | diagonal/familiar 8.23e+03 | orthogonal/unfamiliar 7.59e+03 | diagonal/unfamiliar 8.87e+03
  Alignment: crude b = 1.43e+03
  Alignment:Environment: crude b = -84.3 (against the coded prediction)
  paper: perspective chi2(11) = 61.52, p < .001; 0 vs diagonal t = 7.54, 6.65, 7.68; environment p = .11; interactions with the diagonals ns

## joc147_e1_diff_error: ok
rows 5825 -> 1648 -> 1648; participants 33 -> 33; items -; within: View
cells: starting/familiar 15.9 | preferred/familiar 23.4 | other/familiar 22.7 | starting/unfamiliar 20.4 | preferred/unfamiliar 19.6 | other/unfamiliar 24.5
  View: more than 1 df
  View:Environment: more than 1 df
  paper: familiar: starting vs preferred t = 3.15, p < .001, vs other t = 2.34, p = .02; unfamiliar ns

## joc147_e1_diff_rt: ok  !! median RT 6665 ms: unit?
rows 5825 -> 1648 -> 1538; participants 33 -> 33; items -; within: View
cells: starting/familiar 6.56e+03 | preferred/familiar 7.09e+03 | other/familiar 7.08e+03 | starting/unfamiliar 7.05e+03 | preferred/unfamiliar 7.15e+03 | other/unfamiliar 7.47e+03
  View: more than 1 df
  View:Environment: more than 1 df
  paper: familiar: starting vs preferred t = 1.48, p = .15, vs other t = 1.83, p = .08; unfamiliar ns

## joc147_e1_same_error: ok  !! very unequal cells
rows 5825 -> 1528 -> 1528; participants 31 -> 31; items -; within: View
cells: both/familiar 9.24 | other/familiar 13.9 | both/unfamiliar 15.7 | other/unfamiliar 16.6
  View: crude b = 2.55
  View:Environment: crude b = -3.54 (against the coded prediction)
  paper: familiar t = 0.59, p = .57; unfamiliar t = 0.25, p = .80

## joc147_e1_same_rt: ok  !! very unequal cells; median RT 6516.5 ms: unit?
rows 5825 -> 1528 -> 1421; participants 31 -> 31; items -; within: View
cells: both/familiar 5.33e+03 | other/familiar 6.49e+03 | both/unfamiliar 6.97e+03 | other/unfamiliar 7.64e+03
  View: crude b =  918
  View:Environment: crude b = -383 (against the coded prediction)
  paper: familiar t = 2.38, p = .04; unfamiliar t = 3.91, p < .001

## joc167_e1_choice: ok
rows 33039 -> 32042 -> 32042; participants 52 -> 52; items -; within: Recipient
cells: cozmo/cozmo 0.724 | long/cozmo 0.725 | simon/cozmo 0.778 | cozmo/self 0.705 | long/self 0.767 | simon/self 0.797
  Contact: more than 1 df
  Recipient: crude b = 0.0142
  Contact:Recipient: more than 1 df
  paper: repeated vs one-time b = -.44, z = -2.65, p < .01; none vs one-time b = -.34, z = -1.95, p = .051; self vs Cozmo p = .53; interactions p = .18, .66

## joc177_e2_bad: ok
rows 5964 -> 5040 -> 5040; participants 42 -> 42; items -; within: Result,Group
cells: Win/outgroup 0.549 | Lose/outgroup 0.261 | Win/ingroup 0.214 | Lose/ingroup 0.534
  Result:Group: crude b = 0.608
  paper: result x focus p < .001; feeling good: ingroup > outgroup when winning, reversed when losing

## joc177_e2_bad_authors: ok
rows 5964 -> 4680 -> 4680; participants 39 -> 39; items -; within: Result,Group
cells: Win/outgroup 0.565 | Lose/outgroup 0.256 | Win/ingroup 0.204 | Lose/ingroup 0.549
  Result:Group: crude b = 0.653
  paper: result x focus p < .001; feeling good: ingroup > outgroup when winning, reversed when losing

## joc177_e2_good: ok
rows 5964 -> 5040 -> 5040; participants 42 -> 42; items -; within: Result,Group
cells: Lose/outgroup 0.659 | Win/outgroup 0.298 | Lose/ingroup 0.329 | Win/ingroup 0.718
  Result:Group: crude b = 0.75
  paper: result x focus p < .001; feeling good: ingroup > outgroup when winning, reversed when losing

## joc177_e2_good_authors: ok
rows 5964 -> 4680 -> 4680; participants 39 -> 39; items -; within: Result,Group
cells: Lose/outgroup 0.684 | Win/outgroup 0.294 | Lose/ingroup 0.327 | Win/ingroup 0.747
  Result:Group: crude b = 0.809
  paper: result x focus p < .001; feeling good: ingroup > outgroup when winning, reversed when losing

## joc177_e3_bad: ERROR
no zip member matches PARTICIPANT[^/]*[.]csv$ [start]
rows read NA / prepared - / after filter NA ; dv values:  

## joc177_e3_bad_authors: ERROR
no zip member matches PARTICIPANT[^/]*[.]csv$ [start]
rows read NA / prepared - / after filter NA ; dv values:  

## joc177_e3_good: ERROR
no zip member matches PARTICIPANT[^/]*[.]csv$ [start]
rows read NA / prepared - / after filter NA ; dv values:  

## joc177_e3_good_authors: ERROR
no zip member matches PARTICIPANT[^/]*[.]csv$ [start]
rows read NA / prepared - / after filter NA ; dv values:  

## joc177_e4_bad: ERROR
no zip member matches PARTICIPANT[^/]*[.]csv$ [start]
rows read NA / prepared - / after filter NA ; dv values:  

## joc177_e4_good: ERROR
no zip member matches PARTICIPANT[^/]*[.]csv$ [start]
rows read NA / prepared - / after filter NA ; dv values:  

## joc213_conf_acc: ok  !! very unequal cells
rows 120768 -> 22947 -> 22947; participants 60 -> 60; items -; within: Before,Sequence
cells: error/change 0.828 | correct/change 0.855 | error/repeat 0.924 | correct/repeat 0.937
  Sequence: crude b = 0.09
  Before:Sequence: crude b = 0.00358
  paper: n-2 F(1, 46) = 7.39, p = .009; sequence F(1, 46) = 79.59, p < .001; interaction F(1, 46) = 1.62, p = .209

## joc213_conf_acc_authors: ok  !! very unequal cells
rows 120768 -> 20373 -> 20373; participants 47 -> 47; items -; within: Before,Sequence
cells: error/change 0.863 | correct/change 0.864 | error/repeat 0.946 | correct/repeat 0.943
  Sequence: crude b = 0.0772
  Before:Sequence: crude b = 0.0138
  paper: n-2 F(1, 46) = 7.39, p = .009; sequence F(1, 46) = 79.59, p < .001; interaction F(1, 46) = 1.62, p = .209

## joc213_conf_rt: ok  !! very unequal cells
rows 120768 -> 24021 -> 19345; participants 60 -> 51; items -; accuracy 0.868; within: Before,Sequence
cells: error/repeat  505 | correct/repeat  499 | error/change  521 | correct/change  521
  Sequence: crude b = 19.4
  Before:Sequence: crude b = 3.73
  paper: n-2 F(1, 46) = 1.91, p = .174; sequence F(1, 46) = 84.39, p < .001; interaction F(1, 46) = 4.61, p = .037

## joc213_conf_rt_authors: ok  !! very unequal cells
rows 120768 -> 21242 -> 18171; participants 47 -> 46; items -; accuracy 0.869; within: Before,Sequence
cells: error/repeat  506 | correct/repeat  499 | error/change  521 | correct/change  520
  Sequence: crude b = 18.3
  Before:Sequence: crude b = 4.95
  paper: n-2 F(1, 46) = 1.91, p = .174; sequence F(1, 46) = 84.39, p < .001; interaction F(1, 46) = 4.61, p = .037

## joc213_re1_acc: ok  !! very unequal cells
rows 53760 -> 7619 -> 7619; participants 48 -> 48; items -; within: Before,Sequence
cells: error/change 0.885 | correct/change 0.876 | error/repeat 0.969 | correct/repeat 0.969
  Sequence: crude b = 0.0875
  Before:Sequence: crude b = 0.0255
  paper: n-2 F(1, 31) = 9.34, p = .005; sequence F(1, 31) = 30.40, p < .001; interaction F(1, 31) = 2.83, p = .103

## joc213_re1_acc_authors: ok  !! very unequal cells
rows 53760 -> 5022 -> 5022; participants 32 -> 32; items -; within: Before,Sequence
cells: error/change 0.902 | correct/change 0.878 | error/repeat 0.972 | correct/repeat 0.969
  Sequence: crude b = 0.0809
  Before:Sequence: crude b = 0.0361
  paper: n-2 F(1, 31) = 9.34, p = .005; sequence F(1, 31) = 30.40, p < .001; interaction F(1, 31) = 2.83, p = .103

## joc213_re1_rt: ok  !! very unequal cells
rows 53760 -> 8074 -> 6683; participants 48 -> 43; items -; accuracy 0.879; within: Before,Sequence
cells: error/repeat  407 | correct/repeat  398 | error/change  436 | correct/change  429
  Sequence: crude b = 32.2
  Before:Sequence: crude b = -4.52 (against the coded prediction)
  paper: n-2 F(1, 31) = 1.54, p = .224; sequence F(1, 31) = 31.90, p < .001; interaction F < 1

## joc213_re1_rt_authors: ok  !! very unequal cells
rows 53760 -> 5284 -> 4436; participants 32 -> 29; items -; accuracy 0.882; within: Before,Sequence
cells: error/repeat  404 | correct/repeat  391 | error/change  431 | correct/change  421
  Sequence: crude b = 29.7
  Before:Sequence: crude b = 1.45
  paper: n-2 F(1, 31) = 1.54, p = .224; sequence F(1, 31) = 31.90, p < .001; interaction F < 1

## joc213_re2_acc: ok  !! very unequal cells
rows 107520 -> 16914 -> 16914; participants 95 -> 95; items -; within: Before,Sequence
cells: error/change/feedback 0.873 | correct/change/feedback 0.863 | error/repeat/feedback 0.958 | correct/repeat/feedback 0.967 | error/change/none 0.841 | correct/change/none 0.907 | error/repeat/none 0.957 | correct/repeat/none 0.969
  Sequence: crude b = 0.0915
  Before:Sequence: crude b = -0.000517 (against the coded prediction)
  paper: n-2 F(1, 51) = 3.27, p = .077; sequence significant

## joc213_re2_acc_authors: ok  !! very unequal cells
rows 107520 -> 8728 -> 8728; participants 53 -> 53; items -; within: Before,Sequence
cells: error/change/feedback 0.866 | correct/change/feedback 0.804 | error/repeat/feedback 0.942 | correct/repeat/feedback 0.958 | error/change/none 0.854 | correct/change/none 0.872 | error/repeat/none 0.953 | correct/repeat/none 0.96
  Sequence: crude b = 0.0987
  Before:Sequence: crude b = 0.0489
  paper: n-2 F(1, 51) = 3.27, p = .077; sequence significant

## joc213_re2_rt: ok  !! very unequal cells
rows 107520 -> 17723 -> 15178; participants 95 -> 89; items -; accuracy 0.889; within: Before,Sequence
cells: error/repeat/feedback  417 | correct/repeat/feedback  409 | error/change/feedback  445 | correct/change/feedback  441 | error/repeat/none  426 | correct/repeat/none  410 | error/change/none  441 | correct/change/none  437
  Sequence: crude b = 24.1
  Before:Sequence: crude b = 13.7
  paper: n-2 F < 1; sequence F(1, 51) = 98.84, p < .001; interaction F(1, 51) = 9.01, p = .004

## joc213_re2_rt_authors: ok  !! very unequal cells
rows 107520 -> 9200 -> 7370; participants 53 -> 47; items -; accuracy 0.861; within: Before,Sequence
cells: error/repeat/feedback  415 | correct/repeat/feedback  410 | error/change/feedback  448 | correct/change/feedback  446 | error/repeat/none  422 | correct/repeat/none  404 | error/change/none  438 | correct/change/none  439
  Sequence: crude b = 29.7
  Before:Sequence: crude b = 12.6
  paper: n-2 F < 1; sequence F(1, 51) = 98.84, p < .001; interaction F(1, 51) = 9.01, p = .004

## joc213_re3_acc: ok  !! very unequal cells
rows 66348 -> 30049 -> 30049; participants 57 -> 57; items -; within: Condition
cells: error_neutral 0.578 | error_erroneous 0.575 | correct_neutral 0.756
  Condition: more than 1 df
  paper: F(2, 72) = 1.66, p = .197

## joc213_re3_acc_authors: ok  !! very unequal cells
rows 66348 -> 21370 -> 21370; participants 37 -> 37; items -; within: Condition
cells: error_neutral 0.753 | error_erroneous 0.768 | correct_neutral 0.815
  Condition: more than 1 df
  paper: F(2, 72) = 1.66, p = .197

## joc213_re3_rt: ERROR
task too difficult for an RT analysis (median accuracy 0.624, chance 0.33): analyse accuracy only and remove this spec [exclusions and coding]
columns: participant | counter | block | trial | blocktrial | targetonset | target | target_n1 | target_rep | cresp | cresp_n1 | cresp_rep | distractor | condseq | tarresp | tarresp_n1 | lateresp | RT | RD | errtype | errtype_n1 | acc | acc_n1 | ms | use | cond | keep 
rows read 66348 / prepared 64980 / after filter 35271 ; dv values: NA, 683.379999, 552.525, 648.425, 565.725001, 529.53 

## joc213_re3_rt_authors: ERROR
task too difficult for an RT analysis (median accuracy 0.624, chance 0.33): analyse accuracy only and remove this spec [exclusions and coding]
columns: participant | counter | block | trial | blocktrial | targetonset | target | target_n1 | target_rep | cresp | cresp_n1 | cresp_rep | distractor | condseq | tarresp | tarresp_n1 | lateresp | RT | RD | errtype | errtype_n1 | acc | acc_n1 | ms | use | cond | keep 
rows read 66348 / prepared 64980 / after filter 24398 ; dv values: NA, 683.379999, 552.525, 648.425, 565.725001, 529.53 

## joc93_e1_expect: ok
rows 36 -> 144 -> 144; participants 36 -> 36; items -; within: Label,Mass
cells: light_label/light -1.13 | heavy_label/light 0.0953 | light_label/heavy -1.17 | heavy_label/heavy -0.0774
  Label: crude b = 1.16
  paper: label F(1, 35) = 65.06, p < .001; mass F(1, 35) = 1.10, p = .301; interaction F(1, 35) = 1.35, p = .253

## joc93_e1_gripforce: ok
rows 36 -> 72 -> 70; participants 36 -> 35; items -; within: Label
cells: light_label 42.4 | heavy_label 49.6
  Label: crude b = 7.14
  paper: t(34) = 1.83, p = .076

## joc93_e1_heaviness: ok
rows 36 -> 1440 -> 1439; participants 36 -> 36; items -; within: Label,Mass
cells: heavy_label/light -0.751 | light_label/light -0.787 | heavy_label/heavy 0.797 | light_label/heavy 0.739
  Label: crude b = -0.0473 (against the coded prediction)
  paper: label F(1, 35) = 1.56, p = .219; mass F(1, 35) = 2161.27, p < .001; interaction F(1, 35) = .11, p = .743

## joc93_e1_loadforce: ok
rows 36 -> 72 -> 70; participants 36 -> 35; items -; within: Label
cells: light_label 40.2 | heavy_label 41.9
  Label: crude b = 1.68
  paper: t(34) = 0.95, p = .352

TOTAL: 32 ok, 13 with errors: joc101_e1_agree, joc101_e2_attrib, joc101_e3_attrib, joc101_e4_attrib, joc101_e5_attrib, joc177_e3_bad, joc177_e3_bad_authors, joc177_e3_good, joc177_e3_good_authors, joc177_e4_bad, joc177_e4_good, joc213_re3_rt, joc213_re3_rt_authors
