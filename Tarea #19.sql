
WITH RECURSIVE ancestral_lineage AS (
    SELECT 
        u.unit_id,
        u.unit_name,
        u.parent_unit_id,
        0 AS steps_from_target,
        u.unit_id::TEXT AS path_from_target
    FROM core.review_units u
    WHERE u.unit_id = 4

    UNION ALL

    SELECT 
        parent.unit_id,
        parent.unit_name,
        parent.parent_unit_id,
        child.steps_from_target + 1 AS steps_from_target,
        child.path_from_target || ' -> ' || parent.unit_id::TEXT AS path_from_target
    FROM core.review_units parent
    INNER JOIN ancestral_lineage child 
        ON child.parent_unit_id = parent.unit_id
)
SELECT 
    unit_id,
    unit_name,
    parent_unit_id,
    steps_from_target AS depth,
    path_from_target AS path
FROM ancestral_lineage
ORDER BY 
    steps_from_target ASC;

SELECT 
    COUNT(*) AS total_ancestor_nodes
FROM (
    WITH RECURSIVE ancestral_lineage AS (
        SELECT unit_id, parent_unit_id FROM core.review_units WHERE unit_id = 4
        UNION ALL
        SELECT parent.unit_id, parent.parent_unit_id
        FROM core.review_units parent
        JOIN ancestral_lineage child ON child.parent_unit_id = parent.unit_id
    )
    SELECT unit_id FROM ancestral_lineage
) lineage_count;