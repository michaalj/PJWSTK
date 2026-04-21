import java.util.Scanner;

public class Main {

    public static void main(String[] args) {

        System.out.println("=== Task 1: Code analysis for three values ===");

        int[] valuesOfA = {-3, 0, 5};

        for (int initialA : valuesOfA) {
            System.out.println();
            System.out.println("Analysis for a = " + initialA);

            int a1 = initialA;
            System.out.println("[Code no. 1]");
            if (a1 < 0) {
                System.out.println("Negative");
                a1 = a1 * -1;
                System.out.println("Absolute value is: " + a1);
            } else {
                System.out.println("Positive");
                System.out.println("Absolute value is: " + a1);
            }

            int a2 = initialA;
            System.out.println("[Code no. 2]");
            if (a2 < 0) {
                System.out.println("Negative");
                a2 = a2 * -1;
                System.out.println("Absolute value is: " + a2);
            }
            if (a2 >= 0) {
                System.out.println("Positive");
                System.out.println("Absolute value is: " + a2);
            }
        }

        System.out.println();
        
        System.out.println("=== Task 2: Five random draws without loops ===");

        double draw1 = Math.random();
        double draw2 = Math.random();
        double draw3 = Math.random();
        double draw4 = Math.random();
        double draw5 = Math.random();

        System.out.println("Draw 1: " + draw1);
        System.out.println("Draw 2: " + draw2);
        System.out.println("Draw 3: " + draw3);
        System.out.println("Draw 4: " + draw4);
        System.out.println("Draw 5: " + draw5);

        boolean checkAfterDraw3 = draw1 > 0.2 && draw2 > 0.2 && draw3 > 0.2;
        boolean checkAfterDraw4 = draw2 > 0.2 && draw3 > 0.2 && draw4 > 0.2;
        boolean checkAfterDraw5 = draw3 > 0.2 && draw4 > 0.2 && draw5 > 0.2;

        System.out.println("After draw 3: " + checkAfterDraw3);
        System.out.println("After draw 4: " + checkAfterDraw4);
        System.out.println("After draw 5: " + checkAfterDraw5);

        System.out.println();

        System.out.println("=== Task 3: Checking set intersection ===");

        int value = -3;

        boolean belongsToA = (value > -15 && value <= -10)
                || (value > -5 && value < 0)
                || (value > 5 && value < 10);

        boolean belongsToB = value <= -13
                || (value > -8 && value <= -3);

        boolean belongsToC = value >= -4;

        boolean belongsToIntersection = belongsToA && belongsToB && belongsToC;

        System.out.println("Value: " + value);
        System.out.println("Belongs to A: " + belongsToA);
        System.out.println("Belongs to B: " + belongsToB);
        System.out.println("Belongs to C: " + belongsToC);
        System.out.println("Belongs to the intersection of A, B, and C: " + belongsToIntersection);

        System.out.println();
        System.out.println("=== Task 4: Simplified logical expression ===");
        System.out.println("Original expression: (!(a < b) && !(a > b))");
        System.out.println("Simplest form: (a == b)");

        System.out.println();

        System.out.println("=== Task 5: Vowel or consonant ===");

        Scanner scanner = new Scanner(System.in);

        System.out.print("Enter a single character: ");
        char character = scanner.next().charAt(0);
        char lowerCaseCharacter = Character.toLowerCase(character);

        if (lowerCaseCharacter == 'a' || lowerCaseCharacter == 'e' || lowerCaseCharacter == 'i'
                || lowerCaseCharacter == 'o' || lowerCaseCharacter == 'u' || lowerCaseCharacter == 'y') {
            System.out.println("The entered character '" + character + "' is a vowel.");
        } else if (Character.isLetter(lowerCaseCharacter)) {
            System.out.println("The entered character '" + character + "' is a consonant.");
        } else {
            System.out.println("The entered character '" + character + "' is not a letter.");
        }

        System.out.println();

        System.out.println("=== Task 6: Number of days in a month ===");

        System.out.print("Enter the month number (1-12): ");
        int month = scanner.nextInt();

        System.out.print("Enter the year: ");
        int year = scanner.nextInt();

        int numberOfDays = 0;

        switch (month) {
            case 1, 3, 5, 7, 8, 10, 12 -> numberOfDays = 31;
            case 4, 6, 9, 11 -> numberOfDays = 30;
            case 2 -> {
                boolean isLeapYear = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
                numberOfDays = isLeapYear ? 29 : 28;
            }
            default -> System.out.println("Invalid month number.");
        }

        if (numberOfDays > 0) {
            System.out.println("Month " + month + " in year " + year + " has " + numberOfDays + " days.");
        }

        scanner.close();
    }
}