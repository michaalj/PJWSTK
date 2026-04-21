import java.io.*;
import java.util.*;

public class Main {

    public static void main(String[] args) throws IOException {
        List<double[]> data = new ArrayList<>();
        List<String> labels = new ArrayList<>();
        loadData("../iris_training.txt", data, labels);

        Scanner scanner = new Scanner(System.in);
        System.out.print("Enter k (number of clusters): ");
        int k = Integer.parseInt(scanner.nextLine().trim());

        int numFeatures = data.get(0).length;
        int n = data.size();

        // Initialize centroids by randomly picking k distinct data points
        Random random = new Random(42);
        double[][] centroids = new double[k][numFeatures];
        List<Integer> chosen = new ArrayList<>();
        while (chosen.size() < k) {
            int idx = random.nextInt(n);
            if (!chosen.contains(idx)) {
                chosen.add(idx);
                System.arraycopy(data.get(idx), 0, centroids[chosen.size() - 1], 0, numFeatures);
            }
        }

        int[] assignments = new int[n];
        boolean changed = true;
        int iteration = 0;

        System.out.println();
        while (changed) {
            iteration++;
            changed = false;

            for (int i = 0; i < n; i++) {
                int nearest = nearestCentroid(data.get(i), centroids, k);
                if (nearest != assignments[i]) {
                    assignments[i] = nearest;
                    changed = true;
                }
            }

            double ssq = 0;
            for (int i = 0; i < n; i++) {
                ssq += squaredDistance(data.get(i), centroids[assignments[i]]);
            }
            System.out.printf("Iteration %d: SSQ = %.4f%n", iteration, ssq);

            double[][] newCentroids = new double[k][numFeatures];
            int[] counts = new int[k];
            for (int i = 0; i < n; i++) {
                int c = assignments[i];
                counts[c]++;
                for (int j = 0; j < numFeatures; j++) {
                    newCentroids[c][j] += data.get(i)[j];
                }
            }
            for (int c = 0; c < k; c++) {
                if (counts[c] > 0) {
                    for (int j = 0; j < numFeatures; j++) {
                        newCentroids[c][j] /= counts[c];
                    }
                } else {
                    // Reinitialize empty centroid to a random data point
                    System.arraycopy(data.get(random.nextInt(n)), 0, newCentroids[c], 0, numFeatures);
                }
            }
            centroids = newCentroids;
        }

        System.out.println("\n=== Final Clusters ===");
        for (int c = 0; c < k; c++) {
            Map<String, Integer> labelCounts = new TreeMap<>();
            int total = 0;
            for (int i = 0; i < n; i++) {
                if (assignments[i] == c) {
                    total++;
                    labelCounts.merge(labels.get(i), 1, Integer::sum);
                }
            }
            System.out.printf("Cluster %d (%d points): %s%n", c + 1, total, labelCounts);
            System.out.printf("  Entropy (by species): %.4f bits%n", computeEntropy(labelCounts, total));
        }
        scanner.close();
    }

    static int nearestCentroid(double[] point, double[][] centroids, int k) {
        int nearest = 0;
        double minDist = squaredDistance(point, centroids[0]);
        for (int i = 1; i < k; i++) {
            double dist = squaredDistance(point, centroids[i]);
            if (dist < minDist) {
                minDist = dist;
                nearest = i;
            }
        }
        return nearest;
    }

    static double squaredDistance(double[] a, double[] b) {
        double sum = 0;
        for (int i = 0; i < a.length; i++) {
            double diff = a[i] - b[i];
            sum += diff * diff;
        }
        return sum;
    }

    static double computeEntropy(Map<String, Integer> counts, int total) {
        double entropy = 0;
        for (int count : counts.values()) {
            if (count > 0) {
                double p = (double) count / total;
                entropy -= p * Math.log(p) / Math.log(2);
            }
        }
        return entropy;
    }

    static void loadData(String path, List<double[]> features, List<String> labels) throws IOException {
        BufferedReader reader = new BufferedReader(new FileReader(path));
        String line;
        while ((line = reader.readLine()) != null) {
            line = line.trim();
            if (line.isEmpty()) continue;
            String[] parts = line.split("\\s+");
            double[] feats = new double[parts.length - 1];
            for (int i = 0; i < parts.length - 1; i++) {
                feats[i] = Double.parseDouble(parts[i].replace(",", "."));
            }
            features.add(feats);
            labels.add(parts[parts.length - 1]);
        }
        reader.close();
    }
}
