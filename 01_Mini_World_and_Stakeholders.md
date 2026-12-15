# Mini-World, Stakeholders and Actors

## Mini-world
GeoSafe represents the urban emergency-assembly planning environment in Ankara. It contains neighbourhoods, designated assembly areas, aggregated population records, pedestrian/road network segments, hazard zones, and accessibility assessment results.

A neighbourhood is an administrative spatial unit. It may contain zero, one, or several assembly areas and may have population records for different reference years. Each assembly area has a location, identifier, verification status, source, and—only if reliably documented—usable area or capacity. Road segments form the pedestrian network used to estimate route distances. Hazard zones provide contextual information and do not independently prove that a site is unsafe.

An accessibility assessment relates a neighbourhood to an assembly area under a defined analysis run. It records the method, date, distance threshold, input data references, and result.

## Main business rules
- Each neighbourhood has a unique identifier and boundary geometry.
- Population records are aggregated, tagged with a reference year, and linked to a neighbourhood.
- Official assembly areas must be distinguished from candidate locations and synthetic test records.
- Capacity/usable-area values may be unknown; missing values must not be treated as zero.
- Network distance and straight-line distance are different measures.
- A hazard-zone intersection flags a location for further review; it is not a safety verdict.
- Synthetic records must never be represented as real locations or official capacities.

## Stakeholders and actors

| Actor | Role | Main interaction |
|---|---|---|
| Municipal Planner | Reviews coverage and planning priorities | Views maps, compares neighbourhoods, reviews gap reports |
| Disaster Management Authority / AFAD representative | Reviews preparedness evidence | Reviews official-area information and analytical outputs |
| GIS Analyst / Data Administrator | Maintains data and runs analyses | Imports, validates, manages metadata, executes analysis |
| Citizen | Views public information if a public module is implemented | Searches verified official assembly areas |
| Emergency Response Team | Reviews spatial context for preparedness | Reviews locations, access information, alternatives |

These are proposed user roles; their inclusion does not imply institutional endorsement or adoption.

## Main use scenarios
1. Analyst imports and validates neighbourhood, assembly-area, population, road, and hazard data.
2. Analyst selects a study area and network parameters and runs accessibility analysis.
3. Planner compares population demand with documented capacity where reliable values exist.
4. Planner identifies areas outside a selected access threshold or requiring further capacity review.
5. Authorised user inspects source, status, attributes, and hazard intersections for an assembly area.
6. Citizen searches verified public assembly-area information if an approved public interface exists.

## System boundary
GeoSafe does not predict exact earthquake impacts, certify structural safety, issue evacuation instructions, or replace AFAD/municipal systems or field inspections.

## Data ethics
Population data will be aggregated. No personal names, identity numbers, individual addresses, or movement histories are required. Dataset provider, access date, reference date, licence, CRS, and processing history will be documented.
