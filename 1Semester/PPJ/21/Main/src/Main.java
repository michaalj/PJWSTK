import Task1.*;
import Task2.*;
import Task3.*;
import java.util.Arrays;

public class Main {

    public static void main(String[] args) {
        
        // Task 1: Ball Factory and Static Counter
        System.out.println("=== Task 1: Ball Factory ===");

        Ball b1 = Ball.makeBall();
        Ball b2 = Ball.makeBall();
        Ball b3 = Ball.makeBall();

        System.out.println("Estimation: I created 3 balls.");
        System.out.print("Verification via class method: ");
        Ball.showCounter();

        // Task 2: Person, Age Calculation and Custom Sorting
        System.out.println("\n=== Task 2: Person Class & Sorting ===");

        Person p1 = new Person("John");
        Person p2 = new Person("Josh", 1994);
        Person p3 = new Person("Anna", 1980);
        Person p4 = new Person("Hannah", 1982);

        Person[] people = {p1, p2, p3, p4};

        System.out.println("Oldest person is: " + Person.getOldest(people));

        // Custom sorting implementation based on the getOlder function (Bubble Sort)
        // Sorting from oldest to youngest
        for (int i = 0; i < people.length - 1; i++) {
            for (int j = 0; j < people.length - 1 - i; j++) {
                // If person[j+1] is older than person[j], swap them
                if (Person.getOlder(people[j], people[j + 1]) == people[j + 1]) {
                    Person temp = people[j];
                    people[j] = people[j + 1];
                    people[j + 1] = temp;
                }
            }
        }

        System.out.println("Sorted array (Oldest to Youngest):");
        System.out.println(Arrays.toString(people));

        // Task 3: Custom Queue (FIFO) and Pairing
        System.out.println("\n=== Task 3: Custom Queue (Champions League Draw) ===");

        String[] basketA = {"PSG", "Atletico Madryt", "Sporting CP", "Inter", "Benfica", "Villarreal", "RB Salzburg", "Chelsea"};
        String[] basketB = {"Manchester City", "Liverpool", "Ajax Amsterdam", "Real Madryt", "Bayern Monachium", "Manchester United", "Lille", "Juventus"};

        MyQueue tournamentQueue = new MyQueue();

        for (int i = 0; i < basketA.length; i++) {
            tournamentQueue.put(basketA[i]);
            tournamentQueue.put(basketB[i]);
        }

        System.out.println("Drawn Pairs:");
        // Extracting sequentially by two elements
        while (!tournamentQueue.isEmpty()) {
            String team1 = tournamentQueue.get();
            String team2 = tournamentQueue.get();
            
            // Check just in case the queue had an odd number of elements
            if (team1 != null && team2 != null) {
                System.out.println(team1 + " vs " + team2);
            }
        }
    }
}