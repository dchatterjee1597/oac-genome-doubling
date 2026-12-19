# Whole-genome doubling in oesophageal adenocarcinoma

**If a tumour cell doubles its DNA, does it change which genes it uses most?** This study follows that question from DNA measurements in patient-derived organoids to the RNA patterns that might help explain how these cells divide.

## [Download the master presentation · 42 slides (PDF)](https://dchatterjee1597.github.io/oac-genome-doubling/slides.pdf)

[Interactive presentation](https://dchatterjee1597.github.io/oac-genome-doubling/) · [Thesis (PDF)](https://dchatterjee1597.github.io/oac-genome-doubling/report.pdf) · [Presentation guide](docs/portfolio.md)

### A five-minute tour

| Start here | What to look for |
| --- | --- |
| [Slide 5 · Main findings](https://dchatterjee1597.github.io/oac-genome-doubling/#/4) | Why the strongest pattern in the RNA data cannot yet be attributed to genome doubling. |
| [Slide 15 · Try the slider](https://dchatterjee1597.github.io/oac-genome-doubling/#/14) | Keep one gene’s count fixed and change the total. Its relative abundance can fall by half. |
| [Slide 27 · Change the threshold](https://dchatterjee1597.github.io/oac-genome-doubling/#/26) | See how often each candidate gene reaches a measurable level across 49 libraries. |
| [Slide 33 · Trace the genes](https://dchatterjee1597.github.io/oac-genome-doubling/#/32) | Select CDKN1A, DACT1 or FHL1. Each links to the same three cell-cycle processes. |
| [Slide 39 · Next experiment](https://dchatterjee1597.github.io/oac-genome-doubling/#/38) | How measuring entry into DNA synthesis could test this hypothesis. |

Open the HTML pages from a local copy of [site](https://dchatterjee1597.github.io/oac-genome-doubling/) in your browser. GitHub’s file viewer shows HTML source. The presentation opens in reading mode on small screens. **Explore** opens the demonstrations.

## Try the analysis in a browser

The following examples use **fictional data** and run offline without installing R. Their numbers illustrate the methods and differ from the study findings.

| [RNA explorer](https://dchatterjee1597.github.io/oac-genome-doubling/rna.html) | [Gene explorer](https://dchatterjee1597.github.io/oac-genome-doubling/genes.html) |
| --- | --- |
| [![Example RNA profiles and library composition](publication/rna-preview.png)](https://dchatterjee1597.github.io/oac-genome-doubling/rna.html) | [![Expression of an example gene across fictional libraries](publication/genes-preview.png)](https://dchatterjee1597.github.io/oac-genome-doubling/genes.html) |
| Select a dot and follow that library through the plots. Change the gene selection and compare its neighbours. | Choose a gene and switch from counts to counts per million. Find the processes that share that gene. |

## What the organoid data showed

Across 49 RNA libraries, the strongest pattern of variation closely tracked the share of counts in the ten most abundant genes (Spearman ρ = 0.919). Changing how the analysis adjusted for library size reduced the variation captured by that pattern from **46.8% to 22.1%**.

Three genes linked to cell-cycle control recur across the leading biological processes. None of the 5,407 processes passed the 0.05 threshold after correction for multiple testing. The closest result across six overlapping analyses was 0.0626. Incomplete specimen assignments leave the association with whole-genome doubling unresolved.

![Minimum adjusted p in each of six study analyses](publication/enrichment.svg)

## Run the example

From the project root, use a standard R installation. No package downloads, network connection or patient data are needed.

```sh
Rscript --vanilla scripts/demo.R
Rscript --vanilla tests/run.R
```

On Windows with R 4.5.2 installed in its usual location, use `.\scripts\run.ps1 demo` and `.\scripts\run.ps1 test`. The example writes to `results/demo/`. Open `validation.csv` for the checks and `benchmark_segments.csv` for the reconstructed intervals.

The fictional example contains two separate regions with the same copy-number signal. Grouping by signal alone would collapse them. The reconstruction preserves both regions and splits again at the chromosome boundary.

The demo builds both browser tools under `results/demo/`. See the [RNA analysis](docs/transcriptome.md) and [candidate gene analysis](docs/biology.md) for the full methods and study findings.

## What the local archive supports

| Evidence | Finding | Limit |
| --- | --- | --- |
| One archived segment table | All 2,735 rows matched across five fields | Validates probe aggregation for one profile |
| A second probe file | 378 autosomal segments reconstructed | No saved table for comparison |
| 60,623 genes across 49 count libraries | 41 genes across 25 training columns matched the raw counts in all 1,025 cells | The training subset does not establish the final study cohort |
| 60 exported DESeq2 rows | 46 were annotated as protein coding, 8 as long non-coding RNA and 6 as pseudogenes | The export was capped at 60 rows |
| Sample workbook | 9 of 23 RNA-marked records carry definite WGD calls | The reported 11 versus 9 comparison remains unresolved |

These findings come from a local run on the original archive. The example tests the same R functions with invented values. The enrichment analysis uses the surviving export. Neither the original differential-expression model nor a WGD classifier has been refitted.

## Methods and study records

- [Reproduction guide](REPRODUCIBILITY.md) covers the execution modes and output checks.
- [Evidence inventory](data/manifest/evidence.csv) accounts for the source archive by role.
- [Data dictionary](docs/data_dictionary.md) describes coordinates, identifiers, units and validation.
- [Research record](docs/reconstruction.md) separates original methods, recovered results and unresolved claims.
- [Data availability](DATA_AVAILABILITY.md) and [contributions](CONTRIBUTIONS.md) describe the boundaries of this work.

Core algorithms live in [R](R/), launchers in [scripts](scripts/) and regression checks in [tests](tests/). The [presentation guide](docs/portfolio.md) explains how to view and test the finished site.

## Credit and rights

Nathan Atkins, Conner Sick and Debaditya Chatterjee conducted the MSc group investigation under Gianmarco Contino’s supervision. Debaditya Chatterjee’s portfolio expands on that work. The [contributions statement](CONTRIBUTIONS.md) identifies the shared findings and the additional analyses.

All rights reserved for Debaditya Chatterjee’s original contributions. See the [rights notice](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md).
