
# Week 3 — Statistical Analysis and Risk Engine

## Golden Numbers

Total transactions: 283726
Fraud transactions: 473
Total fraud loss: 58591.39 currency units

## Statistical Hypothesis

H0: Mean fraudulent and legitimate transaction amounts are equal.

H1: Mean fraudulent and legitimate transaction amounts differ.

Significance level: 0.05

## Statistical Results

           Metric      Value
 Legitimate_Count     283253
      Fraud_Count        473
  Legitimate_Mean  88.413575
       Fraud_Mean  123.87186
Legitimate_Median       22.0
     Fraud_Median       9.82
  Mean_Difference  35.458286
   Standard_Error  11.973762
      Z_Statistic   2.961332
       Critical_Z   1.959964
          P_Value   0.003063
         CI_Lower  11.990144
         CI_Upper  58.926428
          Cohen_D   0.141609
         Decision  Reject H0

## Threshold Trade-off

 threshold  flagged  tp  fp  fn     tn  precision   recall      fpr  prevented_loss  missed_loss
       0.3      417 385  32  88 283221   0.923261 0.813953 0.000113        42729.30     15862.09
       0.5      395 371  24 102 283229   0.939241 0.784355 0.000085        40844.43     17746.96
       0.7      372 358  14 115 283239   0.962366 0.756871 0.000049        39008.01     19583.38

## Advanced Excel Features

- Dynamic LET and FILTER functions
- HSTACK and CHOOSECOLS
- SORTBY and TAKE
- XLOOKUP segment enrichment
- Interactive threshold input
- Segment selection
- Conditional risk formatting
- Portfolio risk KPI panel

## Interpretation

Fraudulent transactions have a higher sample mean amount than legitimate
transactions ($123.87 versus $88.41), a difference of $35.46. The 95% confidence
interval for the fraud-minus-legitimate mean difference is $11.99 to $58.93.
The two-tailed Z statistic is 2.961 and the p-value is 0.00306, below the 0.05
significance level, so the null hypothesis of equal means is rejected. This
shows evidence of a difference in average amounts, not that amount alone is a
reliable fraud rule.

The medians point in the opposite direction: $9.82 for fraud and $22.00 for
legitimate transactions. A relatively small number of large fraudulent charges
pulls the fraud mean upward, while the typical fraudulent transaction in this
sample is smaller. Cohen's d is 0.142, a small standardized effect despite the
statistical significance. A practical review policy should combine amount with
risk score and behavioural context rather than apply one amount cutoff.

## Analyst Commentary

The following operational scenarios are cross-checked against the scored
transaction data and the dashboard validation export. A threshold of 0.30
flags 417 transactions, captures 385 of 473 frauds (81.40% recall), and has
92.33% precision. It captures $42,729.30 of the $58,591.39 observed fraud loss.
At 0.50, the queue falls to 395 transactions and precision rises to 93.92%,
but recall falls to 78.44% and captured loss to $40,844.43. At 0.70, precision
rises further to 96.24%, while recall falls to 75.69% and captured loss to
$39,008.01.

| Probability threshold | Alerts | True positives | False positives | Precision | Recall | Fraud loss captured |
|---:|---:|---:|---:|---:|---:|---:|
| 0.30 | 417 | 385 | 32 | 92.33% | 81.40% | $42,729.30 |
| 0.50 | 395 | 371 | 24 | 93.92% | 78.44% | $40,844.43 |
| 0.70 | 372 | 358 | 14 | 96.24% | 75.69% | $39,008.01 |

As an initial operating point, 0.30 favours fraud capture; 0.50 or 0.70 may be
preferable when analyst capacity is tighter. This is a trade-off, not a
universal optimum. The validation assumes a $5 review cost per false positive
for net-benefit calculations and does not model customer friction or
intervention effectiveness.

The scored CSV and exported statistical/threshold cross-checks reproduce the
figures above. The saved workbook still contains cached `#NAME?` results in
dynamic-array cells on `Top50` and `Z_Test`; therefore, these calculations
should be recalculated and visually confirmed in a licensed Excel 365/2024
instance before the workbook is treated as a passed live demonstration.
