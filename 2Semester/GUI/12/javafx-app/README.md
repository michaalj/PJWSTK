# JavaFX App — GUI Lab 12

Six standalone JavaFX animation applications developed as part of the GUI course at PJWSTK (2nd semester).

## Prerequisites

- Java 22+
- Maven 3.9+

## Tasks

### Task 1 — Fade Ellipse
An ellipse that smoothly cycles its opacity from fully visible to nearly transparent using `FadeTransition`.

### Task 2 — Fill Ellipse
An ellipse that smoothly transitions its fill color between blue and red using `FillTransition`.

### Task 3 — Scale Rectangle
A rectangle that smoothly grows and shrinks in a loop using `ScaleTransition`.

### Task 4 — Translate Rectangle
A rectangle that smoothly slides from the top-left corner to the bottom-right corner of the window and back, using `TranslateTransition`.

### Task 5 — Rotate Rectangle
A rectangle that continuously spins 360° in a loop using `RotateTransition`.

### Task 6 — Parallel Transitions
A rectangle that simultaneously scales, translates, and rotates using `ParallelTransition` combining all three transformations from tasks 3–5.

## Running the Applications

```bash
# Task 1 — Fade Ellipse (default)
mvn javafx:run

# Task 2 — Fill Ellipse
mvn javafx:run -Ptask2

# Task 3 — Scale Rectangle
mvn javafx:run -Ptask3

# Task 4 — Translate Rectangle
mvn javafx:run -Ptask4

# Task 5 — Rotate Rectangle
mvn javafx:run -Ptask5

# Task 6 — Parallel Transitions
mvn javafx:run -Ptask6
```

## Project Structure

```
12/
└── javafx-app/
    ├── pom.xml
    ├── README.md
    └── src/
        └── main/
            └── java/
                ├── task1/
                │   └── FadeEllipseApp.java
                ├── task2/
                │   └── FillEllipseApp.java
                ├── task3/
                │   └── ScaleRectApp.java
                ├── task4/
                │   └── TranslateRectApp.java
                ├── task5/
                │   └── RotateRectApp.java
                └── task6/
                    └── ParallelRectApp.java
```
