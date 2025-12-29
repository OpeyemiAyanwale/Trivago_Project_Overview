-- Highlight mismatches across SPA, RESTAURANT, POOL using synchronised features
-- These are cases where highlights exist, but features are missing

WITH spa_highlights AS (
  SELECT
    a.key.accommodation_id,
    lh.language_code,
    h.title,
    h.body,
    abc.abc_class,
    'spa' AS theme_name
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_accommodation_highlight` a
  JOIN UNNEST(localized_highlights) AS lh
  JOIN UNNEST(lh.highlights) AS h
  JOIN `trv-data-tenant-content-prod.content_aux.accommodation_abcd_latest` abc
    ON abc.accommodation_id = a.key.accommodation_id
  WHERE lh.language_code = 'en'
    AND a.key.ctest_id IS NULL
    AND h.metadata.primary_sub_theme_id = 401
    AND abc.abc_class IN ('A', 'B', 'C1')
),

restaurant_highlights AS (
  SELECT
    a.key.accommodation_id,
    lh.language_code,
    h.title,
    h.body,
    abc.abc_class,
    'restaurant' AS theme_name
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_accommodation_highlight` a
  JOIN UNNEST(localized_highlights) AS lh
  JOIN UNNEST(lh.highlights) AS h
  JOIN `trv-data-tenant-content-prod.content_aux.accommodation_abcd_latest` abc
    ON abc.accommodation_id = a.key.accommodation_id
  WHERE lh.language_code = 'en'
    AND a.key.ctest_id IS NULL
    AND h.metadata.primary_sub_theme_id = 107
    AND abc.abc_class IN ('A', 'B', 'C1')
),

pool_highlights AS (
  SELECT
    a.key.accommodation_id,
    lh.language_code,
    h.title,
    h.body,
    abc.abc_class,
    'pool' AS theme_name
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_accommodation_highlight` a
  JOIN UNNEST(localized_highlights) AS lh
  JOIN UNNEST(lh.highlights) AS h
  JOIN `trv-data-tenant-content-prod.content_aux.accommodation_abcd_latest` abc
    ON abc.accommodation_id = a.key.accommodation_id
  WHERE lh.language_code = 'en'
    AND a.key.ctest_id IS NULL
    AND h.metadata.primary_sub_theme_id = 313
    AND abc.abc_class IN ('A', 'B', 'C1')
),

spa_features AS (
  SELECT DISTINCT key.accommodation_id FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_synchronised_accommodation_accommodation_feature_v2`
  WHERE key.accommodation_feature_id = 60
),

restaurant_features AS (
  SELECT DISTINCT key.accommodation_id FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_synchronised_accommodation_accommodation_feature_v2`
  WHERE key.accommodation_feature_id = 47
),

pool_features AS (
  SELECT DISTINCT key.accommodation_id FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_tables.content_synchronised_accommodation_accommodation_feature_v2`
  WHERE key.accommodation_feature_id = 658
)

-- Summary of mismatched accommodations per theme
#all_mismatches AS (
  -- SPA mismatches
  SELECT
    sh.accommodation_id,
    sh.language_code,
    sh.title,
    sh.body,
    '60' AS feature_id,
    'missing_feature' AS feature_status,
    sh.abc_class,
    sh.theme_name
  FROM spa_highlights sh
  LEFT JOIN spa_features sf ON sh.accommodation_id = sf.accommodation_id
  WHERE sf.accommodation_id IS NULL

  UNION ALL

  -- RESTAURANT mismatches
  SELECT
    rh.accommodation_id,
    rh.language_code,
    rh.title,
    rh.body,
    '47' AS feature_id,
    'missing_feature' AS feature_status,
    rh.abc_class,
    rh.theme_name
  FROM restaurant_highlights rh
  LEFT JOIN restaurant_features rf ON rh.accommodation_id = rf.accommodation_id
  WHERE rf.accommodation_id IS NULL


  UNION ALL

  -- POOL mismatches
  SELECT
    ph.accommodation_id,
    ph.language_code,
    ph.title,
    ph.body,
    '658' AS feature_id,
    'missing_feature' AS feature_status,
    ph.abc_class,
    ph.theme_name
  FROM pool_highlights ph
  LEFT JOIN pool_features pf ON ph.accommodation_id = pf.accommodation_id
  WHERE pf.accommodation_id IS NULL
#)



-- Counting mismatches per theme
/*SELECT 
  theme_name,
  COUNT(DISTINCT accommodation_id) AS num_mismatched_accommodations
FROM all_mismatches
GROUP BY theme_name
ORDER BY num_mismatched_accommodations DESC;*/



-- Calculate mismatched ABC1 accommodations per theme and ABC class
/*SELECT 
  sh.theme_name,
  sh.abc_class,
  COUNT(DISTINCT sh.accommodation_id) AS num_distinct_mismatches
FROM spa_highlights sh
LEFT JOIN spa_features sf ON sh.accommodation_id = sf.accommodation_id
WHERE sf.accommodation_id IS NULL
GROUP BY sh.theme_name, sh.abc_class

UNION ALL

SELECT
  rh.theme_name,
  rh.abc_class,
  COUNT(DISTINCT rh.accommodation_id) AS num_distinct_mismatches
FROM restaurant_highlights rh
LEFT JOIN restaurant_features rf ON rh.accommodation_id = rf.accommodation_id
WHERE rf.accommodation_id IS NULL
GROUP BY rh.theme_name, rh.abc_class

UNION ALL

SELECT
  ph.theme_name,
  ph.abc_class,
  COUNT(DISTINCT ph.accommodation_id) AS num_distinct_mismatches
FROM pool_highlights ph
LEFT JOIN pool_features pf ON ph.accommodation_id = pf.accommodation_id
WHERE pf.accommodation_id IS NULL
GROUP BY ph.theme_name, ph.abc_class;*/
