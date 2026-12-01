-- Смотрим, истекло ли опубликованное окно на момент принятия задания.
SELECT
    COUNT(*) FILTER (WHERE window_status = 'late') AS late_pickups,
    COUNT(*) FILTER (WHERE window_status = 'late' AND accepted_at > window_end_at)
        AS late_accepted_after_deadline,
    COUNT(*) FILTER (WHERE window_status = 'late' AND accepted_at <= window_end_at)
        AS late_accepted_by_deadline
FROM lade.v_pickup_metrics
WHERE is_valid_for_timing;
