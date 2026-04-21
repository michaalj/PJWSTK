import java.io.File;
import java.io.FileReader;
import java.io.PrintWriter;
import java.util.Scanner;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Main {

    public static void main(String[] args) {

        File dir = new File("files");
        if (!dir.exists()) dir.mkdirs();

        try (PrintWriter pw = new PrintWriter("files/serverLog.txt")) {
            pw.println("User connected from 192.168.1.15 at 10:00.");
            pw.println("Failed login attempt from 171.94.106.161.");
            pw.println("Data transfer complete for 10.0.0.255.");
        } catch (Exception e) {
            System.out.println("Could not create test file.");
        }

        // Task 1: Date Format Validation

        System.out.println("=== Task 1: Date Validation ===");

        String date1 = "2021-01-12"; // Two digits
        String date2 = "2023-5-8";   // Single digits
        String date3 = "2012-18-01"; // Invalid month

        // yyyy - (optional 0, 1-9 OR 10-12) - (optional 0, 1-9 OR 10-29 OR 30-31)
        Pattern datePattern = Pattern.compile("\\d{4}-(0?[1-9]|1[0-2])-(0?[1-9]|[12]\\d|3[01])");

        System.out.println(date1 + " : " + datePattern.matcher(date1).matches());
        System.out.println(date2 + " : " + datePattern.matcher(date2).matches());
        System.out.println(date3 + " : " + datePattern.matcher(date3).matches());

        // Task 2: Hexadecimal String Validation

        System.out.println("\n=== Task 2: Hexadecimal Method ===");
        
        String testHex1 = "1A3F";
        String testHex2 = "G123"; // 'G' is not valid in hex
        
        System.out.println(testHex1 + " is hex? : " + isHexadecimal(testHex1));
        System.out.println(testHex2 + " is hex? : " + isHexadecimal(testHex2));

        // Task 3: Finding Number Pairs
        
        System.out.println("\n=== Task 3: Number Pairs ===");

        String text = "wieś w Polsce położona w województwie wielkopolskim, w powiecie kolskim, w gminie Olszówka. W latach 1975-1998 miejscowość położona była w województwie konińskim";

        // Looks for a number sequence, a space or hyphen, and another number sequence
        Pattern pairPattern = Pattern.compile("\\b\\d+[ -]\\d+\\b");
        Matcher pairMatcher = pairPattern.matcher(text);
        
        int pairCount = 0;
        while (pairMatcher.find()) {
            pairCount++;
            System.out.println("Found pair: " + pairMatcher.group());
        }

        System.out.println("Total pairs found: " + pairCount);
        
        // Task 4: A.B.C.D. Pattern

        System.out.println("\n=== Task 4: Letter-Dot Pattern ===");

        String patternString = "A.B.C.D.";
        String patternString2 = "X.y.Z.w.";

        Pattern letterDotPattern = Pattern.compile("([A-Za-z]\\.){4}");
        
        System.out.println(patternString + " matches? : " + letterDotPattern.matcher(patternString).matches());
        System.out.println(patternString2 + " matches? : " + letterDotPattern.matcher(patternString2).matches());

        // Task 5: IPv4 Extraction and Hex Conversion
        
        System.out.println("\n=== Task 5: Server Log Parsing ===");

        StringBuilder logs = new StringBuilder();

        try (Scanner in = new Scanner(new FileReader("files/serverLog.txt"))) {
            while (in.hasNextLine()) {
                logs.append(in.nextLine()).append("\n");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Regex for IPv4: 1 to 3 digits separated by dots
        Pattern ipPattern = Pattern.compile("\\b(\\d{1,3})\\.(\\d{1,3})\\.(\\d{1,3})\\.(\\d{1,3})\\b");
        Matcher ipMatcher = ipPattern.matcher(logs.toString());

        int id = 1;
        while (ipMatcher.find()) {
            String hexPart1 = decToHex(ipMatcher.group(1));
            String hexPart2 = decToHex(ipMatcher.group(2));
            String hexPart3 = decToHex(ipMatcher.group(3));
            String hexPart4 = decToHex(ipMatcher.group(4));
            
            // Format: id \t hex:hex:hex:hex
            System.out.println(id++ + "\t" + hexPart1 + ":" + hexPart2 + ":" + hexPart3 + ":" + hexPart4);
        }
    }

    // Helper method for Task 2
    public static boolean isHexadecimal(String text) {
        Pattern hexPattern = Pattern.compile("[0-9A-Fa-f]+");
        return hexPattern.matcher(text).matches();
    }

    // Custom Bitwise Decimal to Hexadecimal Converter for Task 5
    private static String decToHex(String dec) {
        char[] tab = dec.toCharArray();
        int val = 0;
        
        // Convert String to Integer manually
        for (int i = 0; i < tab.length; i++) {
            val = val * 10 + (tab[i] - '0');
        }

        StringBuilder res = new StringBuilder();

        if (val == 0) {
            res.append("0");
        } else {
            // Convert Integer to Hex using Bitwise operators
            while (val > 0) {
                int tmp = val & 0b1111; // Extract last 4 bits
                val >>= 4;              // Shift right 4 bits
                // Use lowercase 'a' to match the output requirement (e.g. ab:5e)
                char hexChar = (char) ((tmp >= 10) ? (tmp - 10 + 'a') : (tmp + '0'));
                res.insert(0, hexChar);
            }
        }

        return res.toString();
    }
}