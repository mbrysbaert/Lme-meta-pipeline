# Lme-meta-pipeline

Standardized mixed-effects reanalysis of open trial-level data from cognitive
psychology articles, with effect sizes from `lme_eff_sizes` (Version 2.0).
The full protocol is in [docs/protocol.md](docs/protocol.md).

## Layout

| Path | Content |
| --- | --- |
| `docs/protocol.md` | the protocol (copy of the live document) |
| `R/lme_eff_sizes.R` | the effect-size function |
| `R/run_experiment.R` | runs one experiment from its `spec.yaml` |
| `R/run_all.R` | runs all experiments in a folder and builds the meta-analysis table |
| `scripts/harvest_stage1.py` | lists a year's articles with full text and data statements |
| `scripts/fetch_data.py` | downloads the data file named in each `spec.yaml` |
| `data/stage1/` | stage 1 records and screening decisions |
| `studies/<id>/` | one folder per experiment: `spec.yaml`, data, results |
| `results/` | `meta_table_*.csv` (one row per focal effect, analysis and coefficient) and run logs |
| `examples/` | the toy example and simulated test cases |
| `.github/workflows/` | GitHub Actions: stage 1 harvest, analyses |

## One experiment

Each experiment folder holds a `spec.yaml` (the stage 2 extraction: data file,
column mapping, factors and their coding, focal effects, the authors' reported
result). See `examples/toy/spec.yaml` for a commented example.

Running it writes:

- `results.csv`: C1, C2, C3, C4 and C4_100 for each focal effect, per analysis
- `es_gaussian.rds`, `es_route.rds`: the `lme_eff_sizes` result objects
- `fit_gaussian.rds`, `fit_route.rds`: the fitted models (not committed; kept
  as a GitHub Actions artifact)
- `run_info.json`: cache key, versions, exclusion counts, random structure used

An experiment is rerun only when its data, its spec, `lme_eff_sizes.R` or the
runner version changes.

```r
source("R/run_experiment.R")
run_experiment("examples/toy")
```

or for a whole folder: `Rscript R/run_all.R studies`.

## Licence of the harvested texts

The full texts in `data/stage1/fulltext/` come from four journals that publish
under CC BY; each file names the article's DOI.
