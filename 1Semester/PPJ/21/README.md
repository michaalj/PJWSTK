# Java OOP, Static Members, and Custom Data Structures

This project demonstrates Object-Oriented Programming (OOP) concepts in Java. It covers the use of static (class-level) members, custom array sorting mechanisms using object logic, and the manual implementation of a LinkedList-based Queue data structure.

The codebase is professionally organized into distinct packages (`Task1`, `Task2`, `Task3`) containing domain models, and a centralized `Main.java` execution file.

## Tasks

### Task 1 - Static Members & Factory Pattern (`Ball`)

Creation of a `Ball` class to demonstrate the difference between instance variables and class (static) variables.

This task demonstrates:
* **Static Fields:** Using a `static int ballCounter` shared across all instances.
* **Factory Method Pattern:** Making the constructor `private` and exposing a `public static Ball makeBall()` method to control object creation and reliably increment the global counter.

### Task 2 - Object Logic and Custom Sorting (`Person`)

A `Person` class that calculates age dynamically and determines seniority between instances.

This task demonstrates:
* **Constructor Chaining:** Using `this(...)` to define default fallback parameters (e.g., default birth year 1995).
* **Static Utility Methods:** Implementing `getOlder(p1, p2)` and `getOldest(Person[])` to evaluate object states.
* **Custom Array Sorting:** Manually implementing a Bubble Sort algorithm in `Main.java` that uses the `getOlder()` method as its comparison engine to sort the array from oldest to youngest.

### Task 3 - Manual Data Structures: Linked Queue (`MyQueue` & `Node`)

Implementation of a custom First-In-First-Out (FIFO) Queue without relying on `java.util.Collection`. 
The Queue is built using a custom `Node` class, proving an advanced understanding of references and memory management in Java.

This task demonstrates:
* **Linked Data Structures:** Managing a continuous chain of `Node` objects via `head` and `next` pointers.
* **FIFO Logic:** `put()` traverses to the end of the chain to append data, while `get()` shifts the `head` pointer to retrieve and detach the oldest data.
* **Pair Processing:** Alternating data insertion from two separate arrays (simulating a tournament draw) and sequential two-by-two extraction loops.

## Structure

```text
21/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Main.java
│       ├── Task1/
│       │   └── Ball.java
│       ├── Task2/
│       │   └── Person.java
│       └── Task3/
│           ├── MyQueue.java
│           └── Node.java
└── README.md