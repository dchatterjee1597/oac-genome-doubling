# Data availability

The original material comes from a collaborative MSc project using human-derived organoid data. Permission to redistribute the data and third-party materials has not been established. This checkout provides fictional fixtures, study summaries and selected statistics about individual libraries. It grants no rights to the original datasets, course materials, papers, logos or group submissions.

## Stage 4 public annotations

The explicit reference-preparation command downloads two public files from HGNC and Enrichr into ignored local storage. The analytical command reads those files offline. It submits no genes, source paths or sample data. Keep the cache, mapped tables, private explorer and all per-run extracts local. See the [reproduction guide](REPRODUCIBILITY.md) for the versions and original sources. The demonstration uses invented gene sets and needs no download.

## Separation of data

| Location | Contents | Git treatment |
| --- | --- | --- |
| `data/synthetic/` | Handwritten example matrices, annotations and probe records | Only nine named fixture files allowed |
| `data/manifest/evidence.csv` | Aggregate inventory with no sample identifiers | Included |
| External archive | Historical inputs, notebooks, deliverables and private records | Kept outside the checkout |
| `publication/` | One aggregate chart, two fictional previews and the browser test | Included |
| `site/` | Interactive slide deck, two synthetic explorers, two PDFs and `.nojekyll` | Only these six files included |
| `results/portfolio/` | Editable DOCX, local HTML and PDFs, figures and both private explorers | Ignored, keep local |
| `results/demo/` | Regenerable example outputs | Ignored |
| `results/private/` | Source filenames, checksums, extracts, identifiers and derived data | Ignored, keep local |

The study PDFs, presentation notes and methods pages describe library-level observations such as peak contributions and unusual count distributions. The release excludes specimen keys, count matrices from the study, individual DNA tracks, editable thesis files and the private research explorers. The downloadable thesis is a PDF. The two public explorer pages contain only synthetic demonstrations.

The Stage 3 synthetic expression panel is generated in R. Private explorers use display IDs, but remain derived human research data and must stay local.

The private adapter reads workbook cells and analytical inputs from `03_data`. It also fingerprints files in `04_analysis`, `05_results` and `06_deliverables`. It does not execute historic scripts or open the personal, access, administration or draft folders. The inventory counts for those other folders come from the initial directory listing.

Only run private mode with authorised local access. Use a separate source directory. Do not attach private manifests, console traces containing paths, historical plots or sample-level results to public issues. Git ignore rules reduce accidental staging but do not protect files from copying, forced inclusion or whole-folder exports. Review the actual tracked file list and data permissions before any distribution.
