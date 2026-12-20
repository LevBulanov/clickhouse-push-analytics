CREATE TABLE IF NOT EXISTS push_demo.push_events_agg_local ON CLUSTER demo_cluster
(
    event_date Date,
    platform LowCardinality(String),
    cnt AggregateFunction(count),
    uniq_users AggregateFunction(uniq, Int64),
    avg_latency AggregateFunction(avg, UInt32)
)
ENGINE = ReplicatedAggregatingMergeTree('/clickhouse/tables/{shard}/push_events_agg_local', '{replica}')
ORDER BY (event_date, platform);

CREATE TABLE IF NOT EXISTS push_demo.push_events_agg ON CLUSTER demo_cluster
AS push_demo.push_events_agg_local
ENGINE = Distributed(
    demo_cluster,
    push_demo,
    push_events_agg_local,
    rand()
);

CREATE MATERIALIZED VIEW IF NOT EXISTS push_demo.push_events_agg_mv ON CLUSTER demo_cluster
TO push_demo.push_events_agg_local
AS
SELECT toDate(event_dt) as event_date,
       platform,
       countState() as cnt,
       uniqState(user_id) as uniq_users,
       avgState(latency_ms) as avg_latency
FROM push_demo.push_events_raw_local
GROUP BY (event_date, platform);
