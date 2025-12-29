SELECT *
FROM `trv-data-tenant-content-prod.cu_accommodation_profile_int.partner_import_name_consolidation_multi`
WHERE TRUE
 AND current_name != new_name
 AND rank_freshness = 1
 AND (
   booking IS TRUE
   OR expedia IS TRUE
   OR ubio_google IS TRUE
   OR ubio_bcom IS TRUE
   OR ubio_tripadvisor IS TRUE
   OR service_desk IS TRUE
   OR trusted_partner_chain IS TRUE
)
 AND lev_similarity > 0.5
ORDER BY accommodation_id, rank_freshness ASC



