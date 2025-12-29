--Query for AB accommodations with a single connection to Booking.com:
WITH ab_accoms AS (
  SELECT key.item_id, abc_dynamic
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.hive__default_trivago_analytic_item_content_score_abc`
  WHERE abc_dynamic IN ('A','B')
),

from_partners AS (
  SELECT key.partner_id, identity_info.accommodation_id, data.name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.connectivity_identified_master_data_proto`
  WHERE key.partner_id = 626  -- Only focusing on Booking.com
),

-- Count booking connections per accommodation
booking_count AS (
  SELECT accommodation_id, 
         COUNT(*) AS num_connections
  FROM from_partners
  GROUP BY accommodation_id
)

-- Select accommodations with exactly one Booking.com connection
SELECT
  ab_accoms.item_id,
  ab_accoms.abc_dynamic,
  from_partners.name AS bcom_name,
  booking_count.accommodation_id
FROM ab_accoms
JOIN from_partners ON ab_accoms.item_id = from_partners.accommodation_id
JOIN booking_count ON from_partners.accommodation_id = booking_count.accommodation_id
WHERE booking_count.num_connections = 1;


--Query for AB accommodations with multiple connections to Booking.com:
WITH ab_accoms AS (
  SELECT key.item_id, abc_dynamic
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.hive__default_trivago_analytic_item_content_score_abc`
  WHERE abc_dynamic IN ('A','B')
),

from_partners AS (
  SELECT key.partner_id, identity_info.accommodation_id, data.name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.connectivity_identified_master_data_proto`
  WHERE key.partner_id = 626  -- Only focusing on Booking.com
),

-- Count booking connections per accommodation
booking_count AS (
  SELECT accommodation_id, 
         COUNT(*) AS num_connections
  FROM from_partners
  GROUP BY accommodation_id
)

-- Select accommodations with multiple Booking.com connections
SELECT
  ab_accoms.item_id,
  ab_accoms.abc_dynamic,
  from_partners.name AS bcom_name,
  booking_count.accommodation_id
FROM ab_accoms
JOIN from_partners ON ab_accoms.item_id = from_partners.accommodation_id
JOIN booking_count ON from_partners.accommodation_id = booking_count.accommodation_id
WHERE booking_count.num_connections > 1;

##################################### FOR C Accommodations ##################################################
--Query for C accommodations with a single connection to Booking.com:
WITH ab_accoms AS (
  SELECT key.item_id, abc_dynamic
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.hive__default_trivago_analytic_item_content_score_abc`
  WHERE abc_dynamic IN ('C1','C2', 'C3')
),

from_partners AS (
  SELECT key.partner_id, identity_info.accommodation_id, data.name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.connectivity_identified_master_data_proto`
  WHERE key.partner_id = 626  -- Only focusing on Booking.com
),

-- Count booking connections per accommodation
booking_count AS (
  SELECT accommodation_id, 
         COUNT(*) AS num_connections
  FROM from_partners
  GROUP BY accommodation_id
)

-- Select accommodations with exactly one Booking.com connection
SELECT
  ab_accoms.item_id,
  ab_accoms.abc_dynamic,
  from_partners.name AS bcom_name,
  booking_count.accommodation_id
FROM ab_accoms
JOIN from_partners ON ab_accoms.item_id = from_partners.accommodation_id
JOIN booking_count ON from_partners.accommodation_id = booking_count.accommodation_id
WHERE booking_count.num_connections = 1;

--Query for C accommodations with multiple connections to Booking.com:
WITH ab_accoms AS (
  SELECT key.item_id, abc_dynamic
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.hive__default_trivago_analytic_item_content_score_abc`
  WHERE abc_dynamic IN ('C1','C2', 'C3')
),

from_partners AS (
  SELECT key.partner_id, identity_info.accommodation_id, data.name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.connectivity_identified_master_data_proto`
  WHERE key.partner_id = 626  -- Only focusing on Booking.com
),

-- Count booking connections per accommodation
booking_count AS (
  SELECT accommodation_id, 
         COUNT(*) AS num_connections
  FROM from_partners
  GROUP BY accommodation_id
)

-- Select accommodations with multiple Booking.com connections
SELECT
  ab_accoms.item_id,
  ab_accoms.abc_dynamic,
  from_partners.name AS bcom_name,
  booking_count.accommodation_id
FROM ab_accoms
JOIN from_partners ON ab_accoms.item_id = from_partners.accommodation_id
JOIN booking_count ON from_partners.accommodation_id = booking_count.accommodation_id
WHERE booking_count.num_connections > 1;

##################################### FOR D Accommodations ##################################################
--Query for D accommodations with a single connection to Booking.com:
WITH ab_accoms AS (
  SELECT key.item_id, abc_dynamic
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.hive__default_trivago_analytic_item_content_score_abc`
  WHERE abc_dynamic IN ('D1','D2','D3')
),

from_partners AS (
  SELECT key.partner_id, identity_info.accommodation_id, data.name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.connectivity_identified_master_data_proto`
  WHERE key.partner_id = 626  -- Only focusing on Booking.com
),

-- Count booking connections per accommodation
booking_count AS (
  SELECT accommodation_id, 
         COUNT(*) AS num_connections
  FROM from_partners
  GROUP BY accommodation_id
)

-- Select accommodations with exactly one Booking.com connection
SELECT
  ab_accoms.item_id,
  ab_accoms.abc_dynamic,
  from_partners.name AS bcom_name,
  booking_count.accommodation_id
FROM ab_accoms
JOIN from_partners ON ab_accoms.item_id = from_partners.accommodation_id
JOIN booking_count ON from_partners.accommodation_id = booking_count.accommodation_id
WHERE booking_count.num_connections = 1;

--Query for D accommodations with multiple connections to Booking.com:
WITH ab_accoms AS (
  SELECT key.item_id, abc_dynamic
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.hive__default_trivago_analytic_item_content_score_abc`
  WHERE abc_dynamic IN ('D1','D2', 'D3')
),

from_partners AS (
  SELECT key.partner_id, identity_info.accommodation_id, data.name
  FROM `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.connectivity_identified_master_data_proto`
  WHERE key.partner_id = 626  -- Only focusing on Booking.com
),

-- Count booking connections per accommodation
booking_count AS (
  SELECT accommodation_id, 
         COUNT(*) AS num_connections
  FROM from_partners
  GROUP BY accommodation_id
)

-- Select accommodations with multiple Booking.com connections
SELECT
  ab_accoms.item_id,
  ab_accoms.abc_dynamic,
  from_partners.name AS bcom_name,
  booking_count.accommodation_id
FROM ab_accoms
JOIN from_partners ON ab_accoms.item_id = from_partners.accommodation_id
JOIN booking_count ON from_partners.accommodation_id = booking_count.accommodation_id
WHERE booking_count.num_connections > 1;

