-- SQL to extract relevant columns for specified aspect ratings from the Booking table
WITH booking_ratings AS (
  SELECT 
    identity_info.accommodation_id,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'cleanliness' THEN aspect_ratings.rating.value ELSE NULL END)) AS cleanliness,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'service' THEN aspect_ratings.rating.value ELSE NULL END)) AS service,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'location' THEN aspect_ratings.rating.value ELSE NULL END)) AS location,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'comfort' THEN aspect_ratings.rating.value ELSE NULL END)) AS comfort,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'facilities' THEN aspect_ratings.rating.value ELSE NULL END)) AS facilities,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'amenities' THEN aspect_ratings.rating.value ELSE NULL END)) AS amenities
  FROM 
    `trv-data-tenant-content-prod.content_import_ubio.SCC-14298-bcom-20240820-ratings`,
    UNNEST(data.aspect_ratings) AS aspect_ratings
  GROUP BY 
    identity_info.accommodation_id
)
SELECT 
  b.accommodation_id,
  b.cleanliness, 
  b.service, 
  b.location, 
  b.comfort, 
  b.facilities, 
  b.amenities,
  p.abc_dynamic 
FROM 
  booking_ratings b
JOIN 
  `content_core_inventory_reports.monthly_performance` p
ON 
  b.accommodation_id = p.accommodation_id
WHERE 
  p.ymd = '2024-07-01';


######################################################################
-- SQL to summarize the coverage in ABC breakdown
WITH booking_ratings AS (
  SELECT 
    identity_info.accommodation_id,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'cleanliness' THEN aspect_ratings.rating.value ELSE NULL END)) AS cleanliness,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'service' THEN aspect_ratings.rating.value ELSE NULL END)) AS service,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'location' THEN aspect_ratings.rating.value ELSE NULL END)) AS location,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'comfort' THEN aspect_ratings.rating.value ELSE NULL END)) AS comfort,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'facilities' THEN aspect_ratings.rating.value ELSE NULL END)) AS facilities,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'amenities' THEN aspect_ratings.rating.value ELSE NULL END)) AS amenities
  FROM 
    `trv-data-tenant-content-prod.content_import_ubio.SCC-14298-bcom-20240820-ratings`,
    UNNEST(data.aspect_ratings) AS aspect_ratings
  GROUP BY 
    identity_info.accommodation_id
),
coverage_analysis AS (
  SELECT 
    b.accommodation_id,
    p.abc_dynamic
  FROM 
    booking_ratings b
  JOIN 
    `content_core_inventory_reports.monthly_performance` p
  ON 
    b.accommodation_id = p.accommodation_id
  WHERE 
    p.ymd = '2024-07-01'
)
SELECT 
  abc_dynamic,
  COUNT(accommodation_id) AS accommodation_count
FROM 
  coverage_analysis
GROUP BY 
  abc_dynamic
ORDER BY 
  abc_dynamic;