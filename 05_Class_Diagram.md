# Class Diagram

```mermaid
classDiagram
    class Neighborhood {
        +int neighborhoodId
        +string name
        +string districtName
        +geometry boundary
        +getPopulation(referenceYear)
        +getAssemblyAreas()
    }
    class PopulationRecord {
        +int populationRecordId
        +int referenceYear
        +int populationTotal
        +bool isEstimated
        +string sourceName
        +validateRecord()
    }
    class AssemblyArea {
        +int assemblyAreaId
        +string officialCode
        +string name
        +string verificationStatus
        +float usableAreaM2
        +int documentedCapacity
        +float footprintAreaM2
        +geometry location
        +getSourceMetadata()
    }
    class RoadSegment {
        +int roadSegmentId
        +string roadType
        +bool pedestrianAccess
        +float lengthM
        +bigint source
        +bigint target
        +geometry geom
    }
    class AccessibilityAssessment {
        +int assessmentId
        +date assessmentDate
        +int proximityRank
        +float networkDistanceM
        +float straightDistanceM
        +float thresholdM
        +string assessmentStatus
        +string method
        +calculateStatus()
    }
    class HazardZone {
        +int hazardZoneId
        +string hazardType
        +bool isSynthetic
        +string sourceName
        +geometry geom
    }
    class HazardExposure {
        +int hazardExposureId
        +string intersectionStatus
        +date assessmentDate
        +evaluateIntersection()
    }

    Neighborhood "1" --> "0..*" PopulationRecord : records
    Neighborhood "1" --> "0..*" AssemblyArea : contains
    Neighborhood "1" --> "0..*" AccessibilityAssessment : subject
    AssemblyArea "1" --> "0..*" AccessibilityAssessment : assessed
    AssemblyArea "1" --> "0..*" HazardExposure : exposure
    HazardZone "1" --> "0..*" HazardExposure : intersection
```

The class diagram presents the main data objects, attributes, conceptual operations, and associations. Spatial calculations will be implemented through database queries and GIS processing tools.
