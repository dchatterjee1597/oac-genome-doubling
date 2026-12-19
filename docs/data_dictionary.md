# Data dictionary and validation rules

## Probe profiles and segment tables

The two tab-delimited profiles are labelled GRCh37. The reader selects three fields by name and skips the other channels. It accepts integral autosome labels 1 through 22, optionally prefixed by `chr`, and excludes X, 23 and Y. Unexpected contigs cause failure. Positions must be positive integers increasing strictly within each chromosome, with chromosomes in numeric order.

| Input | Meaning |
| --- | --- |
| `Chromosome` | Chromosome identifier |
| `Position` | Observed genomic probe coordinate in base pairs |
| `segmented LogR` | Already segmented log ratio supplied in the file |

A run ends at a chromosome change or a change in parsed signal. Gaps between successive probes alone do not define breakpoints. The method neither calls breakpoints from raw intensities nor estimates absolute copy number.

| Output | Meaning |
| --- | --- |
| `Chromosome` | Integer autosome |
| `Start` and `End` | First and last observed positions, both retained verbatim |
| `Num_Probes` | Observations in the run |
| `Segment_Mean` | Shared segmented log ratio |

The reference table must have the same fields, order and length. Coordinates and counts must match exactly. Segment means have an absolute tolerance of 1e-12. No coordinate lift-over or BED conversion is performed.

## Expression matrices

All three matrices carry unversioned Ensembl gene identifiers in column one. Library identifiers label the remaining columns. Count values must be finite nonnegative integers. FPKM values may be fractional. The headers indicate GRCh38. The exact upstream counting history remains uncertain.

| Source | Unit | Check |
| --- | --- | --- |
| `counts_withPD.csv` | Gene-level counts | Unique identifiers, valid values, column totals and duplicate profiles |
| `counts_withPD_fpkm.csv` | Fragments per kilobase per million | Same genes, same sample set as training, positive values require a positive raw count |
| `RF_training_data.csv` | Selected count values | Each column must match exactly one full 41-gene vector among 49 libraries |

Header handling strips the shared RNA prefix and terminal `.converted_counts.tsv`, normalises the separator in the WTSI cohort prefix and shortens a terminal `_1pre` to `_1`. Collisions stop execution. The numerical match must agree with the resulting key. Stage 3 also records suffix-based workbook candidates separately from exact keys. The workflow never translates DNA and RNA prefixes or assigns clinical labels. FPKM can round to zero and is never substituted for counts.

## Ranked and annotated exports

The first column is the join key. `baseMean` is the archived mean normalised count. `log2FoldChange` is the estimated log2 effect. `lfcSE` is its standard error. `stat` is the test statistic. `pvalue` and `padj` are raw and adjusted probabilities. The notebook specifies Yes relative to No for WGD. The rebuild compares all six numeric fields by gene ID with 1e-10 relative tolerance, including very small probabilities. Symbols are descriptive and can be missing.

`biotype` preserves the workbook's historical coding classification. The second workbook must contain exactly the coding IDs with matching statistics. These checks preserve the original gene statistics. [Stage 4](biology.md) adds versioned symbol mappings and separate term-level enrichment statistics.

## Sample metadata

The private adapter reads tumour ID, RNA availability and WGD call from the sample workbook. Definite Yes and No calls, question marks and empty calls are counted separately among RNA-marked records. No inferred labels, patient-level counts or model choices are created. See [Stage 3](transcriptome.md) for match types and exploratory output definitions.
