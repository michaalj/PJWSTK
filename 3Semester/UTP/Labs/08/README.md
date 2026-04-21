# Lab 08 – ExecutorService & TCP

## Tasks

### Task 1 – GUI Task Manager with Futures
**Source:** `src/task1/`

A Swing `JFrame` that submits `Callable` tasks to a fixed thread pool. Tasks appear in a `JList<Future<String>>`. Use the buttons to start, cancel, or show the result of a selected task.

**Run:** Execute `task1.TaskManager`

### Task 2 – Multithreaded TCP Server
**Source:** `src/task2/`

A TCP server on port `8080` using a fixed thread pool of 10. Each client connection is wrapped in a `FutureTask` to allow interruption. The server echoes back every line it receives.

**Test with:** `telnet localhost 8080` or `nc localhost 8080`

**Run:** Execute `task2.Server`

## Project Structure
```
src/
  task1/  – TaskManager.java
  task2/  – Server.java
```
