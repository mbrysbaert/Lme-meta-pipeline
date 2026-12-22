# Dry run 2026-12-22 09:44 UTC, 3 experiments

## joc388_e2_checks: ok
rows 100440 -> 2880 -> 2880; participants 120 -> 120; items -; within: Block,Minute
cells Block: first 2.44 | second 2.62
cells Clock: faster 2.03 | control 2.59 | slower 3.06
cells Minute: m1 1.33 | m2 1.77 | m3 2.19 | m4 4.95
  Block:Clock: more than 1 df
  Block:Clock:Minute: more than 1 df
  paper: checks: Block x Clock-speed p = .090; Time x Block x Clock-speed F(5.45,305.32) = 7.42, p < .001

## joc388_e2_done: ok
rows 160 -> 720 -> 720; participants 120 -> 120; items -; within: Block
cells: first/faster 0.963 | second/faster 0.944 | first/control 0.963 | second/control 0.956 | first/slower 0.988 | second/slower 0.988
  Block:Clock: more than 1 df
  paper: completion rate: Block x Clock-speed p = .560

## joc388_e2_timing: ok
rows 160 -> 695 -> 695; participants 120 -> 120; items -; within: Block
cells: first/slower 2.51 | second/slower 1.62 | first/control 2.23 | second/control 2.65 | first/faster 1.56 | second/faster 5.07
  Block:Clock: more than 1 df
  paper: timing error: Block x Clock-speed p = .053; Clock-speed p = .477

TOTAL: 3 ok, 0 with errors
