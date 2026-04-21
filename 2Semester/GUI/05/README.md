# GUI — Lab 05: Java Multithreading & Concurrency

Covers Java multithreading foundations: spinning up concurrent execution contexts, simulating heavy async computations, and coordinating thread lifecycles via shared state and interrupts.

## Demonstrated Concepts

### Task 1 — Concurrent Execution & Graceful Interruption
- **Lambda `Runnable`:** Thread behaviour is encapsulated with `() -> { ... }` syntax.
- **`interrupt()` Mechanism:** The main thread calls `.interrupt()` on child threads, raising `InterruptedException` during `sleep()` to allow clean exit.

### Task 2 — Asynchronous Worker & State Machine
- **`Runnable` Worker:** A long-running string concatenation task runs on a background thread.
- **State Machine:** Task lifecycle tracked with `TaskState` enum: `CREATED → RUNNING → READY / ABORTED`.
- **`volatile` Visibility:** Ensures state changes from an aborting thread are immediately visible to the worker thread.

## Set Up and Run

```bash
cd 05/Main
javac -d bin src/task1/*.java src/task2/*.java

# Task 1 — prints letters concurrently, terminates after ~5 seconds
java -cp bin task1.Main

# Task 2 — runs heavy string task, reports state changes
java -cp bin task2.Main
```

## Structure

```
05/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── task1/
│       │   ├── Letters.java
│       │   └── Main.java
│       └── task2/
│           ├── Main.java
│           ├── StringTask.java
│           └── TaskState.java
└── README.md
```
