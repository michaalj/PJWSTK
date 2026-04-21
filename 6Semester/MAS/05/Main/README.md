# MAS-05: ORM — Object-Relational Mapping with Hibernate

## Topic
Implementing OOP inheritance and associations in Java, then mapping them to a relational database using Hibernate ORM (JPA annotations). The H2 in-memory database allows running the project without any external database setup.

## Assignment
> Implement inheritance and associations object-oriented style, then use ORM to map them to a relational model. Show the generated tables and the inserted records.

## Domain
University system — persons (students and professors), courses, and enrollments.

## ORM Concepts Demonstrated

### Inheritance Mapping (`JOINED` strategy)
```
persons (base table)
├── students  (joined via FK)
└── professors (joined via FK)
```
- `Person` is abstract with `@Inheritance(strategy = InheritanceType.JOINED)`
- `Student` and `Professor` each get their own table joined to `persons`

### Associations
| Relationship | Type | Table |
|---|---|---|
| Student ↔ Enrollment | One-to-Many | `enrollments.student_id` |
| Course ↔ Enrollment | One-to-Many | `enrollments.course_id` |
| Course ↔ Professor | Many-to-Many | `course_professors` join table |

## Classes
- **Person** (abstract `@Entity`) — firstName, lastName, email
- **Student** extends Person — studentId, enrollmentDate
- **Professor** extends Person — title, department
- **Course** — courseCode, name, credits; linked to professors
- **Enrollment** — association class between Student and Course with enrollmentDate and grade

## Running

### Requirements
- Java 17+
- Maven 3.6+

### Steps
```bash
cd Main
mvn compile exec:java -Dexec.mainClass="mas05.Main"
```
Or run directly from IntelliJ IDEA / VS Code with Maven support.

Hibernate will print the generated SQL DDL and all INSERT/SELECT statements to the console.

## Generated Tables (H2)
After running, Hibernate creates:
- `persons`, `students`, `professors`
- `courses`, `course_professors` (join table)
- `enrollments`
