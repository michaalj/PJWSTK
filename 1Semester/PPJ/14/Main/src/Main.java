import java.util.Scanner;
import java.util.Arrays;

public class Main {

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        System.out.println("=== Task 1: Majority Element Check ===");

        int[] sortedArray = {1, 2, 3, 3, 3, 3, 4, 5}; 
        System.out.println("Array: " + Arrays.toString(sortedArray));
        
        int n = sortedArray.length;
        // Calculate threshold (at least n/2)
        int requiredCount = (int) Math.ceil(n / 2.0); 
        boolean foundMajority = false;

        for (int i = 0; i <= n - requiredCount; i++) {
            if (sortedArray[i] == sortedArray[i + requiredCount - 1]) {
                System.out.println("Result: TRUE. The value '" + sortedArray[i] + "' appears at least n/2 times.");
                foundMajority = true;
                break;
            }
        }
        
        if (!foundMajority) {
            System.out.println("Result: FALSE. No value appears at least n/2 times.");
        }
        System.out.println();

        System.out.println("=== Task 2: 2D Jagged Array ===");
        
        int[] arr1 = new int[(int)(Math.random() * 5) + 2];
        int[] arr2 = new int[(int)(Math.random() * 5) + 2];
        int[] arr3 = new int[(int)(Math.random() * 5) + 2];

        // Fill
        for(int i = 0; i < arr1.length; i++) arr1[i] = (int)(Math.random() * 10);
        for(int i = 0; i < arr2.length; i++) arr2[i] = (int)(Math.random() * 10);
        for(int i = 0; i < arr3.length; i++) arr3[i] = (int)(Math.random() * 10);

        int[][] jaggedArray = {arr1, arr2, arr3};

        System.out.println("2D Array Contents:");
        for (int row = 0; row < jaggedArray.length; row++) {
            System.out.print("Array " + (row + 1) + ": ");
            for (int col = 0; col < jaggedArray[row].length; col++) {
                System.out.print(jaggedArray[row][col] + " ");
            }
            System.out.println();
        }
        System.out.println();

        System.out.println("=== Task 3 & 4: Interactive Stack ===");
        System.out.println("Commands: 'add <number>', 'get', 'quit'");
        System.out.println("Values must be in range [-5, 5]. Out-of-bounds numbers will exit the program.");

        int[] stack = new int[3];
        int size = 0;

        while (true) {
            System.out.print("\nCommand: ");
            String command = scanner.next();

            if (command.equalsIgnoreCase("quit")) {
                System.out.println("Exiting program manually.");
                break;
                
            } else if (command.equalsIgnoreCase("get")) {
                System.out.print("[Before] Array state: ");
                printUserElements(stack, size);

                if (size == 0) {
                    System.out.println("Error: The array contains no data!");
                } else {
                    int retrievedValue = stack[size - 1];
                    size--; // Remove the element by shrinking the logical size
                    System.out.println(">>> Retrieved value: " + retrievedValue);
                }

                System.out.print("[After]  Array state: ");
                printUserElements(stack, size);

            } else if (command.equalsIgnoreCase("add")) {
                int value = scanner.nextInt();

                // Validate interval [-5, 5]
                if (value < -5 || value > 5) {
                    System.out.println("\n>>> Value " + value + " is OUT OF BOUNDS [-5, 5]!");
                    System.out.print(">>> Final array state before terminating: ");
                    printUserElements(stack, size);
                    System.out.println(">>> Terminating program...");
                    System.exit(0);
                }

                System.out.print("[Before] Array state: ");
                printUserElements(stack, size);

                // Capacity check and Task 4 Auto-Resizing
                if (size == stack.length) {
                    System.out.println("Warning: Array is full!");
                    System.out.println(" ->  Task IV Action: Automatically resizing array from size " + stack.length + " to " + (stack.length * 2) + ".");
                    
                    int[] newStack = new int[stack.length * 2];
                    for (int i = 0; i < stack.length; i++) {
                        newStack[i] = stack[i];
                    }
                    stack = newStack;
                }

                // Add the valid element
                stack[size] = value;
                size++;
                System.out.println(" -> Added value: " + value);

                System.out.print("[After]  Array state: ");
                printUserElements(stack, size);

            } else {
                System.out.println("Unknown command. Try 'add', 'get', or 'quit'.");
            }
        }

        scanner.close();
    }

    // Helper method to print only the inserted elements
    private static void printUserElements(int[] array, int currentSize) {
        System.out.print("[");
        for (int i = 0; i < currentSize; i++) {
            System.out.print(array[i]);
            if (i < currentSize - 1) System.out.print(", ");
        }
        System.out.println("]");
    }
}