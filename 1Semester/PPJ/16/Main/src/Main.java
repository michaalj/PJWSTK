public class Main {

    public static void main(String[] args) {
        
        // Task 1: 2D Array Equality
        System.out.println("=== Task 1: 2D Array Equality ===");

        int[][] arr1 = {{1, 2, 3}, {4}, {5, 6}};
        int[][] arr2 = {{1, 2, 3}, {4}, {5, 6}};

        System.out.println(isEqual(arr1, arr2));

        // Task 2: Digit Extraction
        System.out.println("\n=== Task 2: Digit Extraction ===");

        for (int b : splitToDigits(12764))
            System.out.print(b + " ");
        System.out.println();

        // Task 3: Armstrong Number Validation
        System.out.println("\n=== Task 3: Armstrong Number Validation ===");

        System.out.println(isArmstrongNumber(153));
        System.out.println(isArmstrongNumber(200));

        // Task 4: Screen Square Calculator
        System.out.println("\n=== Task 4: Screen Square Calculator ===");

        for (int[] tab : calculateSquares(1920, 1080, 100))
            System.out.println("(" + tab[0] + ", " + tab[1] + ")");
    }

    // METHODS FOR TASK 1

    public static boolean isEqual(int[][] arr1, int[][] arr2) {
        // Check main dimensions
        if (arr1.length != arr2.length)
            return false;

        // Check sub-array dimensions
        for (int i = 0; i < arr1.length; i++)
            if (arr1[i].length != arr2[i].length)
                return false;

        // Check individual elements
        for (int i = 0; i < arr1.length; i++)
            for (int j = 0; j < arr1[i].length; j++)
                if (arr1[i][j] != arr2[i][j])
                    return false;

        return true;
    }

    // METHODS FOR TASK 2
    
    // HELPER METHOD
    public static int countDigits(int number) {
        int counter = 0;
        while (number > 0) {
            counter++;
            number /= 10;
        }
        return counter;
    }

    // MAIN METHOD 
    public static int[] splitToDigits(int number) {
        int[] tmp = new int[countDigits(number)];
        int index = tmp.length - 1;
        while (number > 0) {
            tmp[index--] = number % 10;
            number /= 10;
        }
        return tmp;
    }

    // METHODS FOR TASK 3

    public static boolean isArmstrongNumber(int number) {
        int[] tmp = splitToDigits(number);
        int sum = 0;

        for (int i = 0; i < tmp.length; i++)
            sum += Math.pow(tmp[i], tmp.length);

        return number == sum;
    }

    // METHODS FOR TASK 4

    public static int[][] calculateSquares(int screenWidth, int screenHeight, int side) {
        int w = screenWidth / side;
        int h = screenHeight / side;

        int[][] res = new int[w * h][2];

        // i represents rows (Y axis)
        for (int i = 0; i < h; i++) { 
            // j represents columns (X axis)
            for (int j = 0; j < w; j++) { 
                // X coordinate
                res[i * w + j][0] = j * side; 
                // Y coordinate
                res[i * w + j][1] = i * side; 
            }
        }

        return res;
    }
}