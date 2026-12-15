
# Week 2: Advanced SQL Risk Analysis

## 1. Golden Numbers

Total transactions: 283726
Fraud transactions: 473
Total fraud loss: 58591.39

## 2. Top Three High-Risk Segments

risk_segment  hour_index  hour_of_day  txn_count  fraud_count  hourly_fraud_rate  txn_3h  fraud_3h  rolling_3h_fraud_rate  rolling_3h_avg_of_rates  fraud_loss_3h  rn
      BRS-10          11           11         68           33           0.485294   101.0      42.0               0.415842                 0.316527        3904.54   1
      BRS-07           3            3         29            2           0.068966   103.0      13.0               0.126214                 0.134100          13.00   1
      BRS-20          25            1         26            2           0.076923   131.0       3.0               0.022901                 0.030146         591.98   1

## 3. Weighted vs Unweighted Rolling Rate

risk_segment  hour_index  hour_of_day  txn_count  fraud_count  hourly_fraud_rate  txn_3h  fraud_3h  rolling_3h_fraud_rate  rolling_3h_avg_of_rates  fraud_loss_3h  difference
      BRS-10          29            5          1            0                0.0    19.0      17.0               0.894737                 0.644444         600.21    0.250293

RANGE windows preserve the actual three-hour time interval.
ROWS windows count observations rather than elapsed hours.
Weighted rates account for differences in transaction volumes.

## 4. Volume Spike Detection

Total spikes: 19

risk_segment  hour_index  hour_of_day  txn_count  fraud_count  baseline_avg  spike_ratio  pct_change  history_hours  same_hour_prev_day risk_tier                 spike_type
      BRS-18          24            0        933            0         30.08        31.01     3001.39             24                21.0       Low    Spike vs both baselines
      BRS-11          24            0        462            0         26.33        17.54     1654.43             24                20.0       Low    Spike vs both baselines
      BRS-11          31            7        917            0        107.75         8.51      751.04             24                 8.0       Low    Spike vs both baselines
      BRS-11          33            9       1108            0        173.58         6.38      538.31             24                27.0       Low    Spike vs both baselines
      BRS-18          33            9       1197            0        196.71         6.09      508.52             24                44.0       Low    Spike vs both baselines
      BRS-11          25            1        269            0         44.75         6.01      501.12             24                 5.0       Low    Spike vs both baselines
      BRS-11          26            2        324            0         55.75         5.81      481.17             24                 4.0       Low    Spike vs both baselines
      BRS-11          34           10       1188            0        218.63         5.43      443.40             24                45.0       Low    Spike vs both baselines
      BRS-18          25            1        369            0         68.08         5.42      441.98             24                 6.0       Low    Spike vs both baselines
      BRS-18          34           10       1311            1        244.75         5.36      435.65             24                43.0       Low    Spike vs both baselines
      BRS-18          32            8        846            0        162.38         5.21      421.02             24                22.0       Low    Spike vs both baselines
      BRS-18          31            7        671            0        135.29         4.96      395.97             24                21.0       Low    Spike vs both baselines
      BRS-11          32            8        684            0        145.63         4.70      369.70             24                13.0       Low    Spike vs both baselines
      BRS-11          30            6        414            0         90.63         4.57      356.83             24                 3.0       Low    Spike vs both baselines
      BRS-18          35           11       1312            1        297.58         4.41      340.88             24                40.0       Low    Spike vs both baselines
      BRS-16          15           15         21            0          4.87         4.32      331.51             15                 NaN       Low Spike vs trailing baseline
      BRS-18          26            2        356            0         83.21         4.28      327.84             24                 5.0       Low    Spike vs both baselines
      BRS-11          35           11       1124            0        266.25         4.22      322.16             24                36.0       Low    Spike vs both baselines
      BRS-16          39           15         27            0          6.71         4.02      302.48             24                21.0       Low Spike vs trailing baseline

## 5. Statistically Elevated Hours

 hour_of_day  transactions  frauds  fraud_rate_pct  lift_vs_overall  z_score  significant_95  significant_bonferroni          significance  fraud_loss  avg_model_probability  rate_rank  loss_rank
           2          3308      48          1.4510           8.7039  18.1066            True                    True Elevated (Bonferroni)     3753.16               0.013560          1          4
           3          3487      17          0.4875           2.9244   4.6437            True                    True Elevated (Bonferroni)      233.91               0.005425          3         24
           4          2204      23          1.0436           6.2597  10.0905            True                    True Elevated (Bonferroni)     1548.20               0.010284          2         15
           7          7233      23          0.3180           1.9074   3.1536            True                    True Elevated (Bonferroni)     2757.78               0.003550          5          8
          11         16781      53          0.3158           1.8945   4.7352            True                    True Elevated (Bonferroni)     6570.73               0.003182          6          1

## 6. Top Three Hours by Fraud Rate

 hour_of_day  transactions  frauds  fraud_rate_pct  lift_vs_overall  z_score  significant_95  significant_bonferroni          significance  fraud_loss  avg_model_probability  rate_rank  loss_rank
           2          3308      48          1.4510           8.7039  18.1066            True                    True Elevated (Bonferroni)     3753.16               0.013560          1          4
           4          2204      23          1.0436           6.2597  10.0905            True                    True Elevated (Bonferroni)     1548.20               0.010284          2         15
           3          3487      17          0.4875           2.9244   4.6437            True                    True Elevated (Bonferroni)      233.91               0.005425          3         24

## 7. Top Three Hours by Fraud Loss

 hour_of_day  transactions  frauds  fraud_rate_pct  lift_vs_overall  z_score  significant_95  significant_bonferroni          significance  fraud_loss  avg_model_probability  rate_rank  loss_rank
          11         16781      53          0.3158           1.8945   4.7352            True                    True Elevated (Bonferroni)     6570.73               0.003182          6          1
          18         16959      28          0.1651           0.9904  -0.0513           False                   False   Within normal range     6340.14               0.001500         10          2
          16         16396      22          0.1342           0.8049  -1.0211           False                   False   Within normal range     4505.45               0.001421         14          3

## 8. Advanced Methodology

- Common Table Expressions
- Weighted three-hour rolling fraud rates
- Dense 48-hour grid
- Trailing 24-hour baseline
- Bonferroni correction
- Fisher exact test
- Python-SQL reconciliation

## 9. Production Query Limitations

Merchant IDs and actual timestamps are unavailable.

The production 30-day query averages active days.
A dense calendar grid could incorporate zero-volume days.

## 10. Business Interpretation

Volume spikes require investigation but do not prove fraud.
Fraud rate and fraud loss rankings support different
operational priorities.

Hours represent relative capture time, not clock time.

## 11. Analyst Commentary

The strongest three-hour fraud concentration in the segment/hour results is
BRS-10 at hour index 11: 42 of 101 transactions were fraudulent (41.58%),
with $3,904.54 in fraud loss. BRS-07 also has an elevated local rate at hour
index 3 (13 of 103; 12.62%). BRS-20's peak is lower in absolute terms (3 of
131; 2.29%), but remains well above the portfolio fraud rate of 0.1667%.
These are short-window observations, not stable segment-level forecasts; the
counts and the full-period segment profile should be considered before changing
controls.

The weighted and unweighted rolling rates can tell different stories. For
BRS-10 at hour index 29, the weighted three-hour rate is 89.47% while the
average of the hourly rates is 64.44%. The difference occurs because the two
calculations weight the component hours differently. The weighted rate is the
appropriate transaction-level measure for estimating the share of transactions
that were fraudulent; the unweighted average is useful as a view of hourly
rate movement.

The volume query flags 19 spikes. Most are in Low-tier segments and have no
fraud in the flagged hour, so a volume anomaly should prompt investigation
rather than an automatic fraud conclusion. BRS-18 has one fraud in each of
hours 34 and 35; those observations warrant review, but do not establish that
the volume spike caused or predicted the fraud. Several spikes occur at the
start of the second capture day and during the morning ramp, which may reflect
the dataset's daily volume cycle. BRS-16 at hour 15 is flagged against its
trailing baseline before a same-hour-prior-day comparison is available, so
that alert has less corroborating history.

After Bonferroni correction, hours 2, 3, 4, 7 and 11 remain statistically
elevated. Hour 2 has the highest fraud rate (1.451%, about 8.7 times the
portfolio rate), while hour 11 has the greatest fraud loss ($6,570.73).
Operational teams should distinguish rate-based concentration from dollar
exposure: the most frequent fraud is not necessarily the most costly.

These results describe a roughly 48-hour relative-time sample. The observed
hours are not clock-time-of-day guarantees, segments are model-derived groups
rather than merchant identities, and the 30-day production query is
illustrative because the source has neither merchant identifiers nor real
timestamps.
