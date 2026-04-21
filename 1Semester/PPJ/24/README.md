# Java OOP: Multi-Level Inheritance and Polymorphism

This project demonstrates a deeper dive into Object-Oriented Programming (OOP) in Java, focusing on multi-level inheritance hierarchies, method overriding, array buffering, and polymorphic behavior.

## Tasks

### Phone Hierarchy and Call History Management
The assignment is broken down into a 3-tier class inheritance structure representing the evolution of telephones.

#### 1. Base Class (`Phone`)
* **State:** Contains fundamental properties: `communicationInterface` and `color`.
* **Behavior:** The `call(String number)` method prints the dialed number, and `displayCallHistory()` natively outputs a "No history" message.

#### 2. First-Level Child (`MobilePhone`)
* **Inheritance:** Extends `Phone`.
* **State Expansion:** Introduces a primitive fixed-size array (`String[] callHistory`) bounded to 10 elements.
* **Overriding:** Enhances the `call()` method. It uses `super.call()` to retain the original console output while simultaneously saving the number into the array using a circular buffer logic (`index` resets to 0 when it exceeds 9). It also overrides `displayCallHistory()` to iterate and print the stored numbers safely.

#### 3. Second-Level Child (`Smartphone`)
* **Inheritance:** Extends `MobilePhone`.
* **State Expansion:** Adds an array of `Person` objects representing an address book (`contacts`).
* **Advanced Overriding:** Overrides `displayCallHistory()` again. It retrieves the raw dialed numbers via `getCallHistory()`, iterates through them, and cross-references them with the `contacts` array. If a match is found, it prints the full `Person` details; otherwise, it prints just the raw number.

### Main Execution & Polymorphism
The `Main.java` file validates the architecture using polymorphic arrays.
* Instantiates one of each phone type and places them in a `Phone[]` array.
* Uses nested loops to dial 10 sequential numbers on *all* devices. The loop mathematically ensures that every second dialed number (1-1-1, 3-3-3, etc.) explicitly matches a pre-populated contact in the `Smartphone`.
* Iterates through the array calling `displayCallHistory()`. Because of Java's dynamic method dispatch (polymorphism), each object responds with its specific overridden implementation, despite being stored as a base `Phone` reference.

## Structure

```text
24/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Main.java
│       └── Task1/
│           ├── MobilePhone.java
│           ├── Person.java
│           ├── Phone.java
│           └── Smartphone.java
└── README.md