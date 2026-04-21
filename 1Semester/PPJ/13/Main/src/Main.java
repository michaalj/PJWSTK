import java.util.Scanner;

public class Main {

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        System.out.println("=== Task 1: Array Swapping ===");
        long[] longArr = new long[(int)(Math.random()*11+5)];

        boolean hasConsecutive = true;
        int swapCount = 0;

        while (hasConsecutive) {
            int idx1 = (int) (Math.random() * longArr.length);
            int idx2 = (int) (Math.random() * longArr.length);

            // Swap
            long temp = longArr[idx1];
            longArr[idx1] = longArr[idx2];
            longArr[idx2] = temp;
            swapCount++;

            // Assume false, then check if any adjacent elements are consecutive
            hasConsecutive = false;
            for (int i = 0; i < longArr.length - 1; i++) {
                if (Math.abs(longArr[i] - longArr[i + 1]) == 1) {
                    hasConsecutive = true;
                    break;
                }
            }
        }

        System.out.println("Array successfully shuffled after " + swapCount + " swaps.");
        for (long val : longArr) {
            System.out.print(val + " ");
        }
        System.out.println("\n");

        System.out.println("=== Task 2: Armstrong Numbers in predefined array ===");

        int[] arr = {153, 333, 370, 515, 407, 80};

        for (int num : arr) {
            int tempForDigits = num;
            int digits = 0;
            while (tempForDigits > 0) {
                digits++;
                tempForDigits /= 10;
            }

            int sum = 0;
            int tempForSum = num;
            while (tempForSum > 0) {
                int digit = tempForSum % 10;
                int powerResult = 1;
                for (int p = 0; p < digits; p++) {
                    powerResult *= digit;
                }
                sum += powerResult;
                tempForSum /= 10;
            }

            if (sum == num) {
                System.out.println(num + " is an Armstrong number.");
            }
        }
        System.out.println();

        System.out.println("=== Task 3: Armstrong Numbers from 100 to 10,000,000 ===");

        int armstrongCount = 0;

        // First pass: Count how many Armstrong numbers exist to size the array accurately
        for (int i = 100; i <= 10000000; i++) {
            int tempForDigits = i;
            int digits = 0;
            while (tempForDigits > 0) {
                digits++;
                tempForDigits /= 10;
            }

            int sum = 0;
            int tempForSum = i;
            while (tempForSum > 0) {
                int digit = tempForSum % 10;
                int powerResult = 1;
                for (int p = 0; p < digits; p++) {
                    powerResult *= digit;
                }
                sum += powerResult;
                tempForSum /= 10;
            }

            if (sum == i) {
                armstrongCount++;
            }
        }

        // Second pass: Store them in the dynamically sized array
        int[] armstrongArray = new int[armstrongCount];
        int index = 0;

        for (int i = 100; i <= 10000000; i++) {
            int tempForDigits = i;
            int digits = 0;
            while (tempForDigits > 0) {
                digits++;
                tempForDigits /= 10;
            }

            int sum = 0;
            int tempForSum = i;
            while (tempForSum > 0) {
                int digit = tempForSum % 10;
                int powerResult = 1;
                for (int p = 0; p < digits; p++) {
                    powerResult *= digit;
                }
                sum += powerResult;
                tempForSum /= 10;
            }

            if (sum == i) {
                armstrongArray[index++] = i;
            }
        }

        System.out.println("Found " + armstrongCount + " Armstrong numbers. Array content:");
        for (int val : armstrongArray) {
            System.out.print(val + " ");
        }

        System.out.println("\n");

        scanner.close();
    }
}