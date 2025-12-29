WITH CartesianData AS (
  SELECT 
    h1.accommodation_id,
    h1.highlight_id AS h1_highlight_id,
    h1.content AS h1_content,
    --h1.title AS h1_title, 
    h1.themes AS h1_themes,
    h1.ranking AS h1_ranking,
    h1.content_type AS h1_content_type,
    h2.highlight_id AS h2_highlight_id,
    h2.content AS h2_content,
    --h2.title AS h2_title,
    h2.themes AS h2_themes,
    h2.ranking AS h2_ranking,
    h2.content_type AS h2_content_type,
    ca.cos_distance,
    ca.run_id,
    ARRAY_AGG(h1.highlight_id) OVER (PARTITION BY h1.accommodation_id) AS all_highlights
  FROM `trv-data-tenant-content-prod.hotel_highlights_v2.cartesian_analysis` ca
  WHERE h1.accommodation_id IS NOT NULL 
    AND ca.run_id = 'SCC-14391-regenerate-metadata~snapshot-2025-02-17'
),

TitleData AS (
  SELECT 
    accommodation_id,
    highlight_id,
    title,
    run_id
  FROM `trv-data-tenant-content-prod.hotel_highlights_v2.generation`
  WHERE run_id = 'SCC-14391-regenerate-metadata~snapshot-2025-02-17'
),

FilteredData AS (
  SELECT 
    accommodation_id,
    highlight_id,
    is_valid,
    filtered_by_body,
    filtered_by_duplicate,
    filtered_by_title,
    run_id
  FROM `trv-data-tenant-content-prod.hotel_highlights_v2.filtering`
  WHERE run_id = 'SCC-14391-regenerate-metadata~snapshot-2025-02-17'
),

ThemeData AS (
  SELECT 
    accommodation_id,
    highlight_id,
    primary_theme_id,
    primary_sub_theme_id,
    sub_theme_score,
    run_id
  FROM `trv-data-tenant-content-prod.hotel_highlights_v2.theme_classification`
  WHERE run_id = 'SCC-14391-regenerate-metadata~snapshot-2025-02-17'
)


SELECT 
  cd.accommodation_id,
  cd.h1_highlight_id,
  td1.title AS h1_title, -- Added: Title for h1
  cd.h1_content,
  cd.h1_themes,
  td_theme1.primary_theme_id AS h1_primary_theme_id,
  td_theme1.primary_sub_theme_id AS h1_primary_sub_theme_id, -- Added: primary subtheme for h1
  cd.h1_content_type, -- Added: metadata source (description/review) for h1
  cd.h2_highlight_id,
  td2.title AS h2_title, -- Added: Title for h2
  cd.h2_content,
  cd.h2_themes,
  td_theme2.primary_theme_id AS h2_primary_theme_id,
  td_theme2.primary_sub_theme_id AS h2_primary_sub_theme_id, -- Added: primary subtheme for h2
  cd.h2_content_type, -- Added: metadata source (description/review) for h2
  cd.cos_distance,
  cd.h1_ranking,
  cd.h2_ranking,
  fd.is_valid,
  fd.filtered_by_body,
  fd.filtered_by_duplicate,
  fd.filtered_by_title,
  CASE 
    WHEN cd.cos_distance < 0.25 THEN 'High Confidence Duplicate'
    WHEN cd.cos_distance BETWEEN 0.25 AND 0.3 THEN 'Near Duplicate'
    ELSE 'No Concern'
  END AS duplicate_confidence
FROM CartesianData cd
LEFT JOIN FilteredData fd 
  ON cd.accommodation_id = fd.accommodation_id 
  AND cd.h1_highlight_id = fd.highlight_id
LEFT JOIN ThemeData td_theme1 
  ON cd.h1_highlight_id = td_theme1.highlight_id
LEFT JOIN ThemeData td_theme2 
  ON cd.h2_highlight_id = td_theme2.highlight_id
LEFT JOIN TitleData td1 
  ON cd.h1_highlight_id = td1.highlight_id
LEFT JOIN TitleData td2 
  ON cd.h2_highlight_id = td2.highlight_id
WHERE cd.cos_distance < 0.3 -- threshold for duplicates
AND (fd.is_valid IS NULL OR fd.filtered_by_duplicate = FALSE) -- Identifies potential unfiltered duplicates
AND (fd.is_valid IS NULL OR fd.is_valid = TRUE)
AND cd.accommodation_id IN (6362, 6364, 6376, 15740, 16668, 52311, 52350, 704471, 2274122, 4188710, 7158228, 24720342, 24891904, 30962344); -- Filter for specific accommodation IDs