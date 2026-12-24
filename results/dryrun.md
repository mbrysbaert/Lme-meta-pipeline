# Dry run 2026-12-24 09:39 UTC, 3 experiments

## joc89_e1_rt: ok
rows 24541 -> 5200 -> 3788; participants 26 -> 24; items 200; accuracy 0.789; within: SNR
cells: easy 1.04e+03 | hard 1.22e+03
  SNR: crude b =  172
  paper: chi2(1) = 30.13, p < .001; b = -177.40 ms (easy), SE = 23.96, t = -7.40

## joc89_e2_rt: ok
rows 100981 -> 31004 -> 22520; participants 58 -> 54; items 543; accuracy 0.767; within: SNR,Modality
cells: easy/AV 1.06e+03 | hard/AV 1.12e+03 | easy/audio 1.01e+03 | hard/audio 1.11e+03
  SNR: crude b = 78.5
  Modality: crude b = -34.6 (against the coded prediction)
  SNR:Modality: crude b = 38.2
  paper: SNR chi2(1) = 23.39, p < .001 (77 ms); modality chi2(1) = 6.59, p < .01 (slower in AV); interaction chi2(1) = 18.37, p < .001; easy: 48 ms slower in AV

## joc89_e2_word: ok
rows 30983 -> 30983 -> 30983; participants 57 -> 57; items 543; within: SNR,Modality
cells: hard/audio  0.4 | easy/audio 0.921 | hard/AV 0.739 | easy/AV 0.968
  SNR: crude b = 0.375
  Modality: crude b = 0.193
  SNR:Modality: crude b = -0.291 (against the coded prediction)
  paper: SNR chi2(1) = 223.35, p < .001; modality chi2(1) = 150.57, p < .001

TOTAL: 3 ok, 0 with errors
