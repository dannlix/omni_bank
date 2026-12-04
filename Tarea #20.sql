
WITH RECURSIVE unit_hierarchy AS (
    SELECT 
        u.unit_id,
        u.unit_name,
        u.parent_unit_id,
        0 AS depth,
        u.unit_id::TEXT AS path
    FROM core.review_units u
    WHERE u.parent_unit_id IS NULL

    UNION ALL

    SELECT 
        child.unit_id,
        child.unit_name,
        child.parent_unit_id,
        parent.depth + 1 AS depth,
        parent.path || ' -> ' || child.unit_id::TEXT AS path
    FROM core.review_units child
    INNER JOIN unit_hierarchy parent 
        ON child.parent_unit_id = parent.unit_id
)
CYCLE unit_id SET is_cycle USING path_track
SELECT 
    'core.review_units (OmniBank)' AS dataset_name,
    COUNT(*) AS visited_rows,
    MAX(depth) AS max_depth,
    COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM unit_hierarchy;

WITH RECURSIVE sample_edges (source_id, target_id) AS (
    VALUES 
        (1, 2),
        (2, 3),
        (3, 1), 
        (1, 4)  
),
graph_traversal AS (
    SELECT 
        e.source_id,
        e.target_id,
        0 AS depth,
        e.source_id::TEXT || ' -> ' || e.target_id::TEXT AS path
    FROM sample_edges e
    WHERE e.source_id = 1

    UNION ALL
    SELECT 
        e.source_id,
        e.target_id,
        gt.depth + 1 AS depth,
        gt.path || ' -> ' || e.target_id::TEXT AS path
    FROM sample_edges e
    INNER JOIN graph_traversal gt 
        ON gt.target_id = e.source_id
)
CYCLE target_id SET is_cycle USING path_track
SELECT 
    'Sample Graph (Isolated CTE)' AS dataset_name,
    COUNT(*) AS visited_rows,
    MAX(depth) AS max_depth,
    COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM graph_traversal;