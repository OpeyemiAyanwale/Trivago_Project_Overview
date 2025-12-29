WITH ab_accoms AS (
  SELECT accommodation_id, abc_dynamic, impressions
  FROM `trv-data-tenant-content-prod.content_core_inventory_reports.monthly_performance`
  WHERE ymd = "2024-05-01"
  AND abc_dynamic IN ('D1','D2', 'D3')
  AND impressions IS NOT NULL
),


from_partners AS (
  SELECT key.partner_id, identity_info.accommodation_id, data.accommodation_type, data.name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.connectivity_identified_master_data_proto`
  WHERE key.partner_id IN (626, 406)
),


from_trv AS (
  SELECT key.accommodation_id, name AS trv_name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.content_synchronised_accommodation_accommodation`
)

SELECT
  ab_accoms.accommodation_id AS item_id,
  ab_accoms.abc_dynamic,
  from_partners.partner_id,
  from_partners.accommodation_id,
  MAX(CASE WHEN from_partners.partner_id = 626 THEN from_partners.name END) AS bcom_name,
  MAX(CASE WHEN from_partners.partner_id = 406 THEN from_partners.name END) AS expedia_name,
  from_trv.trv_name,
  ab_accoms.impressions
FROM ab_accoms
INNER JOIN from_partners ON ab_accoms.accommodation_id = from_partners.accommodation_id
INNER JOIN from_trv ON from_partners.accommodation_id = from_trv.accommodation_id
GROUP BY ab_accoms.accommodation_id, ab_accoms.abc_dynamic, from_partners.partner_id, from_partners.accommodation_id, from_trv.trv_name, ab_accoms.impressions;
