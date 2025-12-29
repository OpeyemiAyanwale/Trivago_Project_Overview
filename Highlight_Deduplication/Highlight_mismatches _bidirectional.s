--WITH mismatches AS (
  WITH abc_accoms AS (
  SELECT accommodation_id, abc_class
  FROM `trv-data-tenant-content-prod.content_aux.accommodation_abcd_latest`
  WHERE abc_class IN ('A', 'B', 'C1')
),

-- Highlight tables with content
spa_highlights AS (
  SELECT DISTINCT a.key.accommodation_id, lh.language_code, h.title, h.body
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_accommodation_highlight` a
  JOIN UNNEST(localized_highlights) AS lh
  JOIN UNNEST(lh.highlights) AS h
  WHERE lh.language_code = 'en'
    AND a.key.ctest_id IS NULL
    AND h.metadata.primary_sub_theme_id = 401
),

restaurant_highlights AS (
  SELECT DISTINCT a.key.accommodation_id, lh.language_code, h.title, h.body
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_accommodation_highlight` a
  JOIN UNNEST(localized_highlights) AS lh
  JOIN UNNEST(lh.highlights) AS h
  WHERE lh.language_code = 'en'
    AND a.key.ctest_id IS NULL
    AND h.metadata.primary_sub_theme_id = 107
),

pool_highlights AS (
  SELECT DISTINCT a.key.accommodation_id, lh.language_code, h.title, h.body
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_accommodation_highlight` a
  JOIN UNNEST(localized_highlights) AS lh
  JOIN UNNEST(lh.highlights) AS h
  WHERE lh.language_code = 'en'
    AND a.key.ctest_id IS NULL
    AND h.metadata.primary_sub_theme_id = 313
),

-- Feature tables
spa_features AS (
  SELECT DISTINCT key.accommodation_id
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_synchronised_accommodation_accommodation_feature_v2`
  WHERE key.accommodation_feature_id = 60
),

restaurant_features AS (
  SELECT DISTINCT key.accommodation_id
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_synchronised_accommodation_accommodation_feature_v2`
  WHERE key.accommodation_feature_id = 47
),

pool_features AS (
  SELECT DISTINCT key.accommodation_id
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_synchronised_accommodation_accommodation_feature_v2`
  WHERE key.accommodation_feature_id = 658
)

-- Mismatches
SELECT 
  a.accommodation_id,
  a.abc_class,
  sh.title,
  sh.body,
  'spa' AS theme_name,
  'feature_missing' AS issue
FROM spa_highlights sh
JOIN abc_accoms a ON sh.accommodation_id = a.accommodation_id
LEFT JOIN spa_features sf ON sh.accommodation_id = sf.accommodation_id
WHERE sf.accommodation_id IS NULL

UNION ALL

SELECT 
  a.accommodation_id,
  a.abc_class,
  NULL AS title,
  NULL AS body,
  'spa' AS theme_name,
  'missing_highlight' AS issue
FROM spa_features sf
JOIN abc_accoms a ON sf.accommodation_id = a.accommodation_id
LEFT JOIN spa_highlights sh ON sf.accommodation_id = sh.accommodation_id
WHERE sh.accommodation_id IS NULL

UNION ALL

SELECT 
  a.accommodation_id,
  a.abc_class,
  rh.title,
  rh.body,
  'restaurant' AS theme_name,
  'feature_missing' AS issue,
FROM restaurant_highlights rh
JOIN abc_accoms a ON rh.accommodation_id = a.accommodation_id
LEFT JOIN restaurant_features rf ON rh.accommodation_id = rf.accommodation_id
WHERE rf.accommodation_id IS NULL

UNION ALL

SELECT 
  a.accommodation_id,
  a.abc_class,
  NULL AS title,
  NULL AS body,
  'restaurant' AS theme_name,
  'missing_highlight' AS issue
FROM restaurant_features rf
JOIN abc_accoms a ON rf.accommodation_id = a.accommodation_id
LEFT JOIN restaurant_highlights rh ON rf.accommodation_id = rh.accommodation_id
WHERE rh.accommodation_id IS NULL

UNION ALL

SELECT 
  a.accommodation_id,
  a.abc_class,
  ph.title,
  ph.body,
  'pool' AS theme_name,
  'feature_missing' AS issue, 
FROM pool_highlights ph
JOIN abc_accoms a ON ph.accommodation_id = a.accommodation_id
LEFT JOIN pool_features pf ON ph.accommodation_id = pf.accommodation_id
WHERE pf.accommodation_id IS NULL

UNION ALL

SELECT 
  a.accommodation_id,
  a.abc_class,
  NULL AS title,
  NULL AS body,
  'pool' AS theme_name,
  'missing_highlight' AS issue,
FROM pool_features pf
JOIN abc_accoms a ON pf.accommodation_id = a.accommodation_id
LEFT JOIN pool_highlights ph ON pf.accommodation_id = ph.accommodation_id
WHERE ph.accommodation_id IS NULL

--)


/*SELECT 
  theme_name,
  abc_class,
  issue,
  COUNT(DISTINCT accommodation_id) AS num_affected_accommodations
FROM mismatches
GROUP BY theme_name, issue, abc_class
ORDER BY theme_name, issue, abc_class;*/

