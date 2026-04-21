import dynamic.Knife;
import dynamic.Opener;
import dynamic.PocketKnife;
import overlapping.Person;
import inheritance.CargoPlane;
import inheritance.PassengerCargo;
import inheritance.PassengerPlane;
import inheritance.Plane;
import multiaspect.CargoAirplane;
import multiaspect.PassengerAirplane;

import java.time.LocalDate;

public class Main {
    public static void main(String[] args) {

        System.out.println("\nMultiple Inheritance + Polymorphic Method Calls:\n");

        Plane plane1 = new PassengerPlane("P1", "Boeing 737", 150);
        Plane plane2 = new CargoPlane("C1", "Antonov An-124", 120000);
        Plane plane3 = new PassengerCargo("PC1", "Boeing 747F", 100, 50000);

        System.out.println(plane1.getModel() + ", weight: " + plane1.getWeight());
        System.out.println(plane2.getModel() + ", weight: " + plane2.getWeight());
        System.out.println(plane3.getModel() + ", weight: " + plane3.getWeight());

        System.out.println("\n =-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=\n\n Overlapping:\n");

        Person person1 = new Person("Jan", "Kowalski", LocalDate.of(1990, 5, 15));

        person1.addPassengerRole("ABC123456");
        person1.addEmployeeRole("90051512345", LocalDate.of(2022, 1, 10));

        System.out.println("Is person a passenger? " + person1.isPassenger());
        System.out.println("Is person an employee? " + person1.isEmployee());

        if (person1.isEmployee()) {
            System.out.println("\nEmployee national ID: " + person1.getNationalId());
        }

        if (person1.isPassenger()) {
            System.out.println("\nPassenger document: " + person1.getDocument());
        }

        System.out.println("\n=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=\n\n Multi-Aspect:\n");

        PassengerAirplane passengerPlane = new PassengerAirplane("SP-PAS-001", "Boeing 737", 180);
        System.out.println("Created passenger airplane:");
        System.out.println(passengerPlane);
        System.out.println("Range getters before setting:");
        System.out.println("Fuel Capacity: " + passengerPlane.getFuelCapacity());
        System.out.println("Max Hours of Flight: " + passengerPlane.getMaxHoursOfFlight());
        System.out.println("Turn Around Time: " + passengerPlane.getTurnAroundTimeMinutes());
        System.out.println("Max Flights Per Day: " + passengerPlane.getMaxNumberOfFlightsPerDay());
        System.out.println("Number of seats: " + passengerPlane.getNumberOfSeats());

        System.out.println("\n--- Setting Passenger Airplane as LongRange ---");
        passengerPlane.setAsLongRange(50000.0, 10);
        System.out.println("Passenger airplane after LongRange:");
        System.out.println(passengerPlane);
        System.out.println("Fuel Capacity: " + passengerPlane.getFuelCapacity());
        System.out.println("Max Hours of Flight: " + passengerPlane.getMaxHoursOfFlight());
        System.out.println("Turn Around Time: " + passengerPlane.getTurnAroundTimeMinutes());
        System.out.println("Max Flights Per Day: " + passengerPlane.getMaxNumberOfFlightsPerDay());

        System.out.println("\n--- Setting Passenger Airplane as ShortRange ---");
        passengerPlane.setAsShortRange(45, 8);
        System.out.println("Passenger airplane after ShortRange:");
        System.out.println(passengerPlane);
        System.out.println("Fuel Capacity: " + passengerPlane.getFuelCapacity());
        System.out.println("Max Hours of Flight: " + passengerPlane.getMaxHoursOfFlight());
        System.out.println("Turn Around Time: " + passengerPlane.getTurnAroundTimeMinutes());
        System.out.println("Max Flights Per Day: " + passengerPlane.getMaxNumberOfFlightsPerDay());

        System.out.println("\n\n--- Testing CargoAirplane ---");

        CargoAirplane cargoPlane = new CargoAirplane("SP-CAR-001", "Airbus A330", 60000.0);
        System.out.println("Created cargo airplane:");
        System.out.println(cargoPlane);
        System.out.println("Range getters before setting:");
        System.out.println("Fuel Capacity: " + cargoPlane.getFuelCapacity());
        System.out.println("Max Hours of Flight: " + cargoPlane.getMaxHoursOfFlight());
        System.out.println("Turn Around Time: " + cargoPlane.getTurnAroundTimeMinutes());
        System.out.println("Max Flights Per Day: " + cargoPlane.getMaxNumberOfFlightsPerDay());
        System.out.println("Max cargo weight: " + cargoPlane.getMaxCargoWeight());

        System.out.println("\n--- Setting Cargo Airplane as LongRange ---");
        cargoPlane.setAsLongRange(80000.0, 14);
        System.out.println("Cargo airplane after LongRange:");
        System.out.println(cargoPlane);
        System.out.println("Fuel Capacity: " + cargoPlane.getFuelCapacity());
        System.out.println("Max Hours of Flight: " + cargoPlane.getMaxHoursOfFlight());
        System.out.println("Turn Around Time: " + cargoPlane.getTurnAroundTimeMinutes());
        System.out.println("Max Flights Per Day: " + cargoPlane.getMaxNumberOfFlightsPerDay());

        System.out.println("\n--- Setting Cargo Airplane as ShortRange ---");
        cargoPlane.setAsShortRange(60, 5);
        System.out.println("Cargo airplane after ShortRange:");
        System.out.println(cargoPlane);
        System.out.println("Fuel Capacity: " + cargoPlane.getFuelCapacity());
        System.out.println("Max Hours of Flight: " + cargoPlane.getMaxHoursOfFlight());
        System.out.println("Turn Around Time: " + cargoPlane.getTurnAroundTimeMinutes());
        System.out.println("Max Flights Per Day: " + cargoPlane.getMaxNumberOfFlightsPerDay());

        System.out.println("\n=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=\n\n Dynamic Inheritance:\n");

        Opener o1 = new PocketKnife(new Opener(2010, "dynamic.PocketKnife") {
        }, "Stainless steel");
        System.out.println(o1);

        o1 = new Knife(o1, 12.5);
        System.out.println(o1);

        o1 = new PocketKnife(o1, "Titanium");
        System.out.println(o1);

        System.out.println("EXTENT:");
        for (Opener o : Opener.getExtent()) {
            System.out.println(o);
        }
    }
}
