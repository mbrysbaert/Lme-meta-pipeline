# Last stages of the runs that did not finish

## joc259_disruption (raw)

    Error rates by cell (percent, count):
    Module 1 done. The cleaned data are in m1$data; detection flags and the
    Time limit feasible: estimated batch ~55 min vs stage3_deadline_min = 60 min
    [17:53:38] Fitting 4 independent model(s) in parallel (3 workers):
      [17:53:38] Estimated time = 77-175 min (rough; ~6570 s per maximal fit)
      [18:19:16] batch finished in 1538 s
    Batch done in 1538.0 s
    [18:19:16] Fitting 1 independent model(s) in parallel (1 workers):
      [18:19:40] batch finished in 24 s
    Fallback: using the model WITHOUT ITEM SLOPES as the maximal RT model
    Pruning the RT model (maximal fit from the batch)...
      [18:19:40] maximal model fitted earlier (parallel batch)
      [18:19:40] maximal fit done in 0.0 s; not singular, no pruning needed
    Pruning: none needed; the maximal fit is not singular
    Pruning elapsed: 0.0 s (maximal fits ran in the batch)
    Pruning the accuracy model (maximal fit from the batch)...
      [18:19:41] maximal model fitted earlier (parallel batch)
      [18:19:41] maximal fit done in 0.0 s; not singular, no pruning needed
    Pruning log:
    Pruning elapsed: 3.9 s (maximal fit ran in the batch)
      NOTE: the glmer refit failed (the fit exceeded fit_timeout_min = 20 min (hard per-fit time limit; the limit is checked between optimizer iterations); raise fit_timeout_min or set Inf for really complex analyses); the g
    Module 2 done in 2775.7 s. Results in m2 (m2$fit_rt, m2$fit_acc,
    Accuracy LRT: fitting the full model and one reduced model per fixed term...
    [18:40:21] Fitting 4 independent model(s) in parallel (3 workers):
      [18:53:38] '1': stopped at the overall time limit (stage3_deadline_min)
      [18:53:38] '2': stopped at the overall time limit (stage3_deadline_min)
      [18:53:38] '3': stopped at the overall time limit (stage3_deadline_min)
      [18:53:38] batch finished in 797 s
    Accuracy LRT: the full-model refit failed; Wald tests are reported instead
    Module 3 done. Paths are in m3 (m3$report_path, m3$technical_path).

## joc446_e1_acc (raw)

    Error rates by cell (percent, count):
    Module 1 done. The cleaned data are in m1$data; detection flags and the
    Time limit feasible: estimated batch ~4 min vs stage3_deadline_min = 60 min
    [17:53:36] Fitting 3 independent model(s) in parallel (3 workers):
      [17:53:36] Estimated time = 3-7 min (rough; ~267 s per maximal fit)
      [18:18:37] 'acc_max': the fit exceeded fit_timeout_min = 20 min and was stopped
      [18:18:37] batch finished in 1502 s
    Batch done in 1501.8 s
    [18:18:37] Fitting 2 independent model(s) in parallel (2 workers):
      [18:38:47] batch finished in 1210 s
    Fitting the fallback RT model (random intercepts + main-effect slopes)...
    Fallback 2/3: using the MAIN-EFFECT-SLOPES model as the maximal RT model
    Pruning the RT model (maximal fit from the batch)...
      [18:58:49] maximal model fitted earlier (parallel batch)
      [18:58:49] maximal fit done in 0.0 s; singular/convergence problem, pruning...
      [18:58:49] pruning stopped before the cap; see the log for the reason
    Pruning log (one component per step, refit after each):
      Time limit reached (stage3_deadline_min, or the share of this model); pruning stopped after 0 step(s), the current model is kept
    Pruning elapsed: 0.0 s (maximal fits ran in the batch)
    NOTE: stage-3 time limit reached (stage3_deadline_min = 60 min, counted from the start of module 2); fits already running continue to completion, no new fit will be started
    Pruning the accuracy model (maximal fit from the batch)...
      [18:58:49] maximal model fitted earlier (parallel batch)
      [18:58:49] maximal fit done in 0.0 s; singular/convergence problem, pruning...
      [18:58:49] pruning stopped before the cap; see the log for the reason
    Pruning log:
      Time limit reached (stage3_deadline_min, or the share of this model); pruning stopped after 0 step(s), the current model is kept
    Pruning elapsed: 0.0 s (maximal fit ran in the batch)
      NOTE: the glmer refit failed (not started: the overall time limit (stage3_deadline_min) was reached); the glmmTMB fit is reported
    Module 2 done in 3913.6 s. Results in m2 (m2$fit_rt, m2$fit_acc,
