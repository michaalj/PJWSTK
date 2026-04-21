# Java Advanced OOP, Inheritance, and Exceptions

This project explores the advanced pillars of Object-Oriented Programming in Java. It covers class inheritance, polymorphism, the `super` keyword, abstract geometric mathematics, and robust error handling through custom and standard Exceptions.

## Tasks

### Task 1 - Inheritance & Geometric Polymorphism (`Rectangle`, `Triangle`, etc.)
A hierarchy of shapes demonstrating extending classes and constructor overloading.
* **Inheritance:** `Cuboid` inherits from `Rectangle`; `Pyramid` and `Prism` inherit from `Triangle`.
* **Constructor Overloading:** Initializing 3D shapes using raw dimensions OR passing an instance of the 2D base class using the `super` keyword.
* **Mathematical Operations:** Calculating areas and volumes using `Math.sqrt()`.

### Task 2 - Method Overriding and the `super` keyword (`Person`, `Welder`)
Demonstrates extending the behavior of a base class method.
* **Overriding:** The `Welder` class overrides the `display()` method.
* **State Expansion:** It uses `super.display()` to extract base logic (the name) and appends its specific state (years of experience) to the output string.

### Task 3 - Polymorphism and Instance Identification (`Fruit`, `Tree`)
A simulation of fruit harvesting to demonstrate polymorphism and random generation.
* **Polymorphic Arrays:** Storing subclasses (`Apple`, `Orange`, `Pear`) inside an array defined by the parent class (`Fruit`).
* **The `instanceof` Operator:** Iterating through the harvested fruits and identifying the specific subclass to count the distribution of apples, oranges, and pears until a mass limit (5 kg) is reached.

### Task 4 - Custom Exceptions (`Alarm`, `SmokeDetector`)
Demonstrates how to build and trigger user-defined exceptions.
* **Extending Exception:** Creating a custom `Alarm` class inheriting from `java.lang.Exception`.
* **Throwing Exceptions:** The smoke detector simulates a sensor read and uses the `throw` keyword to trigger the custom exception, which is then gracefully caught in a `try-catch` block.

### Task 5 - Standard Exceptions and State Management (`Rocket`)
Simulates a rocket launch sequence verifying internal states before execution.
* The `launch()` method validates the internal `fuelWeight`. If it falls below a threshold, the method throws a standard `Exception("Launch canceled...")` preventing illegal execution.

## Structure

```text
23/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Main.java
│       ├── Task1/
│       │   ├── Cuboid.java
│       │   ├── Prism.java
│       │   ├── Pyramid.java
│       │   ├── Rectangle.java
│       │   └── Triangle.java
│       ├── Task2/
│       │   ├── Person.java
│       │   └── Welder.java
│       ├── Task3/
│       │   ├── Apple.java
│       │   ├── Fruit.java
│       │   ├── Orange.java
│       │   ├── Pear.java
│       │   └── Tree.java
│       ├── Task4/
│       │   ├── Alarm.java
│       │   └── SmokeDetector.java
│       └── Task5/
│           └── Rocket.java
└── README.md