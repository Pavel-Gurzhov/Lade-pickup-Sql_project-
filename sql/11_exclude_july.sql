-- Июль исключаем по дате фактического забора.
WITH region_counts AS (
    SELECT
        region_id,
        COUNT(*) FILTER (WHERE window_status = 'late') AS late_all_months,
        COUNT(*) FILTER (
            WHERE window_status = 'late'
              AND EXTRACT(MONTH FROM picked_up_at) <> 7
        ) AS late_without_july
    FROM lade.v_pickup_metrics
    WHERE is_valid_for_timing
    GROUP BY region_id
)
SELECT
    region_id,
    ROW_NUMBER() OVER (ORDER BY late_all_months DESC, region_id) AS rank_all_months,
    late_all_months,
    late_all_months - late_without_july AS late_in_july,
    ROW_NUMBER() OVER (ORDER BY late_without_july DESC, region_id) AS rank_without_july,
    late_without_july
FROM region_counts
ORDER BY rank_all_months;
