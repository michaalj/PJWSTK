import Classes.*;

public class Main {

    public static void main(String[] args) {
        
        // Task 1: Person Class
        System.out.println("=== Task 1: Person Class ===");

        Person person = new Person();
        person.name = "John";
        person.surname = "Doe";
        person.birthYear = 1901;

        System.out.println("Person: " + person.name + " " + person.surname + ", born in " + person.birthYear);

        // Task 2: Fruit Class
        System.out.println("\n=== Task 2: Fruit Class ===");

        Fruit fruit = new Fruit("Banana");
        fruit.show();

        // Task 3 & 4: Balloon, Donkey and Dynamic Array
        System.out.println("\n=== Task 3 & 4: Flying Donkey ===");

        Donkey donkey = new Donkey(5); // Donkey weighs 5 kg

        int balloonCount = 0;
        System.out.println("Attaching balloons to the donkey...");
        
        while (!donkey.isFlying()) {
            donkey.addBalloon(new Balloon());
            balloonCount++;
        }

        System.out.println("It took " + balloonCount + " balloons!");
        System.out.println("Donkey says: Ja latam!!!");
    }
}