#  GeoSafe
### GIS-Based Earthquake Emergency Assembly Area Accessibility and Capacity Assessment

**GMT 352 – Geographical Information Systems**  
**Geomatics Engineering**  
**Hacettepe University** 
**Final Project**

---

##  Project Overview

GeoSafe is a GIS-based decision support system designed to evaluate the accessibility, spatial distribution, and capacity adequacy of earthquake emergency assembly areas in Ankara, Türkiye.

The project aims to integrate geographical data, population statistics, neighbourhood boundaries, and pedestrian road networks to assess whether residents can access designated emergency assembly areas.

By combining Geographic Information Systems (GIS), spatial database technologies, and network analysis, GeoSafe aims to identify potential accessibility gaps and support more effective urban disaster preparedness planning.

##  Project Objectives

- Analyse the spatial distribution of emergency assembly areas.
- Evaluate pedestrian accessibility using road network analysis.
- Assess assembly area capacity in relation to population demand.
- Identify neighbourhoods with potential accessibility deficiencies.
- Explore alternative assembly areas for further assessment.
- Support evidence-based urban disaster management and planning.

##  Sustainable Development Goals

This project primarily supports:

- **SDG 11 – Sustainable Cities and Communities**
  - Target 11.5: Reducing the adverse impacts of disasters.
  - Target 11.b: Strengthening integrated disaster risk reduction policies.

It also has a supporting relationship with SDG Target 11.2 through pedestrian accessibility.

##  Study Area

The intended study area is Ankara, Türkiye.

The final pilot study area will be determined according to the availability, completeness, and reliability of official spatial datasets.

##  Data Sources

The project plans to use the following datasets:

| Dataset | Planned Source |
|---|---|
| Emergency Assembly Areas | Ankara Metropolitan Municipality / AFAD |
| Neighbourhood Boundaries | Ankara Metropolitan Municipality GIS |
| Population Statistics | Turkish Statistical Institute (TÜİK) |
| Road Network | OpenStreetMap |
| Earthquake Hazard Data | AFAD |

Data availability, licensing, and reuse conditions will be verified before implementation.

##  Technologies

- QGIS – Spatial data management and mapping
- PostgreSQL – Relational database management
- PostGIS – Spatial database operations
- Python – Data processing and spatial analysis
- GitHub – Project documentation and version control
- Draw.io – System and database diagrams

##  Planned Spatial Analyses

1. Spatial Distribution Analysis
2. Buffer Analysis
3. Pedestrian Network Accessibility Analysis
4. Population and Capacity Assessment
5. Spatial Gap Analysis
6. Alternative Assembly Area Assessment
7. Optional GeoAI-supported Spatial Pattern Analysis

##  Database Design

The proposed database will include entities such as:

- Neighborhood
- AssemblyArea
- PopulationRecord
- RoadSegment
- AccessibilityAssessment
- HazardZone

The database will be implemented using PostgreSQL/PostGIS and will include synthetic test records clearly distinguished from real-world data.

**Developed as part of the GMT352 – Geographical Information Systems Final Project.**

**Hacettepe University – Department of Geomatics Engineering**
