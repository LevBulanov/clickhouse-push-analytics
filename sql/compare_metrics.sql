SELECT platform,
       count() as cnt,
       uniq(user_id) as uniq_users,
       avg(latency_ms) as avg_latency
FROM push_demo.push_events_raw
WHERE toDate(event_dt) >= {border:Date}
GROUP BY platform
ORDER BY platform;

SELECT platform,
       countMerge(cnt) as cnt,
       uniqMerge(uniq_users) as uniq_users,
       avgMerge(avg_latency) as avg_latency
FROM push_demo.push_events_agg
WHERE event_date >= {border:Date}
GROUP BY platform
ORDER BY platform;
