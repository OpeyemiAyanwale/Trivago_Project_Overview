WITH ubio_source_google AS (
  SELECT
    identity_info.accommodation_id AS accommodation_id,
    data.name AS gs_name,
    data.accommodation_type AS gs_accommodation_type,
    data.geo.latitude AS gs_latitude,
    data.geo.longitude AS gs_longitude,
    data.address.city As gs_city,
    "google" AS gs_source
  FROM `trv-data-tenant-content-prod.content_import_ubio.v_google-masterdata-dedup`
),

ubio_source_tripadvisor AS (
  SELECT
    identity_info.accommodation_id AS accommodation_id,
    data.name AS gs_name,
    data.accommodation_type AS gs_accommodation_type,
    data.geo.latitude AS gs_latitude,
    data.geo.longitude AS gs_longitude,
    data.address.city As gs_city,
    "tripadvisor" AS gs_source
  FROM `trv-data-tenant-content-prod.content_import_ubio.v_tripadvisor-masterdata-dedup`
),

ubio_source_bcom AS (
  SELECT
    identity_info.accommodation_id AS accommodation_id,
    data.name AS gs_name,
    data.accommodation_type AS gs_accommodation_type,
    data.geo.latitude AS gs_latitude,
    data.geo.longitude AS gs_longitude,
    data.address.city As gs_city,
    "bcom" AS gs_source
  FROM `trv-data-tenant-content-prod.content_import_ubio.SCC-14298-bcom-20240820-masterdata`
),

union_gs AS (
  SELECT * FROM ubio_source_google
  UNION ALL
  SELECT * FROM ubio_source_tripadvisor
  UNION ALL
  SELECT * FROM ubio_source_bcom
),

abc_filtered_trv AS (
  SELECT 
    a.key.accommodation_id AS accommodation_id,
    a.name AS trv_name,
    a.accommodation_type_id,
    a.latitude AS trv_latitude,
    a.longitude AS trv_longitude,
    a.locality_id AS destination_id  -- this for city mapping
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_synchronised_accommodation_accommodation` a
  JOIN `trv-data-tenant-content-prod.content_aux.accommodation_abcd_latest` abc
    ON a.key.accommodation_id = abc.accommodation_id
  WHERE abc.abc_class IN ('A', 'B', 'C1', 'C2')
),

trv_with_type AS (
  SELECT 
    t.accommodation_id,
    t.trv_name,
    act.name AS trv_accommodation_type,
    t.trv_latitude,
    t.trv_longitude,
    city.city_name AS trv_city,
    city.country_name AS trv_country
  FROM abc_filtered_trv t
  LEFT JOIN `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_catalog_accommodation_type` act
    ON t.accommodation_type_id = act.key.accommodation_type_id
  LEFT JOIN `trv-data-tenant-content-prod.content_aux.city_to_country_today` city
    ON t.destination_id = city.city_id
)

-- Final joined view
SELECT
  t.accommodation_id,
  t.trv_name,
  t.trv_accommodation_type,
  t.trv_latitude,
  t.trv_longitude,
  t.trv_city,
  g.gs_name,
  g.gs_accommodation_type,
  g.gs_latitude,
  g.gs_longitude,
  g.gs_city,
  g.gs_source
FROM trv_with_type t
JOIN union_gs g
  ON t.accommodation_id = g.accommodation_id
ORDER BY t.accommodation_id, g.gs_source;
