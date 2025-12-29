-- Extract ratings from Booking with rounded values
WITH booking_ratings AS (
SELECT 
    identity_info.accommodation_id,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'cleanliness' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS cleanliness,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'staff' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS service,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'location' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS location,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'comfort' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS comfort,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'facilities' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS facilities,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'amenities' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS amenities
  FROM 
    `trv-data-tenant-content-prod.content_import_ubio.SCC-14298-bcom-20240820-ratings`,
    UNNEST(data.aspect_ratings) AS aspect_ratings
  GROUP BY 
    identity_info.accommodation_id
),

-- Extract ratings from Google using positive and negative sentiments with rounded values
google_ratings AS (
  SELECT 
    g.identity_info.accommodation_id,
    ROUND(AVG(CASE WHEN r.name = 'cleanliness' THEN (r.sentiment.positive / NULLIF((r.sentiment.positive + r.sentiment.negative), 0)) * 10 ELSE NULL END), 0) AS cleanliness,
    ROUND(AVG(CASE WHEN r.name = 'service' THEN (r.sentiment.positive / NULLIF((r.sentiment.positive + r.sentiment.negative), 0)) * 10 ELSE NULL END), 0) AS service,
    ROUND(AVG(CASE WHEN r.name = 'location' THEN (r.sentiment.positive / NULLIF((r.sentiment.positive + r.sentiment.negative), 0)) * 10 ELSE NULL END), 0) AS location,
    ROUND(AVG(CASE WHEN r.name = 'atmosphere' THEN (r.sentiment.positive / NULLIF((r.sentiment.positive + r.sentiment.negative), 0)) * 10 ELSE NULL END), 0) AS comfort
  FROM 
    `trv-data-tenant-content-prod.content_import_ubio.v_google-ratings-dedup` g,
    UNNEST(g.data.review_mention_ratings) AS r
  GROUP BY 
    g.identity_info.accommodation_id
),

-- Extract ratings from TripAdvisor and scale to 10 with rounded values
tripadvisor_ratings AS (
  SELECT 
    t.identity_info.accommodation_id,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'cleanliness' THEN (aspect_ratings.rating.value * 2) ELSE NULL END), 0) AS cleanliness,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'service' THEN (aspect_ratings.rating.value * 2) ELSE NULL END), 0) AS service,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'location' THEN (aspect_ratings.rating.value * 2) ELSE NULL END), 0) AS location
  FROM 
    `trv-data-tenant-content-prod.content_import_ubio.v_tripadvisor-ratings-dedup` t,
    UNNEST(t.data.aspect_ratings) AS aspect_ratings
  GROUP BY 
    t.identity_info.accommodation_id
),

-- Combine all ratings with rounded values using UNION ALL
combined_ratings AS (
  SELECT 
    accommodation_id,
    cleanliness,
    service,
    location,
    comfort,
    facilities
  FROM
    booking_ratings
  UNION ALL
  SELECT 
    accommodation_id,
    cleanliness,
    service,
    location,
    comfort,
    NULL AS facilities
  FROM
    google_ratings
  UNION ALL
  SELECT 
    accommodation_id,
    cleanliness,
    service,
    location,
    NULL AS comfort,
    NULL AS facilities
  FROM
    tripadvisor_ratings
),

-- Join combined ratings with ABC breakdown table to analyze coverage with rounded values
combined_with_abc AS (
  SELECT 
    c.accommodation_id,
    MAX(c.cleanliness) AS cleanliness,
    MAX(c.service) AS service,
    MAX(c.location) AS location,
    MAX(c.comfort) AS comfort,
    MAX(c.facilities) AS facilities,
    a.abc_class
  FROM 
    combined_ratings c
  JOIN 
    `trv-data-tenant-content-prod.content_aux.accommodation_abcd_latest` a
  ON 
    c.accommodation_id = a.accommodation_id
  GROUP BY 
    c.accommodation_id, 
    a.abc_class
)

-- Detailed list of accommodations with aspect ratings and ABC classification
SELECT 
  accommodation_id,
  cleanliness,
  service,
  location,
  comfort,
  facilities,
  abc_class
FROM 
  combined_with_abc;

######################################################################################
-- ABC breakdown to analyze coverage for all the three sources
-- Extract ratings from Booking with rounded values
WITH booking_ratings AS (
  SELECT 
    identity_info.accommodation_id,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'cleanliness' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS cleanliness,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'staff' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS service,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'location' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS location,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'comfort' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS comfort,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'facilities' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS facilities,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'amenities' THEN aspect_ratings.rating.value ELSE NULL END), 0) AS amenities
  FROM 
    `trv-data-tenant-content-prod.content_import_ubio.SCC-14298-bcom-20240820-ratings`,
    UNNEST(data.aspect_ratings) AS aspect_ratings
  GROUP BY 
    identity_info.accommodation_id
),

-- Extract ratings from Google using positive and negative sentiments with rounded values
google_ratings AS (
  SELECT 
    g.identity_info.accommodation_id,
    ROUND(AVG(CASE WHEN r.name = 'cleanliness' THEN (r.sentiment.positive / NULLIF((r.sentiment.positive + r.sentiment.negative), 0)) * 10 ELSE NULL END), 0) AS cleanliness,
    ROUND(AVG(CASE WHEN r.name = 'service' THEN (r.sentiment.positive / NULLIF((r.sentiment.positive + r.sentiment.negative), 0)) * 10 ELSE NULL END), 0) AS service,
    ROUND(AVG(CASE WHEN r.name = 'location' THEN (r.sentiment.positive / NULLIF((r.sentiment.positive + r.sentiment.negative), 0)) * 10 ELSE NULL END), 0) AS location,
    ROUND(AVG(CASE WHEN r.name = 'atmosphere' THEN (r.sentiment.positive / NULLIF((r.sentiment.positive + r.sentiment.negative), 0)) * 10 ELSE NULL END), 0) AS comfort
  FROM 
    `trv-data-tenant-content-prod.content_import_ubio.v_google-ratings-dedup` g,
    UNNEST(g.data.review_mention_ratings) AS r
  GROUP BY 
    g.identity_info.accommodation_id
),

-- Extract ratings from TripAdvisor and scale to 10 with rounded values
tripadvisor_ratings AS (
  SELECT 
    t.identity_info.accommodation_id,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'cleanliness' THEN (aspect_ratings.rating.value * 2) ELSE NULL END), 0) AS cleanliness,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'service' THEN (aspect_ratings.rating.value * 2) ELSE NULL END), 0) AS service,
    ROUND(MAX(CASE WHEN aspect_ratings.name = 'location' THEN (aspect_ratings.rating.value * 2) ELSE NULL END), 0) AS location
  FROM 
    `trv-data-tenant-content-prod.content_import_ubio.v_tripadvisor-ratings-dedup` t,
    UNNEST(t.data.aspect_ratings) AS aspect_ratings
  GROUP BY 
    t.identity_info.accommodation_id
),

-- Combine all ratings with rounded values using UNION ALL
combined_ratings AS (
  SELECT 
    accommodation_id,
    cleanliness,
    service,
    location,
    comfort,
    facilities
  FROM
    booking_ratings
  UNION ALL
  SELECT 
    accommodation_id,
    cleanliness,
    service,
    location,
    comfort,
    NULL AS facilities
  FROM
    google_ratings
  UNION ALL
  SELECT 
    accommodation_id,
    cleanliness,
    service,
    location,
    NULL AS comfort,
    NULL AS facilities
  FROM
    tripadvisor_ratings
),

-- Join combined ratings with ABC breakdown table to analyze coverage with rounded values
combined_with_abc AS (
  SELECT 
    c.accommodation_id,
    MAX(c.cleanliness) AS cleanliness,
    MAX(c.service) AS service,
    MAX(c.location) AS location,
    MAX(c.comfort) AS comfort,
    MAX(c.facilities) AS facilities,
    a.abc_class
  FROM 
    combined_ratings c
  JOIN 
    `trv-data-tenant-content-prod.content_aux.accommodation_abcd_latest` a
  ON 
    c.accommodation_id = a.accommodation_id
  GROUP BY 
    c.accommodation_id, 
    a.abc_class
)

-- Coverage analysis to count the number of accommodations in each ABC class
SELECT 
  abc_class,
  COUNT(accommodation_id) AS accommodation_count
FROM 
  combined_with_abc
GROUP BY 
  abc_class
ORDER BY 
  abc_class;