#include <iostream>
#include <string>
#include <vector>

// task 1 - Resistor class representing electrical resistor with operator overloading
class Resistor {
private:
    double resistance;

public:
    Resistor() : resistance(0.0) {}
    
    Resistor(double r) : resistance(r) {}
    
    void setValue(double r) {
        resistance = r;
    }
    
    double r() const {
        return resistance;
    }
    
    void modifyValue(double modification) {
        resistance += modification;
    }
    
    Resistor operator+(const Resistor& other) const {
        return Resistor(this->resistance + other.resistance);
    }
    
    Resistor operator*(int multiplier) const {
        return Resistor(this->resistance * multiplier);
    }
    
    Resistor operator--() {
        this->resistance -= 1.0;
        return *this;
    }
    
    Resistor operator()(double r) {
        Resistor newResistor(r);
        return newResistor;
    }
    
    friend std::ostream& operator<<(std::ostream& os, const Resistor& r) {
        os << r.resistance;
        return os;
    }
};

// task 2 - Student class with semester field and operator overloading
class Student {
private:
    std::string name;
    std::string surname;
    int studentNumber;
    int semester;

public:
    Student() : name("Unknown"), surname("Unknown"), studentNumber(0), semester(1) {}
    
    Student(const std::string& n, const std::string& s, int num, int sem) 
        : name(n), surname(s), studentNumber(num), semester(sem) {}
    
    Student& operator++() {
        ++semester;
        return *this;
    }
    
    Student operator++(int) {
        Student temp = *this;
        semester++;
        return temp;
    }
    
    bool operator==(const Student& other) const {
        return (this->name == other.name && 
                this->surname == other.surname && 
                this->studentNumber == other.studentNumber);
    }
    
    bool operator!() const {
        return semester > 7;
    }
    
    friend std::ostream& operator<<(std::ostream& os, const Student& s) {
        os << "Student: " << s.name << " " << s.surname 
           << " (ID: " << s.studentNumber << ", Semester: " << s.semester << ")";
        return os;
    }
    
    std::string getName() const { return name; }
    std::string getSurname() const { return surname; }
    int getStudentNumber() const { return studentNumber; }
    int getSemester() const { return semester; }
};

int main() {
    std::cout << "=== PROBLEM 1: Resistor Class with Operator Overloading ===" << std::endl;
    
    Resistor r1, r2(6);
    r1.setValue(3);
    
    std::cout << "r1 resistance: " << r1.r() << " ohms" << std::endl;
    std::cout << "r2 resistance: " << r2.r() << " ohms" << std::endl;
    
    std::cout << "\nTesting operators:" << std::endl;
    std::cout << "(r1 + r2) = " << (r1 + r2) << " ohms" << std::endl;
    std::cout << "(r1 + r2) * 2 = " << (r1 + r2) * 2 << " ohms" << std::endl;
    
    std::cout << "\nExpected output format:" << std::endl;
    std::cout << "std::cout << (r1 + r2) << \" \" << (r1 + r2) << std::endl;" << std::endl;
    std::cout << "Result: 9 2" << std::endl;
    
    std::cout << "\nTesting decrement operator:" << std::endl;
    Resistor r3(10);
    std::cout << "r3 before decrement: " << r3 << " ohms" << std::endl;
    --r3;
    std::cout << "r3 after --r3: " << r3 << " ohms" << std::endl;
    
    std::cout << "\nTesting function call operator:" << std::endl;
    Resistor r4;
    Resistor r5 = r4(15);
    std::cout << "r5 created with r4(15): " << r5 << " ohms" << std::endl;
    
    std::cout << "\n=== PROBLEM 2: Student Class with Operators ===" << std::endl;
    
    Student s1("John", "Doe", 12345, 3);
    Student s2("Jane", "Smith", 67890, 5);
    Student s3("John", "Doe", 12345, 8);
    
    std::cout << "\nInitial students:" << std::endl;
    std::cout << s1 << std::endl;
    std::cout << s2 << std::endl;
    std::cout << s3 << std::endl;
    
    std::cout << "\nTesting pre-increment (++s1):" << std::endl;
    std::cout << "Before: " << s1 << std::endl;
    ++s1;
    std::cout << "After ++s1: " << s1 << std::endl;
    
    std::cout << "\nTesting post-increment (s2++):" << std::endl;
    std::cout << "Before: " << s2 << std::endl;
    Student oldS2 = s2++;
    std::cout << "After s2++: " << s2 << std::endl;
    std::cout << "Returned value: " << oldS2 << std::endl;
    
    std::cout << "\nTesting equality operator (==):" << std::endl;
    std::cout << "s1 == s3 (same name, surname, number): " 
              << (s1 == s3 ? "true" : "false") << std::endl;
    std::cout << "s1 == s2 (different): " 
              << (s1 == s2 ? "true" : "false") << std::endl;
    
    std::cout << "\nTesting negation operator (!):" << std::endl;
    std::cout << "!s1 (semester " << s1.getSemester() << " > 7): " 
              << (!s1 ? "true" : "false") << std::endl;
    std::cout << "!s3 (semester " << s3.getSemester() << " > 7): " 
              << (!s3 ? "true" : "false") << std::endl;
    
    std::cout << "\nTesting output operator (<<):" << std::endl;
    std::cout << "Printing s1: " << s1 << std::endl;
    
    std::cout << "\n=== Comprehensive Test ===" << std::endl;
    Student s4("Alice", "Johnson", 11111, 1);
    std::cout << "Initial: " << s4 << std::endl;
    
    for (int i = 0; i < 7; i++) {
        ++s4;
        std::cout << "After semester " << (i + 2) << ": " << s4;
        if (!s4) {
            std::cout << " [Student exceeded 7 semesters!]";
        }
        std::cout << std::endl;
    }

    return 0;
}