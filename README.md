# Whole-genome doubling in oesophageal adenocarcinoma organoids

**When a tumour cell doubles its genome, does it change the balance of RNA it produces?** In our MSc group study, we explored this question in organoids, three-dimensional cultures grown from patients’ tumours. Their DNA offers clues to whether the genome doubled, while their RNA tells us which genes are active and how much each contributes to the total.

[Open the interactive presentation](https://dchatterjee1597.github.io/oac-genome-doubling/) · [Download the 42 slides](https://dchatterjee1597.github.io/oac-genome-doubling/slides.pdf) · [Read the thesis](https://dchatterjee1597.github.io/oac-genome-doubling/report.pdf)

## What ten genes revealed

Of the 49 RNA sequencing libraries, one stood out. It contained 229.9 million counts, more than any other library, yet **ten genes accounted for 90.9% of them**. That left less than a tenth of the total for thousands of other genes. Even a gene producing the same amount of RNA could look less abundant simply because its share of the total had shrunk.

That observation helped explain a pattern across the whole collection. The main pattern of variation across the 49 libraries closely tracked the share of counts in each library’s ten most abundant genes (Spearman’s ρ = 0.919). When we gave those abundant genes less influence over how we compared libraries, the share of variation captured by that pattern fell from **46.8% to 22.1%**.

## From gene expression to cell division

The original study compared organoids with and without evidence of whole-genome doubling. For this portfolio, I returned to the genes it highlighted to ask how widely each appeared across the 49 libraries. Two genes involved in ciliary movement peaked in the same library. Three others, **CDKN1A, DACT1 and FHL1**, each reached the study’s expression threshold in at least ten libraries and shared a role in controlling when cells begin copying DNA.

Those three genes accounted for the leading results in a survey of 5,407 biological processes. The strongest result was exploratory (adjusted p = 0.229). It suggests a question we could answer by observing the cells directly. **Do organoids with evidence of genome doubling differ in the proportion of cells entering DNA synthesis?**

## A five-minute tour

| In the presentation | What to try |
| --- | --- |
| [Slide 15 · A fixed count](https://dchatterjee1597.github.io/oac-genome-doubling/#/14) | Double the library total and watch one gene’s share fall by half. |
| [Slide 22 · Comparing libraries](https://dchatterjee1597.github.io/oac-genome-doubling/#/21) | Switch between four sets of libraries to see how the choice of genes changes the picture. |
| [Slide 27 · Candidate genes](https://dchatterjee1597.github.io/oac-genome-doubling/#/26) | Move the minimum from ten libraries to 49. Which gene still reaches one count per million? |
| [Slide 33 · Cell-cycle control](https://dchatterjee1597.github.io/oac-genome-doubling/#/32) | Select a gene to trace its links to the three leading processes. |
| [Slide 38 · The next experiment](https://dchatterjee1597.github.io/oac-genome-doubling/#/37) | See how measuring the protein p21 alongside DNA synthesis could test the hypothesis. |

On small screens the presentation opens in reading mode. Choose **Explore** for the browser tools or **Notes** for the reasoning and sources behind a slide.

## Try the methods with fictional data

Both explorers run in your browser. They use the same fictional libraries, so you can follow a library from one view to the other while the patient data stay private.

| [RNA explorer](https://dchatterjee1597.github.io/oac-genome-doubling/rna.html) | [Gene explorer](https://dchatterjee1597.github.io/oac-genome-doubling/genes.html) |
| --- | --- |
| [![Expression profiles of fictional RNA libraries](publication/rna-preview.png)](https://dchatterjee1597.github.io/oac-genome-doubling/rna.html) | [![Example gene expression across fictional libraries](publication/genes-preview.png)](https://dchatterjee1597.github.io/oac-genome-doubling/genes.html) |
| Select a dot and change the gene set. Which libraries remain close together? | Pick a gene and switch from raw counts to counts per million. Does the same library still stand out? |

## How the study fits together

The DNA analysis reconstructed all 2,735 intervals in the original reference table. On the RNA side, counts for 41 genes identified 25 libraries in the training data, with all 1,025 values matching exactly. Nine of the 23 workbook records marked for RNA analysis carried definite genome-doubling classifications. I therefore used the original study’s reported estimates for the group comparison and examined library composition independently across all 49 libraries.

The [RNA analysis](docs/transcriptome.md) explains how the library comparisons work. The [gene analysis](docs/biology.md) follows the 46 protein-coding candidates and shows how the results change under six selection rules.

## Run the example locally

With base R installed, run these commands from the repository root.

```sh
Rscript --vanilla scripts/demo.R
Rscript --vanilla tests/run.R
```

The example writes the tables and both explorers to `results/demo/`. Start with `validation.csv` to see the checks. On Windows with R 4.5.2 in its usual location, you can also use `.\scripts\run.ps1 demo` and `.\scripts\run.ps1 test`.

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
