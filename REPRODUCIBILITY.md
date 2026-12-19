# Reproduction guide

Run commands at the root of the checkout. The tested system used Windows, R 4.5.2 and a C locale. The shared analysis uses base R and packages shipped with R. There are no extra R dependencies, remote services or runtime installations. The private adapter, reference preparation and Python tests use Python. The browser tests use Node.js, Playwright and Chrome.

## 1. Demonstration and regression checks

```sh
Rscript --vanilla scripts/demo.R
Rscript --vanilla tests/run.R
```

The Stage 2 demo uses nine invented files under `data/synthetic`. The matrices and test statistics are hand-authored to test joins, arithmetic and validation. They are not statistical estimates from an experiment. The example has five genes, three libraries, two matching training samples, an uncertain WGD call and four expected segments. Rerunning refreshes `results/demo`.

The R tests include malformed counts, duplicate keys, reordered matrices, ambiguous and swapped matches, noncontiguous equal signals, coordinate errors, wrong subsets and tiny probability differences.

## 2. Private reconstruction

Use Python 3.12 with the packages pinned in `requirements-private.txt`. Use an isolated environment if these packages are absent. The tested versions are Python 3.12.14, openpyxl 3.1.5 and et-xmlfile 2.0.0.

```sh
python -m pip install -r requirements-private.txt
python -B tests/test_private.py
python -B scripts/private.py "/absolute/path/to/archive" --rscript "/absolute/path/to/Rscript"
```

The install command is only needed for an unprepared Python environment. With Rscript on PATH the last option is optional. Analysis runs are offline. The separate Stage 4 preparation command downloads public references only when missing. On the original Windows workstation the launcher also detects the bundled Python runtime and the standard R 4.5.2 installation.

```powershell
.\scripts\run.ps1 demo
.\scripts\run.ps1 test
.\scripts\run.ps1 test-private
.\scripts\run.ps1 private -Archive 'D:\path\to\archive'
```

Pass `-Rscript` or `-Python` with an executable path to override detection. The archive must contain its preserved `03_data` through `06_deliverables` trees. The two probe filenames are distinguished by their original study prefixes. The PD profile is the benchmark. No path is written to an R startup file or global configuration.

## 3. Audit trail

1. The adapter computes SHA-256 and byte size for each of 37 files in the four evidence folders. It checks any existing `results/private/baseline.json` before creating a run.
2. Three local extracts provide the fields needed from the Excel workbooks. The R process reads these and the original CSV and probe files. It verifies relationships and checks aggregate metrics against the audited snapshot in `R/workflow.R`.
3. The adapter repeats the source inventory. The first successful run establishes the local baseline. This records the archive as found and cannot prove its history before that date.
4. Each run has its own directory. Only a completed `verified.json` marks success. It records the time, software versions and hashes of the baseline, code and artifacts. Partial runs are unverified. If the baseline changes, inspect the change before accepting any different archive.

## 4. Outputs

The demo writes directly under `results/demo/`. Private runs write under `results/private/run_*/outputs/`. Git ignores the results directory. The release includes selected presentation assets and prebuilt browser examples separately.

| File | Interpretation |
| --- | --- |
| `validation.csv` | Dimensions, library-depth range, label coverage, gene categories and segment counts |
| `benchmark_segments.csv` | Reconstructed table checked against the reference |
| `additional_segments.csv` | Second reconstruction in private mode, no saved reference |
| `expression_matches.csv` | Training keys matched uniquely to count libraries |
| `libraries.csv` | Total counts and detected genes by library |
| `coding_subset.csv` | Coding rows selected from the annotated export and checked against the separate workbook |
| `session.txt` | R version, platform, locale and loaded packages |

## 5. Stage 3 transcriptome explorer

The same commands also generate `transcriptome/index.html` and its backing tables under the demo or private output directory. Open the HTML file directly with JavaScript enabled. It makes no network requests. The private run includes it in the verification manifest.

Stage 3 uses a seeded synthetic panel (seed 301, 720 features and 12 libraries) for the demo. The smaller Stage 2 fixture has only five genes and cannot demonstrate top-ten concentration. Private mode passes all original count columns and their verified training membership to the same analysis functions. No expression value is taken from FPKM or the ranked gene export.

See [the Stage 3 report](docs/transcriptome.md) for the filtering rules, PCA checks, clustering, sample reconciliation and output fields. Regression tests compare the PCA solver with R's `prcomp` and cover invalid inputs, scaling, ambiguous links and synthetic report generation. Results from these commands cannot establish original sample exclusions, recreate the historical WGD contrast or estimate clinical effects.

## 6. Stage 4 candidate genes and functional enrichment

The demo command already produces `results/demo/biology/index.html`. Its 23 candidates use the seeded Stage 3 panel, a fictional 22-row export, one additional gene and six invented term definitions. All identifiers, probabilities and effects in this example are illustrative. It uses the same local enrichment and plotting code as private mode.

For the full analysis with an authorised archive, prepare the references once and run the biology mode. Choose one of the following command pairs.

```powershell
.\scripts\run.ps1 references
.\scripts\run.ps1 biology -Archive 'D:\path\to\archive'
```

```sh
python -B scripts/references.py
python -B scripts/private.py "/absolute/path/to/archive" --biology --rscript "/absolute/path/to/Rscript"
```

The `biology` command reruns the complete reconstruction and uses the resulting Stage 3 library order, normalisation factors and pooled expression mask. The earlier `private` mode still runs stages 1–3 without external references. No browser or credentials are required for the analysis.

`scripts/references.py` contains the exact public URLs and SHA-256 pins. The two files under `results/reference/` are the [HGNC quarterly snapshot](https://storage.googleapis.com/public-download-files/hgnc/archive/archive/quarterly/tsv/hgnc_complete_set_2023-10-01.txt) and [Enrichr GO Biological Process 2023](https://maayanlab.cloud/Enrichr/geneSetLibrary?mode=text&libraryName=GO_Biological_Process_2023). Reference preparation verifies downloaded bytes before saving. Offline analysis independently checks both digests before reading annotations. If a source changes, obtain the pinned snapshot or explicitly evaluate a new version as a separate analysis. Mismatches stop the run.

The run's `verified.json` records the reference digests, code and artifact hashes. Open `outputs/biology/index.html` locally, alongside the transcriptome folder. [Stage 4 methods and findings](docs/biology.md) explain the six analysis families, filtering assumptions, outputs and limitations.

## 7. Presentation and thesis

The [presentation guide](docs/portfolio.md) covers the offline site and its browser tests. The repository includes the analytical code and the finished presentation materials. Rebuilding the study findings requires authorised source data. The private authoring workflow is outside this distribution.
