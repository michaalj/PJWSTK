import Classes.*;

public class Main {

    public static void main(String[] args) {

        System.out.println("=== Phone Inheritance & Polymorphism ===");

        Phone phone = new Phone("VoIP", "GREEN");
        System.out.println(phone);

        MobilePhone mobile = new MobilePhone("3G", "YELLOW");
        System.out.println(mobile);

        Smartphone smartphone = new Smartphone("LTE", "BLUE");
        System.out.println(smartphone);

        smartphone.addContact(new Person("John", "Doe", "1-1-1"));
        smartphone.addContact(new Person("Alice", "Smith", "3-3-3"));
        smartphone.addContact(new Person("Bob", "Johnson", "5-5-5"));
        smartphone.addContact(new Person("Eve", "Brown", "7-7-7"));
        smartphone.addContact(new Person("Charlie", "Davis", "9-9-9"));

        Phone[] phoneArray = {phone, mobile, smartphone};

        System.out.println("\n--- Executing Calls ---");
        for (int i = 0; i < 10; i++) {
            String dialedNumber = i + "-" + i + "-" + i;
            for (Phone p : phoneArray) {
                p.call(dialedNumber);
            }
        }

        System.out.println("\n--- Displaying Call Histories ---");
        for (Phone p : phoneArray) {
            System.out.println("\nHistory for " + p.getClass().getSimpleName() + ":");
            p.displayCallHistory();
        }
    }
}