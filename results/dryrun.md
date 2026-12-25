# Dry run 2026-12-25 08:25 UTC, 3 experiments

## joc218_e1_rt: ok
rows 668944 -> 14596 -> 13216; participants 271 -> 239; items 512; accuracy 0.944; within: Probe,Prime,Delay
cells Probe: repeat  935 | switch  980
cells Prime: switch  957 | repeat  958
cells Delay: m0.5  927 | m1  951 | m3  962 | m5  973 | m7  974
  Probe:Prime: crude b = -1.34 (against the coded prediction)
  Probe:Prime:Delay: more than 1 df
  paper: Probe x Prime ns at any delay (p = .755 in the model comparison); three-way p = .376; probe task sequence p < .001

## joc218_e2_rt: ok
rows 128373 -> 27476 -> 25383; participants 80 -> 76; items 512; accuracy 0.958; within: Probe,Prime,Delay
cells Probe: repeat  982 | switch 1.01e+03
cells Prime: switch  999 | repeat  989
cells Delay: d1  980 | d2  983 | d3  987 | d4 1.01e+03 | d5 1.02e+03
  Probe:Prime: crude b = 16.6
  Probe:Prime:Delay: more than 1 df
  paper: Probe x Prime b = 14.63, t = 2.54, p = .011; three-way p = .319; probe b = -34.43, p < .001

## joc218_e3_rt: ok
rows 234666 -> 11380 -> 10186; participants 269 -> 243; items 512; accuracy 0.947; within: Probe,Prime,Delay
cells Probe: repeat  910 | switch  947
cells Prime: switch  928 | repeat  930
cells Delay: m1  907 | m3  929 | m5  943 | m7  937
  Probe:Prime: crude b = 23.4
  Probe:Prime:Delay: more than 1 df
  paper: Probe x Prime b = -27.80, t = -4.08, p < .001; three-way p = .376; probe b = -26.33, p < .001

TOTAL: 3 ok, 0 with errors
