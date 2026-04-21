# C++ Advanced Problems: Algorithms and Graph Theory

## Overview

C++ project demonstrating STL algorithms, filtering, word grouping, and graph cycle detection.

## Requirements

- **C++17** compiler
- **Standard Library**: vector, set, map, algorithm

## Compilation

```bash
g++ -std=c++17 -Wall -Wextra -O2 -o main main.cpp
./main
```

## Tasks

### Task 1: Vector Sorting
Complete program to display sorted vector elements.
- Use `std::sort`
- Input: `{3, 4, 2, 5, 6, 1}`
- Output: `1 2 3 4 5 6`

### Task 2: Filtered Function
Function that filters vector based on forbidden set.
- Takes `vector<string>` as source
- Takes `set<string>` as forbidden words
- Returns new vector without forbidden words

### Task 3: Word Grouping
Read words until "stop" and group by length.
- Display each group on separate line
- Groups ordered by length
- Example input: `ala ma kota a kot ma ale przy okazji tworzymy dluzszy przyklad teraz stop`

**Expected output:**
```
a
ma
ala kot ale
kota przy
teraz
okazji
dluzszy
tworzymy przyklad
```

### Task 4: Graph Cycle Detection
Detect cycles in directed graph.
- Graph representation: `map<string, set<string>>`
- Use DFS with recursion stack
- Returns true if cycle exists

**Graph structure:**
```
A -> B, C
B -> E
C -> D
D -> B
E -> C
```

**Cycle exists:** A → C → D → B → E → C

## Implementation Details

### Task 2: filtered()
```cpp
vector<string> filtered(const vector<string>& source, 
                       const set<string>& forbidden)
```

### Task 4: has_cycle()
```cpp
bool has_cycle(const map<string, set<string>>& graph)
```
- Uses visited set
- Uses recursion stack
- DFS algorithm

## Expected Output

```
=== Problem 1: Sort Vector ===
1 2 3 4 5 6

=== Problem 4: Graph Cycle Detection ===
Graph HAS a cycle!
Example cycle: A -> C -> D -> B -> E -> C
```