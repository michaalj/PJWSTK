import java.util.Locale;
import java.util.Scanner;

public class Main {

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in).useLocale(Locale.US);

        System.out.println("=== Task 1: Displaying characters ===");

        System.out.println("Characters from code 75 to 150:");
        for (int i = 75; i <= 150; i++) {
            System.out.println((char) i + " - " + i);
        }

        System.out.println();

        System.out.println("=== Task 2: Giving change ===");

        System.out.print("Enter the amount in PLN (for example 1.75): ");
        double amountPLN = scanner.nextDouble();

        int grosz = (int) Math.round(amountPLN * 100);

        int[] denominations = {500, 200, 100, 50, 20, 10, 5, 2, 1};
        String[] names = {"5 zl", "2 zl", "1 zl", "50 gr", "20 gr", "10 gr", "5 gr", "2 gr", "1 gr"};

        System.out.println("Coins to return:");
        for (int i = 0; i < denominations.length; i++) {
            if (grosz >= denominations[i]) {
                int coinCount = grosz / denominations[i];
                System.out.println(coinCount + " * " + names[i]);
                grosz %= denominations[i];
            }
        }

        System.out.println();

        System.out.println("=== Task 3: Converting byte to hexadecimal character ===");
        
        byte value = 13;
        System.out.println("Input value (byte): " + value);

        char hexChar;
        if (value >= 0 && value <= 9) {
            hexChar = (char) ('0' + value);
        } else if (value >= 10 && value <= 15) {
            hexChar = (char) ('A' + (value - 10));
        } else {
            hexChar = '?';
        }

        System.out.println("Hexadecimal value (char): " + hexChar);

        System.out.println();

        System.out.println("=== Task 4: Powers in columns ===");

        System.out.print("Enter the value of n: ");
        int n = scanner.nextInt();

        System.out.println("n\t| n^2\t| n^3\t| n^4");
        System.out.println("---------------------------------");

        for (int i = 1; i <= n; i++) {
            int p1 = i;
            int p2 = p1 * i;
            int p3 = p2 * i;
            int p4 = p3 * i;

            System.out.println(p1 + "\t| " + p2 + "\t| " + p3 + "\t| " + p4);
        }

        System.out.println();

        System.out.println("=== Task 5: Drawing a rhombus ===");
        
        System.out.print("Enter the size parameter for the rhombus: ");
        int size = scanner.nextInt();

        int dimension = 2 * size + 1;

        System.out.println("Generated shape:");
        for (int row = 0; row < dimension; row++) {
            for (int column = 0; column < dimension; column++) {
                if (Math.abs(row - size) + Math.abs(column - size) <= size) {
                    System.out.print("* ");
                } else {
                    System.out.print(". ");
                }
            }
            System.out.println();
        }

        scanner.close();
    }
}