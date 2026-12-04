
CREATE TABLE IF NOT EXISTS core.review_units (
    unit_id INTEGER PRIMARY KEY,
    parent_unit_id INTEGER REFERENCES core.review_units(unit_id),
    unit_name TEXT NOT NULL
);

INSERT INTO core.review_units (unit_id, parent_unit_id, unit_name)
VALUES 
    (1, NULL, 'Central'),
    (2, 1,    'Revisión norte'),
    (3, 1,    'Revisión sur'),
    (4, 2,    'Equipo de cuentas')
ON CONFLICT (unit_id) DO NOTHING;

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
    FROM core.re
SELECT 
    unit_id,view_units child
    INNER JOIN unit_hierarchy parent 
        ON child.parent_unit_id = parent.unit_id
)
    unit_name,
    parent_unit_id,
    depth,
    path
FROM unit_hierarchy
ORDER BY 
    depth ASC, 
    unit_id ASC;

SELECT 
    COUNT(*) AS total_units
FROM core.review_units;