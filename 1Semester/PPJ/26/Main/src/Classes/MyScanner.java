package Classes;

import java.io.InputStream;

public class MyScanner {

    private InputStream inputStream;

    public MyScanner(InputStream inputStream) {
        this.inputStream = inputStream;
    }

    public String readWord() {
        int val;
        StringBuilder res = new StringBuilder();
        try {
            // Read until whitespace or EOF
            while ((val = inputStream.read()) != -1) {
                if (val == ' ' || val == '\t' || val == '\r' || val == '\n' || val == '\f') {
                    // Break if we already read some characters
                    if (res.length() > 0) break; 
                } else {
                    res.append((char) val);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return res.toString();
    }

    public String readLine() {
        int val;
        StringBuilder res = new StringBuilder();
        try {
            while ((val = inputStream.read()) != -1 && val != '\r' && val != '\n') {
                res.append((char) val);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return res.toString();
    }

    public int readInteger() {
        int val;
        boolean isNegative = false;
        int res = 0;
        try {
            // Skip whitespaces before the number
            while ((val = inputStream.read()) != -1) {
                if (val == ' ' || val == '\n' || val == '\r') {
                    if (res > 0 || isNegative) 
                        // Stop if we already started reading
                        break; 
                } else if (val == '-') {
                    isNegative = true;
                } else if (val >= '0' && val <= '9') {
                    res *= 10;
                    res += (val - '0');
                } else {
                    // Stop at any other character
                    break; 
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return isNegative ? -res : res;
    }

    public int readPositiveInteger() throws Exception {
        int val = readInteger();
        if (val < 0) {
            throw new Exception("The number is not positive!");
        }
        return val;
    }
}