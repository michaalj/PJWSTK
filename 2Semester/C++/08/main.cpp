#include <iostream>
#include <string>
#include <vector>

// task 1 - Person class with friend management functionality
class Person {
private:
    static size_t ID;
    std::string name;
    size_t id;
    std::vector<const Person*> friends;

public:
    Person() : name("Unknown"), id(++ID) {}
    
    Person(const std::string& n) : name(n), id(++ID) {}

    void makeFriends(Person& p) {
        bool alreadyFriends = false;
        for (const auto* friendPtr : friends) {
            if (friendPtr->id == p.id) {
                alreadyFriends = true;
                break;
            }
        }
        
        if (!alreadyFriends) {
            friends.push_back(&p);
            p.friends.push_back(this);
        }
    }

    void listOfFriends() const {
        std::cout << "Friends of " << name << "'s friends -> ";
        for (const auto* friendPtr : friends) {
            std::cout << friendPtr->name << "(" << friendPtr->id << ") ";
        }
        std::cout << std::endl;
    }

    std::vector<const Person*> friendsOfFriends() const {
        std::vector<const Person*> result;
        
        for (const auto* friendPtr : friends) {
            for (const auto* friendOfFriend : friendPtr->friends) {
                if (friendOfFriend->id != this->id) {
                    bool alreadyInResult = false;
                    for (const auto* person : result) {
                        if (person->id == friendOfFriend->id) {
                            alreadyInResult = true;
                            break;
                        }
                    }
                    if (!alreadyInResult) {
                        result.push_back(friendOfFriend);
                    }
                }
            }
        }
        
        return result;
    }

    std::string info() const {
        return "Person: " + name + " (ID: " + std::to_string(id) + ")";
    }

    std::string getName() const {
        return name;
    }

    size_t getId() const {
        return id;
    }
};

size_t Person::ID(1);

// task 2 - Node structure for singly linked list
struct Node {
    int data;
    Node* next;
    
    Node(int val) : data(val), next(nullptr) {}
};

bool add(Node*& head, int data) {
    Node* current = head;
    while (current != nullptr) {
        if (current->data == data) {
            return false;
        }
        current = current->next;
    }
    
    Node* newNode = new Node(data);
    
    if (head == nullptr) {
        head = newNode;
        return true;
    }
    
    current = head;
    while (current->next != nullptr) {
        current = current->next;
    }
    current->next = newNode;
    return true;
}

size_t size(const Node* head) {
    size_t count = 0;
    const Node* current = head;
    while (current != nullptr) {
        count++;
        current = current->next;
    }
    return count;
}

void clear(Node*& head) {
    while (head != nullptr) {
        Node* temp = head;
        head = head->next;
        delete temp;
    }
}

void printList(const Node* head) {
    const Node* current = head;
    while (current != nullptr) {
        std::cout << current->data;
        if (current->next != nullptr) {
            std::cout << " ";
        }
        current = current->next;
    }
    std::cout << std::endl;
}

int main() {
    std::cout << "=== PROBLEM 1: Person Class with Friends ===" << std::endl;
    
    Person john("John"), mary("Mary"), kitty("Kitty");
    Person jill("Jill"), bob("Bob"), eve("Eve");

    john.makeFriends(mary);
    john.makeFriends(bob);
    john.makeFriends(eve);
    bob.makeFriends(john);
    bob.makeFriends(jill);
    bob.makeFriends(eve);
    eve.makeFriends(mary);
    eve.makeFriends(kitty);

    std::cout << "\nFriends lists:" << std::endl;
    john.listOfFriends();
    
    std::cout << "\nFriends of John's friends:" << std::endl;
    auto johnsFFriends = john.friendsOfFriends();
    for (const auto* p : johnsFFriends) {
        std::cout << p->info() << std::endl;
    }

    std::cout << "\nExpected output format:" << std::endl;
    std::cout << "John's friends -> Mary(2) Bob(5) Eve(6)" << std::endl;
    std::cout << "Friends of John's friends -> Jill(4) Kitty(3)" << std::endl;

    std::cout << "\n=== PROBLEM 2: Singly Linked List with Node ===" << std::endl;
    
    using std::cout;
    using std::endl;
    
    int tab[] = {1, 4, 1, 3, 5};
    Node* head = nullptr;
    
    for (size_t i = 0, e = std::size(tab); i != e; ++i) {
        bool b = add(head, tab[i]);
        cout << tab[i] << (b ? " " : " NOT ") << "added" << endl;
    }
    
    cout << "Size of the list: " << size(head) << endl;
    
    printList(head);
    
    clear(head);

    return 0;
}