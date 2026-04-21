import java.io.*;
import java.util.*;

public class Main {

    public static void main(String[] args) throws IOException {
        List<int[]> sizesList = new ArrayList<>();
        List<int[]> valsList  = new ArrayList<>();
        List<Integer> capacities = new ArrayList<>();

        parseDataFile("../knapsack.txt", sizesList, valsList, capacities);

        int numDatasets = sizesList.size();
        System.out.println("Loaded " + numDatasets + " dataset(s) from knapsack.txt.");

        Random random = new Random();
        int idx = random.nextInt(numDatasets);
        System.out.println("Randomly selected dataset: " + (idx + 1));

        int[] sizes   = sizesList.get(idx);
        int[] vals    = valsList.get(idx);
        int capacity  = capacities.get(idx);
        int n         = sizes.length;

        System.out.println("Items: " + n + ", Capacity: " + capacity);

        // ── Brute force ──────────────────────────────────────────────────────
        System.out.println("\n=== Brute Force (exhaustive search) ===");
        long totalCombinations = 1L << n;
        System.out.println("Combinations to check: " + totalCombinations);

        long startBF = System.currentTimeMillis();
        int bestVal  = 0;
        long bestMask = 0;

        for (long mask = 0; mask < totalCombinations; mask++) {
            int totalSize = 0, totalValue = 0;
            for (int i = 0; i < n; i++) {
                if ((mask & (1L << i)) != 0) {
                    totalSize  += sizes[i];
                    totalValue += vals[i];
                }
            }
            if (totalSize <= capacity && totalValue > bestVal) {
                bestVal  = totalValue;
                bestMask = mask;
            }
        }
        long timeBF = System.currentTimeMillis() - startBF;

        int bfTotalSize = 0;
        System.out.println("Items selected:");
        for (int i = 0; i < n; i++) {
            if ((bestMask & (1L << i)) != 0) {
                System.out.printf("  [item %2d, size=%2d, value=%2d]%n", i + 1, sizes[i], vals[i]);
                bfTotalSize += sizes[i];
            }
        }
        System.out.println("Total value: " + bestVal + ", Total size: " + bfTotalSize);
        System.out.println("Combinations checked: " + totalCombinations);
        System.out.println("Time: " + timeBF + " ms");

        // ── Heuristic: greedy by value/size ratio ─────────────────────────
        System.out.println("\n=== Heuristic (greedy by value/size ratio) ===");

        long startH = System.currentTimeMillis();

        Integer[] order = new Integer[n];
        for (int i = 0; i < n; i++) order[i] = i;
        Arrays.sort(order, (a, b) -> Double.compare(
                (double) vals[b] / sizes[b],
                (double) vals[a] / sizes[a]));

        int hSize = 0, hVal = 0;
        List<Integer> hItems = new ArrayList<>();
        for (int i : order) {
            if (hSize + sizes[i] <= capacity) {
                hSize += sizes[i];
                hVal  += vals[i];
                hItems.add(i);
            }
        }
        long timeH = System.currentTimeMillis() - startH;

        Collections.sort(hItems);
        System.out.println("Items selected:");
        for (int i : hItems) {
            System.out.printf("  [item %2d, size=%2d, value=%2d]%n", i + 1, sizes[i], vals[i]);
        }
        System.out.println("Total value: " + hVal + ", Total size: " + hSize);
        System.out.println("Time: " + timeH + " ms");

        // ── Comparison ───────────────────────────────────────────────────────
        System.out.println("\n=== Comparison ===");
        System.out.printf("Brute force:  value=%d, time=%d ms%n", bestVal, timeBF);
        System.out.printf("Heuristic:    value=%d, time=%d ms%n", hVal, timeH);
        if (hVal < bestVal) {
            System.out.printf("Heuristic missed %.1f%% of optimal value.%n",
                    100.0 * (bestVal - hVal) / bestVal);
        } else {
            System.out.println("Heuristic found the optimal solution.");
        }
    }

    static void parseDataFile(String path, List<int[]> sizesList, List<int[]> valsList,
                               List<Integer> capacities) throws IOException {
        BufferedReader reader = new BufferedReader(new FileReader(path));
        String line;
        int currentCapacity = 50;
        int[] currentSizes  = null;

        while ((line = reader.readLine()) != null) {
            line = line.trim();
            if (line.isEmpty()) continue;

            if (line.startsWith("length")) {
                for (String part : line.split(",")) {
                    part = part.trim();
                    if (part.startsWith("capacity")) {
                        currentCapacity = Integer.parseInt(part.replace("capacity", "").trim());
                    }
                }
            } else if (line.startsWith("sizes")) {
                currentSizes = parseIntArray(line);
            } else if (line.startsWith("vals")) {
                int[] currentVals = parseIntArray(line);
                if (currentSizes != null) {
                    sizesList.add(currentSizes);
                    valsList.add(currentVals);
                    capacities.add(currentCapacity);
                    currentSizes = null;
                }
            }
        }
        reader.close();
    }

    static int[] parseIntArray(String line) {
        int start = line.indexOf('{');
        int end   = line.indexOf('}');
        if (start == -1 || end == -1) return new int[0];
        String[] parts = line.substring(start + 1, end).split(",");
        int[] result = new int[parts.length];
        for (int i = 0; i < parts.length; i++) {
            result[i] = Integer.parseInt(parts[i].trim());
        }
        return result;
    }
}
