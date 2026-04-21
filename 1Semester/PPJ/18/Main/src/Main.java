import java.util.Arrays;

public class Main {

    public static void main(String[] args) {
        
        // Task 1: Array Element Swap
        System.out.println("=== Task 1: Array Element Swap ===");
        int[] sampleArray = {10, 20, 30, 40, 50};
        System.out.println("Before swap: " + Arrays.toString(sampleArray));
        swap(sampleArray, 1, 3);
        System.out.println("After swap (index 1 and 3): " + Arrays.toString(sampleArray));

        // Task 2: Iterative Bubble Sort
        System.out.println("\n=== Task 2: Iterative Bubble Sort ===");
        int[] arrayToIterativeSort = {64, 34, 25, 12, 22, 11, 90};
        System.out.println("Unsorted array: " + Arrays.toString(arrayToIterativeSort));
        
        bubleSortIt(arrayToIterativeSort);
        
        System.out.println("Sorted array:   " + Arrays.toString(arrayToIterativeSort));

        // Task 3: Recursive Bubble Sort
        System.out.println("\n=== Task 3: Recursive Bubble Sort ===");
        int[] arrayToRecursiveSort = {5, 1, 4, 2, 8, 9, 3};
        System.out.println("Unsorted array: " + Arrays.toString(arrayToRecursiveSort));
        
        bubleSortRe(arrayToRecursiveSort);
        
        System.out.println("Sorted array:   " + Arrays.toString(arrayToRecursiveSort));
    }

    // METHODS FOR TASK 1
    
    public static void swap(int[] tab, int source, int destination) {
        int temp = tab[source];
        tab[source] = tab[destination];
        tab[destination] = temp;
    }

    // METHODS FOR TASK 2
    
    public static void bubleSortIt(int[] tab) {
        int n = tab.length;
        for (int i = 0; i < n - 1; i++) {
            for (int j = 0; j < n - 1 - i; j++) {
                if (tab[j] > tab[j + 1]) {
                    swap(tab, j, j + 1);
                }
            }
        }
    }

    // METHODS FOR TASK 3
    
    // Public API method (Method Overloading)
    public static void bubleSortRe(int[] tab) {
        bubleSortRe(tab, tab.length);
    }

    // Internal recursive method
    private static void bubleSortRe(int[] tab, int n) {
        if (n == 1) {
            return;
        }

        for (int i = 0; i < n - 1; i++) {
            if (tab[i] > tab[i + 1]) {
                swap(tab, i, i + 1);
            }
        }

        bubleSortRe(tab, n - 1);
    }
}