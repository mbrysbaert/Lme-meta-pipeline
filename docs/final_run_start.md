# Final run of the JoC sample with lme_eff_sizes 2.3 (written 27 Dec 2026)

Goal: analyse all JoC experiments once more with version 2.3 of the function, add joc.215, and replace all numbers
in section 8, the audit, the registration and the supplement. Models, exclusions and codings do not change.
Background only when needed: end of docs/lme_eff_sizes_start.md (section 8 there: decisions and tests of 2.1-2.3).

## 1. Before anything is run: three conditions
Put what is open to the author, each with a recommendation, and WAIT. Nothing below section 2 starts without his yes.
- a. **joc.215**: not tried before 15 January 2027. Recipe: docs/state.yaml, paper_notes. Still out of reach: ask whether to wait or to run without it
     (the registration, Part 6, says how it is then reported).
- b. **Which p value** for models without a random slope, in the z-curve and in the share of significant effects? Must be decided BEFORE results are seen.
     p = the model's own; p_ci = with the variation between participants/items estimated from the data (equal to p when the slopes are in the model).
     Facts: 395 of 1106 focal effects within participants have no by-participant slope; estimated variation > 0 for 151, of which 86 have p < .05.
     Simulated null effects: p < .05 in 4-27%, p_ci in 2-10%. Recommendation: p_ci as main analysis, p as comparison (both are reported). No p_ci correction is possible for clmm.
- c. **Anything else that changes the analyses** goes into the same run: RT outlier rule (25 Dec: the present limits stay for JoC), lower RT limit of joc.62 (open question in state.yaml).
     Ask once whether both stay as they are.
- d. **joc.344** (two analyses): the data are not on GitHub. Ask the author for the ResearchBox 1539 zip; recipe in docs/handover.md, section 4.

## 2. Preparation (one commit per step, push after each)
1. `git tag results-2.0 && git push origin results-2.0`: the last state with the results of 2.0, for comparison. (No permission to push a tag: write the commit in this file.)
2. Trial of 2.3 on the five test cases, nothing in studies/ changes: in scripts/adhoc/trial_2_1.R take R/dev/lme_eff_sizes_2.3.R, change the output folder in .github/workflows/trial_2_1.yml to
   results/adhoc/trial_2_3; the push of the workflow starts it. joc62 takes more than half an hour. Expected: 2.0 reproduces the stored r; no p of a term changes; r as in results/adhoc/trial_2_1 (2.1).
3. Code that reads the results:
   - R/run_experiment.R: `lme_eff_sizes = "Version 2.0"` becomes "Version 2.3".
   - New columns in effect_sizes: df, ci_df, p_ci, R2_adj, r_adj, flag. R/run_all.R binds the results.csv files with rbind: files with different columns stop it (during the run, and for joc.344 as long as
     it has not been rerun). Bind on the union of the columns.
   - Terms with more than 1 df now have ci_low / ci_high, but these belong to R2 (r is NA). scripts/meta_focal_table.py works with |r| = sqrt(R2): take the square root of these limits.
   - scripts/meta_focal_table.py: carry p_ci, ci_df and flag along. The flag r_vs_p (scripts/adhoc/screen_r_vs_p.py) was made for the error of 2.0: check that it is now empty or nearly so, then drop it from text.
   - r can be NA for a focal effect (empty cells, model not estimable): count these effects and report them; do not let a script drop them silently.
   - z-curve and share of significant effects: with p and with p_ci (condition b).
   Test the scripts on the present results first: they must give the present numbers.
4. Copy R/dev/lme_eff_sizes_2.3.R over R/lme_eff_sizes.R. Its checksum is part of the cache key: from now on every analysis counts as out of date.

## 3. The run
- The push of R/lme_eff_sizes.R starts nothing by itself. Start "Analyse experiments" by hand: `gh workflow run analyse.yml -f folder=studies -f force=false`.
- 4 parallel jobs, 100 minutes at most per experiment, results pushed per experiment. All models are fitted again, so this takes many hours; a job stops after 6 hours. Start the workflow again
  until `python3 scripts/status.py` shows nothing out of date. Do not push specs meanwhile. An experiment that gets a TIMEOUT marker although it ran before: remove the marker and run it again.
- Do not wait in the chat. Tell the author when to come back, or schedule a check only if he asks for it.

## 4. Checks before any number is used
Compare with the tag results-2.0, per focal effect and model (C3, C4, p):
- p of every term as before (the fits are the same); differences: look at the package versions in run_info.json first. Exceptions: joc73_e1_expect, joc73_e2_expect, joc393_e1 get a p value.
- r: list all changes larger than .02 with the reason: unbalanced design, model without slope (moments), accuracy with several between-participants factors, or proportions with another sign than the log-odds.
  Changes without a reason are errors: stop and look.
- intervals: nearly all change. None may exclude 0 while p_ci > .05 (one-df terms).
- number of analyses, papers and focal effects as before, plus joc.215.

## 5. After the run
1. Scripts in the order of docs/lme_eff_sizes_start.md, section 7. joc.215: line in docs/verdicts.tsv, then scripts/appendix_papers.py.
2. By hand: section8_draft.md, audit_template.md, registration (Claude doc 04f06a48-2954-4ecb-a905-d6b28055819c, node b81cbe3f-d97e): values in Part 1, counts and a row in Part 4, "Final run" in Parts 5 and 6
   (from planned to done), rows in the decision log (Part 7) and in protocol.md. The report on the function (Claude doc 7ceda788-8ea8-44e1-92e1-a1f6a7e928c1): last section.
3. Give the author a short table: main results with 2.0 and with 2.3. Then the Word files, if he wants them.
