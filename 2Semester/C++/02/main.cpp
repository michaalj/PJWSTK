#include <iostream>
#include <vector>
#include <numeric>
#include <algorithm>
#include <array>

// Task 1: sort_bigger_half
std::vector<int> sort_bigger_half(std::vector<int> vec) {
    if (vec.size() < 2) return vec;

    auto mid = vec.begin() + vec.size() / 2;

    long long sum1 = std::accumulate(vec.begin(), mid, 0LL);
    long long sum2 = std::accumulate(mid, vec.end(), 0LL);

    if (sum1 > sum2) {
        std::sort(vec.begin(), mid);
    } else if (sum2 > sum1) {
        std::sort(mid, vec.end());
    } else {
        std::sort(vec.begin(), mid);
    }

    return vec;
}

// Task 2: erase_n_biggest
template <typename T>
std::vector<T> erase_n_biggest(std::vector<T> vec, int n) {
    if (n <= 0) return vec;
    if (static_cast<size_t>(n) >= vec.size()) return {};

    for (int i = 0; i < n; ++i) {
        auto it = std::max_element(vec.begin(), vec.end());
        if (it != vec.end()) {
            vec.erase(it);
        }
    }

    return vec;
}

// Task 3: erase_between_minmax
std::vector<double> erase_between_minmax(std::vector<double> vec) {
    if (vec.size() < 2) return vec;

    auto [min_it, max_it] = std::minmax_element(vec.begin(), vec.end());

    auto first  = (min_it < max_it) ? min_it : max_it;
    auto second = (min_it < max_it) ? max_it : min_it;

    if (std::distance(first, second) > 1) {
        vec.erase(first + 1, second);
    }

    return vec;
}

// Task 4: exchange_boundaries
std::vector<int> exchange_boundaries(std::vector<int> vec) {
    if (!vec.empty()) {
        std::ranges::iter_swap(std::ranges::min_element(vec), std::ranges::max_element(vec));
    }
    return vec;
}

// Task 5: chunk & effectively_idle
enum class move { left, right, idle };

std::ostream& operator<<(std::ostream& os, const move& m) {
    switch (m) {
        case move::left: return os << "left";
        case move::right: return os << "right";
        case move::idle: return os << "idle";
    }
    return os;
}

std::vector<std::array<move, 3>> chunk(const std::vector<move>& vec) {
    std::vector<std::array<move, 3>> res;
    
    for (size_t i = 0; i < vec.size(); i += 3) {
        std::array<move, 3> arr = {move::idle, move::idle, move::idle};
        
        for (size_t j = 0; j < 3; ++j) {
            if (i + j < vec.size()) {
                arr[j] = vec[i + j];
            }
        }
        res.push_back(arr);
    }
    
    return res;
}

bool effectively_idle(const std::array<move, 3>& arr) {
    int balance = 0;
    for (auto m : arr) {
        if (m == move::left)  balance--;
        if (m == move::right) balance++;
    }
    return balance == 0;
}

// Main — Tests
int main() {
    std::cout << "--- TASK 1 ---\n";
    std::vector<int> z1 = {10, 20, 30, 9, 8, 7};
    z1 = sort_bigger_half(z1);
    for (int v : z1) std::cout << v << " ";
    std::cout << "\n\n";

    std::cout << "--- TASK 2 ---\n";
    std::vector<double> z2 = {1.1, 9.9, 3.3, 8.8, 2.2};
    z2 = erase_n_biggest(z2, 2);
    for (double v : z2) std::cout << v << " ";
    std::cout << "\n\n";

    std::cout << "--- TASK 3 ---\n";
    std::vector<double> z3 = {5.0, 1.0, 4.0, 6.0, 9.0, 2.0};
    z3 = erase_between_minmax(z3);
    for (double v : z3) std::cout << v << " ";
    std::cout << "\n\n";

    std::cout << "--- TASK 4 ---\n";
    std::vector<int> z4 = {5, 2, 9, 1, 7};
    z4 = exchange_boundaries(z4);
    for (int v : z4) std::cout << v << " ";
    std::cout << "\n\n";

    std::cout << "--- TASK 5 ---\n";
    std::vector<move> z5 = {move::left, move::right, move::idle, move::left, move::left};
    auto chunks = chunk(z5);

    for (const auto& arr : chunks) {
        std::cout << "[" << arr[0] << ", " << arr[1] << ", " << arr[2] << "] -> ";
        std::cout << (effectively_idle(arr) ? "Idle" : "Moving") << "\n";
    }

    return 0;
}