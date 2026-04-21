#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <sstream>
#include <algorithm>
#include <cctype>

// task 1 - read lines from text file and display with line numbers from standard input
void problem1() {
    std::string filename;
    std::cout << "Enter filename: ";
    std::cin >> filename;
    
    std::ifstream file(filename);
    if (!file.is_open()) {
        std::cerr << "Error: Could not open file " << filename << std::endl;
        return;
    }
    
    std::string line;
    int lineNumber = 1;
    while (std::getline(file, line)) {
        std::cout << lineNumber << ": " << line << std::endl;
        lineNumber++;
    }
    
    file.close();
}

// task 2 - create lambda that counts two parameters and displays result
void problem2() {
    auto calculateAndDisplay = [](int a, int b) {
        int sum = a + b;
        std::cout << "Sum of " << a << " and " << b << " is: " << sum << std::endl;
        return sum;
    };
    
    std::cout << "Lambda example:" << std::endl;
    int result = calculateAndDisplay(5, 8);
    std::cout << "Result saved in variable: " << result << std::endl;
}

// task 3 - write template function printVector that prints vector of any type
template<typename T>
void printVector(const std::vector<T>& vec) {
    for (const auto& element : vec) {
        std::cout << element << " ";
    }
    std::cout << std::endl;
}

void problem3() {
    std::vector<int> intVec = {1, 2, 3, 4, 5};
    std::vector<double> doubleVec = {1.1, 2.2, 3.3, 4.4};
    std::vector<std::string> stringVec = {"hello", "world", "test"};
    
    std::cout << "Integer vector: ";
    printVector(intVec);
    
    std::cout << "Double vector: ";
    printVector(doubleVec);
    
    std::cout << "String vector: ";
    printVector(stringVec);
}

// task 4 - read numbers from user and write to file pairs of consecutive numbers
void problem4() {
    std::string input;
    std::cout << "Enter numbers separated by spaces: ";
    std::cin.ignore();
    std::getline(std::cin, input);
    
    std::istringstream iss(input);
    std::vector<int> numbers;
    int num;
    
    while (iss >> num) {
        numbers.push_back(num);
    }
    
    std::ofstream outFile("output.txt");
    if (!outFile.is_open()) {
        std::cerr << "Error: Could not create output file" << std::endl;
        return;
    }
    
    for (size_t i = 0; i + 1 < numbers.size(); i += 2) {
        outFile << numbers[i] << " " << numbers[i + 1] << std::endl;
    }
    
    if (numbers.size() % 2 == 1) {
        outFile << numbers.back() << " -1" << std::endl;
    }
    
    outFile.close();
    std::cout << "Pairs written to output.txt" << std::endl;
}

// task 5 - read lines from text file and normalize by removing duplicates and sorting
void problem5() {
    std::string filename;
    std::cout << "Enter filename to normalize: ";
    std::cin >> filename;
    
    std::ifstream inFile(filename);
    if (!inFile.is_open()) {
        std::cerr << "Error: Could not open file " << filename << std::endl;
        return;
    }
    
    std::vector<std::string> lines;
    std::string line;
    
    while (std::getline(inFile, line)) {
        if (!line.empty()) {
            std::transform(line.begin(), line.end(), line.begin(), ::tolower);
            lines.push_back(line);
        }
    }
    inFile.close();
    
    std::sort(lines.begin(), lines.end());
    
    auto last = std::unique(lines.begin(), lines.end());
    lines.erase(last, lines.end());
    
    std::ofstream outFile("normalized_" + filename);
    for (const auto& l : lines) {
        outFile << l << std::endl;
    }
    outFile.close();
    
    std::cout << "Normalized file saved as: normalized_" << filename << std::endl;
    
    std::cout << "\nFirst method - all lines in one vector:" << std::endl;
    std::cout << "Which method would find duplicates better?" << std::endl;
    std::cout << "Answer: First method (vector) - duplicates found by sorting then unique" << std::endl;
    std::cout << "Second method (normalization): Each line normalized separately" << std::endl;
}

// task 6 - template function mapped that returns vector of function results
template<typename T, typename Func>
auto mapped(const std::vector<T>& vec, Func func) -> std::vector<decltype(func(std::declval<T>()))> {
    std::vector<decltype(func(std::declval<T>()))> result;
    for (const auto& element : vec) {
        result.push_back(func(element));
    }
    return result;
}

void problem6() {
    auto strings = std::vector<std::string>{"abc", "defghi", "jk", "lmno"};
    
    auto chara = mapped(
        strings,
        [](std::string s) { return s.front(); }
    );
    
    auto sizea = mapped(
        strings,
        [](std::string s) { return s.size(); }
    );
    
    std::cout << "Original strings: ";
    for (const auto& c : strings) {
        std::cout << c << " ";
    }
    std::cout << std::endl;
    
    std::cout << "First characters: ";
    for (const auto& c : chara) {
        std::cout << c << " ";
    }
    std::cout << std::endl;
    
    std::cout << "String sizes: ";
    for (const auto& s : sizea) {
        std::cout << s << " ";
    }
    std::cout << std::endl;
    
    std::cout << "\nExpected output:" << std::endl;
    std::cout << "a d j l" << std::endl;
    std::cout << "3 6 2 4" << std::endl;
}

int main() {
    std::cout << "=== Problem 1: Read File with Line Numbers ===" << std::endl;
    problem1();
    
    std::cout << "\n=== Problem 2: Lambda Function ===" << std::endl;
    problem2();
    
    std::cout << "\n=== Problem 3: Template printVector ===" << std::endl;
    problem3();
    
    std::cout << "\n=== Problem 4: User Input to File Pairs ===" << std::endl;
    problem4();
    
    std::cout << "\n=== Problem 5: File Normalization ===" << std::endl;
    problem5();
    
    std::cout << "\n=== Problem 6: Mapped Function with auto ===" << std::endl;
    problem6();
    
    return 0;
}