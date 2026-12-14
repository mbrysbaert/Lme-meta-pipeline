## The task

Stage 1 screen of a reanalysis project (docs/protocol.md). Each item is one journal article: title, abstract, an excerpt of its methods, its data-availability statement and the repository links found in the full text. Judge each article on these fields:

type: "empirical" for research articles that report new data (also brief reports, registered reports stage 2, data reports, replications). "other" for editorials, reviews, meta-analyses, commentaries, theory or modelling-only papers without new behavioural data, tutorials, stage 1 registered reports, corpus/text analyses, and papers that only reanalyse existing published datasets.
categorical: "yes" if at least one study manipulates or compares conditions or groups defined by a categorical variable (e.g. congruent vs incongruent, two age groups, three instruction conditions). "no" if the studies are purely correlational/individual-differences, observational, psychometric (scale validation, IRT), modelling-only or qualitative. "unclear" if the excerpt does not allow a decision.
repeated: "yes" if each participant contributes several observations of the dependent variable (trials, items, repeated measurements), so that a participant random effect could be estimated. "no" if each participant gives one score per condition only once in total (e.g. a single questionnaire score, one choice per person). "unclear" if the excerpt does not say.
data: "link" if the data statement or links point to shared data in a repository (OSF, GitHub, Zenodo, Dataverse, figshare, PsychArchives, etc.); "request" if data are available only on (reasonable) request; "none" if no data are shared or no statement is found; "restricted" if access needs registration or an agreement. Code-only or materials-only links count as "none" unless the statement says the data are there too.
nexp: number of experiments/studies reported (a number; 1 if one).
topic: the research area in 2 to 5 words (e.g. "visual working memory", "numerical cognition in children").

Hard cases: a paper with several studies counts as categorical/repeated "yes" if at least one study qualifies. When the type is "other", still fill the other fields as well as possible. Base answers only on the text given; do not guess from the title alone.

## The fields

- "type": one of "empirical", "other"
- "categorical": one of "yes", "no", "unclear"
- "repeated": one of "yes", "no", "unclear"
- "data": one of "link", "request", "restricted", "none"
- "nexp": a number
- "topic": text
- "quote": four to ten words in a row, copied from the item, on which the answer rests; null where it rests on something that the item leaves out
