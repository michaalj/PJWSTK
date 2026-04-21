import java.time.LocalDate;
import java.util.Scanner;

public class Main {

    public static void main(String[] args) {

        Scanner scanner = new Scanner(System.in);

        System.out.println("=== Task 1: Triangle validation ===");

        System.out.println("Enter 3 angles of a hypothetical triangle (integers):");
        System.out.print("Angle 1: ");
        int angle1 = scanner.nextInt();
        System.out.print("Angle 2: ");
        int angle2 = scanner.nextInt();
        System.out.print("Angle 3: ");
        int angle3 = scanner.nextInt();

        if (angle1 + angle2 + angle3 == 180 && angle1 > 0 && angle2 > 0 && angle3 > 0) {
            System.out.println("Triangle CAN exist in the Euclidean plane.");
            if (angle1 < 90 && angle2 < 90 && angle3 < 90) {
                System.out.println("The triangle is ACUTE.");
            } else {
                System.out.println("The triangle is NOT acute.");
            }
        } else {
            System.out.println("Triangle CANNOT exist (the sum of angles is not 180 degrees or at least one angle is non-positive).");
        }

        System.out.println();

        System.out.println("=== Task 2: Quadratic equation ===");

        System.out.println("Enter coefficients a, b, c for the equation ax^2 + bx + c = 0:");

        System.out.print("a: ");
        double a = scanner.nextDouble();

        System.out.print("b: ");
        double b = scanner.nextDouble();

        System.out.print("c: ");
        double c = scanner.nextDouble();

        if (a == 0) {
            System.out.println("This is not a quadratic equation (a = 0).");
        } else {
            double delta = (b * b) - (4 * a * c);
            if (delta > 0) {
                double x1 = (-b - Math.sqrt(delta)) / (2 * a);
                double x2 = (-b + Math.sqrt(delta)) / (2 * a);
                System.out.println("The equation has two roots: x1 = " + x1 + ", x2 = " + x2);
            } else if (delta == 0) {
                double x0 = -b / (2 * a);
                System.out.println("The equation has one root: x0 = " + x0);
            } else {
                System.out.println("There are no real roots (delta < 0).");
            }
        }

        System.out.println();

        System.out.println("=== Task 3: Grade calculation ===");

        System.out.print("Enter the number of points earned: ");
        double points = scanner.nextDouble();

        System.out.print("Enter the maximum number of points: ");
        double maxPoints = scanner.nextDouble();

        double percentage = (points / maxPoints) * 100;
        System.out.printf("Result: %.2f%%%n", percentage);

        if (percentage >= 90) {
            System.out.println("Grade: 5.0");
        } else if (percentage >= 80) {
            System.out.println("Grade: 4.5");
        } else if (percentage >= 70) {
            System.out.println("Grade: 4.0");
        } else if (percentage >= 60) {
            System.out.println("Grade: 3.5");
        } else if (percentage >= 50) {
            System.out.println("Grade: 3.0");
        } else {
            System.out.println("Grade: 2.0");
        }

        System.out.println();

        System.out.println("=== Task 4 and Task 5: Loops and multiplication ===");

        System.out.print("Enter the value of 'wrt' for multiplication: ");
        int wrt = scanner.nextInt();

        System.out.println("Task 4 (numbers 1-10) and Task 5 (numbers multiplied by wrt):");
        for (int i = 1; i <= 10; i++) {
            System.out.println("Regular loop (Task 4): " + i + " | Multiplied by wrt (Task 5): " + (i * wrt));
        }

        System.out.println();

        System.out.println("=== Task 6: while vs do-while ===");

        System.out.println("The difference (the entry condition is false, for example 10 < 5):");

        int x = 10;
        System.out.println("while loop:");
        while (x < 5) {
            System.out.println("executed: (while).");
        }

        System.out.println("do-while loop:");
        do {
            System.out.println("executed: (do-while).");
        } while (x < 5);

        System.out.println();

        System.out.println("=== Task 7: Reading numbers until 0 ===");

        System.out.println("Enter numbers. Typing '0' ends the input.");
        int sum = 0;
        int count = 0;
        int enteredNumber;

        while (true) {
            System.out.print("Enter a number: ");
            enteredNumber = scanner.nextInt();

            if (enteredNumber == 0) {
                break;
            }

            sum += enteredNumber;
            count++;
        }

        System.out.println("You entered " + count + " number(s). Their sum is: " + sum);

        System.out.println();

        System.out.println("=== Task 8: Geometric series ===");

        System.out.println("The first 10 elements of the series 1 / (2^n):");
        for (int n = 0; n < 10; n++) {
            double element = 1.0 / Math.pow(2, n);
            System.out.println("n = " + n + " -> " + element);
        }

        System.out.println();

        System.out.println("=== Task 9: Days since the beginning of the year ===");

        System.out.println("option 1");
        int day = 5;
        int month = 4;

        int[] daysInMonths = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};

        int elapsedDays = 0;
        for (int i = 0; i < month - 1; i++) {
            elapsedDays += daysInMonths[i];
        }
        elapsedDays += day;

        System.out.println("Current date: " + day + "." + month);
        System.out.println("Days elapsed since the beginning of the year: " + elapsedDays);

        System.out.println();

        System.out.println("option 2");

        LocalDate currentDate = LocalDate.now();
        
        int day = currentDate.getDayOfMonth();
        int month = currentDate.getMonthValue();
        int elapsedDays = currentDate.getDayOfYear();

        System.out.println("Current date: " + day + "." + month + "." + currentDate.getYear());
        System.out.println("Days elapsed since the beginning of the year: " + elapsedDays);

        System.out.println("=== Task 10: Chessboard pattern ===");

        System.out.print("Enter the chessboard width: ");
        int width = scanner.nextInt();
        System.out.print("Enter the chessboard height: ");
        int height = scanner.nextInt();

        System.out.println("Generated chessboard:");
        for (int i = 0; i < height; i++) {
            for (int j = 0; j < width; j++) {
                if ((i + j) % 2 == 0) {
                    System.out.print("* ");
                } else {
                    System.out.print("  ");
                }
            }
            System.out.println();
        }

        scanner.close();
    }
}