-- Accessibility analysis. Project parameter: 500 m walking threshold (BR-07)
SET search_path = geosafe, public;
SET client_min_messages = warning;
TRUNCATE accessibility_assessment, hazard_exposure RESTART IDENTITY;
DROP MATERIALIZED VIEW IF EXISTS residential_coverage;
DROP TABLE IF EXISTS network_node, area_access_node, neighborhood_origin, node_distance;

-- helper: nodes of connected network parts with at least 100 nodes (ignores tiny isolated fragments)
CREATE TABLE network_node AS
WITH comp AS (SELECT node, component FROM pgr_connectedComponents(
       'SELECT road_segment_id AS id, source, target, length_m AS cost, length_m AS reverse_cost FROM geosafe.road_segment WHERE pedestrian_access')),
 big AS (SELECT component FROM comp GROUP BY 1 HAVING count(*) >= 100),
 pts AS (SELECT source AS node, ST_StartPoint(geom) AS geom FROM road_segment UNION ALL SELECT target, ST_EndPoint(geom) FROM road_segment)
SELECT DISTINCT ON (p.node) p.node, p.geom FROM pts p JOIN comp USING (node) JOIN big USING (component);
ALTER TABLE network_node ADD PRIMARY KEY (node);
CREATE INDEX ON network_node USING gist(geom);
ANALYZE network_node;

-- helper: an area is entered from any node within 25 m of it, otherwise from its nearest node
-- (gap_m = straight off-network distance from that node, added to the walking distance)
CREATE TABLE area_access_node AS
SELECT a.assembly_area_id, n.node, 0::float8 AS gap_m FROM assembly_area a JOIN network_node n ON ST_DWithin(n.geom, coalesce(a.footprint, a.location), 25);
INSERT INTO area_access_node
SELECT a.assembly_area_id, n.node, n.gap FROM assembly_area a
CROSS JOIN LATERAL (SELECT node, ST_Distance(geom, coalesce(a.footprint, a.location)) AS gap FROM network_node ORDER BY geom <-> coalesce(a.footprint, a.location) LIMIT 1) n
WHERE NOT EXISTS (SELECT 1 FROM area_access_node x WHERE x.assembly_area_id = a.assembly_area_id);

ANALYZE area_access_node;

-- helper: origin = network node nearest to the length-weighted centre of residential streets
CREATE TABLE neighborhood_origin AS
SELECT nb.neighborhood_id, o.node, o.geom FROM neighborhood nb
LEFT JOIN LATERAL (SELECT ST_Centroid(ST_Collect(r.geom)) AS c FROM road_segment r
   WHERE r.road_type IN ('residential','living_street') AND ST_Intersects(r.geom, nb.boundary)) s ON true
CROSS JOIN LATERAL (SELECT n.node, n.geom FROM network_node n WHERE ST_Intersects(n.geom, nb.boundary)
   ORDER BY n.geom <-> coalesce(s.c, ST_PointOnSurface(nb.boundary)) LIMIT 1) o;

-- three nearest areas per neighbourhood, by walking distance, among the 15 nearest in a straight line
CREATE TEMP TABLE pairs AS
SELECT o.neighborhood_id, o.node AS source, o.geom, k.assembly_area_id, k.sd, x.node AS target, x.gap_m
FROM neighborhood_origin o
CROSS JOIN LATERAL (SELECT a.assembly_area_id, ST_Distance(o.geom, coalesce(a.footprint, a.location)) AS sd
   FROM assembly_area a ORDER BY o.geom <-> coalesce(a.footprint, a.location) LIMIT 15) k
JOIN area_access_node x USING (assembly_area_id);

INSERT INTO accessibility_assessment (neighborhood_id, assembly_area_id, assessment_date, proximity_rank,
   network_distance_m, straight_distance_m, threshold_m, assessment_status, method)
WITH c AS (SELECT * FROM pgr_dijkstraCost(
   'SELECT road_segment_id AS id, source, target, length_m AS cost, length_m AS reverse_cost FROM geosafe.road_segment WHERE pedestrian_access',
   'SELECT DISTINCT source, target FROM pairs WHERE source <> target', directed := false)),
 d AS (SELECT p.neighborhood_id, p.assembly_area_id, min(p.sd) AS sd,
        min(CASE WHEN p.source = p.target THEN 0 ELSE c.agg_cost END + p.gap_m) AS nd
       FROM pairs p LEFT JOIN c ON c.start_vid = p.source AND c.end_vid = p.target GROUP BY 1, 2),
 r AS (SELECT *, row_number() OVER (PARTITION BY neighborhood_id ORDER BY nd, assembly_area_id) AS rk FROM d WHERE nd IS NOT NULL)
SELECT neighborhood_id, assembly_area_id, DATE '2026-12-27', rk, nd, sd, 500,
       CASE WHEN nd <= 500 THEN 'within_threshold' ELSE 'beyond_threshold' END,
       'pgr_dijkstraCost, undirected OSM pedestrian network'
FROM r WHERE rk <= 3;

-- every node reachable within 1000 m of any area, with its distance
-- (virtual source -1 joined to every access node; edge cost = gap_m)
CREATE TABLE node_distance AS
SELECT node, agg_cost AS dist_m FROM pgr_drivingDistance(
  'SELECT road_segment_id::bigint AS id, source, target, length_m AS cost, length_m AS reverse_cost FROM geosafe.road_segment WHERE pedestrian_access
   UNION ALL SELECT 10000000 + row_number() OVER (), -1, node, gap_m, -1 FROM geosafe.area_access_node',
  -1, 1000, directed := true) WHERE node <> -1;
ALTER TABLE node_distance ADD PRIMARY KEY (node);

-- share of residential street length whose two ends are both within the threshold
CREATE MATERIALIZED VIEW residential_coverage AS
SELECT nb.neighborhood_id, sum(r.length_m) AS residential_m,
  coalesce(sum(r.length_m) FILTER (WHERE a.dist_m <= 500 AND b.dist_m <= 500), 0) / sum(r.length_m) AS share_500m,
  coalesce(sum(r.length_m) FILTER (WHERE a.dist_m <= 1000 AND b.dist_m <= 1000), 0) / sum(r.length_m) AS share_1000m
FROM road_segment r JOIN neighborhood nb ON ST_Intersects(r.geom, nb.boundary) AND ST_Contains(nb.boundary, ST_LineInterpolatePoint(r.geom, 0.5))
LEFT JOIN node_distance a ON a.node = r.source LEFT JOIN node_distance b ON b.node = r.target
WHERE r.road_type IN ('residential','living_street') GROUP BY 1;

INSERT INTO hazard_exposure (assembly_area_id, hazard_zone_id, intersection_status, assessment_date)
SELECT a.assembly_area_id, h.hazard_zone_id, 'intersects_review', DATE '2026-12-27'
FROM assembly_area a JOIN hazard_zone h ON ST_Intersects(coalesce(a.footprint, a.location), h.geom);
ANALYZE;
