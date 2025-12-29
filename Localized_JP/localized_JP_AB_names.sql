WITH non_localized_jp_hotels AS (
  SELECT DISTINCT item_id, abc_dynamic, localized_name_present
  FROM `trv-data-tenant-content-prod.cu_accommodation_profile_int.non_localized_JP_AB_hotels`
), 

unfilt_a_accomm AS (
  SELECT DISTINCT a.key.accommodation_id AS accommodation_id, a.name AS accomm_name, a.accommodation_type_id, b.country_id
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_table_snapshots.content_synchronised_accommodation_accommodation` a
  JOIN `trv-data-tenant-content-prod.content_aux.city_to_country_today` b ON a.locality_id = b.city_id
  JOIN non_localized_jp_hotels c ON a.key.accommodation_id = c.item_id
  WHERE a.ymd = '2024-09-01'
    AND c.abc_dynamic IN ('A', 'B')
    AND b.country_id != 85 -- Exclude Japan
), 

item2_partner_filt AS (
  SELECT DISTINCT a.item_id AS accommodation_id, a.partner_id, a.partner_reference, b.accomm_name, b.accommodation_type_id
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_table_snapshots.global_trivago_item2partner` a
  JOIN unfilt_a_accomm b ON a.item_id = b.accommodation_id
  WHERE a.ymd = '2024-09-01' AND a.status = 5
), 

partner_import_filt AS (
  SELECT DISTINCT b.accommodation_id, b.accomm_name, b.accommodation_type_id, a.partner_id, a.partner_reference, a.name AS part_imp_name,
    REGEXP_CONTAINS(TRIM(a.name), '[\u3041-\u3096\u30A0-\u30FF\u3400-\u4DB5\u4E00-\u9FCB\uF900-\uFA6A\u2E80-\u2FD5\uFF5F-\uFF9F\u31F0-\u31FF\u3220-\u3243\u3280-\u337F]') AS jp_char_check
  FROM `trv-data-tenant-content-prod.ingestion_prod_kafka_table_snapshots.global_trv_bulk_partner_import` a
  JOIN item2_partner_filt b ON a.partner_id = b.partner_id AND a.partner_reference = b.partner_reference
  WHERE a.ymd = '2024-09-01'
)

-- Final, corrected logic ensuring accurate representation
SELECT 
  DISTINCT partner_import_filt.accommodation_id,
  partner_import_filt.accomm_name,
  partner_import_filt.accommodation_type_id,
  ANY_VALUE(partner_import_filt.partner_id) AS partner_id,
  ANY_VALUE(partner_import_filt.partner_reference) AS partner_reference,
  ANY_VALUE(partner_import_filt.part_imp_name) AS part_imp_name,
  partner_import_filt.jp_char_check,
  IF(
    REGEXP_CONTAINS(TRIM(ANY_VALUE(partner_import_filt.part_imp_name)), '[\u3041-\u3096\u30A0-\u30FF\u3400-\u4DB5\u4E00-\u9FCB\uF900-\uFA6A\u2E80-\u2FD5\uFF5F-\uFF9F\u31F0-\u31FF\u3220-\u3243\u3280-\u337F]'),
    1,
    0
  ) AS localized_name_present -- Use calculated presence of Japanese characters
FROM 
  partner_import_filt
JOIN 
  non_localized_jp_hotels c 
ON 
  c.item_id = partner_import_filt.accommodation_id
WHERE 
  partner_import_filt.jp_char_check IS TRUE
GROUP BY 
  partner_import_filt.accommodation_id,
  partner_import_filt.accomm_name,
  partner_import_filt.accommodation_type_id,
  partner_import_filt.jp_char_check;