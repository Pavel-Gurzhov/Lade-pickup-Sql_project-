-- Для очередности проверки важен и масштаб проблемы, и частота внутри района.
WITH region_counts AS (
    SELECT
        region_id,
        COUNT(*) AS completed_pickups,
        COUNT(*) FILTER (WHERE window_status = 'late') AS late_pickups,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY lateness_minutes)
            FILTER (WHERE window_status = 'late') AS median_lateness_minutes
    FROM lade.v_pickup_metrics
    WHERE is_valid_for_timing
    GROUP BY region_id
)
SELECT
    ROW_NUMBER() OVER (ORDER BY late_pickups DESC, region_id) AS priority_rank,
    region_id,
    completed_pickups,
    late_pickups,
    ROUND(100.0 * late_pickups / NULLIF(completed_pickups, 0), 3) AS late_pct,
    ROUND(100.0 * late_pickups / NULLIF(SUM(late_pickups) OVER (), 0), 2)
        AS share_of_city_late_pct,
    median_lateness_minutes
FROM region_counts
ORDER BY priority_rank;
