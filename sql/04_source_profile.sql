-- Сопоставляем число строк с числом уникальных заданий в выгрузке одного города.
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT courier_id) AS unique_couriers,
    COUNT(DISTINCT region_id) AS unique_regions
FROM lade_raw.pickups;
