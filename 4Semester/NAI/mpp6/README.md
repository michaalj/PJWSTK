# MPP 6 – Knapsack Problem: Brute Force vs Heuristic

## Description
Solves the 0/1 knapsack problem using both an exhaustive brute-force search and a greedy  
heuristic, then compares their results and execution times.

## Input
`knapsack.txt` — 15 datasets, each with 30 items and capacity 50.  
A dataset is selected randomly at runtime.

## Features
- Parses all 15 datasets from `knapsack.txt`
- Randomly selects one dataset (1–15)
- **Brute force:** iterates all 2³⁰ subsets; finds the globally optimal solution
- **Heuristic:** greedy selection by descending value/size ratio
- Prints selected items as `[item N, size=S, value=V]` for both approaches
- Reports total value, total size, combinations checked, and execution time

## How to Run
1. Open `Main/` in VS Code with the Java Extension Pack installed
2. Run `Main.java` from `src/`

> **Note:** With 30 items the brute-force search checks ~1 billion subsets.  
> Expect a runtime of several seconds to minutes depending on hardware.

## Algorithm
- **Brute force:** O(2ⁿ) — guaranteed optimal
- **Heuristic:** O(n log n) sort + O(n) greedy fill — fast but not guaranteed optimal
- No ML libraries used

## Example Output
```
Loaded 15 dataset(s) from knapsack.txt.
Randomly selected dataset: 7
Items: 30, Capacity: 50

=== Brute Force (exhaustive search) ===
Combinations to check: 1073741824
Items selected:
  [item  4, size= 1, value=11]
  ...
Total value: 89, Total size: 49
Time: 8423 ms

=== Heuristic (greedy by value/size ratio) ===
Total value: 85, Total size: 47
Time: 0 ms

=== Comparison ===
Brute force:  value=89, time=8423 ms
Heuristic:    value=85, time=0 ms
Heuristic missed 4.5% of optimal value.
```
