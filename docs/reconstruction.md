# Research record

## Stage 1 · Evidence and provenance

The source inventory covers 79 files. It includes four pairs of byte-identical PDF exports and a duplicate copy of the second-semester minutes. These copies do not provide independent corroboration. The [manifest](../data/manifest/evidence.csv) counts physical files, including duplicates. A separate, ignored SHA-256 record covers 13 data files, three notebooks, six model reports and 15 deliverables.

The group report describes planned second-semester work. The submitted poster is the principal source of the later claims. The interview deck is a retrospective account. The separate conference abstract describes a broader investigation and cannot supply cohort labels. The archived group notebook dated March 30 is the main computational record.

## Stage 2 · Local validation on 18 December 2026

| Test | Observed result | Status |
| --- | --- | --- |
| Benchmark profile | 2,196,310 observations, 2,187,879 autosomal, 2,735 segments | All five fields matched the saved output. Maximum absolute difference in parsed means was zero |
| Additional profile | 2,233,132 observations, 2,223,950 autosomal, 378 segments | Reconstructed without a reference table |
| Integer counts | 60,623 unique genes, 49 distinct libraries, 20,925,595 to 229,863,796 counts per library | Validated |
| Historical row-sum rule | 43,393 genes with at least five total counts across all 49 columns | Diagnostic only. The original final subset is unknown |
| Training subset | 41 genes across 25 libraries, 1,025 exact count matches | Validated independently of header aliases |
| Archived results | 60 exported rows below adjusted p of 0.01, including 46 coding, 8 long non-coding and 6 pseudogene rows | Checked across CSV and workbooks |
| Coding effects | 24 positive and 22 negative archived fold changes | Direction counted from the export |
| WGD workbook | 37 records, 23 marked RNA available, 4 positive, 5 negative, 1 uncertain and 13 blank among those 23 | Incomplete |

The historical copy-number implementation grouped observations by segmented signal alone. A repeated value can occur in separated genomic regions. The new code uses contiguous runs within chromosomes. The benchmark comparison establishes agreement on one surviving case. The synthetic regression fixture explicitly exercises a case where grouping by signal would fail.

## What remains unresolved

**Cohort membership.** The introduction describes 18 organoids. The poster reports 11 positive and 9 negative WGD classifications. Neither count can be reconciled to the remaining 25-column expression subset or the 49-column source matrix from the workbook. The notebook flags an outlier but does not provide a complete exclusion log.

**Upstream processing.** Historical notes describe GRCh37 variant conversion, ABSOLUTE 1.0.6 and manual review of competing models. The six model PDFs do not constitute final cohort labels. The complete variants, reference sequences, model objects and sample crosswalk are absent. RNA counting used a GRCh38 annotation in the notebook, but the original alignments and exact lineage of the exported counts are unavailable.

**Downstream claims.** The notebook selects the first 60 rows ordered by adjusted probability. All 60 pass 0.01 in the export, but this cannot establish the total passing that cutoff. The reported 190 at 0.05, the enrichment rankings and a predictive classifier have not been reproduced. The poster cites Enrichr and the script calls gProfileR with another filter. The meeting record describes abandoning the classifier.

## Stage 3 · Transcriptomic investigation

[Read the findings and methods](transcriptome.md). Four overlapping library sets were examined without imputing missing WGD labels. None is assumed to be the original final comparison.

## Stage 4 · Candidate genes and functional enrichment

[Read the biological interpretation](biology.md). The new tests use archived gene rankings and a pinned public annotation snapshot. The original group contrast, 190-gene query and enrichment output remain unrecovered.

## Evidence needed for a historical rerun

Prioritise the following files named in the notebook, plus a record of sample identity, final model choices and exclusions.

- `countdata3_removed_samples_PD_included_outliers_removed.csv`
- `coldata_removed_samples_PD_included_outliers_removed.csv`

The complete DESeq2 object or untruncated results and original enrichment tables would enable independent comparisons. Until then, label any analysis on a newly defined subset as a separate investigation.
