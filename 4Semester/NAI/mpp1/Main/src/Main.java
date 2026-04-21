import java.io.*;
import java.util.*;

public class Main {

    static List<double[]> trainFeatures = new ArrayList<>();
    static List<String> trainLabels = new ArrayList<>();

    public static void main(String[] args) throws IOException {
        loadData("../iris_training.txt", trainFeatures, trainLabels);

        List<double[]> testFeatures = new ArrayList<>();
        List<String> testLabels = new ArrayList<>();
        loadData("../iris_test.txt", testFeatures, testLabels);

        System.out.println("Training samples: " + trainFeatures.size());
        System.out.println("Test samples:     " + testFeatures.size());

        Scanner scanner = new Scanner(System.in);
        System.out.print("Enter k: ");
        int k = Integer.parseInt(scanner.nextLine().trim());

        int correct = 0;
        for (int i = 0; i < testFeatures.size(); i++) {
            String predicted = classify(testFeatures.get(i), k);
            if (predicted.equals(testLabels.get(i))) correct++;
        }

        System.out.println("\n=== Test Results ===");
        System.out.println("Correctly classified: " + correct + " / " + testFeatures.size());
        System.out.printf("Accuracy: %.2f%%%n", 100.0 * correct / testFeatures.size());

        System.out.println("\nManual classification – enter feature vector or 'q' to quit:");
        while (true) {
            System.out.print("> ");
            String line = scanner.nextLine().trim();
            if (line.equalsIgnoreCase("q")) break;
            try {
                String[] parts = line.split("[\\s,;]+");
                double[] features = new double[parts.length];
                for (int i = 0; i < parts.length; i++) {
                    features[i] = Double.parseDouble(parts[i].replace(",", "."));
                }
                System.out.println("Predicted class: " + classify(features, k));
            } catch (NumberFormatException e) {
                System.out.println("Invalid input. Enter space-separated numbers.");
            }
        }
        scanner.close();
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

    static double euclideanDistance(double[] a, double[] b) {
        double sum = 0;
        for (int i = 0; i < a.length; i++) {
            double diff = a[i] - b[i];
            sum += diff * diff;
        }
        return Math.sqrt(sum);
    }

    static String classify(double[] point, int k) {
        double[] distances = new double[trainFeatures.size()];
        for (int i = 0; i < trainFeatures.size(); i++) {
            distances[i] = euclideanDistance(point, trainFeatures.get(i));
        }

        Integer[] indices = new Integer[trainFeatures.size()];
        for (int i = 0; i < indices.length; i++) indices[i] = i;
        Arrays.sort(indices, (a, b) -> Double.compare(distances[a], distances[b]));

        Map<String, Integer> votes = new HashMap<>();
        for (int i = 0; i < k; i++) {
            String label = trainLabels.get(indices[i]);
            votes.put(label, votes.getOrDefault(label, 0) + 1);
        }

        String best = null;
        int bestCount = -1;
        for (Map.Entry<String, Integer> e : votes.entrySet()) {
            if (e.getValue() > bestCount) {
                bestCount = e.getValue();
                best = e.getKey();
            }
        }
        return best;
    }
}
