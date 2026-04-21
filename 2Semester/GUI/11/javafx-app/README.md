# JavaFX App — GUI Lab 11

Three standalone JavaFX applications developed as part of the GUI course at PJWSTK (2nd semester).

## Prerequisites

- Java 22+
- Maven 3.9+

## Tasks

### Task 1 — Toggle Button
A button that alternates its label between `"Hello world!"` and `"Hi"` on each click.

### Task 2 — Text Editor
A styled text area demonstrating JavaFX CSS — dark background, green monospace font.

### Task 3 — Adder
A simple calculator that sums two integer inputs and displays the result on the button.

## Running the Applications

```bash
# Task 1 (default)
mvn javafx:run

# Task 2
mvn javafx:run -Ptask2

# Task 3
mvn javafx:run -Ptask3
```

## Project Structure

```
11/
└── javafx-app/
    ├── pom.xml
    ├── README.md
    └── src/
        └── main/
            └── java/
                ├── task1/
                │   └── ToggleButtonApp.java
                ├── task2/
                │   └── TextEditorApp.java
                └── task3/
                    └── AdderApp.java
```
