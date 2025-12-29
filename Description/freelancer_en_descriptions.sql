-- english language descriptions from freelancer source
-- cpc revenue generating and abc classifiaction of items 
  WITH filtered_descriptions AS (
  SELECT
    d.text,
    d.accommodation_id,
    d.language_tag,
    d.updated_at,
    EXTRACT(YEAR FROM DATE(d.updated_at)) AS year
  FROM `trv-accomm-description-prod.unfiltered_descriptions_input.static_freelancer_descriptions` AS d
  WHERE
    d.language_tag = 'en'
),
revenue_data AS (
  SELECT
    m.accommodation_id,
    m.cpc_revenue
  FROM `trv-hs-src-data-lake-prod.content_core_inventory_reports.monthly_performance` AS m
  WHERE
    m.ymd = "2023-11-01"
),
accommodation_type_data AS (
  SELECT
    key.accommodation_type_id,
    value.name
  FROM `trv-hs-src-data-lake-prod.content__catalog.mv_accommodation_type`
),
unfiltered_accommodations AS (
  SELECT key.accommodation_id,
  value.accommodation_type_id
  FROM `trv-hs-src-data-lake-prod.content__accommodation.mv_accommodation_v2`
  GROUP BY key.accommodation_id,value.accommodation_type_id
),
abc_dynamic AS (
  SELECT key.item_id, value.abc_dynamic
  FROM `trv-hs-src-data-lake-prod.hive__default.mv_trivago_analytic_item_content_score_abc`

)
SELECT
  fd.accommodation_id,  
  ad.name AS accommodation_type,
  fd.text,
  fd.updated_at,
  fd.year,
  rd.cpc_revenue,
  abc.abc_dynamic,
  CASE
    WHEN rd.cpc_revenue >= 1000 THEN 'High Revenue'
    WHEN rd.cpc_revenue >= 500 AND rd.cpc_revenue < 1000 THEN 'Medium Revenue'
    WHEN rd.cpc_revenue < 500 THEN 'Low Revenue'
    ELSE 'No Revenue Data'
  END AS revenue_category
FROM filtered_descriptions AS fd
LEFT JOIN revenue_data AS rd
  ON fd.accommodation_id = rd.accommodation_id
LEFT JOIN unfiltered_accommodations AS ua
  ON fd.accommodation_id = ua.accommodation_id
LEFT JOIN accommodation_type_data AS ad
  ON ua.accommodation_type_id = ad.accommodation_type_id
LEFT JOIN abc_dynamic AS abc
  ON fd.accommodation_id = abc.item_id
WHERE lower(fd.language_tag)='en') 

