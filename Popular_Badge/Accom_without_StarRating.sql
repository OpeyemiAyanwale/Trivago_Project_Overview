-- Accommodation with no star rating criteria 
WITH
-- Initial data query with additional metrics
initial_data AS (
    SELECT
        a.key.accommodation_id,
        a.accommodation_type_id,
        a.star_rating,
        a.review_rating AS tRI_value,
        a.review_count,
        a.name AS accommodation_name,
        p.destination_id,
        p.impressions,
        p.clickouts,
        p.cpc_revenue
    FROM
        `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.content_synchronised_accommodation_accommodation` a
    JOIN
        `trv-data-tenant-content-prod.content_core_inventory_reports.monthly_performance` p
    ON
        a.key.accommodation_id = p.accommodation_id
    WHERE
        p.ymd = "2024-07-01"
        AND a.review_count > 0
        AND a.accommodation_type_id IN (3, 4, 5, 9, 11, 49, 50, 54, 58)
      
),
-- Classify destinations based on clickouts
destination_clickouts AS (
    SELECT
        destination_id,
        abc_dynamic,
        SUM(clickouts) AS total_clickouts
    FROM
        `trv-data-tenant-content-prod.content_core_inventory_reports.monthly_performance`
    WHERE
        ymd = "2024-07-01"
    GROUP BY
        destination_id, abc_dynamic
),
classified_destinations AS (
    SELECT
        destination_id,
        abc_dynamic,
        total_clickouts,
        CASE
            WHEN total_clickouts > (SELECT APPROX_QUANTILES(total_clickouts, 100)[91] FROM destination_clickouts) THEN 'Top'
            WHEN total_clickouts > (SELECT APPROX_QUANTILES(total_clickouts, 100)[51] FROM destination_clickouts) THEN 'Medium'
            ELSE 'Smaller'
        END AS destination_category
    FROM
        destination_clickouts
    WHERE
        abc_dynamic IN ('A', 'B', 'C1', 'C2', 'C3')  -- Apply classification filter
),

-- Check for presence of a main image
main_image_check AS (
    SELECT
        m.accommodation_id,
        MAX(m.is_with_main_image) AS is_with_main_image
    FROM
        `trv-data-tenant-content-prod.visual_content_analytics.accommodation_main_image` m
    GROUP BY
        m.accommodation_id
),
-- Check for the number of gallery images
gallery_image_check AS (
    WITH content_sync AS (
        SELECT
            key.accommodation_id,
            'sync' AS flag
        FROM
            `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.content_synchronised_accommodation_accommodation`
        WHERE
            key.accommodation_id IS NOT NULL  -- Ensure that accommodations are present
    ),
    gallery_images AS (
        SELECT 
            key.accommodation_id,
            COUNT(DISTINCT img.image_id) AS counts_images_in_gallery
        FROM 
            `trv-data-tenant-content-prod.ingestion_prod_int_kafka_tables.content_synchronised_accommodation_image_gallery`
        JOIN UNNEST(images) AS img
        WHERE 
            key.ctest_id = 0 
            AND key.concept_id = 0
        GROUP BY 
            key.accommodation_id
    )
    SELECT
        a.accommodation_id,
        COALESCE(b.counts_images_in_gallery, 0) AS counts_images_in_gallery
    FROM
        content_sync a
    LEFT JOIN
        gallery_images b
    ON
        a.accommodation_id = b.accommodation_id
),
-- Check for presence of a description
description_check AS (
    SELECT
        d.key.accommodation_id AS accommodation_id,
        COUNT(*) AS description_count
    FROM
        `trv-data-tenant-content-prod.ingestion_prod_kafka_batch_table_snapshots.content_accommodation_description` d
    WHERE
        d.ymd = CURRENT_DATE() - 1
    GROUP BY
        d.key.accommodation_id
    HAVING
        COUNT(*) > 0
)
-- Combine all checks with initial data
SELECT
    i.accommodation_id,
    i.accommodation_type_id,
    i.star_rating,
    i.tRI_value,
    i.review_count,
    i.accommodation_name,
    i.destination_id,
    d.abc_dynamic,
    d.destination_category,
    i.impressions,
    i.clickouts,
    i.cpc_revenue,
    CASE WHEN m.is_with_main_image = 1 THEN TRUE ELSE FALSE END AS has_main_image,
    CASE WHEN counts_images_in_gallery >= 10 THEN TRUE ELSE FALSE END AS has_gallery_images,
    CASE WHEN dc.description_count > 0 THEN TRUE ELSE FALSE END AS has_description
FROM
     initial_data i
LEFT JOIN
    classified_destinations d
ON
    i.destination_id = d.destination_id
LEFT JOIN
    main_image_check m
ON
    i.accommodation_id = m.accommodation_id
LEFT JOIN
    gallery_image_check g
ON
    i.accommodation_id = g.accommodation_id
LEFT JOIN
    description_check dc
ON
    i.accommodation_id = dc.accommodation_id
