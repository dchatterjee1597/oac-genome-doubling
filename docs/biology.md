# Stage 4 · Candidate genes and functional enrichment

**Cell-cycle regulation is the clearest hypothesis in the archived list. No process passed multiple-testing correction.** The three smallest raw probabilities came from closely related terms supported by the same three genes. The result warrants a targeted follow-up if the original sample labels and full results are recovered. It does not establish pathway activity, therapeutic vulnerability or causation by whole-genome doubling (WGD).

This is a new analysis of surviving outputs, performed on 18 December 2026. The archived DESeq2 estimates refer to WGD-positive relative to WGD-negative samples according to the notebook. No group comparison was refitted. All expression summaries below use available libraries independently of the incomplete WGD labels.

## What the poster claims can support

| Biological process in the poster | Primary hits | Expected hits | Raw p | BH adjusted p | Rank |
| --- | --- | ---: | ---: | ---: | ---: |
| Negative regulation of cell cycle G1/S phase transition (GO:1902807) | CDKN1A, DACT1, FHL1 | 0.0885 | 0.0000916 | 0.229 | 2 |
| Cilium movement (GO:0003341) | CFAP54, CFAP61 | 0.1491 | 0.00970 | 1.000 | 23 |

The original poster described the first term for 46 coding genes and the second for a broader 190-gene list. Only a capped export of 60 rows, including 46 annotated coding genes, survives. Both terms were checked against the recovered material. The cilium analysis cannot reproduce the reported 190-gene test.

### G1/S regulation

The leading terms GO:2000134, GO:1902807 and GO:1901991 all draw on CDKN1A, DACT1 and FHL1. Counting each as independent support would exaggerate the strength of the finding. The archived effects have mixed signs. CDKN1A and DACT1 have positive estimates, FHL1 a negative one. Over-representation alone cannot establish that entry into S phase increased or decreased.

CDKN1A has the most consistent detection of these three genes. Its product p21 can regulate cell-cycle arrest and DNA replication, and those roles depend on context. In a separate human-cell study, p21 participated in a route to genome doubling through G2 exit. Neither result identifies the mechanism operating in these organoids. See the [review of p21 and replication](https://pubmed.ncbi.nlm.nih.gov/32481484/) and the [experimental study of ERK signalling and genome doubling](https://pubmed.ncbi.nlm.nih.gov/38640927/).

### Cilium movement

CFAP54 and CFAP61 both have negative archived effects. They reach one count per million (CPM) in just six libraries apiece and peak in the same library. In the 19-library overlap, that library accounts for 46.6% and 58.2% of their respective summed CPM. Neither passes the stricter expression filter. This sensitivity limits what can be said about a cohort-wide change.

DNAAF1 is named in the poster and belongs to the reference term. It is measurable in the count matrix but absent from the capped export. It was profiled separately without an invented effect or significance value and never added to the query. A [mouse study of CFAP54](https://pubmed.ncbi.nlm.nih.gov/26224312/) connects the gene to ciliary motility. RNA abundance here provides no direct measurement of ciliary motion.

## Candidate expression across all 49 libraries

| Gene | Archived log2 fold change | Nonzero | At least 1 CPM | Median CPM | Largest share of summed CPM |
| --- | ---: | ---: | ---: | ---: | ---: |
| CDKN1A | +2.51 | 49 | 49 | 36.82 | 9.6% |
| DACT1 | +4.48 | 43 | 10 | 0.186 | 27.8% |
| FHL1 | −4.29 | 46 | 20 | 0.637 | 20.4% |
| CFAP54 | −3.60 | 44 | 6 | 0.284 | 35.4% |
| CFAP61 | −3.35 | 46 | 6 | 0.221 | 34.8% |
| DNAAF1 | Unavailable | 49 | 8 | 0.381 | 23.3% |
| SPART | +21.99 | 20 | 10 | 0 | 35.2% |
| CD40 | +24.41 | 31 | 16 | 0.037 | 14.5% |

**SPART and CD40 require particular caution.** Their extreme historical estimates coexist with many zero counts. In the 19-library overlap, SPART was detected in six libraries and CD40 in seven. The largest contributor supplied 50.8% and 39.1% of summed CPM respectively. With median-ratio scaling the largest shares were 56.9% and 35.5%. These are concentration diagnostics. They do not explain the original estimates or establish which libraries influenced the missing model. Assessing group separation, outlier influence or effect shrinkage would require a verified cohort and design.

## How robust are the results?

| Analysis | Eligible / submitted genes | Background | Minimum adjusted p | Terms below 0.05 |
| --- | ---: | ---: | ---: | ---: |
| Primary coding list | 35 / 46 | 13,846 | 0.229 | 0 |
| Positive historical effect | 21 / 24 | 13,846 | 1.000 | 0 |
| Negative historical effect | 14 / 22 | 13,846 | 0.292 | 0 |
| Coding, including genes without term coverage | 46 / 46 | 18,079 | 0.238 | 0 |
| Stricter expressed coding background | 22 / 46 | 10,479 | 0.0626 | 0 |
| Entire ranked export, any biotype | 35 / 60 | 14,027 | 0.220 | 0 |

The stricter filter retained all three G1/S contributors but removed both cilium hits. The smaller adjusted probability for G1/S changes with eligibility and still exceeds 0.05. These related analyses reuse the same data. The lowest value across them is not an independent confirmation.

## Analysis decisions

1. **Gene identity.** Join by unversioned Ensembl gene ID against the 1 October 2023 [HGNC archive](https://hgnc.genenames.org/download/archive/). Keep unique, approved mappings and intersect exact symbols with the [Enrichr GO Biological Process 2023 library](https://maayanlab.cloud/Enrichr/). Preserve archived labels separately. One historical coding symbol, H3-2, maps to H3-7 and appears among its previous symbols. No alias expansion or remote gene submission is used.
2. **Primary background.** Use mapped protein-coding genes with five or more total counts across the available 49 libraries and membership in at least one term. Five counts follows the notebook's row-sum rule. The full count matrix is a proxy because the tested gene universe and final design are missing. All 46 coding genes have a unique mapping, but 11 mapped symbols lack coverage in this library. Their absence from this snapshot says nothing about whether their functions are known.
3. **Sensitivity analyses.** Split the primary query by archived sign. In a separate comparison include all mapped coding genes meeting the count threshold even without term membership. The stricter comparison also requires the Stage 3 pooled threshold of at least one CPM in ten libraries. The whole-export analysis removes the protein-coding restriction from both query and background while retaining term coverage.
4. **Statistics.** For each term, count unique eligible members and calculate the upper hypergeometric tail including the observed number of hits. Expected hits equal query size times eligible term size divided by background size. Fold enrichment is observed divided by expected. Include all 5,407 terms, even zero-hit terms, in Benjamini-Hochberg adjustment separately within each analysis. Rank by increasing raw probability with GO ID as the tie breaker. The threshold is adjusted p below 0.05. Term probabilities and the original gene-level adjusted probabilities answer different questions.
5. **Limitations.** The 60-row export is truncated, the term collection differs from any undocumented historical version, and selection probability can vary with abundance and annotation coverage. No genome-wide ranked enrichment was attempted. An adjusted result above threshold leaves uncertainty and is not evidence that a process is absent.

## Local outputs

Open `outputs/biology/index.html` under a verified private run. Use the gene selector, library groups and expression units independently of the enrichment selector. An asterisk identifies one of the eight focus genes. All 60 exported rows and DNAAF1 are available. Click an overlapping gene to inspect its expression. The [reproduction guide](../REPRODUCIBILITY.md) describes the public reference files and synthetic mode.

| Files in `biology/` | Contents |
| --- | --- |
| `candidates.csv` and `background.csv` | Original and mapped labels, archived effects, coverage, expression and eligibility flags |
| `observations.csv` and `summary.csv` | Counts, CPM, effective-depth CPM and concentration by gene across the four overlapping Stage 3 views |
| `families.csv` and `focus_terms.csv` | Six test families and the two prespecified biological themes |
| `primary.csv`, `positive.csv`, `negative.csv`, `broader.csv`, `stricter.csv`, `all_export.csv` | Complete term rankings including zero-hit terms |

The largest share is the largest per-library value divided by the sum across the current view. The summary identifies the first CPM maximum on ties. No positive value means the share is undefined. Counts, CPM and median-ratio CPM are provided separately because library composition varies strongly across this archive.
