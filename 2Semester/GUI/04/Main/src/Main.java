import java.util.*;

public class Main {
    public static void main(String[] args) {

        Person kowalski = new Person("Jan", "Kowalski");
        Person nowak = new Person("Adam", "Nowak");
        Person krawczyk = new Person("Bartosz", "Krawczyk");
        Person heniek = new Person("Kierownik", "Heniek");

        Car skoda1 = new Car("WA00001", Car.Brand.SKODA);
        Car skoda2 = new Car("SC36010", Car.Brand.SKODA);
        Car mazda1 = new Car("WA01234", Car.Brand.MAZDA);
        Car mazda2 = new Car("DW01ASD", Car.Brand.MAZDA);
        Car bmw = new Car("WA12690", Car.Brand.BMW);
        Car volvo = new Car("KR60606", Car.Brand.VOLVO);

        // 1. Creating the Map (Person -> List of Cars)
        Map<Person, List<Car>> carMap = new LinkedHashMap<>();
        
        carMap.put(kowalski, Arrays.asList(skoda1, bmw));
        carMap.put(nowak, Arrays.asList(mazda2));
        carMap.put(krawczyk, Arrays.asList(volvo, mazda1, skoda2));
        carMap.put(heniek, new ArrayList<>()); // Empty list for Heniek

        // 2. Printing owners and their cars
        System.out.println("--- Owners and their cars ---");
        for (Map.Entry<Person, List<Car>> entry : carMap.entrySet()) {
            System.out.print(entry.getKey() + " -> ");
            List<Car> cars = entry.getValue();
            
            if (cars.isEmpty()) {
                System.out.println("[No cars]");
            } else {
                List<String> carStrings = new ArrayList<>();
                for (Car c : cars) carStrings.add(c.toString());
                System.out.println(String.join(", ", carStrings));
            }
        }

        // 3. Printing cars with "WA" registration
        System.out.println("\n--- Cars with registration starting with WA ---");
        for (List<Car> cars : carMap.values()) {
            for (Car car : cars) {
                if (car.getRegistrationNumber().startsWith("WA")) {
                    System.out.println(car);
                }
            }
        }
        System.out.println();

        // 4. Filling the blanks in the requested for-loop
        for (Map.Entry<Person, List<Car>> entry : carMap.entrySet()) {
            int amount = entry.getValue().size();
            System.out.println(entry.getKey() + " owns " + amount + " vehicles"); 
            // ex: Jan Kowalski owns 2 vehicles
        }

        System.out.println();
        System.out.println(carMap.get(nowak).get(0));
        // Expected: MAZDA DW01ASD
    }
}