CREATE SCHEMA IF NOT EXISTS lade_raw;
CREATE SCHEMA IF NOT EXISTS lade;

-- Столбцы в порядке исходного CSV. Метки времени загружаются как текст.
CREATE TABLE IF NOT EXISTS lade_raw.pickups (
    order_id bigint,
    region_id integer,
    city text,
    courier_id integer,
    accept_time text,
    time_window_start text,
    time_window_end text,
    lng double precision,
    lat double precision,
    aoi_id integer,
    aoi_type integer,
    pickup_time text,
    pickup_gps_time text,
    pickup_gps_lng double precision,
    pickup_gps_lat double precision,
    accept_gps_time text,
    accept_gps_lng double precision,
    accept_gps_lat double precision,
    ds text
);

CREATE TABLE IF NOT EXISTS lade.dim_courier (
    city text NOT NULL,
    courier_id integer NOT NULL,
    PRIMARY KEY (city, courier_id)
);

CREATE TABLE IF NOT EXISTS lade.dim_region (
    city text NOT NULL,
    region_id integer NOT NULL,
    PRIMARY KEY (city, region_id)
);

CREATE TABLE IF NOT EXISTS lade.dim_aoi (
    city text NOT NULL,
    region_id integer NOT NULL,
    aoi_id integer NOT NULL,
    aoi_type integer NOT NULL,
    PRIMARY KEY (city, region_id, aoi_id),
    FOREIGN KEY (city, region_id) REFERENCES lade.dim_region
);

CREATE TABLE IF NOT EXISTS lade.fact_pickups (
    city text NOT NULL,
    order_id bigint NOT NULL,
    region_id integer NOT NULL,
    aoi_id integer NOT NULL,
    courier_id integer NOT NULL,
    accepted_at timestamp without time zone,
    window_start_at timestamp without time zone,
    window_end_at timestamp without time zone,
    picked_up_at timestamp without time zone,
    pickup_day_code text,
    PRIMARY KEY (city, order_id),
    FOREIGN KEY (city, courier_id) REFERENCES lade.dim_courier,
    FOREIGN KEY (city, region_id, aoi_id) REFERENCES lade.dim_aoi
);
