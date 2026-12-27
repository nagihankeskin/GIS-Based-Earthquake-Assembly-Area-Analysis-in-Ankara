# GeoSafe – W3 Database Realisation, Real Data and Queries

**Study area:** Çankaya, Keçiören and Yenimahalle districts, Ankara (233 neighbourhoods). CRS: EPSG:32636.

## Tables

| Table | Rows | Nature of the data |
|---|---:|---|
| neighborhood | 233 | Real – OpenStreetMap boundaries |
| population_record | 699 | Estimated – real TÜİK district totals (2023–2025, republished by ATO) allocated by residential street length |
| assembly_area | 1,296 | Real locations – 15 OSM assembly points (unverified) and 1,281 OSM parks ≥ 500 m² as candidates |
| road_segment | 102,956 | Real – OSM streets and paths, split at junctions |
| hazard_zone | 250 | **Artificial** test polygons (fixed seed) |
| hazard_exposure | 538 | Derived by spatial intersection with the artificial zones |
| accessibility_assessment | 698 | Derived – up to three nearest areas per neighbourhood (pgRouting) |

## Changes from the W2 logical design
- `road_segment` gained `source`/`target` (routing topology) and `osm_way_id`.
- `assembly_area` gained `footprint` and `footprint_area_m2`. `usable_area_m2` and `documented_capacity` are NULL everywhere because no documented values were found.
- `accessibility_assessment` gained `straight_distance_m` and `proximity_rank`; `population_record` gained `is_estimated`; `hazard_zone` gained `is_synthetic`.
- Helper tables: `network_node`, `area_access_node`, `neighborhood_origin`, `node_distance`; materialized view `residential_coverage`.

## Main results
- 188 of 233 neighbourhoods have a mapped or candidate area within a 500 m walk of their origin point.
- About 72% of the estimated 2025 population lives on streets within 500 m: Keçiören 80.3%, Yenimahalle 68.5%, Çankaya 65.8%.
- By straight line 204 neighbourhoods would pass the 500 m test, so 16 pass only because walking routes are ignored.

These figures describe access to **candidate parks**, not to officially designated assembly areas.

## Limitations
- No official AFAD/municipal register was used. No area is labelled official.
- Neighbourhood populations are estimates. Street-length allocation probably overstates low-density areas and understates high-rise ones, which strongly affects Q4.
- Q4 is a scenario (50% usable, 1.5 m² per person), not documented capacity.
- Areas and roads outside the three districts are not included, so distances near the outer borders may be overstated.
- Completeness depends on OSM mapping, especially in rural neighbourhoods. Bağlum Güzelyurt has no mapped residential streets, so its population is unknown (NULL).

## Reproduce
Set `PGHOST`, `PGPORT`, `PGUSER`, `PGPASSWORD`, `PGDATABASE`, then:

```
pip install geopandas psycopg2-binary scipy matplotlib
python scripts/load_data.py            # drops and recreates the geosafe schema
psql -f sql/02_analysis.sql
psql -f sql/03_queries.sql
python scripts/verify.py               # independent SciPy check
python scripts/make_maps.py
```
Or restore `outputs/geosafe.backup` with pgAdmin into a database that has PostGIS and pgRouting.

## Sources
- OpenStreetMap contributors, ODbL, via Overpass API, 27 December 2026.
- TÜİK ADNKS district totals, republished in ATO *Rakamlarla Ankara*.
