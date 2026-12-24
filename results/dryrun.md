# Dry run 2026-12-24 09:31 UTC, 6 experiments

## joc56_e1_acc: ok
rows 3660 -> 3660 -> 3660; participants 60 -> 60; items 61; within: Relation,Strength
cells: Tx/Lo 0.827 | Thm/Lo 0.899 | Tx/Hi 0.912 | Thm/Hi 0.941
  Relation: crude b = 0.05
  Strength: crude b = 0.0633
  Relation:Strength: crude b = -0.0432 (against the coded prediction)
  paper: relation b = 0.202, p = .11; strength b = 0.422, p = .003; interaction b = -0.124, p = .44

## joc56_e1_rt: ok
rows 3660 -> 3660 -> 3049; participants 60 -> 60; items 61; accuracy 0.897; within: Relation,Strength
cells: Thm/Hi 1.42e+03 | Tx/Hi 1.53e+03 | Thm/Lo 1.52e+03 | Tx/Lo 1.74e+03
  Relation: crude b =  194
  Strength: crude b =  191
  Relation:Strength: crude b =  150
  paper: on -1000/RT: relation b = -0.040, SE = 0.018, p = .015 (one-tailed); strength b = -0.048, SE = 0.017, p = .004; interaction p = .413

## joc76_e1_srtt: ok
rows 24668 -> 12096 -> 11404; participants 28 -> 28; items -; accuracy 0.961; within: BlockType,SOA
cells: ranSOA_seqStim/500  612 | seqSOA_ranStim/500  642 | ranSOA_ranStim/500  668 | ranSOA_seqStim/200  697 | seqSOA_ranStim/200  735 | ranSOA_ranStim/200  752
  BlockType: more than 1 df
  BlockType:SOA: more than 1 df
  SOA: crude b = 99.3
  paper: block type F(2, 54) = 12.48, p < .001; SOA F(1, 27) = 72.09, p < .001; interaction p = .03

## joc76_e1_two: ok
rows 24668 -> 12096 -> 11813; participants 28 -> 28; items -; accuracy 0.98; within: BlockType,SOA
cells: ranSOA_seqStim/200  657 | seqSOA_ranStim/200  689 | ranSOA_ranStim/200  697 | ranSOA_seqStim/500  837 | seqSOA_ranStim/500  840 | ranSOA_ranStim/500  852
  BlockType: more than 1 df
  BlockType:SOA: more than 1 df
  SOA: crude b =  162
  paper: block type F < 1; SOA F(1, 27) = 87.88, p < .001; interaction p = .06

## joc76_e2_srtt: ok
rows 31806 -> 17856 -> 17178; participants 31 -> 31; items -; accuracy 0.975; within: StimSequence,TimeSequence,SOA
cells: sequence/sequence/500  612 | random/sequence/500  657 | sequence/random/500  624 | random/random/500  662 | sequence/sequence/200  727 | random/sequence/200  766 | sequence/random/200  743 | random/random/200  809
  StimSequence: crude b = 49.7
  TimeSequence: crude b = 20.2
  StimSequence:TimeSequence: crude b = 8.41
  SOA: crude b =  131
  paper: position sequence F(1, 29) = 34.40, p < .001; timing sequence F(1, 29) = 8.68, p = .006; SOA F(1, 29) = 136.30, p < .001; interactions ns

## joc76_e2_two: ok
rows 31806 -> 17856 -> 17519; participants 31 -> 31; items -; accuracy 0.984; within: StimSequence,TimeSequence,SOA
cells: sequence/sequence/200  702 | random/sequence/200  711 | sequence/random/200  713 | random/random/200  751 | sequence/sequence/500  879 | random/sequence/500  895 | sequence/random/500  888 | random/random/500  882
  StimSequence: crude b =   13
  TimeSequence: crude b = 11.5
  StimSequence:TimeSequence: crude b = 1.31
  SOA: crude b =  168
  paper: timing sequence F(1, 29) = 7.82, p = .009; position sequence F(1, 29) = 1.37, p = .25; SOA F(1, 29) = 104.84, p < .001

TOTAL: 6 ok, 0 with errors
