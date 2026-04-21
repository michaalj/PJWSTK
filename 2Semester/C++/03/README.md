# C++ Vector Algorithm Tasks

## Overview

C++ template functions for advanced vector manipulation and algorithms.

## Requirements

- **C++17** compiler
- **Standard Library**: vector, algorithm, numeric

## Compilation

```bash
g++ -std=c++17 -Wall -Wextra -O2 -o main main.cpp
./main
```

## Tasks

### Task 1: sort_bigger_half
Sort half of vector with larger sum.

**Function signature:**
```cpp
template<typename T>
vector<T> sort_bigger_half(vector<T> vec)
```

**Algorithm:**
1. Split vector in half
2. Calculate sum of each half
3. Sort the half with larger sum
4. Return modified vector

### Task 2: erase_n_biggest
Remove n largest elements from vector.

**Function signature:**
```cpp
template<typename T>
vector<T> erase_n_biggest(vector<T> vec, size_t n)
```

**Behavior:**
- Removes n largest elements one by one
- If n >= vector size, throws exception (Undefined Behavior prevention)
- Example: removing 3 elements when vector has only 5

**Note:** Ensure function doesn't accept undefined n values.

### Task 3: erase_between_minmax
Remove all elements between minimum and maximum values.

**Function signature:**
```cpp
template<typename T>
vector<T> erase_between_minmax(vector<T> vec)
```

**Algorithm:**
1. Find min and max elements
2. Remove all elements between them (exclusive)
3. Return modified vector

**Note:** Pay attention to UB (Undefined Behavior).

**Edge cases:**
- If multiple min/max, which to choose?
- No elements between min and max

### Task 4: exchange_boundaries
Swap positions of largest and smallest elements.

**Function signature:**
```cpp
template<typename T>
vector<T> exchange_boundaries(vector<T> vec)
```

**Note:** Assumes vector is not empty. No additional changes.

**Hint:** Use `std::ranges::swap` or `std::ranges::iter_swap`

### Task 5: chunk
Split vector into chunks of specified size.

**Function signature:**
```cpp
template<typename T>
vector<vector<T>> chunk(const vector<T>& vec, size_t chunk_size)
```

**Example:**
```cpp
vec = {1,2,3,4,5,6,7,8,9}
chunk(vec, 3) → {{1,2,3}, {4,5,6}, {7,8,9}}
chunk(vec, 4) → {{1,2,3,4}, {5,6,7,8}, {9}}
```

**effectively_idle function:**
- Takes object returned by chunk()
- Checks if all passed triples are effectively 3-element tables
- If yes, swaps pairs of chunks (chunk 0 ↔ chunk 1, chunk 2 ↔ chunk 3)
- Represents "lack of movement" (2 moves that cancel out)

## Implementation Details

### Task 1: Using std::accumulate
```cpp
T sum = std::accumulate(vec.begin(), vec.end(), T(0));
```

### Task 2: Exception handling
```cpp
if (n >= vec.size()) {
    throw std::invalid_argument("n too large");
}
```

### Task 3: Iterator manipulation
```cpp
auto min_it = std::min_element(vec.begin(), vec.end());
auto max_it = std::max_element(vec.begin(), vec.end());
vec.erase(first, last);
```

### Task 4: Iterator swap
```cpp
std::iter_swap(min_it, max_it);
```

### Task 5: Chunking algorithm
```cpp
for (size_t i = 0; i < vec.size(); i += chunk_size) {
    size_t end = min(i + chunk_size, vec.size());
    result.push_back(vector<T>(vec.begin() + i, vec.begin() + end));
}
```

## Expected Behavior

### Task 5 Example:
```
Input: {1,2,3,4,5,6,7,8,9,10,11,12}
Chunk size: 3

Chunks: {{1,2,3}, {4,5,6}, {7,8,9}, {10,11,12}}

After effectively_idle:
{{4,5,6}, {1,2,3}, {10,11,12}, {7,8,9}}

Flattened: 4 5 6 1 2 3 10 11 12 7 8 9
```