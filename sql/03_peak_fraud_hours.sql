
CREATE OR REPLACE VIEW vw_peak_fraud_hours AS

WITH overall AS (
    SELECT
        SUM(is_fraud)::numeric / COUNT(*) AS p0
    FROM fraud_txn
),

hourly AS (
    SELECT
        hour_of_day,
        COUNT(*) AS n,
        SUM(is_fraud) AS frauds,
        SUM(is_fraud)::numeric / COUNT(*) AS p_hat,
        SUM(amount*is_fraud) AS fraud_loss,
        AVG(fraud_probability) AS avg_model_probability
    FROM fraud_txn
    GROUP BY hour_of_day
),

tested AS (
    SELECT h.*, o.p0,

        (h.p_hat-o.p0) /
        SQRT(o.p0*(1-o.p0)/h.n) AS z_score

    FROM hourly h
    CROSS JOIN overall o
)

SELECT
    hour_of_day,
    n AS transactions,
    frauds,

    ROUND(p_hat*100,4) AS fraud_rate_pct,
    ROUND(p_hat/p0,4) AS lift_vs_overall,
    ROUND(z_score,4) AS z_score,

    ABS(z_score)>1.96 AS significant_95,

    ABS(z_score)>3.08 AS significant_bonferroni,

    CASE
        WHEN z_score > 3.08
        THEN 'Elevated (Bonferroni)'

        WHEN z_score > 1.96
        THEN 'Elevated (95%)'

        WHEN z_score < -1.96
        THEN 'Below normal'

        ELSE 'Within normal range'
    END AS significance,

    ROUND(fraud_loss,2) AS fraud_loss,

    ROUND(avg_model_probability,6)
        AS avg_model_probability,

    RANK() OVER (
        ORDER BY p_hat DESC
    ) AS rate_rank,

    RANK() OVER (
        ORDER BY fraud_loss DESC
    ) AS loss_rank

FROM tested;
