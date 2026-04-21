import java.io.File;
import java.io.FileInputStream;
import java.io.PrintWriter;
import java.util.Scanner;

public class Main {

    public static void main(String[] args) {

        File dir = new File("files");
        if (!dir.exists()) {
            dir.mkdirs();
        }

        try (PrintWriter pw1 = new PrintWriter("files/file.txt");
             PrintWriter pw2 = new PrintWriter("files/task1.txt")) {
            pw1.print("Hello World! This is a test file for Task 1.");
            pw2.print("10 20 30 40 50");
        } catch (Exception e) {
            System.out.println("Could not create test files.");
        }

        // Task 1: Reading File Byte by Byte

        System.out.println("=== Task 1: File Content ===");
        try {
            FileInputStream fis = new FileInputStream("files/file.txt");
            int val;
            
            System.out.print("File content: ");
            while ((val = fis.read()) != -1) {
                System.out.print((char) val);
            }
            fis.close();
            System.out.println();
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Task 2: Summing Numbers from File

        System.out.println("\n=== Task 2: Summing Numbers ===");
        try {
            FileInputStream fis = new FileInputStream("files/task1.txt");
            int val;
            int sum = 0;
            int currentValue = 0;
            boolean inNumber = false;

            while ((val = fis.read()) != -1) {
                if (val >= '0' && val <= '9') {
                    currentValue = currentValue * 10 + (val - '0');
                    inNumber = true;
                } else {
                    if (inNumber) {
                        sum += currentValue;
                        currentValue = 0;
                        inNumber = false;
                    }
                }
            }
            if (inNumber) {
                sum += currentValue;
            }
            fis.close();

            System.out.println("Total sum of numbers in task1.txt: " + sum);
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        // Task 3: Generating Sorted Files

        System.out.println("\n=== Task 3: Generating Files ===");
        Scanner scanner = new Scanner(System.in);
        System.out.print("How many files do you want to create? ");
        int fileCount = scanner.nextInt();

        for (int i = 1; i <= fileCount; i++) {
            try {
                PrintWriter pw = new PrintWriter("files/inputData" + i + ".txt");
                int[] arr = new int[10];
                
                for (int j = 0; j < 10; j++) {
                    arr[j] = (int) (Math.random() * 10001);
                }

                // Bubble Sort
                for (int j = 0; j < 9; j++) {
                    for (int k = 0; k < 9 - j; k++) {
                        if (arr[k] > arr[k + 1]) {
                            int tmp = arr[k];
                            arr[k] = arr[k + 1];
                            arr[k + 1] = tmp;
                        }
                    }
                }

                // Writing to file
                for (int j = 0; j < 10; j++) {
                    pw.println(arr[j]);
                }
                pw.close();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }
        System.out.println(fileCount + " files successfully generated and sorted inside the 'files' directory.");

        // Task 4: K-Way Merge of Sorted Files

        System.out.println("\n=== Task 4: K-Way File Merge ===");
        int[] currentValues = new int[fileCount];
        Scanner[] fileScanners = new Scanner[fileCount];

        try {
            PrintWriter pw = new PrintWriter("files/result.txt");

            for (int i = 0; i < fileCount; i++) {
                fileScanners[i] = new Scanner(new File("files/inputData" + (i + 1) + ".txt"));
                currentValues[i] = fileScanners[i].nextInt();
            }

            for (int i = 0; i < fileCount * 10; i++) {
                int min = currentValues[0];
                int minIndex = 0;

                for (int j = 1; j < currentValues.length; j++) {
                    if (currentValues[j] != 100000 && min > currentValues[j]) {
                        min = currentValues[j];
                        minIndex = j;
                    }
                }

                pw.println(min);

                if (fileScanners[minIndex].hasNext()) {
                    currentValues[minIndex] = fileScanners[minIndex].nextInt();
                } else {
                    currentValues[minIndex] = 100000; 
                }
            }
            
            for (Scanner s : fileScanners) {
                if (s != null) s.close();
            }
            pw.close();
            
            System.out.println("Files successfully merged into 'files/result.txt'.");
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        // Task 5: Bitwise Numeral System Conversion

        System.out.println("\n=== Task 5: Bitwise Conversion ===");
        System.out.print("Enter an integer to convert: ");
        int val = scanner.nextInt();

        String bin = "";
        String quad = "";
        String oct = "";
        String hex = "";

        // Binary: 1 bit per digit
        for (int i = 31; i >= 0; i--) {
            bin += (val >> i) & 1;
        }

        // Quaternary: 2 bits per digit
        for (int i = 15; i >= 0; i--) {
            quad += (val >> (i * 2)) & 0b11;
        }

        // Octal: 3 bits per digit
        for (int i = 10; i >= 0; i--) {
            oct += (val >> (i * 3)) & 0b111;
        }

        // Hexadecimal: 4 bits per digit
        for (int i = 7; i >= 0; i--) {
            int tmp = (val >> (i * 4)) & 0b1111;
            hex += (tmp < 10) ? tmp : (char) ('A' + (tmp - 10)) + "";
        }

        System.out.println("bin\t" + bin);
        System.out.println("quad\t" + quad);
        System.out.println("oct\t" + oct);
        System.out.println("hex\t" + hex);

        scanner.close();
    }
}