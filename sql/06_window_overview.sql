-- Знаменатель — завершённые задания с валидным временем.
SELECT
    COUNT(*) AS completed_pickups,
    COUNT(DISTINCT courier_id) AS couriers,
    COUNT(DISTINCT region_id) AS regions,
    COUNT(*) FILTER (WHERE window_status = 'late') AS late_pickups,
    COUNT(*) FILTER (WHERE window_status = 'early') AS early_pickups,
    COUNT(*) FILTER (WHERE window_status = 'within_window') AS within_window_pickups,
    ROUND(100.0 * COUNT(*) FILTER (WHERE window_status = 'late')
        / NULLIF(COUNT(*), 0), 3) AS late_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE window_status = 'within_window')
        / NULLIF(COUNT(*), 0), 3) AS within_window_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE window_status IN ('early', 'within_window'))
        / NULLIF(COUNT(*), 0), 3) AS completed_by_deadline_pct,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY completion_minutes) AS median_completion_minutes
FROM lade.v_pickup_metrics
WHERE is_valid_for_timing;
