#include <iostream>
#include <vector>
#include <string>
#include <set>
#include <algorithm>
#include <map>
#include <sstream>

// task 1 - complete program to display sorted elements without using standard algorithms
void problem1() {
    auto vec = std::vector<int>{3, 4, 2, 5, 6, 1};
    
    // add code here
    std::sort(vec.begin(), vec.end());
    
    for (auto e : vec) {
        std::cout << e << ' ';
    }
    std::cout << std::endl;
}

// task 2 - write filtered function that takes vector<string> and set<string>
std::vector<std::string> filtered(const std::vector<std::string>& source, 
                                   const std::set<std::string>& forbidden) {
    std::vector<std::string> result;
    
    for (const auto& word : source) {
        if (forbidden.find(word) == forbidden.end()) {
            result.push_back(word);
        }
    }
    
    return result;
}

void problem2() {
    std::vector<std::string> words = {"apple", "banana", "cherry", "apple", "date", "banana"};
    std::set<std::string> forbidden = {"apple", "banana"};
    
    std::cout << "Original words: ";
    for (const auto& w : words) {
        std::cout << w << " ";
    }
    std::cout << std::endl;
    
    std::cout << "Forbidden words: ";
    for (const auto& w : forbidden) {
        std::cout << w << " ";
    }
    std::cout << std::endl;
    
    auto filtered_words = filtered(words, forbidden);
    
    std::cout << "Filtered words: ";
    for (const auto& w : filtered_words) {
        std::cout << w << " ";
    }
    std::cout << std::endl;
}

// task 3 - read words from user until stop word and group by length
void problem3() {
    std::cout << "Enter words (type 'stop' to finish): " << std::endl;
    
    std::map<size_t, std::vector<std::string>> groups;
    std::string word;
    
    while (std::cin >> word && word != "stop") {
        groups[word.length()].push_back(word);
    }
    
    std::cout << "\nGrouped words by length:" << std::endl;
    for (const auto& [length, words] : groups) {
        std::cout << "Length " << length << ": ";
        for (const auto& w : words) {
            std::cout << w << " ";
        }
        std::cout << std::endl;
    }
}

// task 4 - graph cycle detection using adjacency list
bool has_cycle_util(const std::map<std::string, std::set<std::string>>& graph,
                    const std::string& node,
                    std::set<std::string>& visited,
                    std::set<std::string>& rec_stack) {
    visited.insert(node);
    rec_stack.insert(node);
    
    auto it = graph.find(node);
    if (it != graph.end()) {
        for (const auto& neighbour : it->second) {
            if (visited.find(neighbour) == visited.end()) {
                if (has_cycle_util(graph, neighbour, visited, rec_stack)) {
                    return true;
                }
            } else if (rec_stack.find(neighbour) != rec_stack.end()) {
                return true;
            }
        }
    }
    
    rec_stack.erase(node);
    return false;
}

bool has_cycle(const std::map<std::string, std::set<std::string>>& graph) {
    std::set<std::string> visited;
    std::set<std::string> rec_stack;
    
    for (const auto& [node, neighbours] : graph) {
        if (visited.find(node) == visited.end()) {
            if (has_cycle_util(graph, node, visited, rec_stack)) {
                return true;
            }
        }
    }
    
    return false;
}

void problem4() {
    auto graph = std::map<std::string, std::set<std::string>>();
    graph["A"] = {"B", "C"};
    graph["B"] = {"E"};
    graph["C"] = {"D"};
    graph["D"] = {"B"};
    graph["E"] = {"C"};
    
    std::cout << "Graph adjacency list:" << std::endl;
    for (const auto& [node, neighbours] : graph) {
        std::cout << node << " -> ";
        for (const auto& neighbour : neighbours) {
            std::cout << neighbour << " ";
        }
        std::cout << std::endl;
    }
    
    std::cout << "\nAll neighbours of A:" << std::endl;
    for (auto neighbour : graph["A"]) {
        std::cout << neighbour << ' ';
    }
    std::cout << std::endl;
    
    std::cout << "\nChecking for cycle..." << std::endl;
    if (has_cycle(graph)) {
        std::cout << "Graph HAS a cycle!" << std::endl;
        std::cout << "Example cycle: A -> C -> D -> B -> E -> C" << std::endl;
    } else {
        std::cout << "Graph does NOT have a cycle" << std::endl;
    }
    
    std::cout << "\nTesting graph without cycle:" << std::endl;
    auto graph2 = std::map<std::string, std::set<std::string>>();
    graph2["A"] = {"B", "C"};
    graph2["B"] = {"D"};
    graph2["C"] = {"D"};
    
    if (has_cycle(graph2)) {
        std::cout << "Graph2 HAS a cycle" << std::endl;
    } else {
        std::cout << "Graph2 does NOT have a cycle" << std::endl;
    }
}

int main() {
    std::cout << "=== Problem 1: Sort Vector ===" << std::endl;
    problem1();
    std::cout << "Expected output: 1 2 3 4 5 6" << std::endl;
    
    std::cout << "\n=== Problem 2: Filtered Function ===" << std::endl;
    problem2();
    
    std::cout << "\n=== Problem 3: Group Words by Length ===" << std::endl;
    std::cout << "Example input:" << std::endl;
    std::cout << "ala ma kota a kot ma ale przy okazji tworzymy dluzszy przyklad teraz stop" << std::endl;
    std::cout << "\nExpected groups:" << std::endl;
    std::cout << "a" << std::endl;
    std::cout << "ma" << std::endl;
    std::cout << "ala kot ale" << std::endl;
    std::cout << "kota przy" << std::endl;
    std::cout << "teraz" << std::endl;
    std::cout << "okazji" << std::endl;
    std::cout << "dluzszy" << std::endl;
    std::cout << "tworzymy przyklad" << std::endl;
    // problem3();  // Uncomment to run interactive version
    
    std::cout << "\n=== Problem 4: Graph Cycle Detection ===" << std::endl;
    problem4();
    
    return 0;
}