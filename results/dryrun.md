# Dry run 2026-12-23 17:33 UTC, 4 experiments

## joc504_pred_choice: ERROR
the dependent variable has a single value after filtering: check the filter and the dv coding [exclusions and coding]
columns: block | ins | env | half | trial | tone | targ_pos | ori_probe1 | ori_probe2 | trial_type | association | iti | trial_descr | trial_code | trial_resp | trial_rt | correct | sound_start | sound_end | isi_start | isi_end | stim_start | stim_end | resp_start | resp_end | iti_start | iti_end | .source | part | Task | Environment | Prior | Phase | bl | Expected | choice | switched | rtms 
rows read 20736 / prepared 20480 / after filter 0 ; dv values:  

## joc504_pred_switch: ERROR
the dependent variable has a single value after filtering: check the filter and the dv coding [exclusions and coding]
columns: block | ins | env | half | trial | tone | targ_pos | ori_probe1 | ori_probe2 | trial_type | association | iti | trial_descr | trial_code | trial_resp | trial_rt | correct | sound_start | sound_end | isi_start | isi_end | stim_start | stim_end | resp_start | resp_end | iti_start | iti_end | .source | part | Task | Environment | Prior | Phase | bl | Expected | choice | switched | rtms 
rows read 20736 / prepared 20480 / after filter 0 ; dv values:  

## joc504_react_acc: ok
rows 20736 -> 20480 -> 20478; participants 32 -> 32; items -; within: Expectancy,Phase,Environment,Prior
cells Expectancy: unexpected 0.861 | expected 0.909
cells Phase: initial 0.902 | middle 0.86 | last 0.905
cells Environment: reversal 0.864 | stable 0.915
cells Prior: false 0.877 | true 0.902
  Expectancy:Phase:Environment: more than 1 df
  Expectancy:Phase:Environment:Prior: more than 1 df
  paper: cueing effect: phase x environment F(1.5, 46.45) = 16.66, p < .001; x prior not significant

## joc504_react_rt: ok
rows 20736 -> 20480 -> 16241; participants 32 -> 32; items -; accuracy 0.889; within: Expectancy,Phase,Environment,Prior
cells Expectancy: expected  476 | unexpected  500
cells Phase: initial  481 | middle  492 | last  484
cells Environment: reversal  487 | stable  484
cells Prior: false  488 | true  483
  Expectancy:Phase:Environment: more than 1 df
  Expectancy:Phase:Environment:Prior: more than 1 df
  paper: cueing effect: phase x environment F(2, 62) = 17.1, p < .001; x prior not significant

TOTAL: 2 ok, 2 with errors: joc504_pred_choice, joc504_pred_switch
