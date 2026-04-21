import java.io.*;
import java.time.LocalDate;
import java.time.Period;
import java.util.*;

public class Player implements Serializable {

    private int id;
    private String name;
    private String surname;
    private LocalDate birthDate;
    private String nationality;
    private Double marketValue = null;
    private static int numOfCountryRepresented = 1;

    private Set<String> clubs = new HashSet<>();
    private static List<Player> players = new ArrayList<>();

    public Player(int id, String name, String surname, LocalDate birthDate, String nationality, Double marketValue, Set<String> clubs) {
        this.id = id;
        this.name = name;
        this.surname = surname;
        this.birthDate = birthDate;
        this.nationality = nationality;
        this.marketValue = marketValue;
        this.clubs = clubs;
        players.add(this);
    }

    public Player(int id, String name, String surname, LocalDate birthDate, String nationality, Set<String> clubs) {
        this.id = id;
        this.name = name;
        this.surname = surname;
        this.birthDate = birthDate;
        this.nationality = nationality;
        this.clubs = clubs;
        players.add(this);
    }

    public int getAge() {
        return Period.between(birthDate, LocalDate.now()).getYears();
    }

    public static List<Player> findPlayersByClub(String clubName) {
        List<Player> result = new ArrayList<>();
        for (Player p : players) {
            if (p.clubs.contains(clubName)) {
                result.add(p);
            }
        }
        return result;
    }

    public static void addPlayer(Scanner scanner) {
        System.out.println("\nAdding new player");

        System.out.print("Player ID: ");
        int id;
        try {
            id = Integer.parseInt(scanner.nextLine());
        } catch (NumberFormatException e) {
            System.out.println("Invalid ID. Cancelled.");
            return;
        }

        for (Player p : players) {
            if (p.id == id) {
                System.out.println("A player with this ID already exists. Cancelled.");
                return;
            }
        }

        String name;
        while (true) {
            System.out.print("First name: ");
            name = scanner.nextLine().trim();
            if (name.isEmpty()) {
                System.out.println("First name cannot be empty.");
            } else {
                break;
            }
        }

        String surname;
        while (true) {
            System.out.print("Last name: ");
            surname = scanner.nextLine().trim();
            if (surname.isEmpty()) {
                System.out.println("Last name cannot be empty.");
            } else {
                break;
            }
        }

        System.out.print("Date of birth (YYYY-MM-DD): ");
        LocalDate birthDate;
        try {
            birthDate = LocalDate.parse(scanner.nextLine());
        } catch (Exception e) {
            System.out.println("Invalid date format. Cancelled.");
            return;
        }

        String nationality;
        while (true) {
            System.out.print("Nationality: ");
            nationality = scanner.nextLine().trim();

            if (nationality.isEmpty()) {
                System.out.println("Nationality cannot be empty.");
                continue;
            }

            if (nationality.contains(",") || nationality.split("\\s+").length > numOfCountryRepresented) {
                System.out.println("Player can represent only one country.");
                continue;
            }
            break;
        }

        System.out.print("Do you want to provide a market value? (yes/no): ");
        String decision = scanner.nextLine().trim().toLowerCase();

        Double marketValue = null;
        if (decision.equals("yes")) {
            while (true) {
                System.out.print("Market value (in millions €): ");
                try {
                    marketValue = Double.parseDouble(scanner.nextLine());
                    if (marketValue < 0.0) {
                        System.out.println("Market value cannot be negative.");
                        continue;
                    }
                    break;
                } catch (NumberFormatException e) {
                    System.out.println("Invalid number. Please try again.");
                }
            }
        }

        System.out.print("Enter number of clubs: ");
        int clubCount;
        try {
            clubCount = Integer.parseInt(scanner.nextLine());
        } catch (NumberFormatException e) {
            System.out.println("Invalid club count. Cancelled.");
            return;
        }

        Set<String> clubs = new HashSet<>();
        for (int i = 0; i < clubCount; i++) {
            System.out.print("Club " + (i + 1) + ": ");
            clubs.add(scanner.nextLine());
        }

        if (marketValue != null) {
            new Player(id, name, surname, birthDate, nationality, marketValue, clubs);
        } else {
            new Player(id, name, surname, birthDate, nationality, clubs);
        }

        System.out.println("Player added.");
    }

    public static boolean removePlayerById(int id) {
        Iterator<Player> iterator = players.iterator();
        while (iterator.hasNext()) {
            Player p = iterator.next();
            if (p.id == id) {
                iterator.remove();
                return true;
            }
        }
        return false;
    }

    public static void writePlayers(ObjectOutputStream stream) throws IOException {
        stream.writeObject(players);
    }

    public static void readPlayers(ObjectInputStream stream) throws IOException, ClassNotFoundException {
        players = (ArrayList<Player>) stream.readObject();
    }

    public static void viewAllPlayers() {
        for (Player player : players) {
            System.out.println(player);
        }
    }

    @Override
    public String toString() {
        return "Player{" +
                "id=" + id +
                ", name='" + name + '\'' +
                ", surname='" + surname + '\'' +
                ", birthDate=" + birthDate +
                ", age=" + getAge() +
                ", nationality='" + nationality + '\'' +
                ", marketValue=" + (marketValue != null ? marketValue + " mln €" : "not available") +
                ", clubs=" + clubs +
                '}';
    }
}
