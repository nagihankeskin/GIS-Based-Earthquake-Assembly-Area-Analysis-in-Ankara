# Sequence Diagram – Running an Accessibility Assessment

```mermaid
sequenceDiagram
    actor Analyst as GIS Analyst
    participant UI as GeoSafe Interface
    participant DB as PostgreSQL/PostGIS
    participant Network as Network Analysis
    participant Report as Results Module

    Analyst->>UI: Select neighbourhood and analysis parameters
    UI->>DB: Request neighbourhood and eligible assembly areas
    DB-->>UI: Return spatial features and source metadata
    UI->>DB: Request pedestrian network data
    DB-->>UI: Return network data
    UI->>Network: Calculate network distances
    Network->>DB: Read network topology and destinations
    DB-->>Network: Return network features
    Network-->>UI: Return distance results
    UI->>DB: Store assessment run and results
    DB-->>UI: Confirm stored assessment
    UI->>Report: Generate map and summary
    Report-->>UI: Return map and assessment table
    UI-->>Analyst: Display potential access gaps and limitations
```

## Sequence explanation
1. The GIS analyst selects a neighbourhood/study area and analysis parameters.
2. GeoSafe retrieves relevant neighbourhood, assembly-area, and source metadata.
3. The system obtains the available pedestrian network.
4. The network component calculates pedestrian-network distances.
5. Assessment results and parameters are stored in PostGIS.
6. The results module prepares a map and summary table.
7. GeoSafe displays potential access gaps and data limitations.

The sequence assumes a routable network and eligible destination records. Missing or incomplete data must be reported rather than hidden.
