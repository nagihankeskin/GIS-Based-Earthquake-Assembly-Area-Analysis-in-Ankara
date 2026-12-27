# Entity–Relationship Diagram

The logical model contains seven entities. `HAZARD_EXPOSURE` is an associative entity for the spatial relationship between assembly areas and hazard zones.

```mermaid
erDiagram
    NEIGHBORHOOD ||--o{ POPULATION_RECORD : has
    NEIGHBORHOOD ||--o{ ASSEMBLY_AREA : contains
    NEIGHBORHOOD ||--o{ ACCESSIBILITY_ASSESSMENT : assessed_for
    ASSEMBLY_AREA ||--o{ ACCESSIBILITY_ASSESSMENT : evaluated_in
    ASSEMBLY_AREA ||--o{ HAZARD_EXPOSURE : has_exposure
    HAZARD_ZONE ||--o{ HAZARD_EXPOSURE : intersects

    NEIGHBORHOOD {
        int neighborhood_id PK
        string name
        string district_name
        string province_name
        geometry boundary
    }
    POPULATION_RECORD {
        int population_record_id PK
        int neighborhood_id FK
        int reference_year
        int population_total
        bool is_estimated
        string source_name
    }
    ASSEMBLY_AREA {
        int assembly_area_id PK
        int neighborhood_id FK
        string official_code
        string name
        string verification_status
        float usable_area_m2
        int documented_capacity
        float footprint_area_m2
        geometry footprint
        geometry location
        string source_name
    }
    ACCESSIBILITY_ASSESSMENT {
        int assessment_id PK
        int neighborhood_id FK
        int assembly_area_id FK
        date assessment_date
        int proximity_rank
        float network_distance_m
        float straight_distance_m
        float threshold_m
        string assessment_status
        string method
    }
    ROAD_SEGMENT {
        int road_segment_id PK
        string road_type
        bool pedestrian_access
        float length_m
        bigint source
        bigint target
        geometry geom
    }
    HAZARD_ZONE {
        int hazard_zone_id PK
        string hazard_type
        bool is_synthetic
        string source_name
        geometry geom
    }
    HAZARD_EXPOSURE {
        int hazard_exposure_id PK
        int assembly_area_id FK
        int hazard_zone_id FK
        string intersection_status
        date assessment_date
    }
```

## Entity descriptions
- **NEIGHBORHOOD:** administrative neighbourhood boundaries.
- **POPULATION_RECORD:** aggregated population by neighbourhood and reference year.
- **ASSEMBLY_AREA:** official or separately labelled candidate assembly-area records.
- **ACCESSIBILITY_ASSESSMENT:** results of neighbourhood-to-area accessibility calculations.
- **ROAD_SEGMENT:** pedestrian/road network features used for routing.
- **HAZARD_ZONE:** contextual hazard polygons from documented sources.
- **HAZARD_EXPOSURE:** spatial intersection record between an assembly area and hazard zone.

## Relationship notes
- One neighbourhood can have many population records and assembly areas.
- One neighbourhood can be assessed against multiple assembly areas.
- One assembly area can appear in multiple assessment runs.
- Assembly areas and hazard zones can have a many-to-many intersection relationship, resolved through HAZARD_EXPOSURE.
- ROAD_SEGMENT is a network feature class. Routing topology/node connectivity will be implemented in the physical database as supported by the chosen network data.
- Capacity and usable-area attributes may be NULL when no reliable source value exists.
