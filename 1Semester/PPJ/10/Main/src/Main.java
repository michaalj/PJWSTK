import java.util.Scanner;
import java.util.Locale;

public class Main {

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in).useLocale(Locale.US);

        System.out.println("=== Task 1: Random number in an interval ===");

        System.out.println("Enter the boundaries of the interval [a, b] (where a < b and a, b < 100):");

        System.out.print("a: ");
        int a = scanner.nextInt();
        System.out.print("b: ");
        int b = scanner.nextInt();

        int failedAttempts = 0;
        int drawnNumber;

        while (true) {
            drawnNumber = (int) (Math.random() * 100);

            if (drawnNumber >= a && drawnNumber <= b) {
                System.out.println("The drawn number is " + drawnNumber + ", it is inside the interval [" + a + ", " + b + "].");
                System.out.println("Total failed attempts: " + failedAttempts);
                break;
            } else {
                System.out.println("The drawn number is " + drawnNumber + ", it is outside the interval [" + a + ", " + b + "].");
                failedAttempts++;
            }
        }

        System.out.println("\n=== Task 2: Double array operations ===");

        double[] doubleArray = new double[10];

        for (int i = 0; i < doubleArray.length; i++) {
            doubleArray[i] = Math.random() * 100;
        }

        System.out.println("Entire array content:");
        for (int i = 0; i < doubleArray.length; i++) {
            System.out.printf("[%d] = %.2f\n", i, doubleArray[i]);
        }

        System.out.println("\nNumbers at even indices:");
        for (int i = 0; i < doubleArray.length; i += 2) {
            System.out.printf("[%d] = %.2f\n", i, doubleArray[i]);
        }

        System.out.println("\nElements whose int conversion is odd:");
        for (int i = 0; i < doubleArray.length; i++) {
            int intValue = (int) doubleArray[i];
            if (intValue % 2 != 0) {
                System.out.printf("[%d] = %.2f (int value: %d)\n", i, doubleArray[i], intValue);
            }
        }

        System.out.println("\n=== Task 3: Minimum value in char array ===");

        char[] charArray = {'Z', 'B', 'K'}; 
        
        int minIndex = 0;

        for (int i = 1; i < charArray.length; i++) {
            if (charArray[i] < charArray[minIndex]) {
                minIndex = i;
            }
        }
        
        System.out.print("Array elements: ");
        for (char c : charArray) System.out.print(c + " ");
        System.out.println("\nIndex of the element with the smallest value: " + minIndex + " (character '" + charArray[minIndex] + "')");

        System.out.println("\n=== Task 4: Interactive char replacement ===");
        char[] randomChars = new char[5];
        
        // Fill the array with random uppercase letters from A to Z
        for (int i = 0; i < randomChars.length; i++) {
            randomChars[i] = (char) ('A' + (int) (Math.random() * 26));
        }

        boolean isFilledWithZeros;

        do {
            System.out.print("\nCurrent array state: ");
            for (char c : randomChars) {
                System.out.print(c + " ");
            }
            System.out.println();

            System.out.print("Enter a character to search for: ");
            char inputChar = scanner.next().charAt(0);
            
            inputChar = Character.toUpperCase(inputChar);

            int occurrences = 0;
            for (int i = 0; i < randomChars.length; i++) {
                if (randomChars[i] == inputChar) {
                    occurrences++;
                    randomChars[i] = '0';
                }
            }

            System.out.println("The character '" + inputChar + "' appeared " + occurrences + " time(s).");

            isFilledWithZeros = true;
            for (char c : randomChars) {
                if (c != '0') {
                    isFilledWithZeros = false;
                    break;
                }
            }

        } while (!isFilledWithZeros);

        System.out.println("\nFinal array state: 0 0 0 0 0");
        System.out.println("The array is fully filled with zeros. Program terminated.");

        scanner.close();
    }
}