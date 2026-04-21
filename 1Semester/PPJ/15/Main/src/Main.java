import java.util.Scanner;

public class Main {

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        // Task I: Simple Void Method

        System.out.println("=== Task 1: Simple Void Method ===");
        show(42);
        System.out.println();

        // Task II: Pass-by-Value Demonstration

        System.out.println("=== Task 2: Variable Modification ===");

        int wrt = 5;
        System.out.println("State of 'wrt' BEFORE calling modifyValue: " + wrt);
        
        modifyValue(wrt);
        
        System.out.println("State of 'wrt' AFTER calling modifyValue: " + wrt);
        
        System.out.println();

        // Task III: 2D Float Array & Diagonals

        System.out.println("=== Task 3: 8x8 Float Matrix & Diagonals ===");
        float[][] matrix = new float[8][8];
        
        fillMatrix(matrix);
        printMatrix(matrix);
        
        float mainDiagonalSum = 0;
        float antiDiagonalSum = 0;

        for (int i = 0; i < matrix.length; i++) {
            // Left-to-right diagonal
            mainDiagonalSum += matrix[i][i];
            // Right-to-left diagonal
            antiDiagonalSum += matrix[i][matrix.length - 1 - i];
        }

        System.out.printf("\nSum of the main (left) diagonal: %.2f\n", mainDiagonalSum);
        System.out.printf("Sum of the anti (right) diagonal: %.2f\n", antiDiagonalSum);
        System.out.println();

        // Task IV: Dice Rolling CLI
        System.out.println("=== Task 4: Dice Roll Simulator ===");
        System.out.println("Available commands: 'roll', 'show', 'quit'");
        
        int[][] rollHistory = new int[0][]; 

        while (true) {
            System.out.print("\nEnter command: ");
            String command = scanner.next();

            if (command.equalsIgnoreCase("quit")) {
                System.out.println("Exiting dice simulator.");
                break;
            } else if (command.equalsIgnoreCase("roll")) {
                // Execute roll method and update history
                rollHistory = performRoll(rollHistory);
            } else if (command.equalsIgnoreCase("show")) {
                // Execute show method
                showRolls(rollHistory);
            } else {
                System.out.println("Unknown command. Please type 'roll', 'show', or 'quit'.");
            }
        }

        scanner.close();
    }

    // METHODS FOR TASK I & II

    public static void show(int value) {
        System.out.println(value);
    }

    public static void modifyValue(int value) {
        System.out.println("Value received: " + value);
        value = value * 5;
        System.out.println("Value modified (multiplied by 5): " + value);
    }

    // METHODS FOR TASK III
    
    public static float getRandomFloat() {
        return (float) (Math.random() * 9 + 1);
    }

    public static void fillMatrix(float[][] arr) {
        for (int row = 0; row < arr.length; row++) {
            for (int col = 0; col < arr[row].length; col++) {
                arr[row][col] = getRandomFloat();
            }
        }
    }

    public static void printMatrix(float[][] arr) {
        System.out.println("Generated 8x8 Matrix:");
        for (int row = 0; row < arr.length; row++) {
            for (int col = 0; col < arr[row].length; col++) {
                System.out.printf("%5.2f ", arr[row][col]);
            }
            System.out.println();
        }
    }

    // METHODS FOR TASK IV

    public static int[][] performRoll(int[][] history) {
        int die1 = (int) (Math.random() * 6) + 1;
        int die2 = (int) (Math.random() * 6) + 1;
        int[] currentRoll = {die1, die2};

        System.out.println(" -> You rolled: " + die1 + " and " + die2);

        int[][] newHistory = new int[history.length + 1][];
        
        for (int i = 0; i < history.length; i++) {
            newHistory[i] = history[i];
        }
        
        newHistory[history.length] = currentRoll;
        
        return newHistory;
    }

    public static void showRolls(int[][] history) {
        if (history.length == 0) {
            System.out.println(" -> No rolls yet. Type 'roll' to start!");
            return;
        }
        
        System.out.println(" -> Roll History:");
        for (int i = 0; i < history.length; i++) {
            System.out.println("    Roll " + (i + 1) + ": [" + history[i][0] + ", " + history[i][1] + "]");
        }
    }
}