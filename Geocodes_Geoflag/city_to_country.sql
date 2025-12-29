SELECT 
    city_name, 
    country_name
FROM 
    `trv-data-tenant-content-prod.content_aux.city_to_country` 
WHERE 
    TIMESTAMP_TRUNC(_PARTITIONTIME, DAY) = TIMESTAMP("2024-10-28")