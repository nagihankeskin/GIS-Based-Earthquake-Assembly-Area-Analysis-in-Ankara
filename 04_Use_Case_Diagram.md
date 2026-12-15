# Use Case Diagram

```mermaid
flowchart LR
    Planner[Municipal Planner]
    Analyst[GIS Analyst / Data Administrator]
    Authority[Disaster Management Authority]
    Citizen[Citizen]
    Team[Emergency Response Team]

    subgraph GeoSafe[GeoSafe System]
        UC1([Import spatial datasets])
        UC2([Validate data and metadata])
        UC3([Manage assembly-area records])
        UC4([Run pedestrian accessibility analysis])
        UC5([Assess documented capacity])
        UC6([Identify potential service gaps])
        UC7([View maps and reports])
        UC8([Inspect hazard-zone intersections])
        UC9([Search verified official assembly areas])
        UC10([Review alternative area options])
    end

    Analyst --> UC1
    Analyst --> UC2
    Analyst --> UC3
    Analyst --> UC4
    Analyst --> UC5
    Analyst --> UC8
    Planner --> UC4
    Planner --> UC5
    Planner --> UC6
    Planner --> UC7
    Planner --> UC10
    Authority --> UC7
    Authority --> UC8
    Authority --> UC10
    Citizen --> UC9
    Team --> UC7
    Team --> UC10
```

## Actor roles
- Municipal Planner: reviews analysis and planning priorities.
- GIS Analyst/Data Administrator: imports, validates, and maintains data.
- Disaster Management Authority: reviews outputs as supporting preparedness information.
- Citizen: searches verified public assembly-area information if an approved public module exists.
- Emergency Response Team: reviews spatial context and alternatives for preparedness coordination.

This is the intended functionality of an academic prototype, not a claim of institutional integration.
