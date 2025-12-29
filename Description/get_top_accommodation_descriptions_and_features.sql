-- top accommodation = accommodation with good impressions
-- why not abc_dynamic = 'A'? Because abc_dynamic is based on clickouts and here we look for 
-- accommodations with impressions on content
WITH top_accommodations AS (
  SELECT
    accommodation_id,
    abc_dynamic
  FROM `trv-hs-src-data-lake-prod.dock.SCC-13799--inventory-report`
  WHERE
    status = TRUE
    AND impressions >= 2000 -- in order to get about 170K accommodations
),
-- get all features for top accommodations
features AS (
  SELECT top_accommodations.accommodation_id, ARRAY_AGG(feature_name.value.name) available_features
  FROM top_accommodations
  LEFT JOIN `trv-hs-src-data-lake-prod.content__accommodation.mv_accommodation_feature` features
    ON top_accommodations.accommodation_id = features.key.accommodation_id
  LEFT JOIN `trv-hs-src-data-lake-prod.content__catalog.mv_accommodation_feature` feature_name
    ON features.key.feature_id = feature_name.key.feature_id
  WHERE feature_name.value.name IS NOT NULL
  GROUP BY 1
  HAVING ARRAY_AGG(feature_name.value.name) IS NOT NULL
),
-- get english descriptions for top accommodations
all_descriptions AS (
  SELECT
    description.key.accommodation_id,
    description.value.*,
    top_accommodations.abc_dynamic
  FROM top_accommodations
  LEFT JOIN `trv-hs-src-data-lake-prod.content__accommodation.mv_description` description
    ON top_accommodations.accommodation_id = description.key.accommodation_id
  WHERE key.language_tag = 'en'
)

SELECT *
FROM features
INNER JOIN all_descriptions
  ON features.accommodation_id = all_descriptions.accommodation_id