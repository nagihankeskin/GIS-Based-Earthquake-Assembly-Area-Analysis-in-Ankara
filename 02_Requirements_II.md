# Requirements – II

## Detailed functional requirements

| ID | Requirement | Priority | Verification |
|---|---|---|---|
| FR-11 | The system shall import spatial datasets with source metadata. | High | Import and metadata test |
| FR-12 | The system shall validate required attributes, geometry, CRS, and invalid geometries before analysis. | High | Validation report |
| FR-13 | The system shall distinguish verified official areas, candidate locations, and synthetic records. | High | Filtering test |
| FR-14 | The analyst shall be able to select a study area and analysis parameters. | High | Configuration test |
| FR-15 | The system shall calculate pedestrian-network distances when a routable network is available. | High | Route-cost test |
| FR-16 | The system shall identify neighbourhoods beyond a user-defined network-distance threshold. | High | Threshold query |
| FR-17 | The system shall compare population demand with documented capacity/usable area when reliable values exist. | High | Capacity calculation |
| FR-18 | The system shall report capacity assessment as unavailable when capacity data are missing or unreliable. | High | Missing-value test |
| FR-19 | The system shall identify spatial intersections between assembly areas and supplied hazard zones for review. | Medium | Spatial query |
| FR-20 | The system shall produce maps and tabular summaries of results. | High | Output review |
| FR-21 | Users shall be able to inspect source provenance and dates. | High | Metadata inspection |
| FR-22 | The system shall export selected results subject to licence restrictions. | Medium | Export test |
| FR-23 | An assessment shall be rerunnable with different thresholds or input versions. | Medium | Repeat-run test |

## Non-functional requirements

| ID | Requirement | Priority | Verification |
|---|---|---|---|
| NFR-09 | The database shall enforce referential integrity using primary and foreign keys. | High | Constraint tests |
| NFR-10 | Spatial layers shall have documented and compatible coordinate reference systems. | High | CRS inspection |
| NFR-11 | Spatial tables shall use spatial indexes where appropriate. | Medium | Index inspection |
| NFR-12 | Dataset provenance, timestamps, and analysis parameters shall be recorded. | High | Metadata audit |
| NFR-13 | Data-management operations shall be restricted to authorised users in the prototype. | Medium | Permission test |
| NFR-14 | The system shall not store unnecessary personally identifying information. | High | Schema review |
| NFR-15 | Missing, unknown, zero, and not-applicable values shall be distinguished. | High | Null/constraint test |
| NFR-16 | The schema shall support additional districts and datasets. | Medium | Extension review |
| NFR-17 | Analyses shall be reproducible from documented inputs and parameters. | High | Repeat-run comparison |
| NFR-18 | Outputs shall state that they are not official safety certifications or evacuation orders. | High | Report/interface review |

## Business rules
- BR-01: Only source-verified records may be labelled official assembly areas.
- BR-02: Candidate and synthetic records must be clearly labelled and excluded from official-area counts.
- BR-03: Capacity adequacy may be calculated only from reliable capacity or usable-area information and a documented method.
- BR-04: Missing capacity must remain unknown, not zero.
- BR-05: Network accessibility depends on network completeness and access restrictions.
- BR-06: Straight-line and network distances must be reported separately.
- BR-07: Distance thresholds are project parameters, not universal safety standards.
- BR-08: Hazard intersection is a flag for review, not proof of unsafety.
- BR-09: Population records must be aggregated and tagged with geography and reference period.
- BR-10: Each assessment must retain date, method, threshold, and input dataset references.

## Assumptions and dependencies
1. Official assembly-area data must be accessible in a permitted reusable format or service.
2. Population data must be available at a geography that can be linked to the study area.
3. Pedestrian network data must support routing.
4. Capacity analysis depends on reliable capacity/usable-area attributes.
5. If complete Ankara-wide data cannot be verified, a pilot area will be selected and the limitation documented.

## W2 acceptance criteria
- Mini-world, system boundary, and business rules documented.
- Stakeholders and actors identified.
- ER diagram has at least five entities and shows relationships.
- Three supporting design diagrams provided in addition to the ER diagram.
- Requirements have unique IDs and testable wording.
