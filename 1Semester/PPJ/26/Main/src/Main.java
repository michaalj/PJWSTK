import Classes.*;
import java.io.File;
import java.io.FileOutputStream;
import java.io.FileReader;
import java.io.InputStream;
import java.io.PrintWriter;

public class Main {

    public static void main(String[] args) {

        File dir = new File("files");
        if (!dir.exists()) dir.mkdirs();

        try (PrintWriter pw1 = new PrintWriter("files/input.txt");
             PrintWriter pw2 = new PrintWriter("files/input5.txt")) {
            // Primes: 7, 11, 13. Narcissistic: 153, 370. Words: Apple, Banana
            pw1.print("7 153 Apple 11 370 Banana 13");
            // 31-bit binary representation of 1,431,655,765
            pw2.print("1010101010101010101010101010101");
        } catch (Exception e) {
            System.out.println("Could not create test files.");
        }

        // Task 1 & 2: System.in reading

        System.out.println("=== Task 1 & 2: Standard InputStream ===");
        System.out.println("Please type a few characters and press ENTER:");
        
        InputStream inputStream = System.in;
        try {
            // Task 1: Read single byte
            int firstVal = inputStream.read();
            System.out.println("First byte read: " + (char)firstVal + " (Code: " + firstVal + ")");
            
            // Task 2: Read remaining available bytes in buffer
            while (inputStream.available() > 0) {
                int val = inputStream.read();
                if (val != '\n' && val != '\r') { // Ignore new lines
                    System.out.println((char)val + " - " + val);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Task 3: MyScanner (Custom Input Wrapper)

        System.out.println("\n=== Task 3: MyScanner ===");
        MyScanner myScanner = new MyScanner(System.in);

        System.out.println("Type a word and press ENTER:");
        System.out.println("Read Word: " + myScanner.readWord());

        try { while(System.in.available() > 0) System.in.read(); } catch (Exception e) {}

        System.out.println("Type a full line and press ENTER:");
        System.out.println("Read Line: " + myScanner.readLine());

        System.out.println("Type a negative integer and press ENTER:");
        System.out.println("Read Integer: " + myScanner.readInteger());

        try { while(System.in.available() > 0) System.in.read(); } catch (Exception e) {}

        System.out.println("Type a positive integer and press ENTER:");
        try {
            System.out.println("Read Positive Integer: " + myScanner.readPositiveInteger());
        } catch (Exception e) {
            System.out.println("Exception caught: " + e.getMessage());
        }

        // Task 4: Custom Object Parsing (PNWReader)

        System.out.println("\n=== Task 4: PNWReader ===");
        try {
            System.out.println("--- Primes ---");
            PNWReader reader1 = new PNWReader(new FileReader("files/input.txt"), PNWReader.PRIMES);
            reader1.show();
            
            System.out.println("--- Narcissistic ---");
            PNWReader reader2 = new PNWReader(new FileReader("files/input.txt"), PNWReader.NARCISSISTIC);
            reader2.show();
            
            System.out.println("--- Words ---");
            PNWReader reader3 = new PNWReader(new FileReader("files/input.txt"), PNWReader.WORDS);
            reader3.show();
            
            System.out.println("--- Testing Exception on second call ---");
            reader3.show(); 
        } catch (Exception e) {
            System.err.println("Exception caught: " + e.getMessage());
        }

        // Task 5: Bitwise Operations & Byte Streams

        System.out.println("\n=== Task 5: Binary String to Bytes ===");
        int res = 0;

        try (FileReader fileReader = new FileReader("files/input5.txt")) {
            int val;
            while ((val = fileReader.read()) != -1) {
                // Shift existing bits left, and append the current bit (0 or 1)
                res = (res << 1) | (val - '0');
            }
            System.out.println("Successfully converted 31 binary characters into Integer: " + res);
        } catch (Exception e) {
            e.printStackTrace();
        }

        try (FileOutputStream fos = new FileOutputStream("files/output.txt")) {
            int tempRes = res;
            // Write integer to file as raw bytes
            while (tempRes > 0) {
                fos.write(tempRes & 0b1111_1111); // Extract the last 8 bits
                tempRes >>= 8;                    // Shift 8 bits right
            }
            System.out.println("Integer written to 'files/output.txt'.");
            System.out.println("Result: Text file compressed to Binary file.");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}