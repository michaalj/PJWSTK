# GUI — PJWSTK, Semester 2

Lab exercises from the Graphical User Interface course at PJWSTK.  
The course progresses from core Java OOP foundations through Swing and into JavaFX animations and FXML-based UI design.

## Labs Overview

| Lab | Topic | Technologies |
|-----|-------|-------------|
| [01](01/) | OOP Refresher — inheritance, custom exceptions, encapsulation | Java |
| [02](02/) | Abstract classes and anonymous inner classes | Java |
| [03](03/) | Interface segregation, `Comparable`, custom exceptions, sorting | Java |
| [04](04/) | Java Collections — `LinkedHashMap`, enums, `equals`/`hashCode` | Java |
| [05](05/) | Multithreading — `Thread`, `Runnable`, `volatile`, state machines | Java |
| [06](06/) | Swing basics — custom painting, `JTextArea` styling, layout managers | Java / Swing |
| [07](07/) | Event handling — `ActionListener`, programmer calculator with base conversion | Java / Swing |
| [08](08/) | Concurrency in Swing, regex, file I/O, image carousel with custom rendering | Java / Swing |
| [09](09/) | Custom `ListModel`, `TableModel`, cell renderers, editable `JTable` | Java / Swing |
| [11](11/) | JavaFX basics — toggle button, styled text editor, integer adder | JavaFX / Maven |
| [12](12/) | JavaFX animations — `FadeTransition`, `FillTransition`, `ScaleTransition`, `TranslateTransition`, `RotateTransition`, `ParallelTransition` | JavaFX / Maven |
| [13](13/) | FXML UI design — login screen, music player UI, helicopter control panel | JavaFX / FXML / Maven |

> Lab 10 was not assigned.

---

## Running the Labs

### Labs 01–05 (pure Java, no dependencies)

Each lab contains a `Main/` VS Code project. Open `Main/` in VS Code with the Java Extension Pack for one-click run, or compile manually:

```bash
cd 01/Main && javac -d bin src/*.java && java -cp bin Main

cd 03/Main && javac -d bin src/Main.java src/geometry/*.java src/devices/*.java && java -cp bin Main

cd 05/Main && javac -d bin src/task1/*.java src/task2/*.java
java -cp bin task1.Main
java -cp bin task2.Main
```

### Labs 06–09 (Swing — included in the JDK)

```bash
# Example for lab 08
cd 08/Main
javac -d bin src/task1/*.java src/task2/*.java src/task3/*.java src/task4/*.java
java -cp bin task1.CountdownApp
```

See each lab's own `README.md` for the exact compile and run commands.

### Labs 11–13 (JavaFX — requires Maven 3.9+ and Java 22+)

```bash
# Example for lab 13
cd 13/javafx-app
mvn javafx:run           # default task
mvn javafx:run -Ptask2   # specific task
```

---

## Prerequisites

| Requirement | Labs |
|-------------|------|
| Java 22+ | all |
| Maven 3.9+ | 11, 12, 13 |
