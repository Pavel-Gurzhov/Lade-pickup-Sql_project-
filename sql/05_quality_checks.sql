SELECT 'duplicate_city_order_keys' AS check_name, COUNT(*) AS affected_count
FROM (
    SELECT city, order_id FROM lade_raw.pickups
    GROUP BY city, order_id HAVING COUNT(*) > 1
) d
UNION ALL
SELECT 'rows_missing_core_values', COUNT(*)
FROM lade_raw.pickups
WHERE order_id IS NULL OR region_id IS NULL OR city IS NULL
   OR courier_id IS NULL OR aoi_id IS NULL OR aoi_type IS NULL
   OR NULLIF(accept_time, '') IS NULL OR NULLIF(pickup_time, '') IS NULL
   OR NULLIF(time_window_start, '') IS NULL OR NULLIF(time_window_end, '') IS NULL
UNION ALL
SELECT 'rows_pickup_before_accept', COUNT(*) FROM lade.fact_pickups
WHERE picked_up_at < accepted_at
UNION ALL
SELECT 'rows_reversed_window', COUNT(*) FROM lade.fact_pickups
WHERE window_end_at < window_start_at
UNION ALL
SELECT 'rows_ds_mismatch', COUNT(*) FROM lade.fact_pickups
WHERE pickup_day_code IS DISTINCT FROM TO_CHAR(picked_up_at, 'MMDD')
UNION ALL
SELECT 'rows_invalid_for_timing', COUNT(*) FROM lade.v_pickup_metrics
WHERE NOT is_valid_for_timing
UNION ALL
SELECT 'raw_fact_row_count_difference', ABS(
    (SELECT COUNT(*) FROM lade_raw.pickups) - (SELECT COUNT(*) FROM lade.fact_pickups)
)
UNION ALL
SELECT 'rows_without_matching_aoi', COUNT(*)
FROM lade.fact_pickups f
LEFT JOIN lade.dim_aoi a USING (city, region_id, aoi_id)
WHERE a.aoi_id IS NULL
UNION ALL
SELECT 'rows_missing_pickup_gps_time', COUNT(*) FROM lade_raw.pickups
WHERE NULLIF(pickup_gps_time, '') IS NULL
UNION ALL
SELECT 'rows_missing_accept_gps_time', COUNT(*) FROM lade_raw.pickups
WHERE NULLIF(accept_gps_time, '') IS NULL
UNION ALL
SELECT 'aoi_ids_seen_in_multiple_regions', COUNT(*)
FROM (
    SELECT city, aoi_id FROM lade_raw.pickups
    GROUP BY city, aoi_id HAVING COUNT(DISTINCT region_id) > 1
) a;
