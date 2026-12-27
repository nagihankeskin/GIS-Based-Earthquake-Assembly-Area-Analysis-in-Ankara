-- GeoSafe use-case queries (W3)
SET search_path = geosafe, public;

\echo Q1 (UC6, planner): neighbourhoods whose nearest mapped/candidate area is beyond 500 m on foot
SELECT n.district_name, n.name, round(a.network_distance_m) AS walk_m, round(a.straight_distance_m) AS straight_m, p.population_total AS est_pop
FROM accessibility_assessment a JOIN neighborhood n USING (neighborhood_id)
JOIN population_record p ON p.neighborhood_id = n.neighborhood_id AND p.reference_year = 2025
WHERE a.proximity_rank = 1 AND a.assessment_status = 'beyond_threshold' ORDER BY a.network_distance_m DESC LIMIT 15;

\echo Q2 (UC4, planner/authority): street coverage and estimated population within 500 m and 1000 m, per district
SELECT n.district_name, count(*) AS neighbourhoods, sum(p.population_total) AS population_2025,
  round(sum(p.population_total * c.share_500m)) AS est_pop_500m, round((100 * sum(p.population_total * c.share_500m) / sum(p.population_total))::numeric, 1) AS pct_500m,
  round((100 * sum(p.population_total * c.share_1000m) / sum(p.population_total))::numeric, 1) AS pct_1000m
FROM neighborhood n JOIN population_record p ON p.neighborhood_id = n.neighborhood_id AND reference_year = 2025
LEFT JOIN residential_coverage c ON c.neighborhood_id = n.neighborhood_id GROUP BY 1 ORDER BY 1;

\echo Q3 (UC5, analyst): capacity status - unknown stays unknown, never zero (BR-04)
SELECT verification_status, count(*) AS areas, count(documented_capacity) AS with_documented_capacity,
  count(*) - count(documented_capacity) AS capacity_unknown, round(sum(footprint_area_m2)) AS gross_footprint_m2
FROM assembly_area GROUP BY 1 ORDER BY 1;

\echo Q4 (UC5/UC10, planner): SCENARIO demand - 50 percent of park footprint usable, 1.5 m2 per person (assumptions, not documented capacity)
WITH s AS (SELECT neighborhood_id, sum(footprint_area_m2) * 0.5 / 1.5 AS cap FROM assembly_area GROUP BY 1)
SELECT n.district_name, n.name, p.population_total AS est_pop, round(coalesce(s.cap, 0)) AS scenario_places,
  round(p.population_total - coalesce(s.cap, 0)) AS shortfall
FROM neighborhood n JOIN population_record p ON p.neighborhood_id = n.neighborhood_id AND reference_year = 2025
LEFT JOIN s ON s.neighborhood_id = n.neighborhood_id ORDER BY shortfall DESC NULLS LAST LIMIT 15;

\echo Q5 (UC10, response team): alternatives when the nearest area intersects a (synthetic) hazard zone
WITH flagged AS (SELECT DISTINCT assembly_area_id FROM hazard_exposure)
SELECT n.name AS neighbourhood, a1.assembly_area_id AS nearest_flagged, round(a1.network_distance_m) AS nearest_m,
  alt.assembly_area_id AS alternative, round(alt.network_distance_m) AS alternative_m
FROM accessibility_assessment a1 JOIN flagged f USING (assembly_area_id) JOIN neighborhood n USING (neighborhood_id)
LEFT JOIN LATERAL (SELECT * FROM accessibility_assessment b WHERE b.neighborhood_id = a1.neighborhood_id AND b.proximity_rank > 1
  AND b.assembly_area_id NOT IN (SELECT assembly_area_id FROM flagged) ORDER BY b.proximity_rank LIMIT 1) alt ON true
WHERE a1.proximity_rank = 1 ORDER BY alternative_m DESC NULLS LAST LIMIT 15;

\echo Q6 (UC8, authority): areas flagged for review by hazard type (synthetic test zones)
SELECT h.hazard_type, count(DISTINCT e.assembly_area_id) AS flagged_areas, count(*) AS intersections, bool_and(h.is_synthetic) AS all_synthetic
FROM hazard_exposure e JOIN hazard_zone h USING (hazard_zone_id) GROUP BY 1 ORDER BY 1;

\echo Q7 (UC9, citizen): five nearest mapped assembly points to a location (32.7200, 39.8900), straight line
SELECT name, verification_status, round(ST_Distance(location, ST_Transform(ST_SetSRID(ST_MakePoint(32.72, 39.89), 4326), 32636))) AS straight_m
FROM assembly_area WHERE verification_status = 'osm_mapped'
ORDER BY location <-> ST_Transform(ST_SetSRID(ST_MakePoint(32.72, 39.89), 4326), 32636) LIMIT 5;

\echo Q8 (planner): straight-line versus network distance (BR-06)
SELECT n.district_name, round(avg(a.straight_distance_m)) AS mean_straight_m, round(avg(a.network_distance_m)) AS mean_walk_m,
  count(*) FILTER (WHERE a.straight_distance_m <= 500) AS within_500_straight, count(*) FILTER (WHERE a.network_distance_m <= 500) AS within_500_walk, count(*) AS neighbourhoods
FROM accessibility_assessment a JOIN neighborhood n USING (neighborhood_id) WHERE a.proximity_rank = 1 GROUP BY 1 ORDER BY 1;
