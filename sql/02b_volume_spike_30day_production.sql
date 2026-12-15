
-- Production variant only.
-- Requires actual merchant IDs and timestamps.
-- Cannot be executed on the Kaggle dataset.

WITH daily AS (
    SELECT
        merchant_id,
        DATE_TRUNC('day',txn_ts)::date AS txn_date,
        COUNT(*) AS txn_count

    FROM payments.transactions

    WHERE txn_ts >=
        CURRENT_DATE - INTERVAL '45 days'

    GROUP BY merchant_id,
             DATE_TRUNC('day',txn_ts)::date
),

baseline AS (
    SELECT *,
        AVG(txn_count) OVER w AS avg_30d,
        COUNT(*) OVER w AS active_days_30d

    FROM daily

    WINDOW w AS (
        PARTITION BY merchant_id
        ORDER BY txn_date
        RANGE BETWEEN INTERVAL '30 days' PRECEDING
        AND INTERVAL '1 day' PRECEDING
    )
)

SELECT
    merchant_id,
    txn_date,
    txn_count,
    ROUND(avg_30d,2) AS avg_30d,

    ROUND(
        100*(txn_count-avg_30d)
        / NULLIF(avg_30d,0),2
    ) AS pct_over_baseline

FROM baseline

WHERE active_days_30d >= 14
AND avg_30d > 0
AND txn_count >= 4*avg_30d
AND txn_date = CURRENT_DATE - 1

ORDER BY pct_over_baseline DESC;
