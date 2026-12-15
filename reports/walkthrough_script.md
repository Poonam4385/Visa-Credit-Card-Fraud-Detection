# Walkthrough presentation script (target: 8 minutes)

This is a ready-to-read script, not a recording or video link. It describes
verified project results and calls out dashboard interactions and Power Query
that still need validation.

## 0:00-0:45 | Introduction

"Hello. This project builds a credit-card fraud-risk analysis workflow, from
data preparation and model evaluation to SQL analysis, Excel review support,
and a Power BI dashboard. The business objective is to identify suspicious
transactions while making the alert workload and missed-fraud trade-offs
visible to investigators."

## 0:45-1:40 | Data preparation

"The source is the public Kaggle credit-card fraud dataset. The prepared
dataset contains 283,726 transactions, including 473 fraud cases, and the
observed fraud loss is 58,591 dollars and 39 cents. The source covers roughly
48 hours, so the time field is relative to the capture window rather than a
reliable calendar timestamp. The notebooks also check data quality, prepare
features, and create the analysis-ready outputs. The raw source and generated
Parquet files are not included in the GitHub package; the README explains how
to obtain the Kaggle input and regenerate those outputs."

## 1:40-2:40 | Machine-learning methodology

"The modeling workflow compares a logistic-regression baseline with
Histogram Gradient Boosting. Scaling and oversampling are fitted within the
training pipeline to avoid leaking validation data. The project uses
stratified validation and an independent holdout. Because fraud represents
about 0.17 percent of the cleaned data, precision-recall metrics are more
informative than accuracy alone. The reported independent holdout PR-AUC for
the selected model is 0.8038. This is retrospective evaluation, not evidence
of live fraud-prevention performance."

## 2:40-3:40 | SQL analytics

"PostgreSQL scripts analyze rolling fraud rates, unusual transaction-volume
spikes, peak relative hours, and reporting views. The isolated validation run
reconciled all 283,726 transactions, 473 frauds, and 58,591 dollars and
39 cents of loss. Elevated fraud rates were observed at relative hours 2, 3,
4, 7, and 11 after the documented multiple-testing correction. A volume spike
is an investigation signal, not proof of fraud. The sample is too short and
lacks merchant identifiers and calendar timestamps for the 30-day production
variant, so that variant was not run."

## 3:40-5:05 | Excel statistics and Top50 review engine

"The workbook provides a two-tailed amount Z-test and a dynamic Top50 review
list. The live Excel Online calculation returned a Z-statistic of 2.961332
and a p-value of 0.003063. At threshold 50 with all segments selected, the
validated workbook reports 395 flagged transactions: 371 true positives and
24 false positives. Precision is 93.924 percent, recall is 78.436 percent,
and captured fraud loss is 40,844 dollars and 43 cents. At threshold 30, the
workbook reports 417 flagged, 385 true positives, 32 false positives,
92.326 percent precision, 81.395 percent recall, and 42,729 dollars and
30 cents captured. The strict-threshold, single-segment, and empty-result
Top50 scenarios were also live-tested. Embedded Power Query connections are
not complete; the existing M scripts are retained, and the observed Excel
Online account did not expose query-creation controls."

## 5:05-6:35 | Power BI dashboard

"The project includes a three-page Power BI report and its PDF export. The
PDF shows the threshold trade-off between recall and false-positive rate, as
well as transaction volume and fraud rate by relative hour. Static source
inspection found 36 visuals and 28 declared DAX measures. The saved PBIX and
PDF are present in the submission folder. In the desktop session, the KPI
cards responded when threshold 0.00 was selected, but the unsaved session was
closed without saving. The saved report's expected 0.50 KPI values are
consistent with the validation exports, but the 0.30/0.50 slicer interaction,
review-cost changes, synchronized slicers, behavioral filtering, drill-through,
and empty-result handling still require interactive verification. I will not
present those interactions as passed."

## 6:35-7:35 | Findings and recommendation

"The central operational trade-off is alert volume versus fraud capture.
Threshold 0.30 captures more fraud loss in this validation but creates more
alerts. Threshold 0.50 is more selective and still captures 40,844 dollars
and 43 cents of fraud loss. Any operating threshold should be chosen with
investigator capacity, customer friction, and the cost of missed fraud in
mind. The Z-test indicates a difference in average transaction amounts, but
the small effect size and median comparison show why amount alone is not a
useful fraud rule."

## 7:35-8:00 | Limitations and close

"The results are based on a short, historical, anonymized dataset. The
analysis does not establish that an intervention prevents future losses.
Power Query integration, the remaining Power BI interaction checks, required
execution screenshots, and the recorded walkthrough are still outstanding.
The next step is to finish those validations and then conduct operational
testing with appropriate production data before deployment. Thank you."
