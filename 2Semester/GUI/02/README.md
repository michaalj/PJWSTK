# GUI — Lab 02: Abstract Classes and Anonymous Inner Classes

Demonstrates anonymous inner classes combined with abstract class architecture, simulating a singing competition where each singer defines its behaviour inline at instantiation.

## Demonstrated Concepts

- **Abstract Classes:** `Singer` defines a rigid template (auto-incrementing IDs, names) while leaving `sing()` abstract.
- **Anonymous Inner Classes:** Instances of `Singer` are created on the fly with an inline `{ ... }` block providing a one-time implementation of `sing()`.
- **Algorithmic String Analysis:** The static `loudest()` method evaluates an array of singers, invokes their `sing()` methods polymorphically, and counts uppercase letters to determine the "loudest" singer.

## Set Up and Run

```bash
cd 02/Main
javac -d bin src/*.java
java -cp bin Main
```

## Structure

```
02/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Main.java
│       └── Singer.java
└── README.md
```
