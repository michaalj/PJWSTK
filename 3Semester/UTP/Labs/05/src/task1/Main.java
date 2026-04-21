package task1;

import java.io.File;
import java.io.FileNotFoundException;
import java.util.List;
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        String home = System.getProperty("user.home");
        Anagrams anagrams = new Anagrams(home + "/allwords.txt");

        for (List<String> wordList : anagrams.getSortedByAnQty()) {
            System.out.println(wordList);
        }
        System.out.println("************************");

        try (Scanner scanner = new Scanner(new File(home, "wordsToFind.txt"))) {
            while (scanner.hasNext()) {
                System.out.println(anagrams.getAnagramsFor(scanner.next()));
            }
        } catch (FileNotFoundException e) {
            throw new RuntimeException(e);
        }
    }
}
