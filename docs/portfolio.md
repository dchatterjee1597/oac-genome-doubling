# Study presentation and examples

## Read or present

[Download the master slides](../site/slides.pdf) or [read the 30-page thesis](../site/report.pdf). For the interactive edition, open [the presentation](../site/index.html) in a browser from a local copy. The presentation includes its own Reveal.js runtime. It needs no server or data connection.

The [public browser edition](../site/index.html) opens in reading mode at widths up to 850 pixels. **Read** and **Present** switch layouts without losing your slide or chosen values. Press **R** when focus is outside a control. In reading mode, scroll down for the commentary. Wide tables and diagrams can scroll independently. Choose **Explore** to open either the [RNA demo](../site/rna.html) or [gene demo](../site/genes.html). Both use fictional data.

Use the slide menu or arrow keys to navigate, **N** for presenter notes, **F** for full screen and **Esc** for an overview. Slides 1–39 cover the study. Slides 40–42 explain the code, tests and explorers. A short interview route is 2, 5, 9, 10, 15, 16, 19, 25, 27, 30, 33, 37 and 39.

| Slide | What to try | What changes |
| --- | --- | --- |
| 15 | Increase total counts in library B | The target count stays at 100 while CPM changes. |
| 22 | Switch among four overlapping library sets | The chart loads the three precomputed PCA fits for that set. |
| 27 | Change detection rule or minimum library count | The chart highlights qualifying genes among eight candidates. It leaves the enrichment tests fixed. |
| 33 | Select a gene button or hover over a line | The diagram isolates that gene’s membership in three related terms. |

The static master shows the full comparison tables on slides 22 and 27. The website toolbar links both PDFs. To preview the GitHub Pages bundle locally, run `python -m http.server 8000 --bind 127.0.0.1 --directory site` and open the local server.

## What the release includes

The interactive slides, presenter notes, two fictional examples and both PDFs are ready to view. The study results refer to the organoid investigation. The examples use invented libraries and gene sets so visitors can try the methods without research data.

Use the [reproduction guide](../REPRODUCIBILITY.md) to run the analytical workflows. The manuscript and presentation authoring files stay in the private workspace. The thesis is available only as a PDF in this distribution.

Run `node publication/test-site.cjs` with Playwright and Chrome to check the static site under a local project path. Set OAC_CHROME to override the browser executable. The test requires no research data.

See [contributions](../CONTRIBUTIONS.md) for the distinction between the group investigation and the portfolio edition.
