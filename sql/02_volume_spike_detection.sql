
CREATE OR REPLACE VIEW vw_volume_spikes AS

WITH grid AS (
    SELECT s.risk_segment, h.hour_index
    FROM segment_profile s
    CROSS JOIN generate_series(0,47) AS h(hour_index)
),

hourly AS (
    SELECT
        g.risk_segment,
        g.hour_index,
        COUNT(t.txn_id) AS txn_count,
        COALESCE(SUM(t.is_fraud),0) AS fraud_count
    FROM grid g
    LEFT JOIN fraud_txn t
        ON g.risk_segment = t.risk_segment
        AND g.hour_index = t.hour_index
    GROUP BY g.risk_segment, g.hour_index
),

baseline AS (
    SELECT *,
        AVG(txn_count) OVER w AS baseline_avg,
        COUNT(*) OVER w AS history_hours,
        LAG(txn_count,24) OVER (
            PARTITION BY risk_segment
            ORDER BY hour_index
        ) AS same_hour_prev_day
    FROM hourly

    WINDOW w AS (
        PARTITION BY risk_segment
        ORDER BY hour_index
        ROWS BETWEEN 24 PRECEDING AND 1 PRECEDING
    )
)

SELECT
    b.risk_segment,
    b.hour_index,
    b.hour_index % 24 AS hour_of_day,
    b.txn_count,
    b.fraud_count,
    ROUND(b.baseline_avg,2) AS baseline_avg,

    ROUND(
        b.txn_count / NULLIF(b.baseline_avg,0),2
    ) AS spike_ratio,

    ROUND(
        100*(b.txn_count-b.baseline_avg)
        / NULLIF(b.baseline_avg,0),2
    ) AS pct_change,

    b.history_hours,
    b.same_hour_prev_day,
    s.risk_tier,

    CASE
        WHEN b.same_hour_prev_day > 0
        AND b.txn_count >= 4*b.same_hour_prev_day
        THEN 'Spike vs both baselines'

        WHEN b.same_hour_prev_day = 0
        THEN 'Previous-day volume zero'

        ELSE 'Spike vs trailing baseline'
    END AS spike_type

FROM baseline b
JOIN segment_profile s USING(risk_segment)

WHERE b.history_hours >= 12
AND b.txn_count >= 20
AND b.baseline_avg > 0
AND b.txn_count >= 4*b.baseline_avg;
