#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <limits>

// task 1 - Student structure with three fields and three methods for different parameter passing types
struct Student {
    std::string name;
    std::string surname;
    int studentNumber;

    void modifyByCopy(Student s) {
        s.name = "Modified";
    }

    void modifyByReference(Student& s) {
        s.name = "Modified";
    }

    void modifyByPointer(Student* s) {
        s->name = "Modified";
    }
};

// task 2 - add semester field to Student structure
struct StudentWithSemester {
    std::string name;
    std::string surname;
    int studentNumber;
    int semester;
};

bool allStudentsOnSameSemester(const std::vector<StudentWithSemester>& students) {
    if (students.empty()) {
        return true;
    }

    int firstSemester = students[0].semester;
    for (const auto& student : students) {
        if (student.semester != firstSemester) {
            return false;
        }
    }
    return true;
}

// task 3 - Point structure with coordinates, constructor and utility functions
struct Point {
    double x;
    double y;

    Point(double xCoord, double yCoord) : x(xCoord), y(yCoord) {}

    void print() const {
        std::cout << "[ " << x << ", " << y << " ]" << std::endl;
    }

    double distanceFrom(const Point& other) const {
        double dx = x - other.x;
        double dy = y - other.y;
        return std::sqrt(dx * dx + dy * dy);
    }

    void move(double dx, double dy) {
        x += dx;
        y += dy;
    }
};

// task 4 - find smallest rectangle that can contain all points
struct Rectangle {
    Point topLeft;
    Point bottomRight;

    Rectangle(const Point& tl, const Point& br) : topLeft(tl), bottomRight(br) {}

    void print() const {
        std::cout << "Rectangle: Top-Left ";
        topLeft.print();
        std::cout << "           Bottom-Right ";
        bottomRight.print();
    }
};

Rectangle findSmallestRectangle(const std::vector<Point>& points) {
    if (points.empty()) {
        return Rectangle(Point(0, 0), Point(0, 0));
    }

    double minX = std::numeric_limits<double>::max();
    double maxX = std::numeric_limits<double>::lowest();
    double minY = std::numeric_limits<double>::max();
    double maxY = std::numeric_limits<double>::lowest();

    for (const auto& point : points) {
        if (point.x < minX) minX = point.x;
        if (point.x > maxX) maxX = point.x;
        if (point.y < minY) minY = point.y;
        if (point.y > maxY) maxY = point.y;
    }

    return Rectangle(Point(minX, maxY), Point(maxX, minY));
}

int main() {
    std::cout << "=== PROBLEM 1: Student Structure ===" << std::endl;
    Student originalStudent{"John", "Doe", 12345};

    Student copyStudent = originalStudent;
    originalStudent.modifyByCopy(copyStudent);
    std::cout << "After modifyByCopy - Original name: " << originalStudent.name 
              << ", Copy name: " << copyStudent.name << std::endl;

    Student refStudent = originalStudent;
    originalStudent.modifyByReference(refStudent);
    std::cout << "After modifyByReference - Original name: " << originalStudent.name 
              << ", Referenced student name: " << refStudent.name << std::endl;

    Student ptrStudent = originalStudent;
    originalStudent.modifyByPointer(&ptrStudent);
    std::cout << "After modifyByPointer - Original name: " << originalStudent.name 
              << ", Pointed student name: " << ptrStudent.name << std::endl;

    std::cout << "\n=== PROBLEM 2: Student Group Check ===" << std::endl;
    std::vector<StudentWithSemester> group1 = {
        {"Alice", "Smith", 1001, 3},
        {"Bob", "Johnson", 1002, 3},
        {"Carol", "Williams", 1003, 3}
    };

    std::vector<StudentWithSemester> group2 = {
        {"Dave", "Brown", 2001, 2},
        {"Eve", "Davis", 2002, 3},
        {"Frank", "Miller", 2003, 2}
    };

    std::cout << "Group 1 - All on same semester: " 
              << (allStudentsOnSameSemester(group1) ? "YES" : "NO") << std::endl;
    std::cout << "Group 2 - All on same semester: " 
              << (allStudentsOnSameSemester(group2) ? "YES" : "NO") << std::endl;

    std::cout << "\n=== PROBLEM 3: Point Structure ===" << std::endl;
    Point p1(3.0, 4.0);
    Point p2(0.0, 0.0);

    std::cout << "Point 1: ";
    p1.print();
    std::cout << "Point 2: ";
    p2.print();

    double distance = p1.distanceFrom(p2);
    std::cout << "Distance between points: " << distance << std::endl;

    p1.move(2.0, -1.0);
    std::cout << "Point 1 after moving by (2, -1): ";
    p1.print();

    std::cout << "\n=== PROBLEM 4: Smallest Rectangle ===" << std::endl;
    std::vector<Point> randomPoints = {
        Point(1.5, 2.3),
        Point(-2.1, 4.7),
        Point(3.8, -1.2),
        Point(0.0, 0.0),
        Point(-1.5, 3.3),
        Point(2.2, 1.1),
        Point(-3.0, -2.5),
        Point(4.5, 5.0),
        Point(1.0, -3.0),
        Point(-0.5, 2.8),
        Point(3.3, 3.7),
        Point(-2.8, 1.5),
        Point(2.9, -0.8),
        Point(-1.2, 4.2),
        Point(3.1, 2.6),
        Point(0.8, -1.9),
        Point(-2.5, 3.9),
        Point(4.2, 0.5),
        Point(1.7, 4.8),
        Point(-0.3, -2.1)
    };

    Rectangle smallest = findSmallestRectangle(randomPoints);
    std::cout << "Points in the collection: " << randomPoints.size() << std::endl;
    smallest.print();

    return 0;
}
