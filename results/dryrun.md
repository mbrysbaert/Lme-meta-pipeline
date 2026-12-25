# Dry run 2026-12-25 09:57 UTC, 12 experiments

## joc143_offline_rt: ok
rows 102176 -> 36226 -> 30710; participants 43 -> 40; items -; accuracy 0.888; within: Congruency,PrevCongruency,Order
cells: con/inc/targetPrime  631 | inc/inc/targetPrime  660 | con/con/targetPrime  628 | inc/con/targetPrime  646 | con/inc/primeTarget  551 | inc/inc/primeTarget  583 | con/con/primeTarget  537 | inc/con/primeTarget  580
  Congruency: crude b = 28.3
  Congruency:PrevCongruency: crude b = 0.0981
  Congruency:Order: crude b = 11.7
  Congruency:PrevCongruency:Order: crude b = 21.2
  paper: congruency F(1, 40) = 78.60, p < .001; congruency x previous congruency not reported as significant; x current order F(1, 40) = 7.46, p = .009

## joc143_online_rt: ok
rows 102176 -> 52879 -> 47115; participants 62 -> 59; items -; accuracy 0.915; within: Congruency,PrevCongruency,Order
cells: con/inc/targetPrime  704 | inc/inc/targetPrime  716 | con/con/targetPrime  698 | inc/con/targetPrime  715 | con/inc/primeTarget  749 | inc/inc/primeTarget  778 | con/con/primeTarget  733 | inc/con/primeTarget  775
  Congruency: crude b = 25.9
  Congruency:PrevCongruency: crude b = 7.25
  Congruency:Order: crude b = 19.9
  Congruency:PrevCongruency:Order: crude b = 9.84
  paper: congruency F(1, 59) = 109.22, p < .001; congruency x previous congruency F(1, 59) = 7.01, p = .010; congruency x order F(1, 59) = 16.49, p < .001; three-way with current order not significant

## joc145_s2_acc: ok  !! very unequal cells
rows 92160 -> 68544 -> 68544; participants 192 -> 192; items -; within: Transition,Expectancy
cells: Wechsel/selten 0.973 | Wiederholung/selten 0.982 | Wechsel/haeufig 0.974 | Wiederholung/haeufig 0.979
  Transition: crude b = 0.00737
  Expectancy: crude b = -0.000518 (against the coded prediction)
  paper: errors: no significant main effects or interactions

## joc145_s2_rt: ok  !! very unequal cells
rows 92160 -> 68544 -> 65382; participants 192 -> 192; items -; accuracy 0.977; within: Transition,Expectancy
cells: Wiederholung/haeufig  971 | Wechsel/haeufig 1.23e+03 | Wiederholung/selten  989 | Wechsel/selten 1.23e+03
  Transition: crude b =  250
  Expectancy: crude b = 10.3
  paper: transition F(1, 187) = 83.476, p < .001; predictability F(1, 187) = 12.891, p < .001; transition x predictability F(1, 187) = 1.460, p = .229

## joc17_e2_rt: ok
rows 7410 -> 7296 -> 6251; participants 114 -> 114; items 64; accuracy 0.932; within: 
cells: success/Young 6.1e+03 | control/Young 6.08e+03 | success/Older 3.88e+03 | control/Older 4.65e+03
  Condition:Group: crude b =  820
  paper: age x condition F(1, 110) = 7.71; older adults 3866 ms (success) vs 4871 ms (control), young adults F < 1

## joc245_e1_cond: ok
rows 17644 -> 2426 -> 2426; participants 24 -> 24; items 128; within: Load,Distractors
cells: 2/3 0.333 | 1/3 0.309 | 2/6 0.381 | 1/6 0.385
  Load: crude b = -0.0105 (against the coded prediction)
  Distractors: crude b = 0.054
  Load:Distractors: crude b = 0.0272
  paper: see paper Table 3 (BF10); Exp 1 evidence against a CL effect; Exp 2-3 CL effect on overall but ambiguous on conditionalised recall; Exp 4 # distractors effect on conditionalised recall only; Exp 5-6 no CL or FT effects

## joc245_e2_cond: ok
rows 17644 -> 2528 -> 2528; participants 24 -> 24; items 128; within: Load,Distractors
cells: 2/3 0.291 | 1/3 0.341 | 2/6 0.302 | 1/6 0.349
  Load: crude b = 0.0478
  Distractors: crude b = 0.00768
  Load:Distractors: crude b = 0.00247
  paper: see paper Table 3 (BF10); Exp 1 evidence against a CL effect; Exp 2-3 CL effect on overall but ambiguous on conditionalised recall; Exp 4 # distractors effect on conditionalised recall only; Exp 5-6 no CL or FT effects

## joc245_e3_cond: ok
rows 17644 -> 2657 -> 2657; participants 24 -> 24; items 128; within: Load,Distractors
cells: 2/3 0.281 | 1/3 0.364 | 2/6 0.342 | 1/6 0.378
  Load: crude b = 0.0624
  Distractors: crude b = 0.0358
  Load:Distractors: crude b = -0.0493 (against the coded prediction)
  paper: see paper Table 3 (BF10); Exp 1 evidence against a CL effect; Exp 2-3 CL effect on overall but ambiguous on conditionalised recall; Exp 4 # distractors effect on conditionalised recall only; Exp 5-6 no CL or FT effects

## joc245_e4_cond: ok
rows 17644 -> 2017 -> 2017; participants 24 -> 24; items 288; within: Load,Distractors
cells: 2/1 0.206 | 1/1 0.22 | 2/3 0.249 | 1/3 0.284
  Load: crude b = 0.0209
  Distractors: crude b = 0.0663
  Load:Distractors: crude b = 0.00505
  paper: see paper Table 3 (BF10); Exp 1 evidence against a CL effect; Exp 2-3 CL effect on overall but ambiguous on conditionalised recall; Exp 4 # distractors effect on conditionalised recall only; Exp 5-6 no CL or FT effects

## joc245_e5_cond: ok
rows 17644 -> 2081 -> 2081; participants 24 -> 24; items 288; within: Load,FreeTime
cells: 2/1 0.339 | 1/1 0.293 | 2/2 0.374 | 1/2 0.326
  Load: crude b = -0.0516 (against the coded prediction)
  FreeTime: crude b = 0.0336
  Load:FreeTime: crude b = -0.015 (against the coded prediction)
  paper: see paper Table 3 (BF10); Exp 1 evidence against a CL effect; Exp 2-3 CL effect on overall but ambiguous on conditionalised recall; Exp 4 # distractors effect on conditionalised recall only; Exp 5-6 no CL or FT effects

## joc245_e6cl_cond: ok
rows 17644 -> 1206 -> 1206; participants 24 -> 24; items 96; within: Load
cells: 2 0.334 | 1 0.293
  Load: crude b = -0.0347 (against the coded prediction)
  paper: see paper Table 3 (BF10); Exp 1 evidence against a CL effect; Exp 2-3 CL effect on overall but ambiguous on conditionalised recall; Exp 4 # distractors effect on conditionalised recall only; Exp 5-6 no CL or FT effects

## joc245_e6ft_cond: ok
rows 17644 -> 1220 -> 1220; participants 24 -> 24; items 96; within: FreeTime
cells: 1 0.332 | 2 0.334
  FreeTime: crude b = 0.00162
  paper: see paper Table 3 (BF10); Exp 1 evidence against a CL effect; Exp 2-3 CL effect on overall but ambiguous on conditionalised recall; Exp 4 # distractors effect on conditionalised recall only; Exp 5-6 no CL or FT effects

TOTAL: 12 ok, 0 with errors
