-- Сравниваем одну и ту же тройку районов, выбранную по итогам всего периода.
WITH valid_pickups AS (
    SELECT region_id, picked_up_at, window_status
    FROM lade.v_pickup_metrics
    WHERE is_valid_for_timing
),
priority_regions AS (
    SELECT region_id
    FROM valid_pickups
    GROUP BY region_id
    ORDER BY COUNT(*) FILTER (WHERE window_status = 'late') DESC, region_id
    LIMIT 3
),
month_counts AS (
    SELECT
        EXTRACT(MONTH FROM p.picked_up_at)::integer AS pickup_month,
        COUNT(*) AS city_completed_pickups,
        COUNT(*) FILTER (WHERE p.window_status = 'late') AS city_late_pickups,
        COUNT(*) FILTER (WHERE r.region_id IS NOT NULL) AS priority_completed_pickups,
        COUNT(*) FILTER (WHERE r.region_id IS NOT NULL AND p.window_status = 'late')
            AS priority_late_pickups
    FROM valid_pickups p
    LEFT JOIN priority_regions r USING (region_id)
    GROUP BY pickup_month
)
SELECT *,
    ROUND(100.0 * priority_completed_pickups / NULLIF(city_completed_pickups, 0), 2)
        AS priority_share_of_orders_pct,
    ROUND(100.0 * priority_late_pickups / NULLIF(city_late_pickups, 0), 2)
        AS priority_share_of_late_pct
FROM month_counts
ORDER BY pickup_month;
