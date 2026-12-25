# Dry run 2026-12-25 10:38 UTC, 11 experiments

## joc350_l1_acc: ok
rows 25536 -> 12096 -> 12096; participants 126 -> 126; items 95; within: Relatedness,PrimeType
cells: unrel/noncompound 0.94 | rel/noncompound 0.937 | unrel/opaque 0.948 | rel/opaque 0.957 | unrel/transparent 0.966 | rel/transparent 0.969
  Relatedness: crude b = 0.00298
  Relatedness:PrimeType: more than 1 df
  paper: see paper (accuracy glmer)

## joc350_l1_acc_authors: ok
rows 25536 -> 9024 -> 9024; participants 94 -> 94; items 95; within: Relatedness,PrimeType
cells: unrel/noncompound 0.933 | rel/noncompound 0.934 | unrel/opaque 0.942 | rel/opaque 0.951 | unrel/transparent 0.96 | rel/transparent 0.963
  Relatedness: crude b = 0.00421
  Relatedness:PrimeType: more than 1 df
  paper: see paper (accuracy glmer)

## joc350_l1_rt: ok
rows 25536 -> 12096 -> 11385; participants 126 -> 123; items 95; accuracy 0.967; within: Relatedness,PrimeType
cells: rel/noncompound  638 | unrel/noncompound  655 | rel/opaque  633 | unrel/opaque  648 | rel/transparent  585 | unrel/transparent  624
  Relatedness: crude b = 24.8
  Relatedness:PrimeType: more than 1 df
  paper: prime type x relatedness chi2(2) = 9.83, p < .001 (smaller priming for form than transparent and opaque); transparent vs opaque z = -0.84 n.s.

## joc350_l1_rt_authors: ok
rows 25536 -> 9024 -> 8519; participants 94 -> 92; items 95; accuracy 0.965; within: Relatedness,PrimeType
cells: rel/noncompound  631 | unrel/noncompound  650 | rel/opaque  622 | unrel/opaque  643 | rel/transparent  580 | unrel/transparent  618
  Relatedness: crude b = 26.5
  Relatedness:PrimeType: more than 1 df
  paper: prime type x relatedness chi2(2) = 9.83, p < .001 (smaller priming for form than transparent and opaque); transparent vs opaque z = -0.84 n.s.

## joc350_l2_acc: ok
rows 25536 -> 12000 -> 12000; participants 125 -> 125; items 95; within: Relatedness,PrimeType
cells: unrel/noncompound 0.927 | rel/noncompound 0.935 | unrel/opaque 0.919 | rel/opaque 0.922 | unrel/transparent 0.95 | rel/transparent 0.955
  Relatedness: crude b = 0.00517
  Relatedness:PrimeType: more than 1 df
  paper: see paper (accuracy glmer)

## joc350_l2_rt: ok
rows 25536 -> 12000 -> 10511; participants 125 -> 117; items 95; accuracy 0.942; within: Relatedness,PrimeType
cells: rel/noncompound  765 | unrel/noncompound  804 | rel/opaque  785 | unrel/opaque  812 | rel/transparent  731 | unrel/transparent  774
  Relatedness: crude b = 34.7
  Relatedness:PrimeType: more than 1 df
  paper: relatedness chi2(1) = 88.53, p < .0001; relatedness x prime type n.s.

## joc388_e1_checks: ok
rows 120 -> 3200 -> 3200; participants 80 -> 80; items -; within: Block,Minute
cells Block: first 1.22 | second  1.3
cells Clock: faster 1.11 | slower 1.42
cells Minute: m1 0.616 | m2 0.931 | m3 1.13 | m4 2.37
  Block:Clock: crude b = 0.433
  Block:Clock:Minute: more than 1 df
  paper: checks: Block x Clock-speed F(1,63) = 7.86, p = .007; Time x Block x Clock-speed F(2.41,152.02) = 4.15, p = .012

## joc53_e1_rt: ok  !! very unequal cells
rows 72000 -> 16501 -> 14520; participants 48 -> 46; items 50; accuracy 0.918; within: StopAssociation,Distractor
cells: 0/0/2  752 | 80/0/2  757 | 0/1/2  809 | 80/1/2  822 | 0/0/1  713 | 80/0/1  766 | 0/1/1  767 | 80/1/1  822
  StopAssociation: crude b = 34.4
  StopAssociation:Distractor: crude b = 5.13
  StopAssociation:Instruction: crude b = 45.4
  StopAssociation:Distractor:Instruction: crude b = 3.11
  paper: both experiments pooled: word type p < .001; condition x word type p < .001; word type x distractor p = .349; three-way p = .447; no-signal RT 80% / 0% stop words: instructed 933 / 863 ms, uninstructed 921 / 900 ms

## joc53_e2_rt: ok  !! very unequal cells
rows 108000 -> 25407 -> 23844; participants 72 -> 72; items 50; accuracy 0.939; within: StopAssociation,Distractor
cells: 0/0/2  953 | 80/0/2  981 | 0/1/2  999 | 80/1/2 1.02e+03 | 0/0/1  924 | 80/0/1 1.01e+03 | 0/1/1  966 | 80/1/1 1.04e+03
  StopAssociation: crude b = 53.9
  StopAssociation:Distractor: crude b = -7.9 (against the coded prediction)
  StopAssociation:Instruction: crude b =   56
  StopAssociation:Distractor:Instruction: crude b = -7.46 (against the coded prediction)
  paper: both experiments pooled: word type p < .001; condition x word type p < .001; word type x distractor p = .349; three-way p = .447; no-signal RT 80% / 0% stop words: instructed 933 / 863 ms, uninstructed 921 / 900 ms

## joc77_e1_rt: ok
rows 5400 -> 5400 -> 5245; participants 15 -> 15; items -; accuracy 0.973; within: Breathing,SetSize,Feature
cells Breathing: control  673 | mouth_tape  681 | nasal_plug  707
cells SetSize: 9  619 | 31  756
cells Feature: colour  517 | orientation  617 | conjunction  934
  Breathing: more than 1 df
  Breathing:SetSize: more than 1 df
  Breathing:Feature: more than 1 df
  paper: log RT, target present / absent: breathing F(2, 28) = 1.79, p = .19 (both); breathing x feature p = .41 / F(4, 56) = 2.60, p < .05; breathing x set size p = .65 (both)

## joc77_e2_rt: ok
rows 46656 -> 46656 -> 43632; participants 36 -> 36; items -; accuracy 0.941; within: Breathing,SetSize,Contrast
cells Breathing: control  682 | nasal  699 | mouth  694
cells SetSize: 19  655 | 37  730
cells Contrast: 6  634 | 5  687 | 4  756
  Breathing: more than 1 df
  Breathing:SetSize: more than 1 df
  Breathing:Contrast: more than 1 df
  paper: target present: breathing F(2, 70) = .87, p = .42; breathing x contrast p < .001; target absent: breathing p = .79, breathing x contrast F(4, 140) = 4.11, p < .01

TOTAL: 11 ok, 0 with errors
