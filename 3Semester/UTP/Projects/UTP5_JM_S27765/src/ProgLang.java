import java.io.*;
import java.util.*;
import java.util.function.Predicate;

public class ProgLang {

    private final Map<String, Set<String>> langsMap = new LinkedHashMap<>();
    private final Map<String, Set<String>> progsMap = new LinkedHashMap<>();

    public ProgLang(String filePath) {
        loadFile(filePath);
    }

    private void loadFile(String filePath) {
        try (Scanner scanner = new Scanner(new File(filePath))) {
            while (scanner.hasNextLine()) {
                String[] parts = scanner.nextLine().split("\t");
                String language = parts[0];
                Set<String> programmers = langsMap.computeIfAbsent(language, k -> new LinkedHashSet<>());
                for (int i = 1; i < parts.length; i++) {
                    String name = parts[i].trim();
                    if (!name.isEmpty()) {
                        programmers.add(name);
                        progsMap.computeIfAbsent(name, k -> new LinkedHashSet<>()).add(language);
                    }
                }
            }
        } catch (FileNotFoundException e) {
            throw new RuntimeException(e);
        }
    }

    public Map<String, Set<String>> getLangsMap() {
        return langsMap;
    }

    public Map<String, Set<String>> getProgsMap() {
        return progsMap;
    }

    public Map<String, Set<String>> getLangsMapSortedByNumOfProgs() {
        return sorted(langsMap, (e1, e2) -> {
            int diff = e2.getValue().size() - e1.getValue().size();
            return diff != 0 ? diff : e1.getKey().compareTo(e2.getKey());
        });
    }

    public Map<String, Set<String>> getProgsMapSortedByNumOfLangs() {
        return sorted(progsMap, (e1, e2) -> {
            int diff = e2.getValue().size() - e1.getValue().size();
            return diff != 0 ? diff : e1.getKey().compareTo(e2.getKey());
        });
    }

    public Map<String, Set<String>> getProgsMapForNumOfLangsGreaterThan(int n) {
        return filtered(progsMap, entry -> entry.getValue().size() > n);
    }

    public <K, V> Map<K, V> sorted(Map<K, V> map, Comparator<Map.Entry<K, V>> comparator) {
        LinkedHashMap<K, V> result = new LinkedHashMap<>();
        map.entrySet().stream()
                .sorted(comparator)
                .forEach(entry -> result.put(entry.getKey(), entry.getValue()));
        return result;
    }

    public <K, V> Map<K, V> filtered(Map<K, V> map, Predicate<Map.Entry<K, V>> predicate) {
        LinkedHashMap<K, V> result = new LinkedHashMap<>();
        map.entrySet().stream()
                .filter(predicate)
                .forEach(entry -> result.put(entry.getKey(), entry.getValue()));
        return result;
    }
}
