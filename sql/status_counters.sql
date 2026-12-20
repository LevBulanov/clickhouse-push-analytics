CREATE TABLE IF NOT EXISTS push_demo.push_counters_local ON CLUSTER demo_cluster
(
    event_date Date,
    platform LowCardinality(String),
    delivered_count UInt64,
    failed_count UInt64,
    opened_count UInt64,
    user_id UInt64
)
ENGINE = ReplicatedSummingMergeTree('/clickhouse/tables/{shard}/push_counters_local', '{replica}')
ORDER BY (event_date, platform);

CREATE TABLE IF NOT EXISTS push_demo.push_counters ON CLUSTER demo_cluster
AS push_demo.push_counters_local
ENGINE = Distributed(
    demo_cluster,
    push_demo,
    push_counters_local,
    rand()
);

CREATE MATERIALIZED VIEW IF NOT EXISTS push_demo.push_counters_mv ON CLUSTER demo_cluster
TO push_demo.push_counters_local
AS
SELECT toDate(event_dt) as event_date,
       platform,
       countIf(status == 'delivered') as delivered_count,
       countIf(status == 'failed') as failed_count,
       countIf(status == 'opened') as opened_count,
       any(user_id) AS user_id
FROM push_demo.push_events_raw_local
GROUP BY (event_date, platform);
