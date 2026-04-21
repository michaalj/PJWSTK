import java.io.*;
import java.util.*;

public class Main {

    static double[] weights;
    static double threshold;
    static final double LEARNING_RATE = 0.01;

    public static void main(String[] args) throws IOException {
        List<double[]> trainFeatures = new ArrayList<>();
        List<Integer> trainLabels = new ArrayList<>();
        loadData("../iris_training.txt", trainFeatures, trainLabels);

        List<double[]> testFeatures = new ArrayList<>();
        List<Integer> testLabels = new ArrayList<>();
        loadData("../iris_test.txt", testFeatures, testLabels);

        int numFeatures = trainFeatures.get(0).length;
        weights = new double[numFeatures];
        threshold = 0.5;
        Random random = new Random(42);
        for (int i = 0; i < numFeatures; i++) {
            weights[i] = (random.nextDouble() - 0.5) * 0.1;
        }

        System.out.println("Training perceptron (Iris-setosa vs rest) using delta rule...");
        int epochs = train(trainFeatures, trainLabels);
        System.out.println("Converged after " + epochs + " epoch(s).");

        int correct = 0;
        for (int i = 0; i < testFeatures.size(); i++) {
            if (compute(testFeatures.get(i)) == testLabels.get(i)) correct++;
        }
        System.out.println("\n=== Test Results ===");
        System.out.println("Correctly classified: " + correct + " / " + testFeatures.size());
        System.out.printf("Accuracy: %.2f%%%n", 100.0 * correct / testFeatures.size());

        Scanner scanner = new Scanner(System.in);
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
                int result = compute(features);
                System.out.println("Predicted: " + (result == 1 ? "Iris-setosa" : "not Iris-setosa"));
            } catch (NumberFormatException e) {
                System.out.println("Invalid input.");
            }
        }
        scanner.close();
    }

    static int train(List<double[]> features, List<Integer> labels) {
        int maxEpochs = 10000;
        for (int epoch = 1; epoch <= maxEpochs; epoch++) {
            boolean allCorrect = true;
            for (int i = 0; i < features.size(); i++) {
                double[] x = features.get(i);
                int d = labels.get(i);
                int y = compute(x);
                if (y != d) {
                    allCorrect = false;
                    double error = d - y;
                    for (int j = 0; j < weights.length; j++) {
                        weights[j] += LEARNING_RATE * error * x[j];
                    }
                    threshold -= LEARNING_RATE * error;
                }
            }
            if (allCorrect) return epoch;
        }
        return maxEpochs;
    }

    static void loadData(String path, List<double[]> features, List<Integer> labels) throws IOException {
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
            labels.add(parts[parts.length - 1].equals("Iris-setosa") ? 1 : 0);
        }
        reader.close();
    }

    static int compute(double[] inputs) {
        double net = -threshold;
        for (int i = 0; i < weights.length; i++) {
            net += weights[i] * inputs[i];
        }
        return net >= 0 ? 1 : 0;
    }
}
