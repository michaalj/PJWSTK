import monsters.Monster;
import university.Room;
import university.Student;
import university.University;

public class Main {

    public static void main(String[] args) {
        
        // MONSTER SIMULATION
        System.out.println("=== PART 1: MONSTERS ===");
        
        // Default constructor
        Monster m1 = new Monster();
        // Parameterized
        Monster m2 = new Monster("Orc", 150, 25);
        
        m1.show();
        m2.show();

        System.out.println("\n=== PART 2: MONSTER TOURNAMENT ===");
        
        // Generate 12 random monsters
        Monster[] fighters = new Monster[12];
        for (int i = 0; i < fighters.length; i++) {
            int randomHealth = (int) (Math.random() * 100) + 50;  // 50 to 149
            int randomStrength = (int) (Math.random() * 20) + 10; // 10 to 29
            fighters[i] = new Monster("Fighter_" + (i + 1), randomHealth, randomStrength);
        }

        // Round Robin Tournament (Everyone fights everyone)
        for (int i = 0; i < fighters.length; i++) {
            for (int j = i + 1; j < fighters.length; j++) {
                Monster winner = arena(fighters[i], fighters[j]);
                if (winner != null) {
                    winner.addWin();
                }
            }
        }

        // Bubble Sort monsters by wins (Descending)
        for (int i = 0; i < fighters.length - 1; i++) {
            for (int j = 0; j < fighters.length - 1 - i; j++) {
                if (fighters[j].getWins() < fighters[j + 1].getWins()) {
                    Monster temp = fighters[j];
                    fighters[j] = fighters[j + 1];
                    fighters[j + 1] = temp;
                }
            }
        }

        // Display Tournament Results
        System.out.println("--- TOURNAMENT RESULTS ---");
        for (int i = 0; i < fighters.length; i++) {
            System.out.print((i + 1) + " Place: ");
            fighters[i].show();
        }

        // UNIVERSITY MANAGEMENT

        System.out.println("\n=== PART 3: UNIVERSITY MANAGEMENT ===");
        
        University pjwstk = new University("PJWSTK Warsaw");
        pjwstk.setAddress("Koszykowa 86");

        // Create rooms
        Room r1 = new Room(101, 2);
        r1.setProjector(true);
        Room r2 = new Room(102, 3);

        // Use the static method to add rooms to university
        University.addRoom(pjwstk, r1);
        University.addRoom(pjwstk, r2);

        // Create Students
        Student s1 = new Student("Alice", "Smith");
        Student s2 = new Student("Bob", "Johnson");
        Student s3 = new Student("Charlie", "Brown");
        Student s4 = new Student("David", "Williams");
        Student s5 = new Student("Eve", "Davis");
        Student s6 = new Student("Frank", "Miller");

        // Assign non-static method to add students
        pjwstk.addStudent(s1);
        pjwstk.addStudent(s2);
        pjwstk.addStudent(s3);
        pjwstk.addStudent(s4);
        pjwstk.addStudent(s5);

         // This should trigger the Error message
        pjwstk.addStudent(s6);

        pjwstk.showUniversityInfo();
        
        System.out.println("Testing Unique IDs:");
        s1.show();
        s6.show();
    }

    // Static Arena Method
    public static Monster arena(Monster m1, Monster m2) {
        // Heal them before the fight begins
        m1.heal();
        m2.heal();

        while (m1.isAlive() && m2.isAlive()) {
            m1.takeDamage(m2.getPower());
            m2.takeDamage(m1.getPower());
        }

        // Determine winner
        if (m1.isAlive() && !m2.isAlive()) return m1;
        if (!m1.isAlive() && m2.isAlive()) return m2;

        // Draw (both died at the same time)
        return null;
    }
}