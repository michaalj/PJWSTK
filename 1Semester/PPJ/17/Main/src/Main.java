public class Main {

    public static void main(String[] args) {

        // Task 1: Print Calendar Month
        System.out.println("=== Task 1: Print Calendar Month ===");
        System.out.println("December 2022:");
        printMonth(12, 2022);

        // Task 2: Recursive Palindrome Check
        System.out.println("=== Task 2: Recursive Palindrome Check ===");

        char[] tab1 = {'k', 'a', 'j', 'a', 'k'};
        char[] tab2 = {'K', 'a', 'j', 'a', 'k'};
        char[] tab3 = {'A', 'n', 'n', 'a'};
        char[] tab4 = {'a', 'n', 'n', 'a'};
        char[] tab5 = {'m', 'a', 'r', 's'};
        char[] tab6 = {'M', 'a', 'r', 's'};
        char[] tab7 = {'R', 'o', 'w', 'e', 'r'};

        System.out.println("kajak : " + isPalindrome(tab1));
        System.out.println("Kajak : " + isPalindrome(tab2));
        System.out.println("Anna  : " + isPalindrome(tab3));
        System.out.println("anna  : " + isPalindrome(tab4));
        System.out.println("mars  : " + isPalindrome(tab5));
        System.out.println("Mars  : " + isPalindrome(tab6));
        System.out.println("Rower : " + isPalindrome(tab7));

        // Task 3: Palindrome from the Middle
        System.out.println("\n=== Task 3: Palindrome from the Middle ===");

        printPalindrome(tab1);
        printPalindrome(tab2);
        printPalindrome(tab3);
        printPalindrome(tab4);
        printPalindrome(tab5);
        printPalindrome(tab6);
        printPalindrome(tab7);
    }

    // METHODS FOR TASK 1

    public static void printMonth(int m, int y) {
        int days = calculateDaysInMonth(m, y);
        int dayOfWeek = calculateDayOfWeek(m, y);

        int counter = 0;

        // Print initial tabs for the first week
        for (int i = 0; i < dayOfWeek; i++) {
            System.out.print("\t");
            counter++;
        }

        // Print the days
        for (int i = 1; i <= days; i++) {
            System.out.print(i + "\t");
            counter++;
            // New line after every Sunday
            if (counter % 7 == 0) {
                System.out.println();
            }
        }
        System.out.println("\n");
    }

    public static int calculateDayOfWeek(int m, int y) {
        // January 1st, 1 year = Monday
        int sumOfDays = 0;

        for (int i = 1; i <= y; i++) {
            for (int j = 1; (i != y && j <= 12) || (i == y && j < m); j++) {
                sumOfDays += calculateDaysInMonth(j, i);
            }
        }

        return sumOfDays % 7;
    }

    public static int calculateDaysInMonth(int m, int y) {
        return switch (m) {
            case 4, 6, 9, 11 -> 30;
            case 2 -> ((y % 4 == 0 && y % 100 != 0) || (y % 400 == 0)) ? 29 : 28;
            default -> 31;
        };
    }

    // METHODS FOR TASK 2
    public static boolean isPalindrome(char[] arr) {
        return isPalindrome(arr, 0);
    }

    public static boolean isPalindrome(char[] arr, int index) {
        if (index > arr.length / 2) {
            return true;
        }
        return (Character.toLowerCase(arr[index]) == Character.toLowerCase(arr[arr.length - 1 - index])) 
                && isPalindrome(arr, index + 1);
    }

    // METHODS FOR TASK 3
    public static void printPalindrome(char[] arr) {
        if (isPalindrome(arr)) {
            System.out.println(printPalindrome(arr, 0, ""));
        }
    }

    public static String printPalindrome(char[] arr, int index, String res) {
        if (index > arr.length / 2 - 1) {
            return res;
        }
        return printPalindrome(arr, index + 1, arr[index] + res + arr[arr.length - 1 - index]);
    }
}