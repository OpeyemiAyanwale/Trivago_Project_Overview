# 1. Changes on Accommodation Type Group Level

WITH 
accommodation_type_id_changes AS(
SELECT 
  a.key.accommodation_id,
  abc_class,
  a.name,
  a.accommodation_type_id as old_accommodation_type_id,
  old_at.name as old_accommodation_type_name,
  t.accommodation_type_id as new_accommodation_type_id, 
  new_at.name as new_accommodation_type_name,
  CASE
    WHEN a.accommodation_type_id in (2,3,4,5,9,11,49,50,53,54,58) THEN 'Hotel-like'
    WHEN a.accommodation_type_id in (8,6) THEN 'Apartment-like'
    ELSE 'Unknown'
  END AS old_accommodation_type_group,
  CASE
    WHEN t.accommodation_type_id in (2,3,4,5,9,11,49,50,53,54,58) THEN 'Hotel-like'
    WHEN t.accommodation_type_id in (8,6) THEN 'Apartment-like'
    ELSE 'Unknown'
  END AS new_accommodation_type_group
FROM `trv-accomm-type-assign-prod.ingestion_prod_kafka_tables.content_accommodation_accommodation_v2` a
INNER JOIN `trv-accomm-type-assign-stage.x_gayal_misc.accom_type_assignment` t ON a.key.accommodation_id = t.accommodation_id
INNER JOIN `trv-data-tenant-content-prod.content_aux.accommodation_abcd_latest` c ON a.key.accommodation_id = c.accommodation_id
INNER JOIN `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_catalog_accommodation_type` old_at ON old_at.key.accommodation_type_id = a.accommodation_type_id
INNER JOIN `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_catalog_accommodation_type` new_at ON new_at.key.accommodation_type_id = t.accommodation_type_id
WHERE  
  dt = "2025-07-10T09:03:30.659963"
),

type_group_changes AS (
SELECT 
  accommodation_id,
  abc_class,
  name,
  old_accommodation_type_group,
  new_accommodation_type_group,
  old_accommodation_type_name, 
  new_accommodation_type_name  
FROM accommodation_type_id_changes
WHERE old_accommodation_type_group IS DISTINCT FROM new_accommodation_type_group  -- to get occurrences where Hotel-like -> Apartment-like vice versa (type group)
ORDER BY abc_class, accommodation_id
)

# Breakdown on how many items (%) are changing an accommodation type from hotel-like to apartment-like and vice versa.
SELECT
  COUNT(*) AS total_group_changes,
  ROUND(SUM(CASE WHEN old_accommodation_type_group = 'Hotel-like' AND new_accommodation_type_group = 'Apartment-like' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS pct_hotel_to_apartment,
  ROUND(SUM(CASE WHEN old_accommodation_type_group = 'Apartment-like' AND new_accommodation_type_group = 'Hotel-like' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS pct_apartment_to_hotel,
  SUM(CASE WHEN old_accommodation_type_group = 'Hotel-like' AND new_accommodation_type_group = 'Apartment-like' THEN 1 ELSE 0 END) AS count_hotel_to_apartment,
  SUM(CASE WHEN old_accommodation_type_group = 'Apartment-like' AND new_accommodation_type_group = 'Hotel-like' THEN 1 ELSE 0 END) AS count_apartment_to_hotel
FROM type_group_changes;