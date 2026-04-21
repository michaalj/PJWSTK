package task1;

import java.io.File;
import java.io.FileNotFoundException;
import java.util.*;
import java.util.stream.Collectors;

public class Anagrams {
    private final Map<String, List<String>> anagramsMap = new HashMap<>();

    public Anagrams(String filePath) {
        loadFromFile(filePath);
    }

    private void loadFromFile(String filePath) {
        try (Scanner scanner = new Scanner(new File(filePath))) {
            while (scanner.hasNext()) {
                String word = scanner.next();
                anagramsMap.computeIfAbsent(getKey(word), k -> new ArrayList<>()).add(word);
            }
        } catch (FileNotFoundException e) {
            throw new RuntimeException(e);
        }
        anagramsMap.values().forEach(Collections::sort);
    }

    private String getKey(String word) {
        char[] chars = word.toCharArray();
        Arrays.sort(chars);
        return new String(chars);
    }

    public List<List<String>> getSortedByAnQty() {
        return anagramsMap.values().stream()
            .sorted(Comparator.<List<String>>comparingInt(List::size).reversed()
                .thenComparing(l -> l.get(0)))
            .collect(Collectors.toList());
    }

    public String getAnagramsFor(String word) {
        String key = getKey(word);
        List<String> group = anagramsMap.get(key);
        if (group == null || !group.contains(word)) {
            return word + ": null";
        }
        List<String> anagrams = group.stream()
            .filter(w -> !w.equals(word))
            .collect(Collectors.toList());
        return word + ": " + anagrams;
    }
}
