import geometry.*;
import devices.*;
import java.util.Arrays;
import java.util.Comparator;

public class Main {
    public static void main(String[] args) {

        System.out.println("=== TASK I & II: Geometry, Exceptions & Comparable ===");
        
        try {
            Square[] squares = {
                new Square(4),
                new Square(2),
                new Square(6),
                new Square(1),
                new Square(3)
            };

            System.out.println("Before sorting:");
            System.out.println(Arrays.toString(squares));

            Arrays.sort(squares);

            System.out.println("After sorting (by area):");
            System.out.println(Arrays.toString(squares));

            System.out.println("\nTrying to create a square with length 10...");
            new Square(10); 
            
        } catch (TooBigSquareException e) {
            System.err.println("Exception caught: " + e.getMessage());
        }

        
        System.out.println("\n=== TASK III: Interfaces & Anonymous Comparators ===");

        LandlinePhone landline = new LandlinePhone("Panasonic", 50.0);
        MobilePhone mobileNoSim = new MobilePhone("Nokia", 100.0, false);
        MobilePhone mobileSim = new MobilePhone("Motorola", 150.0, true);
        GameConsole offlineConsole = new GameConsole("Sony", 400.0, false);
        GameConsole onlineConsole = new GameConsole("Microsoft", 450.0, true);
        Smartphone smartphone = new Smartphone("Apple", 1200.0, true, true);

        Callable[] callingDevices = {landline, mobileNoSim, mobileSim, smartphone};
        Playable[] gamingDevices = {offlineConsole, onlineConsole, smartphone};

        System.out.println("--- Testing Calling Functionality ---");
        for (Callable device : callingDevices) {
            System.out.print(device.getClass().getSimpleName() + ": ");
            device.call("123-456-789");
        }

        System.out.println("\n--- Testing Gaming Functionality ---");
        for (Playable device : gamingDevices) {
            System.out.print(device.getClass().getSimpleName() + ": ");
            device.playGame("Cyberpunk");
        }

        ElectronicDevice[] allDevices = {
            landline, mobileNoSim, mobileSim, offlineConsole, onlineConsole, smartphone
        };

        Arrays.sort(allDevices, new Comparator<ElectronicDevice>() {
            @Override
            public int compare(ElectronicDevice d1, ElectronicDevice d2) {
                return Double.compare(d1.getPrice(), d2.getPrice());
            }
        });

        System.out.println("\n--- All Devices Sorted By Price ---");
        for (ElectronicDevice device : allDevices) {
            System.out.println(device.toString());
        }
    }
}