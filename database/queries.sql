-- Analytical SQL queries (MySQL 8+; also checked using SQLite).

-- Q1 Reconcile source and integrated counts
SELECT 'March' AS snapshot, COUNT(*) AS source_rows FROM march_raw
UNION ALL SELECT 'December', COUNT(*) FROM december_raw
UNION ALL SELECT 'Combined', COUNT(*) FROM listing;

-- Q2 Count and average rent by period and governorate
SELECT SUBSTR(p.collected_date,1,7) AS period, l.governorate,
 COUNT(*) AS listings, ROUND(AVG(p.price_egp),2) AS average_rent_egp
FROM listing p JOIN location l ON p.location_id=l.location_id
GROUP BY SUBSTR(p.collected_date,1,7),l.governorate
ORDER BY period,listings DESC;

-- Q3 Property type comparison
SELECT SUBSTR(collected_date,1,7) AS period, property_type,
 COUNT(*) AS listings, ROUND(AVG(price_egp),2) AS average_rent_egp
FROM listing GROUP BY SUBSTR(collected_date,1,7),property_type
ORDER BY period,average_rent_egp DESC;

-- Q4 Rent per sqm in sufficiently represented towns, excluding area below 10 sqm
SELECT l.governorate,l.town,COUNT(*) AS valid_listings,
 ROUND(AVG(p.price_egp/NULLIF(p.size_sqm*1.0,0)),2) AS average_rent_per_sqm_egp
FROM listing p JOIN location l ON p.location_id=l.location_id
WHERE p.size_sqm>=10 GROUP BY l.governorate,l.town
HAVING COUNT(*)>=30 ORDER BY average_rent_per_sqm_egp DESC;

-- Q5 Rank districts within each governorate, at least 30 listings
WITH district_summary AS (
 SELECT l.governorate,l.town,l.district,COUNT(*) AS listings,AVG(p.price_egp) AS avg_rent
 FROM listing p JOIN location l ON p.location_id=l.location_id
 WHERE l.district<>'Unknown' GROUP BY l.governorate,l.town,l.district HAVING COUNT(*)>=30
), ranked AS (
 SELECT *, DENSE_RANK() OVER(PARTITION BY governorate ORDER BY avg_rent DESC) AS rent_rank
 FROM district_summary
)
SELECT governorate,town,district,listings,ROUND(avg_rent,2) AS average_rent_egp,rent_rank
FROM ranked WHERE rent_rank<=5 ORDER BY governorate,rent_rank;

-- Q6 Furnishing comparison, keep unknown separate
SELECT CASE WHEN furnished IN ('YES','NO','PARTLY') THEN furnished ELSE 'Unknown' END AS furnishing,
 COUNT(*) AS listings, ROUND(AVG(price_egp),2) AS average_rent
FROM listing GROUP BY CASE WHEN furnished IN ('YES','NO','PARTLY') THEN furnished ELSE 'Unknown' END
ORDER BY average_rent DESC;

-- Q7 Unadjusted mean change across snapshots
WITH m AS (SELECT AVG(price_egp) AS m FROM listing WHERE SUBSTR(collected_date,1,7)='2026-03'),
 d AS (SELECT AVG(price_egp) AS d FROM listing WHERE SUBSTR(collected_date,1,7)='2026-12')
SELECT ROUND(m,2) AS march_mean,ROUND(d,2) AS december_mean,ROUND((d/NULLIF(m,0)-1)*100,2) AS change_pct FROM m CROSS JOIN d;

-- Q8 Composition-adjusted mean change (March weights across common segments)
WITH grouped AS (
 SELECT l.governorate,p.property_type,SUBSTR(p.collected_date,1,7) AS period,
 COUNT(*) AS n, AVG(p.price_egp) AS avg_rent
 FROM listing p JOIN location l ON p.location_id=l.location_id
 GROUP BY l.governorate,p.property_type,SUBSTR(p.collected_date,1,7)
), paired AS (
 SELECT m.n AS weight,m.avg_rent AS march_rent,d.avg_rent AS december_rent
 FROM grouped m JOIN grouped d ON m.governorate=d.governorate AND m.property_type=d.property_type
 WHERE m.period='2026-03' AND d.period='2026-12'
), adjusted AS (
 SELECT SUM(weight*march_rent)/SUM(weight) AS march_adjusted,
 SUM(weight*december_rent)/SUM(weight) AS december_adjusted FROM paired
)
SELECT ROUND(march_adjusted,2) AS march_adjusted,ROUND(december_adjusted,2) AS december_adjusted,
 ROUND((december_adjusted/NULLIF(march_adjusted,0)-1)*100,2) AS change_pct FROM adjusted;
