# Study presentation and examples

## Read or present

[Open the interactive presentation](https://dchatterjee1597.github.io/oac-genome-doubling/), [download the 42 slides](https://dchatterjee1597.github.io/oac-genome-doubling/slides.pdf) or [read the 30-page thesis](https://dchatterjee1597.github.io/oac-genome-doubling/report.pdf). For offline use, keep the files in the site folder together and open `site/index.html` in a browser.

The study begins with a question about genome doubling and the balance of gene expression. For a short tour, start with [the deepest library](https://dchatterjee1597.github.io/oac-genome-doubling/#/12), see [how normalisation changes the pattern](https://dchatterjee1597.github.io/oac-genome-doubling/#/20) and follow [three cell-cycle genes](https://dchatterjee1597.github.io/oac-genome-doubling/#/32) to [the proposed experiment](https://dchatterjee1597.github.io/oac-genome-doubling/#/37).

The presentation opens in reading mode at widths up to 850 pixels. **Read** and **Present** switch layouts while preserving your slide and control settings. Press **R** outside a control to switch modes. In reading mode, scroll down for the commentary and sideways inside wide figures. **Explore** opens the [RNA explorer](https://dchatterjee1597.github.io/oac-genome-doubling/rna.html) or [Gene explorer](https://dchatterjee1597.github.io/oac-genome-doubling/genes.html). Both use fictional data.

Use the slide menu or arrow keys to navigate and **N** for presenter notes. In presentation mode, **F** opens full screen and **Esc** shows an overview. Slides 1–39 cover the study. Slides 40–42 explain the code, tests and explorers.

| Slide | What to try | What changes |
| --- | --- | --- |
| 15 | Increase total counts in library B | The target count stays at 100 while CPM changes. |
| 22 | Switch among four overlapping library sets | The chart loads the three precomputed PCA fits for that set. |
| 27 | Change detection rule or minimum library count | The chart highlights qualifying genes among eight candidates. It leaves the enrichment tests fixed. |
| 33 | Select a gene button or hover over a line | The diagram isolates that gene’s membership in three related terms. |

The PDF shows the full comparison tables on slides 22 and 27. The website toolbar links both PDFs. To preview the GitHub Pages bundle locally, run `python -m http.server 8000 --bind 127.0.0.1 --directory site` and open the local server.

## What the release includes

The interactive slides, presenter notes, two fictional examples and both PDFs are ready to view. The study results refer to the organoid investigation. The examples use invented libraries and gene sets so visitors can try the methods without research data.

Use the [reproduction guide](../REPRODUCIBILITY.md) to run the analytical workflows. The manuscript and presentation authoring files stay in the private workspace. The thesis is available only as a PDF in this distribution.

Run `node publication/test-site.cjs` with Playwright and Chrome to check the static site under a local project path. Set OAC_CHROME to override the browser executable. The test requires no research data.

See [contributions](../CONTRIBUTIONS.md) for the distinction between the group investigation and the portfolio edition.
