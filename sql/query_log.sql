SELECT
    query_duration_ms,
    read_rows,
    formatReadableSize(read_bytes) AS read_bytes_h,
    formatReadableSize(memory_usage) AS mem_h,
    substring(query, 1, 60) AS q
FROM system.query_log
WHERE type = 'QueryFinish'
  AND event_time >= now() - INTERVAL 10 MINUTE
  AND (query LIKE '%countMerge%' OR query LIKE '%count() AS cnt%')
ORDER BY event_time DESC;
