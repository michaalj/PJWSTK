#include <iostream>
#include <vector>
#include <algorithm>
#include <numeric>
#include <stdexcept>

// task 1 - sort_bigger_half function that sorts half of vector with larger sum
template<typename T>
std::vector<T> sort_bigger_half(std::vector<T> vec) {
    if (vec.empty()) {
        return vec;
    }
    
    size_t mid = vec.size() / 2;
    
    T sum_first_half = std::accumulate(vec.begin(), vec.begin() + mid, T(0));
    T sum_second_half = std::accumulate(vec.begin() + mid, vec.end(), T(0));
    
    if (sum_first_half > sum_second_half) {
        std::sort(vec.begin(), vec.begin() + mid);
    } else {
        std::sort(vec.begin() + mid, vec.end());
    }
    
    return vec;
}

void task1() {
    std::vector<int> vec1 = {5, 2, 8, 1, 9, 3, 7, 4};
    std::vector<int> vec2 = {10, 1, 2, 3, 4, 5};
    
    std::cout << "Test 1:" << std::endl;
    std::cout << "Original: ";
    for (int n : vec1) std::cout << n << " ";
    std::cout << std::endl;
    
    auto result1 = sort_bigger_half(vec1);
    std::cout << "After sort_bigger_half: ";
    for (int n : result1) std::cout << n << " ";
    std::cout << std::endl;
    
    std::cout << "\nTest 2:" << std::endl;
    std::cout << "Original: ";
    for (int n : vec2) std::cout << n << " ";
    std::cout << std::endl;
    
    auto result2 = sort_bigger_half(vec2);
    std::cout << "After sort_bigger_half: ";
    for (int n : result2) std::cout << n << " ";
    std::cout << std::endl;
}

// task 2 - erase_n_biggest function that removes n largest elements
template<typename T>
std::vector<T> erase_n_biggest(std::vector<T> vec, size_t n) {
    if (n >= vec.size()) {
        throw std::invalid_argument("n is greater than or equal to vector size");
    }
    
    for (size_t i = 0; i < n; ++i) {
        if (vec.empty()) break;
        
        auto max_it = std::max_element(vec.begin(), vec.end());
        vec.erase(max_it);
    }
    
    return vec;
}

void task2() {
    std::vector<int> vec = {5, 2, 8, 1, 9, 3, 7, 4};
    
    std::cout << "Original vector: ";
    for (int n : vec) std::cout << n << " ";
    std::cout << std::endl;
    
    try {
        auto result = erase_n_biggest(vec, 3);
        std::cout << "After removing 3 biggest elements: ";
        for (int n : result) std::cout << n << " ";
        std::cout << std::endl;
    } catch (const std::invalid_argument& e) {
        std::cout << "Error: " << e.what() << std::endl;
    }
    
    std::cout << "\nTesting undefined behavior (n >= size):" << std::endl;
    try {
        auto result = erase_n_biggest(vec, 10);
        std::cout << "Result: ";
        for (int n : result) std::cout << n << " ";
        std::cout << std::endl;
    } catch (const std::invalid_argument& e) {
        std::cout << "Exception caught: " << e.what() << std::endl;
    }
}

// task 3 - erase_between_minmax function that removes elements between min and max
template<typename T>
std::vector<T> erase_between_minmax(std::vector<T> vec) {
    if (vec.size() <= 2) {
        return vec;
    }
    
    auto min_it = std::min_element(vec.begin(), vec.end());
    auto max_it = std::max_element(vec.begin(), vec.end());
    
    if (min_it == max_it) {
        return vec;
    }
    
    auto first = min_it;
    auto last = max_it;
    
    if (first > last) {
        std::swap(first, last);
    }
    
    ++first;
    
    if (first < last) {
        vec.erase(first, last);
    }
    
    return vec;
}

void task3() {
    std::vector<int> vec1 = {5, 2, 8, 1, 9, 3, 7, 4};
    std::vector<int> vec2 = {3, 1, 4, 5, 9, 2, 6};
    
    std::cout << "Test 1:" << std::endl;
    std::cout << "Original: ";
    for (int n : vec1) std::cout << n << " ";
    std::cout << std::endl;
    
    auto result1 = erase_between_minmax(vec1);
    std::cout << "After erase_between_minmax: ";
    for (int n : result1) std::cout << n << " ";
    std::cout << std::endl;
    
    std::cout << "\nTest 2:" << std::endl;
    std::cout << "Original: ";
    for (int n : vec2) std::cout << n << " ";
    std::cout << std::endl;
    
    auto result2 = erase_between_minmax(vec2);
    std::cout << "After erase_between_minmax: ";
    for (int n : result2) std::cout << n << " ";
    std::cout << std::endl;
}

// task 4 - exchange_boundaries function that swaps largest and smallest elements
template<typename T>
std::vector<T> exchange_boundaries(std::vector<T> vec) {
    if (vec.empty()) {
        return vec;
    }
    
    auto min_it = std::min_element(vec.begin(), vec.end());
    auto max_it = std::max_element(vec.begin(), vec.end());
    
    std::iter_swap(min_it, max_it);
    
    return vec;
}

void task4() {
    std::vector<int> vec = {5, 2, 8, 1, 9, 3, 7, 4};
    
    std::cout << "Original: ";
    for (int n : vec) std::cout << n << " ";
    std::cout << std::endl;
    
    auto result = exchange_boundaries(vec);
    std::cout << "After exchange_boundaries: ";
    for (int n : result) std::cout << n << " ";
    std::cout << std::endl;
    
    std::cout << "\nNote: Using std::ranges::swap or std::ranges::iter_swap" << std::endl;
}

// task 5 - chunk function that splits vector into chunks of specified size
template<typename T>
std::vector<std::vector<T>> chunk(const std::vector<T>& vec, size_t chunk_size) {
    if (chunk_size == 0) {
        throw std::invalid_argument("chunk_size cannot be zero");
    }
    
    std::vector<std::vector<T>> result;
    
    for (size_t i = 0; i < vec.size(); i += chunk_size) {
        size_t end = std::min(i + chunk_size, vec.size());
        result.push_back(std::vector<T>(vec.begin() + i, vec.begin() + end));
    }
    
    return result;
}

template<typename T>
std::vector<std::vector<T>> effectively_idle(const std::vector<T>& vec, size_t chunk_size) {
    auto chunks = chunk(vec, chunk_size);
    
    bool hasMovement = false;
    for (size_t i = 0; i + 1 < chunks.size(); i += 2) {
        if (chunks[i].size() == chunk_size && chunks[i + 1].size() == chunk_size) {
            std::swap(chunks[i], chunks[i + 1]);
            hasMovement = true;
        }
    }
    
    if (!hasMovement) {
        std::cout << "No movement - lack of pairs or idle movement" << std::endl;
    }
    
    return chunks;
}

void task5() {
    std::vector<int> vec = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12};
    
    std::cout << "Original vector: ";
    for (int n : vec) std::cout << n << " ";
    std::cout << std::endl;
    
    std::cout << "\nChunking with size 3:" << std::endl;
    auto chunks = chunk(vec, 3);
    for (size_t i = 0; i < chunks.size(); ++i) {
        std::cout << "Chunk " << i << ": ";
        for (int n : chunks[i]) std::cout << n << " ";
        std::cout << std::endl;
    }
    
    std::cout << "\nEffectively idle with chunk size 3:" << std::endl;
    auto swapped = effectively_idle(vec, 3);
    for (size_t i = 0; i < swapped.size(); ++i) {
        std::cout << "Chunk " << i << ": ";
        for (int n : swapped[i]) std::cout << n << " ";
        std::cout << std::endl;
    }
    
    std::cout << "\nFlattened result:" << std::endl;
    for (const auto& chunk : swapped) {
        for (int n : chunk) std::cout << n << " ";
    }
    std::cout << std::endl;
    
    std::cout << "\nNote: effectively_idle swaps pairs of chunks (0<->1, 2<->3, etc.)" << std::endl;
    std::cout << "If last chunk is incomplete or there's no pair, no swap occurs" << std::endl;
}

int main() {
    std::cout << "=== Task 1: sort_bigger_half ===" << std::endl;
    task1();
    
    std::cout << "\n=== Task 2: erase_n_biggest ===" << std::endl;
    task2();
    
    std::cout << "\n=== Task 3: erase_between_minmax ===" << std::endl;
    task3();
    
    std::cout << "\n=== Task 4: exchange_boundaries ===" << std::endl;
    task4();
    
    std::cout << "\n=== Task 5: chunk and effectively_idle ===" << std::endl;
    task5();
    
    return 0;
}