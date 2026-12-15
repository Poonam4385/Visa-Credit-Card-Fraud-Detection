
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


CREATE OR REPLACE VIEW vw_fraud_txn_bi AS

SELECT
    t.*,
    s.risk_tier,
    s.fraud_rate AS segment_fraud_rate

FROM fraud_txn t
JOIN segment_profile s USING(risk_segment);
