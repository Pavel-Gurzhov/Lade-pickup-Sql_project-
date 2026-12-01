-- Повторяем сравнение для окон одинаковой длительности.
WITH two_hour_windows AS (
    SELECT region_id, window_status
    FROM lade.v_pickup_metrics
    WHERE is_valid_for_timing
      AND window_end_at - window_start_at = INTERVAL '2 hours'
),
region_counts AS (
    SELECT
        region_id,
        COUNT(*) AS completed_pickups,
        COUNT(*) FILTER (WHERE window_status = 'late') AS late_pickups
    FROM two_hour_windows
    GROUP BY region_id
)
SELECT
    region_id,
    completed_pickups,
    late_pickups,
    ROUND(100.0 * late_pickups / NULLIF(completed_pickups, 0), 3) AS late_pct,
    ROUND(100.0 * late_pickups / NULLIF(SUM(late_pickups) OVER (), 0), 2)
        AS share_of_segment_late_pct
FROM region_counts
ORDER BY late_pickups DESC, region_id;
