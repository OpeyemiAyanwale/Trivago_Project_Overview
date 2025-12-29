--- Identified Accommodations with Multiple Chains
WITH MultipleChains AS (
    SELECT 
        accommodation_id
    FROM 
        `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
    GROUP BY 
        accommodation_id
    HAVING 
        COUNT(DISTINCT chain_id) > 1
),

DetailedChains AS (
    SELECT 
        a.accommodation_id, 
        a.chain_id,
        p.chain_name,
        partner_id  -- Directly taking partner_id
    FROM 
        `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain` a
    JOIN 
        `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-chain_to_partners` p
    ON 
        a.chain_id = p.chain_id
    JOIN 
        UNNEST(p.partner_ids) AS partner_id  -- Unnest partner_ids array into individual rows
    JOIN 
        MultipleChains mc
    ON 
        a.accommodation_id = mc.accommodation_id
)

-- Aggregating distinct data 
SELECT 
    accommodation_id,
    STRING_AGG(DISTINCT CAST(chain_id AS STRING), ', ') AS chains,
    STRING_AGG(DISTINCT chain_name, ', ') AS chain_names,
    STRING_AGG(DISTINCT CAST(partner_id AS STRING), ', ') AS partner_ids
FROM 
    DetailedChains
GROUP BY 
    accommodation_id;


##################################################################

--retrieves a list of chains, their aggregated, distinct partner IDs and count of these distinct partners
SELECT 
    chain_id,
    chain_name,
    ARRAY_AGG(DISTINCT partner_id) AS partner_ids,
    COUNT(DISTINCT partner_id) AS partner_count
FROM (
    SELECT 
        chain_id,
        chain_name,
        partner_id
    FROM 
        `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-chain_to_partners`,
        UNNEST(partner_ids) AS partner_id  
) AS flattened
GROUP BY 
    chain_id, chain_name
ORDER BY 
    partner_count DESC;
