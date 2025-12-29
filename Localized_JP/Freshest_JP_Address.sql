--- Load and Filter Japanese Accommodations
WITH 
unfilt_a_accomm AS (
  SELECT 
    a.key.accommodation_id, 
    a.street_address AS accomm_addr, 
    a.accommodation_type_id
  FROM 
      `trv-data-tenant-content-prod.ingestion_prod_kafka_table_snapshots.content_synchronised_accommodation_accommodation` a
  JOIN 
      `trv-data-tenant-content-prod.content_aux.city_to_country_today` b
  ON 
      a.locality_id = b.city_id
  WHERE 
      a.ymd = "2024-09-01"  -- Use the latest available date
      AND b.country_id = 85  -- Focus on Japan
),

-- Join with `item2partner` to get the freshest references
item2_partner_filt AS (
  SELECT DISTINCT 
      a.item_id AS accommodation_id,
      a.partner_id, 
      a.partner_reference,
      b.accomm_addr,
      b.accommodation_type_id
  FROM 
      `trv-data-tenant-content-prod.ingestion_prod_kafka_table_snapshots.global_trivago_item2partner` a
  JOIN 
      unfilt_a_accomm b
  ON 
      a.item_id = b.accommodation_id
  WHERE 
      a.ymd = '2024-09-01'  -- Use the latest available date
      AND a.status = 5  -- Ensure freshest status
),

-- Fetching the freshest address from partner import data
partner_import_filt AS (
  SELECT
    b.accommodation_id,
    b.accomm_addr,
    b.accommodation_type_id,
    a.partner_id,
    a.partner_reference,
    TRIM(a.address) AS part_imp_addr,  -- Ensure clean formatting of addresses
    ROW_NUMBER() OVER (PARTITION BY b.accommodation_id ORDER BY a.ymd DESC) AS rn,
    REGEXP_CONTAINS(TRIM(a.address), '[\u3041-\u3096\u30A0-\u30FF\u4E00-\u9FAF\u3400-\u4DBF\uF900-\uFAFF]') AS jp_char_check
  FROM 
      `trv-data-tenant-content-prod.ingestion_prod_kafka_table_snapshots.global_trv_bulk_partner_import` a
  JOIN 
      item2_partner_filt b
  ON 
      a.partner_id = b.partner_id AND a.partner_reference = b.partner_reference
  WHERE 
      a.ymd = '2024-09-01'
)

-- Selecting the freshest address ensuring it contains Japanese characters
SELECT 
  accommodation_id,
  accomm_addr,
  accommodation_type_id,
  partner_id,
  partner_reference,
  part_imp_addr,
  jp_char_check
FROM 
  partner_import_filt
WHERE 
  jp_char_check IS TRUE
  AND rn = 1  -- Ensure only the freshest address is chosen
ORDER BY 
  accommodation_id;


-- Selecting only accommodation_id and partner import address (part_imp_addr)
/*SELECT 
  accommodation_id,
  part_imp_addr
FROM 
  partner_import_filt
WHERE 
  jp_char_check IS TRUE
  AND rn = 1  -- Ensure only the freshest address is chosen
ORDER BY 
  accommodation_id;*/
