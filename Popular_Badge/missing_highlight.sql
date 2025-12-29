-- Number of 'Popular Choice' Accommodations Missing Hotel Highlights
WITH most_popular AS (
  SELECT key.accommodation_id
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_batch_table_snapshots.content_synchronised_accommodation_label_most_popular`
  WHERE ymd = CURRENT_DATE() - 1
),

accommodation_details AS (
  SELECT key.accommodation_id, accommodation_type_id, star_rating, review_rating AS tRI_value, review_count
  FROM `ingestion_prod_kafka_table_snapshots.content_synchronised_accommodation_accommodation`
  WHERE ymd = CURRENT_DATE() - 1
),

joined_data AS (
  SELECT mp.accommodation_id, ad.accommodation_type_id, ad.star_rating, ad.tRI_value, ad.review_count
  FROM most_popular mp
  JOIN accommodation_details ad
  ON mp.accommodation_id = ad.accommodation_id
),

monthly_performance AS (
  SELECT accommodation_id, destination_id, abc_dynamic
  FROM `content_core_inventory_reports.monthly_performance`
  WHERE ymd = "2024-07-01"
),

joined_with_performance AS (
  SELECT jd.accommodation_id, jd.accommodation_type_id, jd.star_rating, jd.tRI_value, jd.review_count, mpf.destination_id, mpf.abc_dynamic
  FROM joined_data jd
  LEFT JOIN monthly_performance mpf
  ON jd.accommodation_id = mpf.accommodation_id
  WHERE mpf.destination_id IS NOT NULL AND mpf.abc_dynamic IS NOT NULL
),

hotel_highlights AS (
  SELECT id AS accommodation_id
  FROM `trv-data-tenant-content-prod.content_accommodation_highlights.SCC-14180-highlights-finalised`
),

missing_highlights AS (
  SELECT jwp.accommodation_id, jwp.accommodation_type_id, jwp.star_rating, jwp.tRI_value, jwp.review_count, jwp.destination_id
  FROM joined_with_performance jwp
  LEFT JOIN hotel_highlights hh
  ON jwp.accommodation_id = hh.accommodation_id
  WHERE hh.accommodation_id IS NULL
)

SELECT 
  COUNT(DISTINCT accommodation_id) as missing_highlights_count,
  accommodation_type_id,
  COUNT(accommodation_id) AS count
FROM missing_highlights
GROUP BY accommodation_type_id
ORDER BY count DESC;