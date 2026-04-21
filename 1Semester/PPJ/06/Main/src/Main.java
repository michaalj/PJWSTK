public class Main {
    public static void main(String[] args) {

        System.out.println("=== Task 1: Truth tables for logical AND and OR ===");

        boolean[] values = {false, true};

        System.out.printf("%-8s %-8s %-8s %-8s%n", "A", "B", "A && B", "A || B");

        for (boolean a : values) {
            for (boolean b : values) {
                System.out.printf("%-8s %-8s %-8s %-8s%n", a, b, a && b, a || b);
            }
        }

        System.out.println();

        System.out.println("=== Task 2: Checking a boolean variable with if ===");

        boolean isRaining = true;

        if (isRaining) {
            System.out.println("It is raining.");
        } else {
            System.out.println("It is not raining.");
        }

        System.out.println();

        System.out.println("=== Task 3: Conditional value assignment ===");

        int value = isRaining ? 5 : 8;

        System.out.println("isRaining = " + isRaining);
        System.out.println("Assigned value = " + value);

        System.out.println();

        System.out.println("=== Task 4: Weather state detection ===");

        //boolean isRaining = true;
        boolean isSunny = false;

        System.out.println(
            switch ((isRaining ? 0 : 1) + (isSunny ? 2 : 4)) {
                case 2 -> "Rainbow";
                case 4 -> "Drizzle";
                case 3 -> "Sunny";
                default -> "Cloudy";
            }
        );
        
        System.out.println();

        System.out.println("=== Task 5: Code analysis without braces ===");

        System.out.print("Program output: ");

        if (3 < 52.0)
            System.out.print("Hello");
        System.out.print(" PPJ");

        System.out.println();
        System.out.println("Final output: Hello PPJ");
        System.out.println();

        System.out.println("=== Task 6: Difference or sum based on input values ===");

        Scanner scanner = new Scanner(System.in);

        System.out.print("Enter the first integer: ");
        int firstNumber = scanner.nextInt();

        System.out.print("Enter the second integer: ");
        int secondNumber = scanner.nextInt();

        if (firstNumber > 0 && secondNumber > 0) {
            int difference = firstNumber - secondNumber;
            System.out.println("Both numbers are positive.");
            System.out.println("Difference = " + difference);
        } else {
            int sum = firstNumber + secondNumber;
            System.out.println("At least one number is not positive.");
            System.out.println("Sum = " + sum);
        }

        scanner.close();
    }
}
