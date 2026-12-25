# Coding check before the analyses of the JoC sample

Asked for by the author on 25 Dec 2026. Purpose: find errors in OUR coding. Not a recalculation: models are rerun (by GitHub) only where a coding error is found.
Decided: no random sample; full attention to papers that disagree, a short check of the papers with only null results, a quick comparison of numbers and means for the rest.
Everything needed is in the repository: do not download or probe files that already have a probe or inventory, do not re-read whole papers.

## State (tick off here; a session may stop after any paper)

### A. Unexplained, look first

- [x] joc.145 (2 analyses): ERROR, corrected: the expectancy effect of the paper is a main effect, we had taken the interaction with switching. Now RT p = .051 / .0003, errors ns, as in the paper.
- [x] joc.143 (2 analyses): OMISSION, corrected: the paper's first question (sequence effect x order of prime and target) was in the model but not listed as focal. Offline p = .002, online .10 / .017. The missing two-way effect offline is as in the paper.
- [x] joc.11 (12 analyses): coding correct (counts, means, conditions). With the paper's own model and exclusions the edge effect is t = -1.69 (paper 2.44).
- [x] joc.17 (2 analyses): Exp 1 correct. Exp 2 ERROR, corrected: the filter kept only the outliers (145 of 7410 trials). Now p = .043 / .012.
- [x] joc.85 (4 analyses): coding correct. Exp 2: by the data the congruity effect is larger BELOW the standard (27 vs 18 ms), the reverse of the paper's text.
- [x] joc.245 (14 analyses): ERROR in the 7 conditional analyses, corrected: words recalled in any order count (IFR), not only in the right position. The paper too finds no effect of free time.
- [x] joc.368 (2 analyses): ERROR, corrected: we had analysed the delayed test; the paper is about the immediate test (all pairs). Now Exp 1 interaction p = 2e-6 / 9e-13, Exp 2 ns, as reported.
- [x] joc.388 (6 analyses): ERROR in the checks of Exp 1, corrected: the raw log of block 1 is misaligned (checks at the wrong person and minute); now the authors' table, as in the paper. Block x clock speed p = .0009 (was .47), with minute .003. The other 5 analyses are right.

### B. Unexplained, second

- [x] joc.53 (2 analyses): ERROR, corrected: we had analysed the wrong responses (code 1) instead of the correct ones (code 2). Slowing for stop words now p < 1e-6 and larger when instructed (p = .0003 and 1e-5), no effect of distractors, as in the paper.
- [x] joc.77 (now 2 analyses): ERROR, corrected: the workbook has a second sheet with Exp 2, never coded; and in Exp 1 the same search is called orientation (control) and shape (other conditions), so terms were dropped. Exp 1 no effect of breathing, Exp 2 breathing x difficulty p = .0007 / .0006, both as in the paper.
- [x] joc.250 (1 analyses): coding correct: with the paper's own model and limits its statistics are reproduced exactly (t = 2.24 and -2.05). Lower RT limit set to 100 ms afterwards (author: no independent decision in self-paced reading); interaction p = .30 / .12.
- [x] joc.261 (4 analyses): coding correct: counts and means right, the authors' fitted models give their statistics. Their model for Exp 1 has no random slopes, that for Exp 2 none for the interaction; with them p = .065 and .19. (The z = 7.25 for compatibility in Exp 2 in the text is that of the intercept; the effect has z = 5.01.)
- [x] joc.350 (4 analyses, now 6): ERROR, corrected: the item number is another word in the online and the lab file; item is now the target word. Native speakers prime x type p = .006 / .0002 (was .29), second language ns, as in the paper. Authors' sample added for the native speakers (25% dropped).
- [x] joc.167 (1 analyses): coding correct: groups, recipients, trials and scores right (32042 trials). The paper's b = -.44 is the group difference on the first trial of a block, in a model without block or learning-rate differences between people; group means .71 / .74 / .79 (one-time, repeated, none), p = .21.
- [x] joc.472 (8 analyses): coding correct: conditions, choices and reversals as in the authors' scripts. With the paper's random intercepts of people only the dilemma effect is found (b = -.33, z = -4.5; paper OR = .75); with the 24 dilemmas random it is not (z = -.9). Utilitarian choices run from .18 to .95 per dilemma.

### C. A reason is already logged; only confirm that the coding is right

- [x] joc.135 (3 analyses): coding correct: 42 trials per person, onsets, conditions and window right. Exp 2: colour competitor preferred only in colour (p = .001), as in the paper. Exp 3 (blank screen) has few looks (12% of the trials per object); by person the colour effects are ns. The paper's t = 2.41 and -2.99 treat the 50-ms bins as independent.
- [x] joc.351 (3 analyses): coding correct: groups, orders, 18 + 18 trials per person and means right (Exp 2 .60 / .55 and .73 / .74, paper .60 / .54 and .73 / .74). In the authors' sample their model gives p = .002 (paper .003), see 22 Dec.
- [x] joc.415 (8 analyses): coding correct: exactly the paper's numbers of trials (18050 and 27233). With the paper's random slopes (difficulty only) the reward effect on accuracy in Exp 2 is found (p = .015, x difficulty .011; paper .01 and .01); with all slopes it is not (.88, .59).
- [x] joc.420 (2 analyses): TWO ERRORS, corrected: 34 of the 146 people are in a second file, never coded; and the files score the novel derivations the wrong way round (the authors repair this in their script). Now exactly the paper's 16815 correct trials and its table of accuracies. Accuracy group x type p = 1e-5 / 7e-13; RT type p = 2e-9, group x type .20 / 7e-5 (was .55 / .012).
- [x] joc.477 (3 analyses): coding correct: pictures, pair types, time-outs and the 6 dropped people right; means and number of trials as in the paper (2195 trials, paper 2194). The paper's regression without random effects gives p = .001 (paper .002).

### D. Only null results (a coding error also gives null results): short check of the design

- [x] joc.153 (4 analyses, now 6): coding correct: people, conditions and means right (Exp 2 adults 7.97 / 8.91 / 12.34 / 15.00% errors, identical to the paper). The effect in Exp 1 is weak in the paper too (three-way chi2 = 9.42; 8.4 here with the paper's random intercepts and nearly its sample). The authors dropped 34 of the 131 people of Exp 2 (26%): authors' sample added (rule of 22 Dec).
- [x] joc.196 (2 analyses, now 3): Exp 1 and 2 correct (means .77 / .75 and .71 / .72, study times 181.2 / 175.2 s, all as in the paper). OMISSION, corrected: Exp 3 (study-time investment task) is trial-level and was never coded. Less time invested when a resit is available, p = 5e-8, no reliable interaction with feedback (.07), as reported.
- [x] joc.271 (1 analysis): coding correct: 172 people, conditions right; same minus different 8.1% (active) and 14.0% (passive), identical to the paper. With the paper's random intercepts of people only its statistic is reproduced exactly (interaction z = -6.53); with random slopes it is weaker (.052 / .014), by person p = .047.
- [x] joc.324 (4 analyses): ERROR, corrected: the authors' item file lacks 6 people (2 P-Hackers, 4 Team Bikes): their script removes two header rows that these raw files do not have. Now the raw files, 88 people each. Three Tweets had another name before and after the game (Team Bikes 2, Fake News Dudes 1). By person the paper's F values are reproduced exactly (Team Bikes F = 4.33); with Tweets random p = .15 / .17 (was .18 / .22).
- [x] joc.342 (3 analyses): coding correct: 107 children, 68 + 58 adults, 8 trials each, as in the paper. Correct after non-predictive / predictive sentences: children .57 / .58, adults .66 / .65 and .71 / .73.
- [x] joc.357 (1 analysis): coding correct: 52 people, 16 paintings per perspective; egocentric .37, allocentric .32, first / third person .36 / .33 (paper .37, .32, .35, .33).
- [x] joc.448 (1 analysis, now 3): OMISSION, corrected: Exp 2 and 3 were excluded because the past / future coding was thought to be missing; it is a column of the files (TimeType). Space-time congruency Exp 2 p = .039 / .021, Exp 3 p = .018 / .006, Exp 1 none, all as reported. Exp 1: sign of the effect turned (positive = congruency). Exp 3: the authors' answer key is wrong for 3 past words in one block; corrected here (author agrees, 25 Dec). Their interaction in accuracy (z = 15.3) comes from this error: in their own model z = 15.4 with the key of the file, -0.2 with the right key.
- [x] joc.463 (1 analysis, now 3): ERROR and OMISSION, corrected: 2331 replay trials with a microsaccade of the person's own were kept (the authors drop them); and Exp 1 (intended and unintended microsaccades) is in the second project, never coded. The paper's three estimates are reproduced exactly (11.78, 3.34, -5.04 ms); p = .23, .85, .69, no effect binding, as reported.
- [x] joc.494 (2 analyses): coding correct: 74 people, conditions, feedback and response relation right (own score agrees with the authors' column in 98.6% of the trials; the rest are trials with a wrong prime response). RT pattern as in the paper. Errors: binding 1.6% for everybody (F = 3.56 by person, p = .06), 1.0% (p = .20) in the authors' 71 people of their file; paper p = .44. Our p = .024 (glmer) depends on the 3 to 6 people whom the authors dropped (8%, below the 20% rule).
- [x] joc.514 (1 analysis): coding correct: 94 people, keys and accuracy agree. Past words 816 / 795 ms (left / right key), future words 826 / 781: the congruity effect is small. The paper's -.0043 (t = -.73) comes from a model with neutral words, age and activity; past against future only gives t = -2.0 on log10 RT, in line with our -1000/RT (p = .027).

### E. All other coded papers: numbers and means
- [x] scripts: people in the file against the number in the full text (never against `reported: n`), both checks in one. 156 of 238 samples identical, 82 looked at. TWO ERRORS, corrected on 25 Dec:
  - joc.78 (4 analyses): half of the people had been dropped (15 of 32, 22 of 46, 23 of 48, 19 of 40): DUMMY is the response mapping of the person, not a code for filler trials. In Exp 1-3 the "incompatible" trials also held the univalent stimuli; practice trials were included. Now the authors' column N_COMP.
  - joc.501 (4 analyses): the pilots (exp.1a, 2a; 305 people in Exp 1) were stacked with the experiments. Now 501 and 511 people, as in the paper.
  - More people in the file than in the paper, all kept by our rule (authors' exclusions): 89, 177, 213, 325, 375, 402 (48 / 47, paper 40), 411, 464, 483, 496, 499, 511.
  - Fewer, small and in the shared files themselves: 36 (78 of 80), 39 Exp 1 (68 of 69), 190 (97 of 100), 375 Exp 1 (33 of 35), 508 (132 of 136). joc.207 Exp 2 (20 people, data of another paper): no number in the paper.
  - OPEN: joc.39 Exp 2: 97 people in the file, 80 in the paper, "no participants excluded"; reason not known, all kept.
- [x] script: conditions with accuracy below chance in one cell only (scripts/coding_audit.R, all 640 specs; cells in results/audit_cells.csv): 19 analyses with a cell below .5 (31, 89, 101, 157, 246, 307, 455, 481, 501, 504), all because of the task (recall, choices, reversal trials). No reversed column. Also looked for people with an accuracy of .25 or less: joc.325 and joc.401 (8 of 60 people hardly ever answered; removed by our 70% rule), no reversed keys.
- [x] script: cell means against the paper (all numbers in the section of the experiment): 113 analyses with fewer than 60% of the cells found, 60 of these looked at (the rest: hardly any usable number in the text, or the same data as an analysis looked at). No error found; differences are due to exclusions or scale (joc.147 ms / s, 466 number of names with i against yes / no, 73 Exp 2 RT counted from the word, 1000 ms before the signal).
- [x] script: workbooks read without a sheet name: outside groups A to D 9 workbooks from 6 papers (20, 36, 48, 148, 329, 435). All have one sheet, except joc.36 (Exp 2 and 3) and joc.329 (Exp 2), coded on 25 Dec (see below). Workbooks inside zips: joc.359 only, one file per analysis.
- [x] script: analyses that stack several files (160, 244, 325, 503, 517, 518 have items): item codes mean the same in each file. The same script also compared item codes with the text of the item within one file. ERROR, corrected on 25 Dec: joc.459, statementId is a slot in the list (12 statements per id); item is now the statement.
- [x] script: experiments in the paper that have no spec (compared the experiment numbers in the full text with the specs, 110 papers: 10 suspicious). Reason right or no other experiment: 177 (Exp 1 = validation in the supplement), 466 (Study 2 = corpus of names, no trials), 48, 76, 121 (experiments of other papers), 411 (all 4 there). OMISSIONS, coded on 25 Dec:
  - joc.36 Exp 2 and 3: sheets 2 and 3 of the workbook ("not in this file" was wrong).
  - joc.329 Exp 2: sheet 2 of the workbook ("not in the shared file" was wrong).
  - joc.157 Study 1: strategy per person and triplet.
  - joc.375 Exp 1: omission trials are in the behavioural .mat files ("means only" was wrong). Exp 3: coded with the 30 people of the authors' final table (decision of the author, 25 Dec): joc375_e3_learn, _distractor, _target, flagged as half of the sample.
  - joc.122 (whole paper had been excluded: "timing condition not in the files"): the codes are in the authors' Description.txt; coded.
- [x] script: accuracy per item and response key (all columns with 2 to 8 values): no other case like joc.448. Single items below .1: joc.273 one sentence, joc.446 "fern" (1 of 180): left.
- Already explained, skip: joc.20 Exp 1 (17 of 26 people shared), joc.323. Checked on 25 Dec: 21, 96, 108, 129, 182, 218, 227, 235, 462, 225, 255, 256, 259, 317, 344.

Results after the corrections (25 Dec), all in line with the paper: joc.78 p = 2e-9, 5e-9, 3e-11, .009; joc.501 Group x Knowledge 2e-20 and 3e-25; joc.459 p = .008 / .003 (was 2e-6; paper .005); joc.329 Exp 2 Mapping 2e-23, x Type .001, x Group .19 (paper < .001, .002, .102); joc.375 Exp 1 .005 and .001 (paper .005 and .001); joc.157 Study 1 cell percentages identical; joc.36 Exp 2 and 3 be > get. joc.122: RT as reported on -1000/RT, small effects in errors that the paper does not have.
Still open after group E: joc.39 Exp 2 (97 people, paper 80).

## Step 1 for each paper of A to D (cheap; usually enough)
1. `sed -n '/^data:/,$p' studies/<id>/spec.yaml` (without long file lists), prepare.R, and `python3 scripts/check_results.py joc.N`.
2. The paper: only the sentences with the design, the numbers of trials and people, and the test and means of the disputed effect (regular expression on data/stage1/fulltext, cut at 400 characters).
3. Columns: data/stage2/probe/joc<N>_* and the table in data/stage2/inventory/10_5334_joc_<N>.md (first 40 lines of the right file).
4. Cell means and counts from the raw data: one R script for SEVERAL papers in one run (pattern: scripts/adhoc/check_codes.R, dispatched with adhoc.yml; it downloads its files itself).
Compare counts per cell, people and means with the paper.

## Errors found on 25 Dec: look for these first
- Column that means something else (stimulus modality taken for compatibility, joc.129); levels interchanged (1 = frequent, not rare, joc.96).
- Trials that belong to another analysis: practice, single-task or manipulation-check trials (joc.129, 227), blocks with another task (joc.96).
- People lost by empty condition columns, or twice in the file (joc.129).
- Empty combination of conditions: the model drops the term without a message (joc.21, 462).
- The authors use a selection of trials (joc.108): not our error; the authors' sample only if more than 20% of the people were dropped.

Added after group A (joc.17, 145, 245, 368):
- A flag column read the wrong way round (outliers: 1 = kept); the sign is a very small `rows_in` in run_info.json.
- The wrong table or test of the same experiment (delayed instead of immediate test): compare the overall level of performance with the paper.
- The wrong focal term: read which effect the paper calls its hypothesis (main effect or interaction).
- A conditional score defined differently from the authors' script.

Added after part 2 (joc.53, 77, 350, 388):
- An accuracy code other than 0/1 (joc.53: 2 = correct, 1 = wrong key). Sign: `accuracy_retained` above 1 or a small `rows_out` in run_info.json. All 620 analyses screened on 25 Dec: only joc.53.
- A second sheet in the workbook; one condition with two names (joc.77).
- Item numbers that differ between two stacked files: item effects too weak or strange (joc.350).
- A raw log that does not agree with the authors' own summary table (joc.388): compare the two.

Added after part 3 (joc.420):
- A second data file with more people (collected during the review): compare the number of people with the paper AND the other files of the repository. The field `reported: n` was wrong too: it had been filled in from our file.
- An accuracy column that the authors' script repairs before use (here reversed for one of the three conditions). Sign: accuracy below chance, or best in the group that should be worst, in one condition only.

Added after group D (joc.196, 324, 448, 463):
- An experiment that was never coded: compare the experiments in the paper with the specs, and look at ALL projects in the inventory (joc.463: second project) and all folders (joc.196).
- An experiment excluded because a column was thought to be missing: look at the full list of columns, the inventory cuts it ("... more columns", joc.448).
- A compiled file of the authors with fewer people than their raw file (joc.324).
- An answer key that is wrong for some items: accuracy 0 with one key and 1 with the other (joc.448 Exp 3).
- Trials that belong to no condition (joc.463: replay trials with an eye movement).
- Items with another name in another phase (joc.324).

Added after group E (joc.36, 78, 122, 157, 329, 375, 459, 501):
- A code that is constant within a person (DUMMY in joc.78) is a group or counterbalancing code: do not filter on it. Compare participants_in with the paper.
- Pilot files next to the main files (joc.501: exp.1a, 1b): do not stack.
- An item id that is a position in a list (joc.459): compare id and text.
- "Not in the file" noted after looking at the first sheet only, or without reading the authors' Description or codebook.

## Step 2, only where step 1 finds an error
Correct the spec (scripts/specgen.py), push, read results/dryrun.md, compare the means, wait for the fit. Then: line in docs/verdicts.tsv, short entry in docs/progress.md (error or not, with the reason).
Policies (exclusions, outlier rule, random effects) are not changed; questions go to questions_open.

## At the end (once, not per paper)
DONE on 25 Dec, late evening: appendix tab remade, rows in both decision logs, counts in Part 4 of the registration. The appendix tab is now node b41b7acc-8405 (import: batch = create node from the blob + file update with `kind: patch, patch: [{op: set, path: [content], value: {kind: node, id: $lid:n2}}]`).
- `python3 scripts/appendix_papers.py <scratchpad>/appendix.docx`, import it as new body of the appendix tab (state.yaml, later). joc.21 was changed to "Largely agrees" on 25 Dec and is not yet in the tab.
- One row in the decision log of the registration and of protocol.md: which papers were checked, how they were chosen, what was corrected; say that a check of disagreements can only raise the agreement rate.
- Report to the author: errors found per group, new totals. Then the analyses of the complete sample (state.yaml, later).

## Size
About 7 papers per session, one session = one chat. Close each with `scripts/close.sh "message" --model "<yours>" --checkin`.
