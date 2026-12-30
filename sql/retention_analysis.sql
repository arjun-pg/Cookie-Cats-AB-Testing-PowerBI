-- Cookie Cats A/B Testing: Retention Summary by Variant (Outlier Removed)
SELECT
    version,
    COUNT(DISTINCT userid) AS total_users,
    ROUND(AVG(CAST(sum_gamerounds AS FLOAT)), 2) AS avg_gamerounds,
    SUM(CASE WHEN retention_1 = 1 THEN 1 ELSE 0 END) AS retained_day_1,
    ROUND(100.0 * AVG(CAST(retention_1 AS FLOAT)), 2) AS day_1_retention_pct,
    SUM(CASE WHEN retention_7 = 1 THEN 1 ELSE 0 END) AS retained_day_7,
    ROUND(100.0 * AVG(CAST(retention_7 AS FLOAT)), 2) AS day_7_retention_pct
FROM cookie_cats
WHERE sum_gamerounds < 3000
GROUP BY version
ORDER BY version;