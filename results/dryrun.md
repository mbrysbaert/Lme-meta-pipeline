# Dry run 2026-12-25 18:16 UTC, 10 experiments

## joc122_acc: ERROR
'names' attribute [8] must be the same length as the vector [2] [prepare script]
rows read 22581 / prepared - / after filter NA ; dv values:  

## joc122_rt: ERROR
'names' attribute [8] must be the same length as the vector [2] [prepare script]
rows read 22581 / prepared - / after filter NA ; dv values:  

## joc157_s1_mem: ERROR
factor Distance: values not among the listed levels [exclusions and coding]
columns: Subject | Triplet | Direction | Distance | memory 
rows read 16 / prepared 896 / after filter 896 ; dv values: 1, 0, NA 

## joc329_e2_rt: ERROR
factor Group: values not among the listed levels [exclusions and coding]
columns: participant | Condition | trialnr | Match | accuracy | PresentationTime | Langgroup | Item | Mapping | Type | Preference | rawrt 
rows read 15416 / prepared - / after filter 15416 ; dv values: 596.2, 619.6, 514.3, 629.2, 410, 446.6 

## joc329_rt: ok
rows 2719 -> 2719 -> 2714; participants 24 -> 24; items 60; accuracy    1; within: Mapping,Type
cells: Single/Synonym/Bilingual  555 | Double/Synonym/Bilingual  686 | Single/Homograph/Bilingual  558 | Double/Homograph/Bilingual  758 | Single/Synonym/Monolingual  565 | Double/Synonym/Monolingual  677 | Single/Homograph/Monolingual  567 | Double/Homograph/Monolingual  745
  Mapping: crude b =  153
  Mapping:Type: crude b =   65
  Mapping:Group: crude b = -13.4 (against the coded prediction)
  paper: homograph cost larger than synonym cost; no reliable group difference (see paper)

## joc36_e1: ok
rows 617 -> 617 -> 617; participants 78 -> 78; items 16; within: Passive,Adjunct
cells: get/By 3.82 | be/By 5.47 | get/no_By 4.07 | be/no_By 5.87
  Passive: crude b = 1.62
  Passive:Adjunct: crude b = 0.264
  paper: see paper

## joc36_e2: ok
rows 1080 -> 1080 -> 1080; participants 60 -> 60; items 18; within: Passive,Adjunct
cells: get/non-agentive-by 49.2 | be/non-agentive-by 61.5 | get/agentive-by 64.6 | be/agentive-by 83.6 | get/non-by_adverbial 66.2 | be/non-by_adverbial 81.1
  Passive: crude b = 15.4
  Adjunct: more than 1 df
  Passive:Adjunct: more than 1 df
  paper: main effects of passive type and adjunct type (bootstrapped 95% CIs, Table 7)

## joc36_e3: ok
rows 752 -> 750 -> 750; participants 47 -> 47; items 16; within: Passive,Adjunct
cells: get/By 4.67 | be/By 5.87 | get/no_By 4.52 | be/no_By 6.24
  Passive: crude b = 1.46
  Passive:Adjunct: crude b = 0.532
  paper: be-passives higher; the by-phrase lowers be-passives slightly more (bootstrapped 95% CIs, Table 10)

## joc375_e1_omission: ok
rows 7920 -> 6282 -> 6282; participants 33 -> 33; items -; within: Distractor,Instruction
cells: low/informative 0.221 | high/informative 0.255 | low/general 0.184 | high/general 0.306
  Distractor: crude b = 0.078
  Distractor:Instruction: crude b = 0.0861
  paper: Distractor F(1,34) = 8.97, p = .005; Distractor x Instruction F(1,34) = 12.27, p = .001

## joc375_e2_rt: ok  !! 35% of trials removed
rows 26631 -> 36555 -> 23748; participants 242 -> 174; items -; accuracy 0.881; within: Distractor,Instruction
cells: low/informative/colour_valid  623 | high/informative/colour_valid  623 | low/general/colour_valid  625 | high/general/colour_valid  639 | low/informative/value_valid  615 | high/informative/value_valid  622 | low/general/value_valid  612 | high/general/value_valid  631
  Distractor: crude b =  9.1
  Distractor:Instruction: crude b =   11
  Distractor:Instruction:Group: crude b = -6.38 (against the coded prediction)
  paper: Distractor F(1,183) = 35.95, p < .001; Distractor x Instruction F(1,183) = 11.75, p = .001; three-way see paper

TOTAL: 6 ok, 4 with errors: joc122_acc, joc122_rt, joc157_s1_mem, joc329_e2_rt
