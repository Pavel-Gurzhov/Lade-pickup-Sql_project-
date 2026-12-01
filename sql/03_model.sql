BEGIN;

TRUNCATE TABLE lade.fact_pickups, lade.dim_courier, lade.dim_aoi, lade.dim_region;

INSERT INTO lade.dim_courier (city, courier_id)
SELECT DISTINCT city, courier_id FROM lade_raw.pickups;

INSERT INTO lade.dim_region (city, region_id)
SELECT DISTINCT city, region_id FROM lade_raw.pickups;

INSERT INTO lade.dim_aoi (city, region_id, aoi_id, aoi_type)
SELECT DISTINCT city, region_id, aoi_id, aoi_type FROM lade_raw.pickups;

-- Время в CSV без года. 2000 используется для расчёта интервалов.
INSERT INTO lade.fact_pickups (
    city, order_id, region_id, aoi_id, courier_id,
    accepted_at, window_start_at, window_end_at, picked_up_at, pickup_day_code
)
SELECT
    city, order_id, region_id, aoi_id, courier_id,
    ('2000-' || NULLIF(accept_time, ''))::timestamp,
    ('2000-' || NULLIF(time_window_start, ''))::timestamp,
    ('2000-' || NULLIF(time_window_end, ''))::timestamp,
    ('2000-' || NULLIF(pickup_time, ''))::timestamp,
    LPAD(ds, 4, '0')
FROM lade_raw.pickups;

CREATE OR REPLACE VIEW lade.v_pickup_metrics AS
WITH validated AS (
    SELECT *,
        (
            accepted_at IS NOT NULL AND picked_up_at IS NOT NULL
            AND window_start_at IS NOT NULL AND window_end_at IS NOT NULL
            AND picked_up_at >= accepted_at
            AND window_end_at >= window_start_at
        ) AS is_valid_for_timing
    FROM lade.fact_pickups
)
SELECT *,
    CASE
        WHEN NOT is_valid_for_timing THEN 'invalid'
        WHEN picked_up_at < window_start_at THEN 'early'
        WHEN picked_up_at > window_end_at THEN 'late'
        ELSE 'within_window'
    END AS window_status,
    CASE WHEN is_valid_for_timing
        THEN EXTRACT(EPOCH FROM picked_up_at - accepted_at) / 60.0
    END AS completion_minutes,
    CASE WHEN is_valid_for_timing
        THEN GREATEST(EXTRACT(EPOCH FROM picked_up_at - window_end_at) / 60.0, 0)
    END AS lateness_minutes
FROM validated;

ANALYZE lade.fact_pickups;
COMMIT;
