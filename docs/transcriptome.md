# Stage 3 · RNA-seq quality and expression structure

**The strongest pooled pattern tracks library composition.** The proportion of counts assigned to each library's ten most abundant genes correlated strongly with the first principal component (Spearman rho 0.919). The corresponding association with total counts was much smaller (rho 0.255). The available evidence does not identify the cause of this pattern or establish a WGD effect.

This is an exploratory reanalysis of the archived count matrix. All 49 libraries remain in the pooled analysis. No WGD labels were imputed and no libraries were rejected.

## Sample reconciliation

Five count keys match RNA-marked workbook IDs directly after removing the common file wrappers. Eighteen more are candidates after normalising a terminal `_1pre` to `_1`. The suffix may carry sampling information, so these remain candidate links. Twenty-six count keys have no workbook match. Fourteen workbook records have no count key under these rules. DNA and RNA prefixes were kept separate.

The 25 verified training columns and 23 workbook candidates overlap in 19 libraries. Six occur only in the training set of these two collections, four only in the workbook candidate set and 20 in neither. The nine definite calls in the RNA-marked workbook rows all fall within the overlap, including four that require a suffix match. The 19-library intersection cannot resolve the original 18 versus 20 discrepancy.

## Results across the four views

The following measurements were obtained locally on 18 December 2026. Each row is a separate fit. The views share samples and cannot be treated as independent validation cohorts.

| Libraries | n | Genes retained | PC1 | PC2 | Median pairwise r | Review flags* |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| All counts | 49 | 15,584 | 46.8% | 6.1% | 0.843 | 15 |
| Training matrix columns | 25 | 15,632 | 44.8% | 8.0% | 0.834 | 8 |
| Workbook candidates | 23 | 15,611 | 18.2% | 11.0% | 0.856 | 3 |
| Overlap | 19 | 15,771 | 20.1% | 12.4% | 0.851 | 2 |

*Counts refer to distinct libraries with at least one flag. The same library may appear in several views.*

### Why pooled flags need context

The 11 PR libraries had a median of 196.4 million assigned counts, compared with 32.7 million for the 38 WTSI libraries. All 11 PR libraries triggered a pooled review flag. These groups come from header prefixes. They do not confirm batch, treatment, patient independence or sample type. Filtering all flagged libraries would eliminate one entire header family.

The most concentrated library had 229.9 million counts but only 13,840 detected genes. Its ten largest contributors accounted for 90.9% of counts. Its median correlation with the other libraries was 0.571. This is a priority for checking counting provenance and library composition. The counts alone cannot establish whether technical or biological factors explain it.

The library corresponding by suffix to the historical notebook's outlier note did not trigger any of the four screens in any view. The original notebook used different preprocessing and a different or unresolved sample set. This check neither confirms nor overturns the historical exclusion.

### Sensitivity to normalisation and gene selection

| View | PC1 with median ratios | Distance rho with median ratios | PC1 with top 500 genes | Distance rho with top 500 |
| --- | ---: | ---: | ---: | ---: |
| All | 22.1% | 0.714 | 18.6% | 0.655 |
| Training | 28.2% | 0.940 | 21.5% | 0.742 |
| Workbook | 15.5% | 0.973 | 15.7% | 0.587 |
| Overlap | 17.3% | 0.969 | 18.4% | 0.623 |

Distance rho compares the ranks of all pairwise Euclidean distances in the two-dimensional PCA projection with those in the corresponding primary fit. It is invariant to component sign. In the pooled view the absolute correlation between PC1 and concentration fell from 0.919 to 0.696 with median ratios. The workbook and overlap views were more stable under this change of normalisation than under restriction to the most variable genes. Variance shares have different denominators across fits.

## Methods and interpretation

1. Count each gene with a positive raw count as detected. Compute depth and the top-ten share before filtering. Use the verified training matrix only to identify columns. All expression analyses start with the full raw gene matrix.
2. Within each view retain genes reaching one count per million (CPM) in at least 20% of libraries, rounded up, with a minimum of two. Apply log2(1 + CPM). The historical total-count filter remains a separate Stage 2 diagnostic.
3. Centre genes across libraries without variance scaling. Diagonalise the sample Gram matrix. Report variance fractions relative to total nonnegative eigenvalue mass. Orient each axis so its largest absolute score is positive. Signs are arbitrary. Correlate PC1 with QC metrics using Spearman ranks. The header-family fraction is between-family sum of squares divided by total PC1 sum of squares.
4. For median ratios, start with genes positive in every library of the view. Take the median log count relative to each gene's mean log count. Centre the offsets, exponentiate and multiply by geometric mean library depth. Substitute this effective depth in the CPM formula using the original filter. Separately refit primary PCA on the 500 highest-variance filtered genes. These procedures are independent checks of the analysis choices.
5. Compute Pearson correlations across filtered log expression and use average linkage on one minus correlation. Compute each library's median correlation excluding its diagonal. The dendrogram is descriptive. No cluster cut or significance test was imposed.
6. Flag absolute log2-depth deviations above three scaled median absolute deviations, low detection or low median similarity below minus three, and high top-ten share above three. R's MAD consistency factor is 1.4826. A zero MAD disables that rule. All scores are relative to the current view.

These choices are new for Stage 3. The thresholds are review heuristics. No differential-expression tests, pathway claims or predictive models are supported by this screen alone.

## Inspect the evidence

Open `transcriptome/index.html` locally from the relevant output folder. Select a view, then a library or heatmap cell. The PCA selector changes only the left plot. Filtered PC1 remains the reference for the composition plot, which can also show depth. Heatmap colours rescale per view.

- `sample_crosswalk.csv` preserves original workbook IDs, count keys, candidate status and archived calls. Display IDs follow input column order.
- `cohorts.csv` contains exact summary statistics for each fit. Missing values indicate unavailable checks, such as the family fraction for a single family.
- Each view includes `qc.csv` with component scores, flags, metrics and leaf order, `genes.csv` with retained features and variances, and `spectrum.csv` with primary and variable-gene variance fractions.
- `correlation.csv` and `merges.csv` record the heatmap and dendrogram. Negative node indices refer to one-based rows of the view's QC table. Positive indices refer to earlier merge rows.

All private outputs, including the display-ID explorer, remain local. The synthetic explorer uses a separate fictional panel and is suitable for demonstrating the controls.
