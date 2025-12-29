-- To assign accommodations to their most relevant/appropriate chains and flag them accordingly --

SELECT * FROM `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain` LIMIT 100;


--Add a Flag Column Preferred and Non-Preferred Chains to accommodation chain table--
--ALTER TABLE `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
--ADD COLUMN is_preferred BOOLEAN;



--Creating/Updating the preferred_chains Table--
CREATE OR REPLACE TABLE `trv-data-tenant-content-prod.cu_accommodation_profile_int.preferred_chains` AS
WITH ChainPriority AS (
  SELECT 
      DISTINCT a.accommodation_id, 
      a.chain_id,
      ROW_NUMBER() OVER (PARTITION BY a.accommodation_id ORDER BY a.chain_id) AS rank
  FROM 
      `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain` a
  LEFT JOIN 
      `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-chain_to_partners` p
  ON 
      a.chain_id = p.chain_id
  LEFT JOIN 
      UNNEST(p.partner_ids) AS partner_id
  WHERE a.accommodation_id IN (
        SELECT accommodation_id 
        FROM `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
        GROUP BY accommodation_id
        HAVING COUNT(DISTINCT chain_id) > 1
  )
)
SELECT
    accommodation_id,
    chain_id
FROM 
    ChainPriority
WHERE 
    rank = 1;



-- Ensure Full Matching Before Updates: Validate the preferred_chains table--
SELECT *
FROM `trv-data-tenant-content-prod.cu_accommodation_profile_int.preferred_chains` AS pc
WHERE NOT EXISTS (
    SELECT 1
    FROM `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain` AS atc
    WHERE 
        pc.accommodation_id = atc.accommodation_id 
        AND pc.chain_id = atc.chain_id
);



-- Verify the content of preferred_chains table ---
SELECT * FROM `trv-data-tenant-content-prod.cu_accommodation_profile_int.preferred_chains` LIMIT 50;

--  Verify the content of accommodation_chains table --
SELECT * FROM `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain` LIMIT 50;



-- Flagging Preferred Chains
UPDATE
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain` a
SET
    is_preferred = TRUE
WHERE
    STRUCT(a.accommodation_id, a.chain_id) IN (
        SELECT
            STRUCT(accommodation_id, chain_id) 
        FROM 
            `trv-data-tenant-content-prod.cu_accommodation_profile_int.preferred_chains`
    );



-- Flag Non-Preferred Chains
-- Reset the flag for lower priority chains
UPDATE
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain` a
SET
    is_preferred = FALSE
WHERE
    is_preferred IS NULL;



-- Filter Preferred Chains (is_preferred = TRUE)
SELECT *
FROM 
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
WHERE 
    is_preferred = TRUE;



-- Filter Non-Preferred Chains (is_preferred = FALSE)
SELECT *
FROM 
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
WHERE 
    is_preferred = FALSE;



/*UPDATE
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
SET
    is_preferred = NULL
WHERE
    is_preferred IS NOT NULL;*/



SELECT COUNT(*)
FROM 
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
WHERE 
    is_preferred = TRUE;



SELECT COUNT(*)
FROM 
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
WHERE 
    is_preferred = FALSE;


-- Check if each accommodation has exactly one 'TRUE' priority and the rest 'FALSE' as others
SELECT 
    accommodation_id,
    SUM(CASE WHEN is_preferred = TRUE THEN 1 ELSE 0 END) AS true_count,
    SUM(CASE WHEN is_preferred = FALSE THEN 1 ELSE 0 END) AS false_count
FROM 
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
GROUP BY 
    accommodation_id
HAVING 
    true_count = 1 AND false_count >= 1;



-- Filter and review all preferred chains for quick summary verification
SELECT * 
FROM 
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
WHERE 
    is_preferred = TRUE
LIMIT 50; 


-- Filter and review all non-preferred chains 
SELECT * 
FROM 
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
WHERE 
    is_preferred = FALSE
LIMIT 50;



--- check some accommodation id for example 5014, 14695, 18438, 139686, 39153324
SELECT *
FROM 
    `trv-data-tenant-content-prod.cu_accommodation_profile_int.SCC-14235-accommodation_to_chain`
WHERE 
    accommodation_id IN (5014, 14695, 18438, 139686, 39153324);