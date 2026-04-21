public class Main {

    public static void main(String[] args) {
        runTask1();
        runTask2();
        runTask3();
        runTask4();
        runTask5();
    }

    private static void runTask1() {
        System.out.println("=== Task 1: Integer literals ===");

        System.out.println("First literal: " + 1000000);
        System.out.println("Second literal: " + 1_000_000);
    }

    private static void runTask2() {
        System.out.println();
        System.out.println("=== Task 2: Student number as a hexadecimal value ===");

        int studentNumberAsHex = 0b0010_0111_0111_0110_0101;
        String hexadecimalForm = "27765";
        String groupedBinaryForm = "0010_0111_0111_0110_0101";

        System.out.println("Hexadecimal form: " + hexadecimalForm);
        System.out.println("Binary form grouped by hexadecimal digits: " + groupedBinaryForm);
        System.out.println("Decimal value of the binary literal: " + studentNumberAsHex);
        System.out.println("Hex verification: 0x" + Integer.toHexString(studentNumberAsHex).toUpperCase());
    }

    private static void runTask3() {
        System.out.println();
        System.out.println("=== Task 3: Arithmetic operations on literals ===");

        System.out.println("-- Integer literals --");
        System.out.println("3 + 6 = " + (3 + 6));
        System.out.println("3 - 6 = " + (3 - 6));
        System.out.println("3 * 6 = " + (3 * 6));
        System.out.println("3 / 6 = " + (3 / 6));
        System.out.println("3 % 6 = " + (3 % 6));

        System.out.println();
        System.out.println("-- Floating-point literals --");
        System.out.println("3.14 + 1.23 = " + (3.14 + 1.23));
        System.out.println("3.14 - 1.23 = " + (3.14 - 1.23));
        System.out.println("3.14 * 1.23 = " + (3.14 * 1.23));
        System.out.println("3.14 / 1.23 = " + (3.14 / 1.23));
        System.out.println("3.14 % 1.23 = " + (3.14 % 1.23));

        System.out.println();
        System.out.println("-- Character literals --");
        System.out.println("'e' + 'f' = " + ('e' + 'f'));
        System.out.println("'e' - 'f' = " + ('e' - 'f'));
        System.out.println("'e' * 'f' = " + ('e' * 'f'));
        System.out.println("'e' / 'f' = " + ('e' / 'f'));
        System.out.println("'e' % 'f' = " + ('e' % 'f'));
    }

    private static void runTask4() {
        System.out.println();
        System.out.println("=== Task 4: Manual result of (sqrt(2))^2 - 2 ===");

        System.out.println("Expected mathematical result: 0");
    }

    private static void runTask5() {
        System.out.println();
        System.out.println("=== Task 5: Floating-point precision check ===");

        double sqTwo = Math.sqrt(2);
        double result = sqTwo * sqTwo - 2;

        System.out.println("sqrt(2) = " + sqTwo);
        System.out.println("(sqrt(2))^2 - 2 = " + result);
        System.out.println("Is the result exactly equal to 0.0? " + (result == 0.0));
    }
}