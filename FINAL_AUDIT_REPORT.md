# Final Project Audit

## Scope and scoring

This audit maps the 12 mandatory deliverables in the [original PRD](../f48f0304065f76b0032f0901a62b94bd.docx) to the current project artifacts. It distinguishes file availability from functional verification:

- **PASS**: the deliverable and its stated evidence were inspected and meet the PRD requirement. This does not imply a fresh end-to-end rerun unless explicitly stated.
- **PARTIAL**: an artifact or static/cached evidence exists, but a required runtime check, feature, or evidence item remains incomplete.
- **FAIL**: a mandatory deliverable is absent.
- **UNVERIFIED**: the evidence does not establish whether the requirement works. Individual gates may be unverified even when a broader deliverable is partial.

The compliance score uses equal weighting: PASS = 1, PARTIAL = 0.5, FAIL/UNVERIFIED = 0. The totals are 8 PASS, 3 PARTIAL, and 1 FAIL deliverable: **9.5 / 12 = 79.2%**. This score measures PRD deliverable coverage, not submission readiness; missing evidence and submission items are listed separately below.

## Stage 2 update: Excel Online correction verified; Power Query remains blocked

The verified alternative workbook was opened in the signed-in free Excel for
the web account. It was recalculated, downloaded, checked before replacement,
and saved as `excel/Fraud_Statistical_Analysis.xlsx`. The original canonical
workbook was backed up first; its pre-replacement SHA-256 matched the backup
(`4D7BDB61B4E89A8FA008482DD2EF72889A855A2F255BBB6B777D4F436BD2C5FF`).
The downloaded workbook and saved canonical file have matching SHA-256
`3F67D23C3A519D60E08C923B717764551BE9FD8835E1EACEA0CB407F713B9847`.
The downloaded package contains six worksheets, all 35 expected formula
cells, no cached formula-error cells, the existing `tblTxn` and `tblSegment`
tables, the Top50 chart, three data-validation rules, and three conditional-
formatting ranges. No Power Query or connection parts are embedded.

All 35 formulas in `Z_Test`, `Top50`, and `Notes` were evaluated live in Excel
Online without formula errors. The Z-test returned Z = 2.961332 and p =
0.003063. At B2 = 30, live KPIs were 417 flagged, 385 true positives, 32
false positives, 92.326% precision, 81.395% recall, and 42,729.30 captured
fraud loss. At B2 = 50, they were 395 flagged, 371 true positives, 24 false
positives, 93.924% precision, 78.436% recall, and 40,844.43 captured fraud
loss. The four required Top50 scenarios were tested: 50/All, 99/All,
50/BRS-10, and 100/BRS-01. The strict 99 case still displays 50 rows because
the workbook's display cap is 50; the single-segment output contains only
BRS-10 rows; the empty case displays the expected no-transactions message.
Threshold 50 and segment All were restored before saving.

The downloaded canonical workbook was uploaded from the local project folder
and reopened in Excel Online. OneDrive assigned the duplicate title
`Fraud_Statistical_Analysis 2.xlsx`; the reopened workbook retained B2 = 50,
B3 = All, the expected 50-threshold KPIs, Z = 2.961332, and p = 0.003063.

Power Query integration is still incomplete. In the signed-in Excel Online
UI, Data > More Options exposed `Refresh All` and `Queries & Connections`, but
no visible Get Data, New Query, or Edit Query controls. The Queries pane
showed 0 queries and the Connections pane showed 0 connections. Since there
were no queries, refresh behavior could not be tested. This documents the
limitation observed in this account/UI, not a universal product-plan claim.
The M scripts `excel/TransactionsScored.m` and `excel/SegmentProfile.m` remain
available and were not misrepresented as embedded connections.

## Stage 3 update: Python and SQL execution passed; Power BI remains incomplete

Both mandatory notebooks ran from fresh kernels in an isolated project copy
with no cell errors: `01_data_preparation.ipynb` completed 16/16 code cells
and `02_risk_scoring.ipynb` completed 34/34. The regenerated processed
datasets matched the existing outputs row-for-row. Threshold curves, scored
transactions, segment profiles, and holdout metrics matched; the largest
reported floating-point differences were 5.72e-14 for a model-comparison
Brier score and 2.22e-16 for development-model test predictions. Fraud-model
predictions matched exactly. Original project models and datasets were not overwritten. The executed
notebook copies and output transcripts are preserved in
`reports/reproducibility/stage3/`; no notebook cells were rerun in Stage 4.
Required Python screenshots have not been saved in `reports/screenshots/`.

The sample-compatible SQL scripts `00_schema_and_load.sql` and
`01_rolling_fraud_rate.sql` through `04_reporting_views.sql` all exited
successfully in the separate `fraud_stage3_validation` PostgreSQL database.
Fresh reconciliation returned 283,726 transactions, 473 fraud transactions,
and 58,591.39 total fraud loss. The expected tables, reporting views, and
indexes were present. Volume-spike output matched the existing 19-row export;
segment counts, fraud losses, and tiers matched, with risk-lift differences
no greater than 0.000046; peak-hour findings matched. The 30-day production
variant was not run against the two-day sample. The isolated validation
server has been stopped. Logs and fresh CSV exports are saved under
`reports/sql_results/stage3_*`; SQL screenshots have not been saved.

The Power BI report initially loaded with the expected threshold-0.50 KPIs.
Selecting the visible 0.00 threshold row changed the KPI cards, confirming
that the threshold slicer responds. The unsaved 0.00 session was closed using
Don't save. The saved canonical PBIX SHA-256
(`355B19811EB1E3AA324A293207B8E7485C4C208B2D6D5C29B4945ECD2F8D52DF`) still
matches its pre-run saved copy. Review-cost behavior, the 0.30/0.50 scenarios,
other pages, slicer synchronization, drill-through, and empty-result handling
remain unverified. No Power BI screenshots were saved.

## Executive findings

- The processed-data totals reconcile: **283,726 transactions**, **473 fraud transactions**, and **$58,591.39** observed fraud loss.
- At threshold **0.50**, the Python and Power BI validation exports and saved SQL reconciliation context agree with the live Excel Online formulas: **395 flagged**, **371 true positives**, **24 false positives**, **93.924% precision**, **78.436% recall**, and **$40,844.43** captured-loss estimate.
- Both required notebooks passed fresh-kernel execution in an isolated copy: 16/16 and 34/34 code cells completed without errors. Regenerated outputs matched existing processed data and key model/risk outputs; only negligible floating-point differences were found. Original models and datasets were not overwritten.
- All four saved model artifacts loaded. Scaling, clustering, and classifier inference passed on five existing rows in the pinned environment. No fitting or retraining was performed.
- All sample-compatible SQL scripts (00-04) executed successfully in a separate validation database. Fresh SQL reconciliation returned 283,726 transactions, 473 frauds, and 58,591.39 fraud loss; expected tables, views, and indexes were present. The 30-day production variant was not run on the two-day sample.
- The canonical Excel workbook now contains the downloaded and validated alternative workbook with threshold 0.50 restored. All 35 formula cells were live-checked in Excel Online; the downloaded package has no cached formula errors and preserves both table names, the chart, dropdowns, and conditional formatting. Power Query is still absent: the observed Excel Online UI showed 0 queries and 0 connections and no query-creation/edit controls.
- The requested Power BI PBIX and three-page PDF are present. The PDF was visually inspected; source inspection found 36 visuals and 28 declared DAX measures. Live slicer synchronization and drill-through behavior remain unverified.
- The final report source was corrected to reflect Stage 2/3 evidence, and its PDF was regenerated from that source. Structural PDF validation found **7 pages**, within the PRD's 6-10 page range.
- The screenshots directory contains the analytical plots and completed Excel Online evidence set (Z-test, four Top50 scenarios, threshold 30, and the zero-query/connection panes). Requested Stage 3 Python, SQL, and Power BI screenshots are not present.
- `README.md`, `requirements.txt`, and `.gitignore` were checked. A local Git repository and reviewed commits are prepared; the raw CSV, Parquet outputs, backups, duplicate exports, and machine-specific PBIP source trees are excluded. The common credential scan found only notebook `getpass` prompts, not embedded credentials. No GitHub remote URL or walkthrough recording/link is present.

## 12-deliverable audit

| PRD requirement | File location | Expected result | Actual result / evidence | Status | Required corrective action |
|---|---|---|---|---|---|
| **D1. Data preparation notebook** | [01_data_preparation.ipynb](./notebooks/01_data_preparation.ipynb); [data quality report](./reports/week1_data_quality_report.md) | Reproducible audit, cleaning, scaling/feature preparation, and model-ready outputs with required evidence. | Fresh-kernel run in an isolated project copy completed all 16/16 code cells without errors. Regenerated processed datasets matched existing outputs row-for-row; the original project data was not overwritten. Required screenshots are not in the project. | **PASS** | Capture the requested notebook execution and data-quality screenshots in `reports/screenshots/`. |
| **D2. Risk scoring notebook** | [02_risk_scoring.ipynb](./notebooks/02_risk_scoring.ipynb); [threshold curve](./data/processed/threshold_curve.csv) | Cross-validation/OOF scoring, threshold analysis, segment profile, and validation outputs. | Fresh-kernel run in the isolated copy completed all 34/34 code cells without errors. Threshold curves, scored transactions, segment profiles, and holdout metrics matched; maximum observed prediction difference was 2.22e-16 and fraud-model predictions matched exactly. Required screenshots are not in the project. | **PASS** | Capture the requested model-evaluation screenshots in `reports/screenshots/`. |
| **D3. Processed data and saved models** | [data/processed/](./data/processed/); [models/](./models/) | Required processed dataset and saved inference artifacts are present and usable. | Required paths exist. All four saved joblib artifacts loaded; scaler transform, segment prediction, and both classifier probability predictions succeeded on five existing rows. No training or project-data writes occurred. | **PASS** | None for artifact availability and inference smoke test. |
| **D4. Week 1 data-quality report** | [week1_data_quality_report.md](./reports/week1_data_quality_report.md) | Report the cleaning audit and reconciled dataset/fraud counts. | Report is present and consistent with the processed totals of 283,726 transactions and 473 frauds; the isolated fresh notebook run independently reproduced these totals. | **PASS** | None. |
| **D5. Six SQL scripts** | [sql/](./sql/) | Six usable SQL scripts for schema/load, fraud-rate, volume, peak-hour, reporting, and production-variant analysis. | The schema/load and sample-compatible analysis/view scripts 00-04 all executed successfully in an isolated PostgreSQL validation database. The production-oriented 30-day variant was intentionally not executed against the two-day sample because its input requirements are absent. | **PASS** | Capture SQL execution evidence. Test the 30-day variant only when the documented production table and history are available. |
| **D6. SQL result exports and findings memo** | [SQL results](./reports/sql_results/); [week 2 findings](./reports/week2_sql_findings.md) | Query outputs, reconciliation, findings, and execution-plan evidence are saved and internally consistent. | Fresh reconciliation matches the golden totals. Fresh volume-spike output matches the existing 19-row export; segment counts, fraud losses, and tiers match, with risk-lift differences <= 0.000046; peak-hour findings match. Execution log, query outputs, and schema inventory are saved under `reports/sql_results/stage3_*`. | **PASS** | Capture the required query-output, EXPLAIN, and manual segment-reconciliation screenshots in `reports/screenshots/`. |
| **D7. Excel Z-test and Top50 engine** | [canonical workbook](./excel/Fraud_Statistical_Analysis.xlsx); [Power Query setup aids](./excel/TransactionsScored.m), [SegmentProfile.m](./excel/SegmentProfile.m) | Embedded CSV Power Query connections; preserved `tblTxn`/`tblSegment`; working Z-test and dynamic Top50 scenarios at the required default threshold; screenshots. | Excel Online live-checked all 35 formula cells without formula errors. The downloaded workbook has no cached formula-error cells and preserves both tables, the chart, dropdowns, and conditional formatting. Threshold 30/50 values and all four Top50 scenarios passed; threshold 50/All was restored. The canonical file was replaced only after package validation and reopened in Excel Online, where its default KPIs and Z-test persisted. Queries and Connections panes each showed zero items; no query-creation/edit controls were visible. | **PARTIAL** | In an Excel environment that exposes Power Query creation/editing, embed and refresh both retained M queries into the existing tables, preserve table names, and capture successful refresh evidence. |
| **D8. Statistical findings memo** | [week 3 statistical findings](./reports/week3_statistical_findings.md) | Document the Z-test, confidence interval, effect size, and interpretation consistently with the analysis. | Memo is present; its Z-statistic, p-value, confidence interval, and effect size agree with the 17 live `Z_Test` formulas in Excel Online. | **PASS** | None. |
| **D9. Three-page Power BI dashboard and PDF** | [requested PBIX](./dashboard/Risk_Command_Dashboard.pbix); [dashboard PDF](./dashboard/Risk_Command_Dashboard.pdf); [threshold export](./powerbi/threshold_validation.csv) | Three report pages, dashboard PDF, consistent KPIs, 0.50/0.30 scenarios, and functioning slicers/drill-through. | PBIX and three-page PDF are present; PDF pages were visually inspected. Static source inspection found 36 visuals and 28 declared measures. The report initially loaded with expected 0.50 KPIs; selecting 0.00 changed the KPI cards. The unsaved 0.00 session was closed with Don't save. The on-disk canonical PBIX SHA-256 matches its pre-run saved copy. Default slicer selection, review-cost changes, other pages, synchronization, behavioral filtering, drill-through, empty-result handling, and required screenshots remain unverified. | **PARTIAL** | Reopen the saved PBIX, verify threshold 0.50 and review cost 5, then test 0.30, all pages, synchronization, segment filtering, drill-through, and empty results. Save only after restoring the required defaults and capture genuine screenshots. |
| **D10. Final report PDF (6-10 pages)** | [final report Markdown](./reports/final_report.md); [final report PDF](./reports/final_report.pdf) | Accurate report with summary, methods, weekly findings, threshold trade-offs, limitations, and next steps; 6-10 pages. | Corrected the stale workbook, notebook, SQL, and dashboard verification statements in the Markdown source and regenerated the PDF. Structural validation found **7 pages**. | **PASS** | None. |
| **D11. Recorded walkthrough, 7-10 minutes** | [walkthrough script](./reports/walkthrough_script.md); README | A 7-10 minute recording with a shareable link in README. | A script exists, but no recording, duration evidence, or link is present in the workspace/README. | **FAIL** | Record the walkthrough, confirm duration, upload/share it with the reviewer, and add its URL to README. |
| **D12. GitHub repository** | [README](./README.md); [requirements](./requirements.txt); [.gitignore](./.gitignore) | Actual repository with required documentation, appropriate large-file/secret exclusions, and a public or mentor-shared URL. | Local Git is initialized and the intended deliverables have been reviewed and committed. The 143.8 MiB raw CSV, Parquet outputs, backups, duplicate exports, and PBIP source trees containing machine-specific absolute paths are excluded. A common-pattern scan found only `getpass` prompts, not embedded credentials. No remote GitHub repository or shareable URL has been created. | **PARTIAL** | Create/publish the remote repository, verify the pushed content and visibility, and share its URL with the reviewer. |

## Required manual work and evidence

The `reports/screenshots/` folder contains the analytical plots listed here and the completed Excel Online evidence listed under Excel evidence. The Excel captures do not replace Python, SQL, or Power BI execution evidence. Save the remaining recommended screenshots in that folder:

### Execution evidence

- [ ] Save Python screenshots: `python_data_quality_audit.png`, `python_scaling_smote_pipeline.png`, and `python_model_evaluation.png`. Both notebooks have already completed fresh-kernel runs in an isolated copy; no original models or datasets were overwritten.
- [ ] Save SQL screenshots: `sql_rolling_fraud_rate.png`, `sql_volume_spike_results.png`, `sql_peak_fraud_hours.png`, `sql_explain_plan.png`, and `sql_manual_segment_reconciliation.png`. Applicable scripts already ran successfully in the isolated PostgreSQL validation database; the execution log and CSV results are saved in `reports/sql_results/`.
- [ ] For `sql/02b_volume_spike_30day_production.sql`, provide a transaction-grain `payments.transactions` table with `merchant_id` and calendar timestamp `txn_ts`, at least 45 days of complete daily history including yesterday, consistent timezone handling, and at least 14 active baseline days. Amount and fraud-label fields are not required.

### Excel evidence

- [x] Downloaded and validated the Excel Online workbook before replacing the canonical file. The previous canonical file is preserved in the verified Stage 2 backup; the canonical and downloaded file hashes match.
- [x] Live-checked all 35 formula cells across `Z_Test`, `Top50`, and `Notes`; no live formula errors. The downloaded workbook package has zero cached formula-error cells.
- [x] Verified Z = 2.961332 and p = 0.003063; tested thresholds 30 and 50 and all four Top50 scenarios; restored B2 = 50 and B3 = All.
- [x] Reopened the local canonical workbook in Excel Online. OneDrive named the uploaded duplicate `Fraud_Statistical_Analysis 2.xlsx`; B2 = 50, B3 = All, the expected threshold KPIs, Z-statistic, and p-value persisted.
- [x] Captured `excel_z_test_formulas.png`, `excel_top50_default_050.png`, `excel_top50_threshold_030.png`, `excel_top50_strict_099.png`, `excel_top50_segment_brs10.png`, `excel_top50_empty_brs01_threshold100.png`, `excel_online_queries_0.png`, and `excel_online_connections_0.png`.
- [ ] Power Query remains the Excel blocker. The observed Excel Online UI has 0 queries and 0 connections, exposes `Refresh All` but no visible Get Data/New Query/Edit Query controls, and has no existing query to refresh. In a compatible Excel environment, embed and refresh `TransactionsScored.m` and `SegmentProfile.m` without duplicating or renaming `tblTxn`/`tblSegment`.

### Power BI evidence

- [ ] Reopen the saved Power BI PBIX and verify threshold 0.50 and review cost 5. Then test threshold 0.30, all report pages, slicer synchronization, behavioural segment filtering, transaction drill-through, KPI calculations, and empty-result handling. The unsaved 0.00 session was closed without saving; no interaction beyond the observed 0.00 response is claimed as verified.
- [ ] Recommended screenshots: `powerbi_dashboard_threshold_050.png`, `powerbi_dashboard_threshold_030.png`, `powerbi_threshold_kpi_reconciliation.png`, `powerbi_measure_list_28.png`, and `powerbi_drillthrough_validation.png`.

### Submission evidence

- [ ] Record and share the 7-10 minute walkthrough; add the link to README.
- [ ] Create and populate the actual GitHub repository, excluding raw/oversized and duplicate exports; verify the staged content and share the repository URL.

## Submission readiness

**Not ready for final submission. Compliance: 79.2% (9.5/12 weighted points).** Both notebooks and the applicable SQL scripts passed fresh execution, and their outputs were reconciled. Required Python, SQL, and Power BI screenshots are still missing. Excel formulas, workbook save/reopen, and Excel screenshots are verified, but embedded Power Query connections remain outstanding. Power BI restoration to threshold 0.50 and review cost 5, page/slicer/drill-through/empty-result checks remain incomplete; the unsaved 0.00 session was closed without saving and the on-disk PBIX matches the pre-run copy. The walkthrough recording/link and shared GitHub repository URL remain outstanding.

## Latest Submission Update

GitHub: https://github.com/Poonam4385/Visa-Credit-Card-Fraud-Detection

Alternative execution evidence:
[Evidence Index](reports/verified_evidence/index.html)

- Executed Python notebooks and SQL logs are retained.
- Genuine existing outputs are exported as HTML evidence.
- Incorrect automated screenshots were removed.
- Original analytical plots and Excel evidence are retained.
- Power BI static evidence and dashboard files are included.
- Live Power BI interaction checks remain incomplete.
- Embedded Power Query connections remain incomplete.
- Walkthrough video remains outstanding unless supplied separately.
- Excluded datasets require regeneration or separate provision.
- Reviewer approval is required for alternative evidence.

This package is a partial-compliance submission, not a claim
that all mandatory requirements have been fulfilled.
