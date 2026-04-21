# Lab 07 – Threads

## Tasks

### Task 1 – Running and Stopping Threads
**Source:** `src/task1/`

`Letters` spawns one thread per character in a given string. Each thread prints its letter every second. After 5 seconds the main thread calls `stop()`, which sets a `volatile` flag and joins all worker threads.

**Run:** Execute `task1.Main`

### Task 2 – StringTask with States
**Source:** `src/task2/`

`StringTask` simulates a long-running computation (string concatenation via `+`). Supports states `CREATED → RUNNING → READY/ABORTED`. Run without arguments to let it finish; run with argument `abort` to interrupt it after 1 second.

**Run:** Execute `task2.Main` or `task2.Main abort`

## Project Structure
```
src/
  task1/  – Letters.java, Main.java
  task2/  – StringTask.java, TaskState.java, Main.java
```
