# Fraud Risk Analytics

Visa Payments Risk & Fraud Analytics capstone project. The project cleans and
scores credit-card transactions, performs SQL risk analysis, develops an Excel
review engine, and provides a Power BI dashboard project.

## Project map

- `notebooks/01_data_preparation.ipynb` - data audit, cleaning, segmentation,
  feature preparation and model-ready outputs.
- `notebooks/02_risk_scoring.ipynb` - risk scoring, validation and exports.
- `data/processed/` and `models/` - processed datasets, metrics and saved models.
- `sql/` - PostgreSQL schema/load and five analysis/view scripts.
- `reports/sql_results/` - query outputs, reconciliation and execution plan.
- `excel/Fraud_Statistical_Analysis.xlsx` - statistical analysis and Top50 review
  engine.
- `dashboard/Risk_Command_Dashboard.pbix` and
  `dashboard/Risk_Command_Dashboard.pdf` - the saved Power BI deliverables.
- `powerbi/` - threshold validation exports and analytical inputs. The local
  PBIP source trees are excluded from GitHub preparation because their
  `File.Contents` paths are machine-specific; the PBIX/PDF remain included.
- `reports/` - weekly findings, validation and visual evidence.
- [FINAL_AUDIT_REPORT.md](FINAL_AUDIT_REPORT.md) - evidence-based status of all
  12 PRD deliverables, blockers and remaining submission tasks.

## Run the project

### Python

Use Python 3.12 (recommended; dependencies are pinned in `requirements.txt`).
From the project root:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
jupyter notebook
```

Run the notebooks in order with **Restart Kernel and Run All**. The notebooks
download the public Kaggle dataset `mlg-ulb/creditcardfraud`; the download cells
need network access. The expected reconciliation totals are 283,726 cleaned
transactions, 473 fraud transactions and 58,591.39 in observed fraud loss.
The 143.84 MiB raw CSV and generated Parquet files are excluded from Git.
Download the source through the notebook's KaggleHub flow and rerun the
notebooks to recreate those generated files. The processed scored CSV and
split-ID CSV are retained for downstream analysis.

### PostgreSQL

Run from the project root against a PostgreSQL database:

```powershell
psql -d fraud_risk -f sql/00_schema_and_load.sql
psql -d fraud_risk -f sql/01_rolling_fraud_rate.sql
psql -d fraud_risk -f sql/02_volume_spike_detection.sql
psql -d fraud_risk -f sql/03_peak_fraud_hours.sql
psql -d fraud_risk -f sql/04_reporting_views.sql
```

`02b_volume_spike_30day_production.sql` is a production-oriented variant. The
provided sample spans about 48 hours and has no merchant IDs or real timestamps,
so its 30-day production assumptions cannot be tested on this dataset. The
variant expects a transaction-grain `payments.transactions` table with
`merchant_id` and a calendar timestamp column named `txn_ts`. Supply at least
45 days of complete daily history, including yesterday, with timestamps
normalized to a consistent time zone. The query groups transactions by
merchant and date, uses the preceding 30 days as its baseline, requires at
least 14 active baseline days, and evaluates yesterday's volume. It does not
use amount or fraud-label columns. Query exports and SQL findings are in
`reports/sql_results/` and `reports/week2_sql_findings.md`.

Do not run the production variant against the sample schema. Run it only after
the production table and required history are available:

```powershell
psql -d production_db -f sql/02b_volume_spike_30day_production.sql
```

### Excel

The canonical workbook is `excel/Fraud_Statistical_Analysis.xlsx`. Its
transaction and segment tables are named `tblTxn` and `tblSegment`; the
intended CSV sources are `data/processed/transactions_scored.csv` and
`data/processed/segment_profile.csv`.

**Stage 2 live verification:** the alternative workbook was opened in the
signed-in free Excel for the web account, recalculated, downloaded, checked,
and saved as the canonical workbook. Its six sheets, dynamic formulas,
dropdown validation, chart, conditional formatting, and both table names were
preserved. All 35 formula cells on `Z_Test`, `Top50`, and `Notes` evaluated
without live formula errors. The downloaded workbook package contains no
cached formula-error cells. The Z-test returns Z = 2.961332 and p = 0.003063.

At B2 = 30, the live Top50 KPIs are 417 flagged, 385 true positives, 32 false
positives, 92.326% precision, 81.395% recall, and 42,729.30 captured fraud
loss. At the restored default B2 = 50 and B3 = All, they are 395 flagged,
371 true positives, 24 false positives, 93.924% precision, 78.436% recall,
and 40,844.43 captured fraud loss. The four live Top50 scenarios were tested:
default 50/All, strict 99/All, 50/BRS-10, and empty 100/BRS-01. The 50-row
display cap means both default and strict cases show 50 rows. The single-
segment case showed only BRS-10 transactions; the empty case displayed the
expected no-transactions message.

**Power Query remains incomplete.** In this signed-in Excel Online session,
the Data ribbon exposed `Refresh All` and `Queries & Connections`, but no
visible Get Data, New Query, or Edit Query controls. The pane showed 0 queries
and 0 connections, so a refresh could not be tested. The observed UI does not
permit completing the required query creation/editing; this is not a claim
about every Microsoft 365 plan or account. The existing
`excel/TransactionsScored.m` and `excel/SegmentProfile.m` scripts are retained
as setup templates, not embedded connections. Before importing them into
Power Query, set each template's `ProjectRoot` value to the local project path.
D7 remains PARTIAL until both queries are created and refreshed in an Excel
environment that exposes those controls.

Excel Online evidence is saved in `reports/screenshots/`: `excel_z_test_formulas.png`,
`excel_top50_default_050.png`, `excel_top50_threshold_030.png`,
`excel_top50_strict_099.png`, `excel_top50_segment_brs10.png`,
`excel_top50_empty_brs01_threshold100.png`, `excel_online_queries_0.png`,
and `excel_online_connections_0.png`. See `FINAL_AUDIT_REPORT.md` for the
remaining submission gates.

### Power BI

The saved deliverables are `dashboard/Risk_Command_Dashboard.pbix` and
`dashboard/Risk_Command_Dashboard.pdf`. The three-page PDF was visually
inspected; its first page shows the threshold trade-off and relative-hour
charts. Static PBIP inspection found 36 visuals and 28 declared DAX measures.
The local PBIP source trees are not included in GitHub preparation because
their file-source definitions contain machine-specific absolute paths; use the
saved PBIX/PDF deliverables unless those sources are made portable.

The saved PBIX was not modified during Stage 4. Its on-disk SHA-256 matches
the pre-run saved copy. In the desktop session, selecting threshold 0.00
changed KPI cards, then the unsaved report was closed with **Don't save**.
The saved report's KPI values are consistent with threshold 0.50, but the
current default slicer selection was not re-verified after closing. Review-cost
changes, other-page interactions, synchronized slicers, drill-through, and
empty-result handling remain unverified. No Stage 4 Power BI screenshots were
captured.

## Findings

- The cleaned dataset contains 283,726 transactions, including 473 frauds
  (0.1667%); total observed fraud loss is 58,591.39.
- Histogram Gradient Boosting led the model comparison (PR-AUC 0.8576 versus
  0.7544 for Logistic Regression); independent holdout PR-AUC was 0.8038.
- The SQL analysis found elevated fraud rates at relative hours 2, 3, 4, 7 and
  11 after Bonferroni correction. Volume spikes are investigation signals, not
  proof of fraud.
- The two-tailed amount Z-test gives Z = 2.961, p = 0.00306 and a 95% confidence
  interval of 11.99 to 58.93 for the fraud-minus-legitimate mean difference.
  Cohen's d is 0.142; medians are 9.82 for fraud and 22.00 for legitimate
  transactions.
- At probability threshold 0.30, the validation flags 417 transactions, with
  92.33% precision, 81.40% recall and 42,729.30 of fraud loss captured. This is
  a provisional operating point, not a universal optimum; the review-cost
  assumption and customer impact should be confirmed with operations.

## Stage 3 reproducibility and Stage 4 evidence status

Both mandatory notebooks ran from fresh kernels in an isolated copy with no
cell errors: 16/16 code cells for data preparation and 34/34 for risk scoring.
Regenerated processed datasets matched row-for-row; model and threshold
outputs matched with only negligible floating-point differences. Original
models and datasets were not overwritten. The executed notebook copies and
transcripts extracted from their embedded outputs are preserved under
`reports/reproducibility/stage3/`; no cells were rerun in Stage 4.

Sample-compatible SQL scripts 00-04 passed in a separate PostgreSQL
validation database. Reconciliation returned 283,726 transactions, 473
frauds, and 58,591.39 total fraud loss; expected schema objects and analytical
results matched. Logs and fresh CSV exports are in `reports/sql_results/`.
The 30-day production variant was intentionally not run against the two-day
sample. The extracted notebook transcripts and SQL logs are execution
evidence, not screenshots.

The project has 18 existing screenshots, including analytical plots and the
Excel Online evidence set. Mandatory Python, SQL, and Power BI screenshots
remain missing. Excel's live formula and threshold tests are complete, but
embedded Power Query remains incomplete because no query authoring controls
were available in the observed Excel Online account.

For Power BI, the unsaved threshold-0.00 desktop session was closed without
saving. The saved canonical PBIX SHA-256 is
`355B19811EB1E3AA324A293207B8E7485C4C208B2D6D5C29B4945ECD2F8D52DF`, matching
the pre-run saved copy. The initial 0.50 KPI display and response to selecting
0.00 were observed, but threshold 0.30/0.50, review cost 5/alternative cost,
other pages, synchronized slicers, segment filtering, drill-through, and
empty-result handling were not fully verified. No changes were saved and the
dashboard PDF was not regenerated.

Repository packaging excludes the 143.84 MiB raw CSV, generated Parquet
files, backups, duplicate exports, and local PBIP source trees that contain
machine-specific absolute paths. The original Kaggle source and notebook
regeneration steps are documented above. A local Git history is prepared;
there is no remote GitHub repository or shareable URL yet.

## Submission status

The project is not yet ready for final submission. Remaining mandatory work: capture genuine Python, SQL, and Power BI screenshots;
finish Power BI interaction verification at threshold 0.50 and review cost 5;
create/refresh the two Excel Power Query connections in a compatible Excel
environment; record and share the 7-10 minute walkthrough; and publish the
reviewed local Git history to a GitHub repository. The final report PDF is
regenerated from corrected Markdown and has seven pages. The 30-day production
SQL variant remains conditional on access to its documented production inputs.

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

[Final submission status](SUBMISSION_STATUS.md)

## Recorded Walkthrough
https://go.screenpal.com/watch/cOloDXnaCeO

[Final Verification](SUBMISSION_STATUS.md)

## Latest Excel Power Query Update

- Two embedded Power Queries created successfully.
- Two connections verified.
- 283726 transactions and 20 segments refreshed.
- Statistical workbook: excel/Fraud_Statistical_Analysis.xlsx
- Power Query workbook: excel/Fraud_PowerQuery_Test.xlsx
- Single-workbook integration remains limited by Excel version compatibility.
- Reviewer acceptance of separate workbooks is required.

