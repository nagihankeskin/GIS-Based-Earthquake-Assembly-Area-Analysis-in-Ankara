-- GeoSafe physical schema (PostgreSQL 15 + PostGIS + pgRouting), EPSG:32636
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgrouting;
DROP SCHEMA IF EXISTS geosafe CASCADE;
CREATE SCHEMA geosafe;
SET search_path = geosafe, public;

CREATE TABLE neighborhood (
  neighborhood_id serial PRIMARY KEY,
  osm_id bigint UNIQUE NOT NULL,
  name text NOT NULL,
  district_name text NOT NULL,
  province_name text NOT NULL DEFAULT 'Ankara',
  source_name text NOT NULL,
  boundary geometry(MultiPolygon,32636) NOT NULL CHECK (ST_IsValid(boundary)));

CREATE TABLE population_record (
  population_record_id serial PRIMARY KEY,
  neighborhood_id int NOT NULL REFERENCES neighborhood,
  reference_year int NOT NULL CHECK (reference_year BETWEEN 2000 AND 2100),
  population_total int CHECK (population_total >= 0),  -- NULL = could not be estimated
  is_estimated boolean NOT NULL,
  source_name text NOT NULL,
  UNIQUE (neighborhood_id, reference_year));

CREATE TABLE assembly_area (
  assembly_area_id serial PRIMARY KEY,
  neighborhood_id int NOT NULL REFERENCES neighborhood,
  official_code text,                 -- NULL: no official register was available
  name text,
  verification_status text NOT NULL CHECK (verification_status IN ('official','osm_mapped','candidate','synthetic')),
  usable_area_m2 double precision CHECK (usable_area_m2 > 0),   -- NULL = unknown (BR-04)
  documented_capacity int CHECK (documented_capacity > 0),      -- NULL = unknown (BR-04)
  footprint_area_m2 double precision CHECK (footprint_area_m2 > 0), -- gross mapped polygon area
  location geometry(Point,32636) NOT NULL,
  footprint geometry(MultiPolygon,32636),
  source_name text NOT NULL,
  CHECK (verification_status <> 'official' OR official_code IS NOT NULL)); -- BR-01

CREATE TABLE road_segment (
  road_segment_id serial PRIMARY KEY,
  osm_way_id bigint NOT NULL,
  road_type text NOT NULL,
  pedestrian_access boolean NOT NULL,
  length_m double precision NOT NULL CHECK (length_m > 0),
  source bigint NOT NULL,   -- network topology (OSM node ids)
  target bigint NOT NULL,
  geom geometry(LineString,32636) NOT NULL);

CREATE TABLE hazard_zone (
  hazard_zone_id serial PRIMARY KEY,
  hazard_type text NOT NULL,
  is_synthetic boolean NOT NULL,
  source_name text NOT NULL,
  geom geometry(Polygon,32636) NOT NULL);

CREATE TABLE hazard_exposure (
  hazard_exposure_id serial PRIMARY KEY,
  assembly_area_id int NOT NULL REFERENCES assembly_area,
  hazard_zone_id int NOT NULL REFERENCES hazard_zone,
  intersection_status text NOT NULL,
  assessment_date date NOT NULL,
  UNIQUE (assembly_area_id, hazard_zone_id));

CREATE TABLE accessibility_assessment (
  assessment_id serial PRIMARY KEY,
  neighborhood_id int NOT NULL REFERENCES neighborhood,
  assembly_area_id int NOT NULL REFERENCES assembly_area,
  assessment_date date NOT NULL,
  proximity_rank int NOT NULL,
  network_distance_m double precision NOT NULL CHECK (network_distance_m >= 0),
  straight_distance_m double precision NOT NULL,   -- reported separately (BR-06)
  threshold_m double precision NOT NULL,
  assessment_status text NOT NULL CHECK (assessment_status IN ('within_threshold','beyond_threshold')),
  method text NOT NULL,
  UNIQUE (neighborhood_id, assembly_area_id, assessment_date, threshold_m));

CREATE INDEX ON neighborhood USING gist(boundary);
CREATE INDEX ON assembly_area USING gist(location);
CREATE INDEX ON assembly_area USING gist(footprint);
CREATE INDEX ON road_segment USING gist(geom);
CREATE INDEX ON hazard_zone USING gist(geom);
CREATE INDEX ON road_segment(source);
CREATE INDEX ON road_segment(target);
