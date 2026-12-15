
# Week 1 — Data Quality and Fraud Risk Analysis

## Dataset Audit

Original transactions: 284807
Clean transactions: 283726
Duplicates removed: 1081
Fraud transactions: 473
Fraud rate: 0.1667%

## Methodology

- Cyclical hour feature engineering
- 20 Behavioural Risk Segments using MiniBatchKMeans
- Training-only RobustScaler and SMOTE
- Five-fold stratified cross-validation
- Regularized Logistic Regression
- Regularized Histogram Gradient Boosting
- Nested sigmoid probability calibration
- Permutation feature importance

## Model Comparison

                      Model   PR_AUC  ROC_AUC  Brier_Score
Histogram Gradient Boosting 0.857602 0.980184     0.000403
        Logistic Regression 0.754373 0.978117     0.002453

## Independent Holdout Performance

                      Model  Threshold   PR_AUC  ROC_AUC  Precision   Recall  F1_Score  False_Positive_Rate  Brier_Score  True_Positives  False_Positives  False_Negatives  True_Negatives
Histogram Gradient Boosting       0.11 0.803839 0.974529   0.813187 0.778947  0.795699               0.0003     0.000449              74               17               21           56634

## Recommended Threshold

0.11

## Threshold Scenarios

 threshold  flagged  tp  fp  fn     tn  precision   recall      fpr  prevented_loss  missed_loss
       0.3      417 385  32  88 283221   0.923261 0.813953 0.000113        42729.30     15862.09
       0.5      395 371  24 102 283229   0.939241 0.784355 0.000085        40844.43     17746.96
       0.7      372 358  14 115 283239   0.962366 0.756871 0.000049        39008.01     19583.38

## Reconciliation

Total transactions: 283726
Fraud count: 473
Total fraud loss: 58591.39

## Limitations

The dataset covers approximately 48 hours.
Hours represent relative capture time, not clock time.
Behavioural segments are not actual merchant identities.
Captured fraud loss is a retrospective estimate.
