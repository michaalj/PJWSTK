#include <iostream>
#include <string>
#include <vector>
#include <filesystem>
#include <fstream>

namespace fs = std::filesystem;

// task 1 - function that lists all files with extensions in a given folder recursively and prints them to console
void listAllFilesRecursively(const std::string& folderPath) {
    try {
        for (const auto& entry : fs::recursive_directory_iterator(folderPath)) {
            if (entry.is_regular_file()) {
                std::cout << entry.path().string() << std::endl;
            }
        }
    } catch (const fs::filesystem_error& e) {
        std::cerr << "Filesystem error: " << e.what() << std::endl;
    }
}

// task 2 - function that prints full directory tree for a given folder path
void printDirectoryTree(const std::string& path, const std::string& prefix = "", bool isLast = true) {
    try {
        fs::path dirPath(path);
        
        if (!fs::exists(dirPath)) {
            std::cerr << "Path does not exist: " << path << std::endl;
            return;
        }

        std::cout << prefix;
        std::cout << (isLast ? "└── " : "├── ");
        std::cout << dirPath.filename().string() << std::endl;

        if (fs::is_directory(dirPath)) {
            std::vector<fs::directory_entry> entries;
            for (const auto& entry : fs::directory_iterator(dirPath)) {
                entries.push_back(entry);
            }

            for (size_t i = 0; i < entries.size(); ++i) {
                bool last = (i == entries.size() - 1);
                std::string newPrefix = prefix + (isLast ? "    " : "│   ");
                printDirectoryTree(entries[i].path().string(), newPrefix, last);
            }
        }
    } catch (const fs::filesystem_error& e) {
        std::cerr << "Filesystem error: " << e.what() << std::endl;
    }
}

// task 3 - base Instrument class with tuning, material and polymorphic methods
class Instrument {
protected:
    std::string tuning;
    std::vector<std::string> material;

public:
    Instrument(const std::string& t, const std::vector<std::string>& m) 
        : tuning(t), material(m) {}

    virtual ~Instrument() = default;

    virtual void play(const std::string& song) const {
        std::cout << "Playing musical piece: " << song << std::endl;
    }

    virtual void maintenance() const {
        std::cout << "Instrument fixed!" << std::endl;
    }

    virtual void printInfo() const = 0;
};

// task 3 - Saxophone class derived from Instrument
class Saxophone : public Instrument {
public:
    Saxophone() : Instrument("Eb", {"brass", "lacquer"}) {}

    void maintenance() const override {
        std::cout << "Cushions changed, mechanism oiled" << std::endl;
    }

    void printInfo() const override {
        std::cout << "Saxophone - strings changed and tuned" << std::endl;
    }
};

// task 3 - Violin class derived from Instrument
class Violin : public Instrument {
public:
    Violin() : Instrument("GDAE", {"wood", "strings"}) {}

    void maintenance() const override {
        std::cout << "Strings changed and tuned" << std::endl;
    }

    void printInfo() const override {
        std::cout << "Violin - strings changed and tuned" << std::endl;
    }
};

// task 3 - Piano class derived from Instrument
class Piano : public Instrument {
public:
    Piano() : Instrument("Standard", {"wood", "steel strings", "felt hammers"}) {}

    void maintenance() const override {
        std::cout << "Hammers attuned" << std::endl;
    }

    void printInfo() const override {
        std::cout << "Piano - hammers attuned" << std::endl;
    }
};

// task 4 - RPG Character base class with attributes and status
enum class CharacterStatus {
    NORMAL,
    CHARMED,
    UNCONCIOUS,
    DEAD
};

class Character {
protected:
    std::string name;
    int strength;
    int wisdom;
    int charisma;
    int hp;
    int level;
    CharacterStatus status;

public:
    Character() 
        : name("Unknown"), strength(10), wisdom(10), charisma(10), 
          hp(100), level(1), status(CharacterStatus::NORMAL) {}

    Character(const std::string& n, int str, int wis, int cha, int health, int lvl)
        : name(n), strength(str), wisdom(wis), charisma(cha), 
          hp(health), level(lvl), status(CharacterStatus::NORMAL) {}

    virtual ~Character() = default;

    virtual void attack(Character& target) {
        if (status == CharacterStatus::UNCONCIOUS || status == CharacterStatus::DEAD) {
            std::cout << name << " cannot attack (status prevents action)" << std::endl;
            return;
        }

        int damage = strength + level;
        target.takeDamage(damage);
        std::cout << name << " attacked " << target.getName() 
                  << " with fist! Damage: " << damage << std::endl;
    }

    void takeDamage(int damage) {
        if (status == CharacterStatus::DEAD) {
            return;
        }

        hp -= damage;
        std::cout << name << " took " << damage << " damage. HP: " << hp << std::endl;

        if (hp <= 0) {
            hp = 0;
            status = CharacterStatus::DEAD;
            std::cout << name << " has died!" << std::endl;
        }
    }

    void setStatus(CharacterStatus newStatus) {
        status = newStatus;
    }

    CharacterStatus getStatus() const {
        return status;
    }

    std::string getName() const {
        return name;
    }

    int getHP() const {
        return hp;
    }

    int getLevel() const {
        return level;
    }

    std::string getStatusString() const {
        switch(status) {
            case CharacterStatus::NORMAL: return "NORMAL";
            case CharacterStatus::CHARMED: return "CHARMED";
            case CharacterStatus::UNCONCIOUS: return "UNCONCIOUS";
            case CharacterStatus::DEAD: return "DEAD";
            default: return "UNKNOWN";
        }
    }

    virtual void printInfo() const {
        std::cout << "Character: " << name << std::endl;
        std::cout << "  HP: " << hp << " | Level: " << level << std::endl;
        std::cout << "  STR: " << strength << " | WIS: " << wisdom << " | CHA: " << charisma << std::endl;
        std::cout << "  Status: " << getStatusString() << std::endl;
    }
};

// task 5 - Mage class derived from Character with virtual attack method
class Mage : public Character {
public:
    Mage() : Character("Mage", 5, 18, 12, 80, 1) {}

    Mage(const std::string& n, int str, int wis, int cha, int health, int lvl)
        : Character(n, str, wis, cha, health, lvl) {}

    void attack(Character& target) override {
        if (status == CharacterStatus::UNCONCIOUS || status == CharacterStatus::DEAD) {
            std::cout << name << " cannot attack (status prevents action)" << std::endl;
            return;
        }

        int magicDamage = wisdom + level * 2;
        target.takeDamage(magicDamage);
        std::cout << name << " cast a spell on " << target.getName() 
                  << "! Magic damage: " << magicDamage << std::endl;
    }

    void changeStatus(Character& target) {
        if (status == CharacterStatus::UNCONCIOUS || status == CharacterStatus::DEAD) {
            std::cout << name << " cannot cast spells (status prevents action)" << std::endl;
            return;
        }

        target.setStatus(CharacterStatus::UNCONCIOUS);
        std::cout << name << " changed " << target.getName() 
                  << "'s status to UNCONCIOUS!" << std::endl;
    }
};

// task 5 - Warrior class derived from Character with virtual attack method
class Warrior : public Character {
public:
    Warrior() : Character("Warrior", 18, 8, 10, 150, 1) {}

    Warrior(const std::string& n, int str, int wis, int cha, int health, int lvl)
        : Character(n, str, wis, cha, health, lvl) {}

    void attack(Character& target) override {
        if (status == CharacterStatus::UNCONCIOUS || status == CharacterStatus::DEAD) {
            std::cout << name << " cannot attack (status prevents action)" << std::endl;
            return;
        }

        int physicalDamage = strength * 2 + level;
        target.takeDamage(physicalDamage);
        std::cout << name << " attacked " << target.getName() 
                  << " with sword! Physical damage: " << physicalDamage << std::endl;
    }

    void reduceHP(int amount, int targetLevel, int targetStrength) {
        int actualDamage = amount - (level + strength / 2);
        if (actualDamage < 0) {
            actualDamage = 0;
        }

        takeDamage(actualDamage);
    }
};

int main() {
    std::cout << "=== PROBLEM 1: List All Files Recursively ===" << std::endl;
    std::cout << "Listing files in current directory:" << std::endl;
    listAllFilesRecursively(".");
    std::cout << std::endl;

    std::cout << "=== PROBLEM 2: Print Directory Tree ===" << std::endl;
    std::cout << "Directory tree structure:" << std::endl;
    printDirectoryTree(".");
    std::cout << std::endl;

    std::cout << "=== PROBLEM 3: Instrument Class Hierarchy ===" << std::endl;
    std::vector<Instrument*> instruments;
    instruments.push_back(new Saxophone());
    instruments.push_back(new Violin());
    instruments.push_back(new Piano());

    for (const auto& instrument : instruments) {
        instrument->play("Symphony No. 5");
        instrument->maintenance();
        instrument->printInfo();
        std::cout << "---" << std::endl;
    }

    for (auto& instrument : instruments) {
        delete instrument;
    }
    std::cout << std::endl;

    std::cout << "=== PROBLEM 4: RPG Character Class ===" << std::endl;
    Character hero("Hero", 15, 12, 14, 100, 5);
    Character enemy("Goblin", 8, 6, 5, 50, 3);

    hero.printInfo();
    std::cout << std::endl;
    enemy.printInfo();
    std::cout << std::endl;

    hero.attack(enemy);
    enemy.attack(hero);
    std::cout << std::endl;

    std::cout << "=== PROBLEM 5: Mage and Warrior Classes ===" << std::endl;
    Mage mage("Gandalf", 6, 20, 15, 80, 10);
    Warrior warrior("Aragorn", 20, 10, 12, 150, 10);
    Character monster("Orc", 12, 5, 3, 80, 5);

    std::cout << "Initial states:" << std::endl;
    mage.printInfo();
    std::cout << std::endl;
    warrior.printInfo();
    std::cout << std::endl;
    monster.printInfo();
    std::cout << std::endl;

    std::cout << "Combat sequence:" << std::endl;
    mage.attack(monster);
    warrior.attack(monster);
    std::cout << std::endl;

    std::cout << "Mage uses status change ability:" << std::endl;
    mage.changeStatus(monster);
    std::cout << std::endl;

    std::cout << "Monster tries to attack while UNCONCIOUS:" << std::endl;
    monster.attack(mage);
    std::cout << std::endl;

    std::cout << "Final states:" << std::endl;
    mage.printInfo();
    std::cout << std::endl;
    warrior.printInfo();
    std::cout << std::endl;
    monster.printInfo();

    return 0;
}