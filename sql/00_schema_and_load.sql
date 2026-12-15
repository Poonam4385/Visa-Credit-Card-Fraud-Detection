
CREATE TABLE IF NOT EXISTS fraud_txn (
    txn_id BIGINT PRIMARY KEY,
    time_seconds INTEGER NOT NULL,
    day_index SMALLINT NOT NULL,
    hour_index SMALLINT NOT NULL
        CHECK (hour_index BETWEEN 0 AND 47),
    hour_of_day SMALLINT NOT NULL
        CHECK (hour_of_day BETWEEN 0 AND 23),
    amount NUMERIC(12,2) NOT NULL
        CHECK (amount >= 0),
    risk_segment VARCHAR(10) NOT NULL,
    is_fraud SMALLINT NOT NULL
        CHECK (is_fraud IN (0,1)),
    fraud_probability NUMERIC(8,6) NOT NULL
        CHECK (fraud_probability BETWEEN 0 AND 1),
    risk_score NUMERIC(6,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS segment_profile (
    risk_segment VARCHAR(10) PRIMARY KEY,
    txn_count INTEGER,
    fraud_count INTEGER,
    total_amount NUMERIC(14,2),
    avg_amount NUMERIC(14,6),
    fraud_loss NUMERIC(14,2),
    avg_fraud_probability NUMERIC(10,6),
    fraud_rate NUMERIC(10,6),
    risk_lift NUMERIC(12,6),
    risk_tier VARCHAR(10)
);


TRUNCATE TABLE fraud_txn, segment_profile;

\copy fraud_txn FROM 'data/processed/transactions_scored.csv' WITH (FORMAT CSV, HEADER TRUE);
\copy segment_profile FROM 'data/processed/segment_profile.csv' WITH (FORMAT CSV, HEADER TRUE);


CREATE INDEX IF NOT EXISTS idx_segment_hour
ON fraud_txn(risk_segment, hour_index);

CREATE INDEX IF NOT EXISTS idx_hour
ON fraud_txn(hour_of_day);

CREATE INDEX IF NOT EXISTS idx_probability
ON fraud_txn(fraud_probability);

ANALYZE fraud_txn;


SELECT
    COUNT(*) AS transactions,
    SUM(is_fraud) AS fraud_count,
    SUM(amount * is_fraud) AS total_fraud_loss
FROM fraud_txn;
