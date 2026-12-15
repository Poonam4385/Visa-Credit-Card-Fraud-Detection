# Predictive Fraud Analytics and Behavioural Risk Segmentation

## Executive summary

This capstone builds a fraud analytics workflow over the ULB credit-card
transaction sample. After removing duplicate records, the analysis contains
283,726 transactions, 473 confirmed fraud transactions, and 58,591.39 in
observed fraud loss. The fraud prevalence is 0.1667%, so evaluation emphasizes
precision-recall performance and threshold trade-offs rather than accuracy.

The reported model comparison favours Histogram Gradient Boosting over
Logistic Regression. On the independent holdout, Histogram Gradient Boosting
achieves PR-AUC 0.8038, precision 0.8132 and recall 0.7789 at the reported
0.11 probability threshold. Threshold validation at 0.30, 0.50 and 0.70
illustrates the operational trade-off between queue size, precision, recall and
fraud loss captured. A 0.30 probability threshold is a reasonable provisional
operating point when fraud capture is prioritized: it flags 417 transactions,
captures 385 frauds, and captures 42,729.30 of observed fraud loss. It is not a
universal optimum; review capacity, customer friction and intervention
effectiveness need operational input.

The SQL work identifies relative hours with elevated fraud rates, rolling
segment-hour patterns and volume anomalies. The amount Z-test rejects equal
fraudulent and legitimate means, but the small Cohen's d and the lower fraud
median show that mean differences should not be turned into a single amount
rule.

The project has substantial analytical and dashboard artifacts, but the
release is not yet complete. Excel Online live-checked all 35 formula cells
without formula errors, and the downloaded canonical workbook has no cached
formula-error cells; embedded Power Query connections remain incomplete.
Both notebooks and the sample-compatible SQL scripts passed isolated
Stage 3 execution. The three-page dashboard PDF is saved under `dashboard/`,
but required Power BI interactions and Python, SQL, and Power BI screenshots
remain release gates. The final walkthrough recording and shared GitHub URL
have not been created.

## 1. Data preparation and modelling

The raw dataset contains 284,807 rows and 492 fraud labels. The preparation
report records 1,081 duplicate rows removed, leaving 283,726 transactions and
473 frauds. The final fraud rate is 0.1667%. The project creates cyclical time
features and 20 behavioural risk segments, and stores processed data and model
artifacts under `data/processed/` and `models/`.

The documented workflow uses a training-only RobustScaler and SMOTE within
model pipelines, stratified cross-validation, an independent holdout, and
permutation feature importance. In the reported model comparison, Histogram
Gradient Boosting has PR-AUC 0.8576 and ROC-AUC 0.9802; Logistic Regression
has PR-AUC 0.7544 and ROC-AUC 0.9781. Independent holdout metrics for Histogram
Gradient Boosting are PR-AUC 0.8038, ROC-AUC 0.9745, precision 0.8132, recall
0.7789, and 17 false positives at the reported threshold.

The reconciliation totals used across Python, SQL, Excel and BI are:

| Measure | Value |
|---|---:|
| Clean transactions | 283,726 |
| Fraud transactions | 473 |
| Legitimate transactions | 283,253 |
| Observed fraud loss | 58,591.39 |
| Fraud prevalence | 0.1667% |

These totals match the processed-data golden numbers and threshold validation
exports. Both required notebooks completed fresh-kernel Restart-and-Run-All
validation in an isolated project copy: 16/16 and 34/34 code cells completed
without errors. Regenerated processed datasets matched row-for-row; model
outputs differed only by negligible floating-point amounts. All four saved
joblib artifacts loaded successfully; the scaler, segmenter and both
classifiers passed a five-row inference smoke test. Original models and
datasets were not overwritten, and no model was retrained.

## 2. SQL risk analysis

The six PostgreSQL scripts implement schema loading, rolling three-hour fraud
rates, volume-spike detection, peak-hour significance analysis, and reporting
views. Sample-compatible scripts 00-04 executed successfully in a separate
validation database. Reconciliation returned 283,726 transactions, 473 frauds,
and 58,591.39 total fraud loss; the expected tables, views, and indexes were
present. Fresh volume-spike, segment, and peak-hour outputs matched the saved
findings. The 30-day production variant was not run against the two-day
sample. The findings memo reports 19 volume spikes and hours 2, 3, 4, 7 and
11 as elevated after Bonferroni correction.

The most concentrated three-hour segment windows in the reported results are
BRS-10 at hour index 11 (42 frauds of 101 transactions; 41.58%), BRS-07 at
hour index 3 (13 of 103; 12.62%), and BRS-20 at hour index 25 (3 of 131;
2.29%). The windows are short and should not be interpreted as stable
segment-level forecasts. Hour 2 has the highest reported fraud rate (1.451%),
while hour 11 has the largest reported hourly fraud loss (6,570.73), showing
why rate and loss rankings answer different operational questions.

Most flagged volume spikes occur in Low-tier segments and have no fraud in
the flagged hour. The alerts are prompts for investigation, not evidence that
the volume anomaly itself is fraudulent. The sample covers about 48 hours,
uses relative capture time rather than calendar timestamps, and has no
merchant identifiers. The 30-day production variant is consequently
illustrative and cannot be fully validated against this sample.

## 3. Statistical analysis

The two-tailed two-sample Z-test compares the mean transaction amount for
legitimate and fraudulent transactions. The groups are large enough for a
normal approximation to the sampling distribution of the means; an
unpooled, Welch-style standard error is used.

| Measure | Legitimate | Fraud |
|---|---:|---:|
| Sample size | 283,253 | 473 |
| Mean amount | 88.4136 | 123.8719 |
| Median amount | 22.00 | 9.82 |
| Sample standard deviation | 250.3790 | 260.2110 |

The fraud-minus-legitimate mean difference is 35.4583, with standard error
11.9738, Z = 2.9613, two-tailed p = 0.003063, and a 95% confidence interval
from 11.9901 to 58.9264. At alpha 0.05, the null hypothesis of equal means is
rejected. Cohen's d is 0.1416, a small standardized effect. The fraudulent
median is below the legitimate median despite the higher fraud mean, consistent
with a right-skewed fraud-amount distribution in which a smaller number of
large charges lift the mean. Amount should therefore be considered alongside
risk score and behavioural features, not used as a single fraud cutoff.

## 4. Threshold operating scenarios

The following counts and loss values are from the scored transaction
validation exports:

| Probability threshold | Alerts | True positives | False positives | Precision | Recall | Loss captured | Loss missed |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 0.30 | 417 | 385 | 32 | 92.33% | 81.40% | 42,729.30 | 15,862.09 |
| 0.50 | 395 | 371 | 24 | 93.92% | 78.44% | 40,844.43 | 17,746.96 |
| 0.70 | 372 | 358 | 14 | 96.24% | 75.69% | 39,008.01 | 19,583.38 |

Lowering the threshold from 0.50 to 0.30 adds 22 alerts, including 14
additional true positives and eight additional false positives, and captures
an additional 1,884.87 in observed fraud loss. Raising it to 0.70 reduces the
queue and false positives but also misses more fraud. The project validation
assumes a review cost of 5 per false positive in its net-benefit calculation;
it does not account for customer friction, false-decline costs, or the causal
effectiveness of interventions. Operations should set the final threshold
after confirming those costs and analyst capacity.

## 5. Dashboard and communication

The Power BI project source has three pages: Executive Overview, Behavioural
Risk Segmentation, and Transaction Drill-through. Static source inspection
counts 36 visuals and 28 declared DAX measures. The three-page PDF is saved as
`dashboard/Risk_Command_Dashboard.pdf`; its first page displays the threshold
trade-off and relative-hour charts. The threshold validation CSV reconciles
the 0.30, 0.50 and 0.70 scenarios with the scored transaction metrics. The
PDF is static evidence: slicer synchronization and actual drill-through
behavior remain unverified. The desktop report initially displayed the
expected 0.50 KPIs, and selecting 0.00 changed the KPI cards. That unsaved
session was closed without saving; the on-disk PBIX still matches its pre-run
copy. Other threshold, review-cost, page, slicer, segment, drill-through, and
empty-result interactions were not fully verified. The recommended
operating discussion is to present 0.30 as a fraud-capture-oriented scenario
and show 0.50/0.70 as lower-volume alternatives.

## 6. Limitations and completion gates

- The dataset represents roughly 48 hours; relative hour values are not
  calendar-time guarantees.
- Behavioural segments are model-derived groups, not merchant or customer
  identities.
- Prevented-loss values are retrospective sums of fraud amounts above a
  threshold, not measured intervention impact.
- Threshold recommendations depend on review cost, customer impact and
  available analyst capacity.
- The canonical Excel workbook preserves `tblTxn` and `tblSegment`; all 35
  formulas were live-checked in Excel Online, and its downloaded package has
  no cached formula-error cells. The Z-test returned Z = 2.961332 and
  p = 0.003063. Thresholds 30 and 50 and all four required Top50 scenarios
  were tested. Power Query remains incomplete because the observed Excel
  Online account exposed no query-creation/edit controls; both M scripts are
  retained as templates whose `ProjectRoot` value must be set locally.
- Existing screenshots include analytical plots and Excel Online evidence.
  Mandatory Python, SQL, and Power BI execution screenshots are still missing.
- The requested PBIX and three-page dashboard PDF are present. Required
  interactive Power BI checks, the 7-10 minute walkthrough recording/link,
  and a shared GitHub repository URL remain outstanding. Local repository
  packaging excludes raw data, generated Parquet files, backups, duplicate
  exports, and machine-specific PBIP source trees.

This report summarizes the available project artifacts and cross-check
exports. It does not claim that the outstanding release gates above have
passed.
