import java.util.Map;
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        Huffman huffman = new Huffman();

        while (true) {
            System.out.println("Please enter the string to encode (or type 'q' to quit):");
            String text = scanner.nextLine();

            if (text.equalsIgnoreCase("q")) {
                break;
            }

            Map<Character, String> huffmanCode = huffman.buildHuffmanTree(text);
            StringBuilder encodedString = new StringBuilder();

            for (char ch : text.toCharArray()) {
                encodedString.append(huffmanCode.get(ch));
            }

            System.out.println("Huffman Codes: " + huffmanCode);
            System.out.println("Encoded String: " + encodedString.toString());
            System.out.println("Encoded Length in bits: " + encodedString.length());
        }

        scanner.close();
    }
}
