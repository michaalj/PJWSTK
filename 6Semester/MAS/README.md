# MAS — Modeling and Analysis of Systems

University course assignments (PJWSTK, 6th semester).  
Each assignment focuses on a specific OOP/UML modeling concept implemented in Java.

## Assignments

| Folder | Topic | Key Concept |
|--------|-------|-------------|
| [01](01/Main/README.md) | Class Extent & Serialization | Static extent, optional/multi-valued attributes, binary serialization |
| [02](02/Main/README.md) | Associations, Composition, Qualified Associations | Bidirectional links, composition enforcement, association with attribute |
| [03](03/Main/README.md) | Advanced Inheritance Patterns | Multiple inheritance, overlapping specialization, multi-aspect, dynamic inheritance |
| [04](04/Main/README.md) | OCL Constraints | {unique}, {subset}, {ordered}, custom business constraints |
| [05](05/Main/README.md) | ORM with Hibernate | JPA/Hibernate, JOINED inheritance, one-to-many, many-to-many |

## Structure

```
MAS/
├── 01/   Extent & Serialization
│   ├── Main/src/          Java sources
│   └── *.png              UML diagram
├── 02/   Associations
├── 03/   Inheritance Patterns
├── 04/   OCL Constraints
└── 05/   ORM (Maven project)
    └── Main/
        ├── pom.xml
        └── src/main/java/mas05/
```

## Technologies
- **Java 17+**
- **Hibernate ORM 6.4** + **H2** (assignment 05 only)
- **Maven** (assignment 05 only)
- IDE: IntelliJ IDEA or VS Code with Java Extension Pack
