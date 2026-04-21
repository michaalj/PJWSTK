public class Main {

    public static void main(String[] args) {

        System.out.println("=== Task 1: Code analysis ===");

        int x = 5;
        int result = (x = 4) * x;

        System.out.println("Initial value: int x = 5");
        System.out.println("Expression: (x = 4) * x");
        System.out.println("Result: " + result);

        System.out.println("=== Task 2: Single println mathematical expression ===");

        System.out.println((((1+2*3+4)/(5-6))+78)/(9-(10/11d)));

        System.out.println("=== Task 3: Primitive types with minimum and maximum values ===");

        boolean booleanMin = false;
        boolean booleanMax = true;

        byte byteMin = -128;
        byte byteMax = 0b0111_1111;

        short shortMin = -0b1000_0000_0000_0000;
        short shortMax = 077777;

        int intMin = -2_147_483_648;
        int intMax = 0x7FFF_FFFF;

        long longMin = -9_223_372_036_854_775_808L;
        long longMax = 0x7FFF_FFFF_FFFF_FFFFL;

        float floatMin = -3.4028235E38F;
        float floatMax = 3.4028235E38F;

        double doubleMin = -1.7976931348623157E308;
        double doubleMax = 1.7976931348623157E308;

        char charMin = '\u0000';
        char charMax = '\uFFFF';

        System.out.println("boolean min: " + booleanMin);
        System.out.println("boolean max: " + booleanMax);

        System.out.println("byte min: " + byteMin);
        System.out.println("byte max: " + byteMax);

        System.out.println("short min: " + shortMin);
        System.out.println("short max: " + shortMax);

        System.out.println("int min: " + intMin);
        System.out.println("int max: " + intMax);

        System.out.println("long min: " + longMin);
        System.out.println("long max: " + longMax);

        System.out.println("float min: " + floatMin);
        System.out.println("float max: " + floatMax);

        System.out.println("double min: " + doubleMin);
        System.out.println("double max: " + doubleMax);

        System.out.println("char min code: " + (int) charMin);
        System.out.println("char max code: " + (int) charMax);

        System.out.println("=-=-=- Task 4 -=-=-=");

        System.out.println("=== Task 4: Leap year check ===");

        int year = 2021;

        boolean divisibleBy4 = year % 4 == 0;
        boolean notDivisibleBy100 = year % 100 != 0;
        boolean divisibleBy400 = year % 400 == 0;
        boolean isLeapYear = (divisibleBy4 && notDivisibleBy100) || divisibleBy400;

        System.out.println("Year: " + year);
        System.out.println("Divisible by 4: " + divisibleBy4);
        System.out.println("Not divisible by 100: " + notDivisibleBy100);
        System.out.println("Divisible by 400: " + divisibleBy400);

        if (isLeapYear) {
            System.out.println("Verdict: Year " + year + " is a leap year.");
        } else {
            System.out.println("Verdict: Year " + year + " is not a leap year.");
        }

        System.out.println("=-=-=- Task 5 -=-=-=");

        System.out.println("=== Task 5: Which literals represent the same value as 1234.567 ===");

        double referenceLiteral = 1234.567;

        System.out.println("Reference literal: " + referenceLiteral);
        System.out.println("1234.567L -> invalid literal in Java");
        System.out.println("12.34567E2 -> " + (12.34567E2 == referenceLiteral));
        System.out.println("1.234567E06 -> " + (1.234567E06 == referenceLiteral));
        System.out.println("1234567E-3 -> " + (1234567E-3 == referenceLiteral));

        System.out.println("=== Task 6: Examples of 64-bit literals in Java ===");

        long longDecimal = 9_223_372_036_854_775_807L;
        long longBinary = 0b1111_0000_1111_0000L;
        long longOctal = 0777L;
        long longHex = 0x7FFF_FFFF_FFFF_FFFFL;

        double doubleDecimal = 1234.567;
        double doubleScientific = 1.234567E3;
        double doubleHex = 0x1.2p10;

        System.out.println("64-bit integer literals (long):");
        System.out.println("Decimal long: " + longDecimal);
        System.out.println("Binary long: " + longBinary);
        System.out.println("Octal long: " + longOctal);
        System.out.println("Hex long: " + longHex);

        System.out.println();
        System.out.println("64-bit floating-point literals (double):");
        System.out.println("Decimal double: " + doubleDecimal);
        System.out.println("Scientific double: " + doubleScientific);
        System.out.println("Hexadecimal floating-point double: " + doubleHex);

    }

}
