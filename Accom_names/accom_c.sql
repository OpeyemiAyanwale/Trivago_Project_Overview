WITH ab_accoms AS (
  SELECT key.item_id, abc_dynamic
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.hive__default_trivago_analytic_item_content_score_abc`
  WHERE abc_dynamic IN ('C1','C2', 'C3')
),

from_partners AS (
  SELECT key.partner_id, identity_info.accommodation_id, data.accommodation_type, data.name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.connectivity_identified_master_data_proto`
  WHERE key.partner_id IN (626, 406)
),



from_trv AS (
  SELECT key.accommodation_id, name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.content_synchronised_accommodation_accommodation`
)

SELECT
  ab_accoms.item_id,
  ab_accoms.abc_dynamic,
  from_partners.partner_id,
  from_partners.accommodation_id,
  MAX(CASE WHEN from_partners.partner_id = 626 THEN from_partners.name END) AS bcom_name,
  MAX(CASE WHEN from_partners.partner_id = 406 THEN from_partners.name END) AS expedia_name,
  from_trv.name AS trv_name
FROM ab_accoms
INNER JOIN from_partners ON ab_accoms.item_id = from_partners.accommodation_id
INNER JOIN from_trv ON from_partners.accommodation_id = from_trv.accommodation_id
GROUP BY ab_accoms.item_id, ab_accoms.abc_dynamic, from_partners.partner_id, from_partners.accommodation_id, from_trv.name;
