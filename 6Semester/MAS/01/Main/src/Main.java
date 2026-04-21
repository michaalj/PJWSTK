import java.io.*;
import java.time.LocalDate;
import java.util.List;
import java.util.Scanner;
import java.util.Set;

public class Main {
    public static void main(String[] args) {

        String filePath = "players.bin";
        File file = new File(filePath);

        if (file.exists()) {
            try {
                ObjectInputStream in = new ObjectInputStream(new FileInputStream(file));
                Player.readPlayers(in);
                in.close();
                System.out.println("Players loaded from file.");
            } catch (IOException | ClassNotFoundException e) {
                System.out.println("Error while loading: " + e.getMessage());
            }
        } else {
            createExamplePlayers();
        }

        Scanner scanner = new Scanner(System.in);
        int option;

        do {
            showMenu();

            option = scanner.nextInt();
            scanner.nextLine();

            switch (option) {
                case 1:
                    listOfAllPlayers();
                    break;
                case 2:
                    showPlayersByClub(scanner);
                    break;
                case 3:
                    writeExtentToFile(filePath);
                    break;
                case 4:
                    readExtentFromFile(filePath);
                    break;
                case 5:
                    Player.addPlayer(scanner);
                    break;
                case 6:
                    erasePlayer(scanner);
                    break;
                case 7:
                    System.out.println("Program terminated.");
                    break;
                default:
                    System.out.println("Invalid option. Please try again.");
            }
        } while (option != 7);
        scanner.close();
    }

    public static void showMenu() {
        System.out.println("\n=== MENU ===");
        System.out.println("1. List all players");
        System.out.println("2. Show players by club");
        System.out.println("3. Save extent to file");
        System.out.println("4. Load extent from file");
        System.out.println("5. Add new player");
        System.out.println("6. Remove player by ID");
        System.out.println("7. Exit");
        System.out.print("Choose option: ");
    }

    public static void listOfAllPlayers() {
        System.out.println("\n==== List of all players ====");
        Player.viewAllPlayers();
    }

    public static void showPlayersByClub(Scanner scanner) {
        System.out.print("Enter club name: ");
        String club = scanner.nextLine();
        List<Player> filtered = Player.findPlayersByClub(club);
        if (filtered.isEmpty()) {
            System.out.println("No players from club: " + club);
        } else {
            System.out.println("Players from club " + club + ":");
            for (Player p : filtered) {
                System.out.println(p);
            }
        }
    }

    public static void writeExtentToFile(String filePath) {
        try {
            ObjectOutputStream out = new ObjectOutputStream(new FileOutputStream(filePath));
            Player.writePlayers(out);
            out.close();
            System.out.println("Extent saved to file.");
        } catch (IOException e) {
            System.out.println("Error while saving: " + e.getMessage());
        }
    }

    public static void readExtentFromFile(String filePath) {
        try {
            ObjectInputStream in = new ObjectInputStream(new FileInputStream(filePath));
            Player.readPlayers(in);
            in.close();
            System.out.println("Extent loaded from file.");
        } catch (IOException | ClassNotFoundException e) {
            System.out.println("Error while loading: " + e.getMessage());
        }
    }

    public static void erasePlayer(Scanner scanner) {
        System.out.print("Enter player ID to remove: ");
        try {
            int id = Integer.parseInt(scanner.nextLine());
            boolean removed = Player.removePlayerById(id);
            if (removed) {
                System.out.println("Player removed.");
            } else {
                System.out.println("No player found with the given ID.");
            }
        } catch (NumberFormatException e) {
            System.out.println("Invalid ID.");
        }
    }

    public static void createExamplePlayers() {
        Player p1 = new Player(1, "Jude", "Bellingham", LocalDate.of(2003, 6, 29), "England", 100.0, Set.of("Birmingham", "Borussia Dortmund", "Real Madrid", "Barcelona"));
        Player p2 = new Player(2, "Robert", "Lewandowski", LocalDate.of(1988, 8, 21), "Poland", 20.0, Set.of("Lech Poznan", "Borussia Dortmund", "Bayern", "Barcelona"));
        Player p3 = new Player(3, "Vinícius", "Júnior", LocalDate.of(2000, 7, 12), "Brazil", 180.0, Set.of("Flamengo", "Real Madrid"));
        Player p4 = new Player(4, "Mateusz", "Krawiecki", LocalDate.of(2003, 4, 15), "Poland", Set.of("Gryf Slupsk", "Czarni Slupsk", "PJATK"));
        Player p5 = new Player(5, "Cristiano", "Ronaldo", LocalDate.of(1985, 2, 5), "Portugal", 35.0, Set.of("Sporting", "Manchester United", "Real Madrid", "Juventus", "Al Nassr"));
        Player p6 = new Player(6, "Kylian", "Mbappé", LocalDate.of(1998, 12, 20), "France", 150.0, Set.of("Monaco", "PSG", "Real Madrid"));
        Player p7 = new Player(7, "Grzegorz", "Scuffers", LocalDate.of(2002, 8, 24), "Poland", Set.of("Pogon Grodzisk Mazowiecki", "PJATK", "Legia Warszawa"));
        Player p8 = new Player(8, "Krzysztof", "Korzeniowski", LocalDate.of(2003, 12, 14), "Poland", Set.of("Gryf Slupsk", "Czarni Slupsk", "PJATK"));
        Player p9 = new Player(9, "Luka", "Modrić", LocalDate.of(1985, 9, 9), "Croatia", 15.0, Set.of("Dinamo Zagreb", "Tottenham", "Real Madrid"));

        System.out.println("Example players created.");
    }
}
