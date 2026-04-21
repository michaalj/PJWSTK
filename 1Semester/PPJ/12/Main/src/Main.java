public class Main {

    public static void main(String[] args) {
        
        System.out.println("=== Task 1: Arrays - Merge, Intersection, and Missing Elements ===");
        
        int[] arr1 = new int[(int)(Math.random()*10)];
        int[] arr2 = new int[(int)(Math.random()*10)];

        System.out.print("Array 1: ");
        for (int i = 0; i < arr1.length; i++) {
            arr1[i] = (int) (Math.random() * 10);
            System.out.print(arr1[i] + " ");
        }
        System.out.print("\nArray 2: ");
        for (int i = 0; i < arr2.length; i++) {
            arr2[i] = (int) (Math.random() * 10);
            System.out.print(arr2[i] + " ");
        }
        System.out.println();

        int[] combined = new int[arr1.length + arr2.length];
        for (int i = 0; i < arr1.length; i++) combined[i] = arr1[i];
        for (int i = 0; i < arr2.length; i++) combined[arr1.length + i] = arr2[i];
        
        System.out.print("Combined array: ");
        for (int val : combined) System.out.print(val + " ");
        System.out.println();

        int[] tempIntersection = new int[Math.min(arr1.length, arr2.length)];
        int interCount = 0;
        
        for (int v1 : arr1) {
            boolean inArr2 = false;
            for (int v2 : arr2) {
                if (v1 == v2) { inArr2 = true; break; }
            }
            if (inArr2) {
                boolean alreadyAdded = false;
                for (int i = 0; i < interCount; i++) {
                    if (tempIntersection[i] == v1) { alreadyAdded = true; break; }
                }
                if (!alreadyAdded) {
                    tempIntersection[interCount++] = v1;
                }
            }
        }
        
        int[] intersection = new int[interCount];
        for (int i = 0; i < interCount; i++) intersection[i] = tempIntersection[i];
        
        System.out.print("Intersection array: ");
        for (int val : intersection) System.out.print(val + " ");
        System.out.println();

        int min = combined[0];
        int max = combined[0];
        for (int val : combined) {
            if (val < min) min = val;
            if (val > max) max = val;
        }

        int missingCount = 0;
        for (int i = min + 1; i < max; i++) {
            boolean found = false;
            for (int val : combined) {
                if (val == i) { found = true; break; }
            }
            if (!found) missingCount++;
        }

        int[] missingElements = new int[missingCount];
        int missingIndex = 0;
        for (int i = min + 1; i < max; i++) {
            boolean found = false;
            for (int val : combined) {
                if (val == i) { found = true; break; }
            }
            if (!found) {
                missingElements[missingIndex++] = i;
            }
        }

        System.out.print("Missing elements between " + min + " and " + max + ": ");
        for (int val : missingElements) System.out.print(val + " ");
        System.out.println("\n");

        System.out.println("=== Task 2: Palindrome Array Check ===");
        int[] tab = {1, 2, 3, 4, 4, 3, 2, 1};
        boolean isPalindrome = true;
        
        for (int i = 0; i < tab.length / 2; i++) {
            if (tab[i] != tab[tab.length - 1 - i]) {
                isPalindrome = false;
                break;
            }
        }
        System.out.print("Array tab: ");
        for (int val : tab) System.out.print(val + " ");
        System.out.println("\nIs palindrome? " + isPalindrome + "\n");

        System.out.println("=== Task 3: Splitting a Boolean Array ===");

        boolean[] boolArray = new boolean[10];
        int trueCount = 0;
        
        System.out.print("Original boolean array: ");
        for (int i = 0; i < boolArray.length; i++) {
            boolArray[i] = Math.random() > 0.5;
            if (boolArray[i]) trueCount++;
            System.out.print(boolArray[i] + " ");
        }
        System.out.println();

        int falseCount = boolArray.length - trueCount;
        boolean[] trueArr = new boolean[trueCount];
        boolean[] falseArr = new boolean[falseCount];

        int tIndex = 0;
        int fIndex = 0;
        for (boolean val : boolArray) {
            if (val) {
                trueArr[tIndex++] = val;
            } else {
                falseArr[fIndex++] = val;
            }
        }
        
        System.out.println("True array size: " + trueArr.length);
        System.out.println("False array size: " + falseArr.length + "\n");

        System.out.println("=== Task 4: Permutation Map Visualization ===");

        int size = (int) (Math.random() * 6) + 10; 
        int[] permArray = new int[size];

        for (int i = 0; i < size; i++) {
            permArray[i] = i;
        }

        for (int i = 0; i < size; i++) {
            int swapIndex = (int) (Math.random() * size);
            int temp = permArray[i];
            permArray[i] = permArray[swapIndex];
            permArray[swapIndex] = temp;
        }

        for (int i = 0; i < size; i++) {
            System.out.printf("%-3d", permArray[i]); 
        }
        System.out.println();

        for (int row = 0; row < size; row++) {
            for (int col = 0; col < size; col++) {
                if (permArray[col] == row) {
                    System.out.print("* ");
                } else {
                    System.out.print(".  ");
                }
            }
            System.out.println();
        }
    }
}