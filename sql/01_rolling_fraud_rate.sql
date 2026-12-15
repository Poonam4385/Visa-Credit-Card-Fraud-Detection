
CREATE OR REPLACE VIEW vw_segment_hour_rolling AS

WITH hourly AS (
    SELECT
        risk_segment,
        hour_index,
        COUNT(*) AS txn_count,
        SUM(is_fraud) AS fraud_count,
        SUM(amount * is_fraud) AS fraud_amount
    FROM fraud_txn
    GROUP BY risk_segment, hour_index
)

SELECT
    risk_segment,
    hour_index,
    hour_index % 24 AS hour_of_day,
    txn_count,
    fraud_count,

    ROUND(
        fraud_count::numeric / txn_count, 6
    ) AS hourly_fraud_rate,

    SUM(txn_count) OVER w AS txn_3h,

    SUM(fraud_count) OVER w AS fraud_3h,

    ROUND(
        (SUM(fraud_count) OVER w)::numeric /
        NULLIF(SUM(txn_count) OVER w, 0), 6
    ) AS rolling_3h_fraud_rate,

    ROUND(
        AVG(fraud_count::numeric / txn_count)
        OVER w, 6
    ) AS rolling_3h_avg_of_rates,

    SUM(fraud_amount) OVER w AS fraud_loss_3h

FROM hourly

WINDOW w AS (
    PARTITION BY risk_segment
    ORDER BY hour_index
    RANGE BETWEEN 2 PRECEDING AND CURRENT ROW
);


WITH ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY risk_segment
            ORDER BY rolling_3h_fraud_rate DESC,
                     hour_index
        ) AS rn
    FROM vw_segment_hour_rolling
    WHERE txn_3h >= 100
)

SELECT *
FROM ranked
WHERE rn = 1
ORDER BY rolling_3h_fraud_rate DESC;
