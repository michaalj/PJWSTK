import Task1.*;
import Task2.*;
import Task3.*;
import Task4.*;
import Task5.*;

public class Main {
    public static void main(String[] args) {

        // Task 1: Inheritance and Geometry
        System.out.println("=== Task 1: Geometry ===");
        Rectangle rectangle = new Rectangle(4, 5);
        rectangle.showArea();

        Cuboid cuboid = new Cuboid(rectangle, 10);
        cuboid.showArea();
        cuboid.showVolume();

        Triangle triangle = new Triangle(6);
        triangle.showArea();

        Pyramid pyramid = new Pyramid(triangle, 8);
        pyramid.showArea();
        pyramid.showVolume();

        // Task 2: 'super' keyword
        System.out.println("\n=== Task 2: Person & Welder ===");
        Person person = new Person("John");
        System.out.println(person.display());

        Welder welder = new Welder("Bob", 15);
        System.out.println(welder.display());

        // Task 3: Polymorphism
        System.out.println("\n=== Task 3: Fruit Harvesting ===");
        Tree tree = new Tree();
        Fruit[] basket = new Fruit[100];
        
        double totalMass = 0;
        int count = 0;
        int apples = 0, oranges = 0, pears = 0;

        while (totalMass < 5000 && count < 100) {
            Fruit pickedFruit = tree.pickFruit();
            basket[count] = pickedFruit;
            totalMass += pickedFruit.getWeight();
            
            if (pickedFruit instanceof Apple) apples++;
            else if (pickedFruit instanceof Orange) oranges++;
            else if (pickedFruit instanceof Pear) pears++;
            
            count++;
        }

        double totalMassKg = Math.round((totalMass / 1000.0) * 100.0) / 100.0;
        System.out.println("Harvested " + totalMassKg + " kg of fruits.");
        System.out.println("Total fruits in basket: " + count);
        System.out.println("Apples: " + apples + ", Oranges: " + oranges + ", Pears: " + pears);

        // Task 4: Custom Exceptions
        System.out.println("\n=== Task 4: Smoke Detector ===");
        SmokeDetector detector = new SmokeDetector();
        
        try {
            detector.check();
            detector.check();
            detector.check();
        } catch (Alarm e) {
            System.err.println("ALARM CAUGHT: " + e.getMessage());
        }

        // Task 5: Exceptions
        System.out.println("\n=== Task 5: Rocket Launch ===");
        Rocket rocket = new Rocket("Apollo", 800);
        
        rocket.refuel(); 

        try {
            rocket.launch();
        } catch (Exception e) {
            System.err.println("LAUNCH ERROR: " + e.getMessage());
        }
    }
}