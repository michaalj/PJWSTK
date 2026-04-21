import java.io.*;
import java.util.*;

public class Main {

    static final int ALPHABET_SIZE = 26;
    static List<String> languages = new ArrayList<>();
    static double[][] weights; // [numLanguages][ALPHABET_SIZE + 1], last element is bias

    static final double LEARNING_RATE = 0.01;

    public static void main(String[] args) throws IOException {
        String trainingDir = "TrainingFiles";
        String testDir = "TestFiles";

        File trainRoot = new File(trainingDir);
        File[] langDirs = trainRoot.listFiles(File::isDirectory);
        if (langDirs == null || langDirs.length == 0) {
            System.out.println("No language directories found in " + trainingDir);
            return;
        }
        Arrays.sort(langDirs, Comparator.comparing(File::getName));
        for (File d : langDirs) languages.add(d.getName());

        int K = languages.size();
        System.out.println("Languages detected: " + languages);

        List<double[]> trainVectors = new ArrayList<>();
        List<Integer> trainLabels = new ArrayList<>();
        for (int i = 0; i < K; i++) {
            File[] files = new File(trainingDir + "/" + languages.get(i))
                    .listFiles(f -> f.getName().endsWith(".txt"));
            if (files == null) continue;
            Arrays.sort(files, Comparator.comparing(File::getName));
            for (File f : files) {
                trainVectors.add(fileToVector(f));
                trainLabels.add(i);
            }
        }

        List<double[]> testVectors = new ArrayList<>();
        List<Integer> testLabels = new ArrayList<>();
        for (int i = 0; i < K; i++) {
            File[] files = new File(testDir + "/" + languages.get(i))
                    .listFiles(f -> f.getName().endsWith(".txt"));
            if (files == null) continue;
            Arrays.sort(files, Comparator.comparing(File::getName));
            for (File f : files) {
                testVectors.add(fileToVector(f));
                testLabels.add(i);
            }
        }

        System.out.println("Training samples: " + trainVectors.size());
        System.out.println("Test samples:     " + testVectors.size());

        weights = new double[K][ALPHABET_SIZE + 1];
        Random random = new Random(42);
        for (int i = 0; i < K; i++) {
            for (int j = 0; j <= ALPHABET_SIZE; j++) {
                weights[i][j] = (random.nextDouble() - 0.5) * 0.1;
            }
        }

        System.out.println("Training...");
        int epochs = train(trainVectors, trainLabels, K);
        System.out.println("Training completed after " + epochs + " epoch(s).");

        int correct = 0;
        for (int i = 0; i < testVectors.size(); i++) {
            if (classify(testVectors.get(i), K) == testLabels.get(i)) correct++;
        }
        System.out.println("\n=== Test Results ===");
        System.out.println("Correctly classified: " + correct + " / " + testVectors.size());
        System.out.printf("Accuracy: %.2f%%%n", 100.0 * correct / testVectors.size());

        Scanner scanner = new Scanner(System.in);
        System.out.println("\nInteractive mode – paste text and press Enter, or type 'q' to quit:");
        while (true) {
            System.out.print("> ");
            String line = scanner.nextLine().trim();
            if (line.equalsIgnoreCase("q")) break;
            if (line.isEmpty()) continue;
            double[] vec = textToVector(line);
            int predicted = classify(vec, K);
            System.out.println("Detected language: " + languages.get(predicted));
        }
        scanner.close();
    }

    static double[] fileToVector(File file) throws IOException {
        StringBuilder sb = new StringBuilder();
        BufferedReader reader = new BufferedReader(new FileReader(file));
        String line;
        while ((line = reader.readLine()) != null) sb.append(line).append(' ');
        reader.close();
        return textToVector(sb.toString());
    }

    static double[] textToVector(String text) {
        int[] counts = new int[ALPHABET_SIZE];
        int total = 0;
        for (char c : text.toLowerCase().toCharArray()) {
            if (c >= 'a' && c <= 'z') {
                counts[c - 'a']++;
                total++;
            }
        }
        double[] vec = new double[ALPHABET_SIZE];
        for (int i = 0; i < ALPHABET_SIZE; i++) {
            vec[i] = total > 0 ? (double) counts[i] / total : 0.0;
        }
        return vec;
    }

    static int train(List<double[]> vectors, List<Integer> labels, int K) {
        int maxEpochs = 10000;
        for (int epoch = 1; epoch <= maxEpochs; epoch++) {
            boolean allCorrect = true;
            for (int s = 0; s < vectors.size(); s++) {
                double[] x = vectors.get(s);
                int trueLabel = labels.get(s);
                for (int i = 0; i < K; i++) {
                    int desired = (i == trueLabel) ? 1 : 0;
                    int output = computePerceptron(i, x);
                    if (output != desired) {
                        allCorrect = false;
                        double error = desired - output;
                        for (int j = 0; j < ALPHABET_SIZE; j++) {
                            weights[i][j] += LEARNING_RATE * error * x[j];
                        }
                        weights[i][ALPHABET_SIZE] += LEARNING_RATE * error;
                    }
                }
            }
            if (allCorrect) return epoch;
        }
        return maxEpochs;
    }

    static int computePerceptron(int lang, double[] x) {
        double net = weights[lang][ALPHABET_SIZE];
        for (int j = 0; j < ALPHABET_SIZE; j++) {
            net += weights[lang][j] * x[j];
        }
        return net >= 0 ? 1 : 0;
    }

    static int classify(double[] x, int K) {
        double bestNet = Double.NEGATIVE_INFINITY;
        int best = 0;
        for (int i = 0; i < K; i++) {
            double net = weights[i][ALPHABET_SIZE];
            for (int j = 0; j < ALPHABET_SIZE; j++) {
                net += weights[i][j] * x[j];
            }
            if (net > bestNet) {
                bestNet = net;
                best = i;
            }
        }
        return best;
    }
}
