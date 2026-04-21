package Classes;

import java.io.FileReader;

public class PNWReader {

    public static final int PRIMES = 0;
    public static final int NARCISSISTIC = 1;
    public static final int WORDS = 2;

    private FileReader fileReader;
    private int type;
    private boolean alreadyShown = false;

    public PNWReader(FileReader fileReader, int type) {
        this.fileReader = fileReader;
        if (type != PRIMES && type != NARCISSISTIC && type != WORDS) {
            throw new IllegalArgumentException("Invalid type provided!");
        }
        this.type = type;
    }

    public void show() throws Exception {
        if (alreadyShown) {
            throw new IllegalStateException("The show() method has already been called!");
        }
        alreadyShown = true;

        int val;
        
        if (type == PRIMES || type == NARCISSISTIC) {
            boolean isNumber = false;
            int res = 0;

            while ((val = fileReader.read()) != -1) {
                if (val >= '0' && val <= '9') {
                    res *= 10;
                    res += (val - '0');
                    isNumber = true;
                } else if (val == ' ' || val == '\n' || val == '\r') {
                    if (isNumber) {
                        if (type == PRIMES && isPrime(res)) System.out.println(res);
                        if (type == NARCISSISTIC && isNarcissistic(res)) System.out.println(res);
                    }
                    res = 0;
                    isNumber = false;
                }
            }
            // Check the last parsed number
            if (isNumber) {
                if (type == PRIMES && isPrime(res)) System.out.println(res);
                if (type == NARCISSISTIC && isNarcissistic(res)) System.out.println(res);
            }

        } else { // type == WORDS
            boolean isWord = false;
            StringBuilder currentWord = new StringBuilder();

            while ((val = fileReader.read()) != -1) {
                if ((val < '0' || val > '9') && val != ' ' && val != '\n' && val != '\r') {
                    currentWord.append((char) val);
                    isWord = true;
                } else if (isWord) {
                    System.out.println(currentWord.toString());
                    currentWord.setLength(0); // Clear builder
                    isWord = false;
                }
            }
            if (isWord) {
                System.out.println(currentWord.toString());
            }
        }
        fileReader.close();
    }

    private boolean isPrime(int val) {
        if (val < 2) return false;
        for (int i = 2; i <= Math.sqrt(val); i++) {
            if (val % i == 0) return false;
        }
        return true;
    }

    private boolean isNarcissistic(int val) {
        int sum = 0;
        int digits = countDigits(val);
        int tmpVal = val;

        while (tmpVal > 0) {
            sum += Math.pow(tmpVal % 10, digits);
            tmpVal /= 10;
        }
        return sum == val;
    }

    private int countDigits(int val) {
        if (val == 0) return 0;
        return 1 + countDigits(val / 10);
    }
}