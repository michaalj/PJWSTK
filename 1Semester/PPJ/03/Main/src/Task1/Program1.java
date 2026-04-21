public class Program1 {
    public static void main(String[] args) {
        
        System.out.println("=== Task I: Primitive types and equality comparisons ===");

        final boolean booleanValue = true;
        final double doubleValue = 65.5;
        final int intValue = 65;
        final char charValue = 'A';

        printValue("booleanValue", booleanValue);
        printValue("doubleValue", doubleValue);
        printValue("intValue", intValue);
        printValue("charValue", charValue + " (code: " + (int) charValue + ")");

        System.out.println();
        System.out.println("=== Pairwise comparisons with == ===");

        printComparison("booleanValue == booleanValue", booleanValue == booleanValue);
        printInvalidComparison("booleanValue == doubleValue");
        printInvalidComparison("booleanValue == intValue");
        printInvalidComparison("booleanValue == charValue");

        printInvalidComparison("doubleValue == booleanValue");
        printComparison("doubleValue == doubleValue", doubleValue == doubleValue);
        printComparison("doubleValue == intValue", doubleValue == intValue);
        printComparison("doubleValue == charValue", doubleValue == charValue);

        printInvalidComparison("intValue == booleanValue");
        printComparison("intValue == doubleValue", intValue == doubleValue);
        printComparison("intValue == intValue", intValue == intValue);
        printComparison("intValue == charValue", intValue == charValue);

        printInvalidComparison("charValue == booleanValue");
        printComparison("charValue == doubleValue", charValue == doubleValue);
        printComparison("charValue == intValue", charValue == intValue);
        printComparison("charValue == charValue", charValue == charValue);
    }

    private static void printValue(String name, Object value) {
        System.out.printf("%-12s = %s%n", name, value);
    }

    private static void printComparison(String expression, boolean result) {
        System.out.printf("%-30s -> %s%n", expression, result);
    }

    private static void printInvalidComparison(String expression) {
        System.out.printf("%-30s -> not allowed in Java%n", expression);
    }
}
