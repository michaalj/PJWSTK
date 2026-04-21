import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {

        addExampleDataAndAssociations();

        Scanner scanner = new Scanner(System.in);
        int choice;

        do {
            showMenu();

            while (!scanner.hasNextInt()) {
                System.out.println("Invalid option. Enter a number.");
                scanner.next();
            }

            choice = scanner.nextInt();

            switch (choice) {
                case 1:
                    showPlanes();
                    break;
                case 2:
                    showAirports();
                    break;
                case 3:
                    showEngines();
                    break;
                case 4:
                    showTechnicalPersonnel();
                    break;
                case 5:
                    showPilots();
                    break;
                case 6:
                    showServices();
                    break;
                case 7:
                    removePlane(scanner);
                    break;
                case 8:
                    removeAirport(scanner);
                    break;
                case 9:
                    removePilot(scanner);
                    break;
                case 10:
                    removeService(scanner);
                    break;
                case 11:
                    removePersonnel(scanner);
                    break;
                case 12:
                    getPlaneFromPilotsCertificate(scanner);
                    break;
                case 0:
                    System.out.println("=== Program terminated ===");
                    break;
                default:
                    System.out.println("Invalid choice.");
            }

        } while (choice != 0);
        scanner.close();
    }

    public static void showMenu() {
        System.out.println("\n=== MENU ===");
        System.out.println("1. Show all planes");
        System.out.println("2. Show all airports");
        System.out.println("3. Show all engines");
        System.out.println("4. Show all technical personnel");
        System.out.println("5. Show all pilots");
        System.out.println("6. Show all services");
        System.out.println("7. Remove plane");
        System.out.println("8. Remove airport");
        System.out.println("9. Remove pilot");
        System.out.println("10. Remove service");
        System.out.println("11. Remove technical personnel");
        System.out.println("12. Show planes assigned to pilot's certificate");
        System.out.println("0. Exit");
        System.out.print("Choose option: ");
    }

    public static void showPlanes() {
        System.out.println("\n--- List of all planes ---");
        for (Plane p : Plane.getExtent()) {
            System.out.println(p);
        }
    }

    public static void showAirports() {
        System.out.println("\n--- List of all airports ---");
        for (Airport a : Airport.getExtent()) {
            System.out.println(a);
        }
    }

    public static void showEngines() {
        System.out.println("\n--- List of all engines ---");
        for (Engine e : Engine.getExtent()) {
            System.out.println(e);
        }
    }

    public static void showTechnicalPersonnel() {
        System.out.println("\n--- List of technical personnel ---");
        for (TechnicalPersonnel t : TechnicalPersonnel.getExtent()) {
            System.out.println(t);
        }
    }

    public static void showPilots() {
        System.out.println("\n--- List of pilots ---");
        for (Pilot p : Pilot.getExtent()) {
            System.out.println(p);
        }
    }

    public static void showServices() {
        System.out.println("\n--- List of all services ---");
        int count = 0;
        for (TechnicalPersonnel tp : TechnicalPersonnel.getExtent()) {
            for (Service s : tp.getServices()) {
                System.out.println((count++) + ". " + s);
            }
        }
        if (count == 0) {
            System.out.println("No services available.");
        }
    }

    public static void removePlane(Scanner scanner) {
        System.out.print("Enter plane ID to remove: ");
        int idToDelete = scanner.nextInt();
        Plane toRemove = Plane.getExtent().stream()
                .filter(p -> p.getId() == idToDelete)
                .findFirst().orElse(null);
        if (toRemove != null) {
            toRemove.delete();
            System.out.println("Plane removed along with its engines and associations.");
        } else {
            System.out.println("No plane found with the given ID.");
        }
    }

    public static void removeAirport(Scanner scanner) {
        System.out.print("Enter airport ID to remove: ");
        String airportId = scanner.next();
        Airport toRemove = null;

        for (Airport a : Airport.getExtent()) {
            if (a.getId().equalsIgnoreCase(airportId)) {
                toRemove = a;
                break;
            }
        }

        if (toRemove != null) {
            toRemove.delete();
            System.out.println("Airport " + airportId + " removed.");
        } else {
            System.out.println("No airport found with ID: " + airportId);
        }
    }

    public static void removePilot(Scanner scanner) {
        System.out.print("Enter pilot ID to remove: ");
        int pilotId = scanner.nextInt();
        Pilot pilotToRemove = null;

        for (Pilot p : Pilot.getExtent()) {
            if (p.getId() == pilotId) {
                pilotToRemove = p;
                break;
            }
        }

        if (pilotToRemove != null) {
            pilotToRemove.delete();
            System.out.println("Pilot with ID " + pilotId + " removed.");
        } else {
            System.out.println("No pilot found with the given ID.");
        }
    }

    public static void removeService(Scanner scanner) {
        System.out.println("--- Available services ---");
        int index = 0;
        List<Service> allServices = new ArrayList<>();
        for (TechnicalPersonnel tp : TechnicalPersonnel.getExtent()) {
            for (Service s : tp.getServices()) {
                System.out.println(index + ". " + s);
                allServices.add(s);
                index++;
            }
        }
        System.out.print("Select service number to remove: ");
        int selected = scanner.nextInt();
        if (selected >= 0 && selected < allServices.size()) {
            allServices.get(selected).delete();
            System.out.println("Service removed.");
        } else {
            System.out.println("Invalid selection.");
        }
    }

    public static void removePersonnel(Scanner scanner) {
        System.out.print("Enter personnel ID to remove: ");
        int techId = scanner.nextInt();
        TechnicalPersonnel techToDelete = null;
        for (TechnicalPersonnel tp : TechnicalPersonnel.getExtent()) {
            if (tp.getId() == techId) {
                techToDelete = tp;
                break;
            }
        }

        if (techToDelete != null) {
            techToDelete.delete();
            System.out.println("Technical personnel with ID " + techId + " removed.");
        } else {
            System.out.println("No personnel found with the given ID.");
        }
    }

    public static void getPlaneFromPilotsCertificate(Scanner scanner) {
        System.out.print("Enter pilot ID: ");
        int pilotId = scanner.nextInt();
        scanner.nextLine();
        Pilot selectedPilot = null;

        for (Pilot p : Pilot.getExtent()) {
            if (p.getId() == pilotId) {
                selectedPilot = p;
                break;
            }
        }

        if (selectedPilot == null) {
            System.out.println("No pilot found with the given ID.");
            return;
        }

        System.out.print("Enter certificate name: ");
        String cert = scanner.nextLine();

        Plane plane = selectedPilot.getPlaneForCertificate(cert);
        if (plane == null) {
            System.out.println("No plane assigned to this certificate.");
        } else {
            System.out.println("--- Plane assigned to certificate '" + cert + "' ---");
            System.out.println(plane);
        }
    }

    public static void addExampleDataAndAssociations() {
        Airport lax = new Airport("LAX", "Los Angeles");
        Airport waw = new Airport("WAW", "Warsaw");
        Airport mad = new Airport("MAD", "Madrid");

        Plane a380 = new Plane(1, "Airbus", "A380", 853);
        Plane a350 = new Plane(2, "Airbus", "A350", 350);
        Plane b787_9 = new Plane(3, "Boeing", "787-9 Dreamliner", 242);
        Plane b777_300ER = new Plane(4, "Boeing", "777-300ER", 396);
        Plane b777_X = new Plane(5, "Boeing", "777-X", 396);
        Plane b787_10 = new Plane(6, "Boeing", "787-10 Dreamliner", 242);
        Plane a340 = new Plane(7, "Airbus", "A340", 300);

        a380.addAirport(lax);
        a350.addAirport(mad);
        b787_9.addAirport(waw);
        b787_10.addAirport(waw);
        b777_300ER.addAirport(lax);
        b777_X.addAirport(waw);
        a340.addAirport(mad);

        try {
            a380.createEngine("E1", "Rolls-Royce Trent 900");
            a380.createEngine("E2", "Rolls-Royce Trent 900");
            a380.createEngine("E3", "Rolls-Royce Trent 900");
            a380.createEngine("E4", "Rolls-Royce Trent 900");

            a350.createEngine("E5", "Rolls-Royce Trent XWB");
            a350.createEngine("E6", "Rolls-Royce Trent XWB");

            b787_9.createEngine("E7", "Rolls-Royce Trent 1000");
            b787_9.createEngine("E8", "Rolls-Royce Trent 1000");

            b777_300ER.createEngine("E9", "General Electric GE90");
            b777_300ER.createEngine("E10", "General Electric GE90");

            b777_X.createEngine("E11", "General Electric GE90");
            b777_X.createEngine("E12", "General Electric GE90");

            b787_10.createEngine("E15", "Rolls-Royce Trent 1000");
            b787_10.createEngine("E16", "Rolls-Royce Trent 1000");

            a340.createEngine("E17", "CFM International CFM56");
            a340.createEngine("E18", "CFM International CFM56");
            a340.createEngine("E19", "CFM International CFM56");
            a340.createEngine("E20", "CFM International CFM56");

        } catch (Exception e) {
            System.err.println("Error creating engines: " + e.getMessage());
        }

        TechnicalPersonnel t1 = new TechnicalPersonnel(1001);
        TechnicalPersonnel t2 = new TechnicalPersonnel(1002);

        new Service("A380 Service", LocalDate.of(2025, 1, 1), LocalDate.of(2025, 1, 3), t1, a380);
        new Service("A350 Engine Replacement", LocalDate.of(2025, 2, 10), LocalDate.of(2025, 2, 15), t2, a350);

        Pilot p1 = new Pilot(2001);
        p1.addCertificate(a380.getModel(), a380);
        p1.addCertificate(a340.getModel(), a340);
        p1.addCertificate(a350.getModel(), a350);
        p1.addCertificate(b787_9.getModel(), b787_9);
        p1.addCertificate(b777_300ER.getModel(), b777_300ER);
        p1.addCertificate(b777_X.getModel(), b777_X);
        p1.addCertificate(b787_10.getModel(), b787_10);

        Pilot p2 = new Pilot(2002);
        p2.addCertificate(b787_9.getModel(), b787_9);
        p2.addCertificate(b777_300ER.getModel(), b777_300ER);
        p2.addCertificate(b777_X.getModel(), b777_X);
        p2.addCertificate(b787_10.getModel(), b787_10);

        Pilot p3 = new Pilot(2003);
        p3.addCertificate(a380.getModel(), a380);
        p3.addCertificate(a340.getModel(), a340);
        p3.addCertificate(a350.getModel(), a350);
    }
}
