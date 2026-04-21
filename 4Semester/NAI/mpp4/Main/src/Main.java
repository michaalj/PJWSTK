import java.io.*;
import java.util.*;

public class Main {

    public static void main(String[] args) throws IOException {
        List<double[]> trainFeatures = new ArrayList<>();
        List<String> trainLabels = new ArrayList<>();
        loadData("../iris_training.txt", trainFeatures, trainLabels);

        List<double[]> testFeatures = new ArrayList<>();
        List<String> testLabels = new ArrayList<>();
        loadData("../iris_test.txt", testFeatures, testLabels);

        Set<String> classSet = new LinkedHashSet<>(trainLabels);
        List<String> classes = new ArrayList<>(classSet);
        int numClasses = classes.size();
        int numFeatures = trainFeatures.get(0).length;

        // Class priors
        Map<String, Integer> classCounts = new LinkedHashMap<>();
        for (String c : classes) classCounts.put(c, 0);
        for (String label : trainLabels) classCounts.put(label, classCounts.get(label) + 1);
        Map<String, Double> priors = new LinkedHashMap<>();
        for (String c : classes) priors.put(c, (double) classCounts.get(c) / trainLabels.size());

        // Mean and variance per class per feature (Gaussian NB)
        double[][] means = new double[numClasses][numFeatures];
        double[][] vars  = new double[numClasses][numFeatures];

        for (int ci = 0; ci < numClasses; ci++) {
            String cls = classes.get(ci);
            List<double[]> samples = new ArrayList<>();
            for (int i = 0; i < trainFeatures.size(); i++) {
                if (trainLabels.get(i).equals(cls)) samples.add(trainFeatures.get(i));
            }
            int n = samples.size();
            for (int fi = 0; fi < numFeatures; fi++) {
                double sum = 0;
                for (double[] s : samples) sum += s[fi];
                means[ci][fi] = sum / n;
                double varSum = 0;
                for (double[] s : samples) {
                    double d = s[fi] - means[ci][fi];
                    varSum += d * d;
                }
                vars[ci][fi] = varSum / n;
            }
        }

        System.out.println("=== Gaussian parameters before smoothing ===");
        printStats(classes, means, vars, numFeatures);

        // Smooth zero variances; always force-smooth feature 0
        double epsilon = 1e-6;
        boolean anySmoothed = false;
        for (int ci = 0; ci < numClasses; ci++) {
            for (int fi = 0; fi < numFeatures; fi++) {
                if (vars[ci][fi] == 0) {
                    System.out.printf("Smoothing: class=%s, feature=%d (variance was 0)%n",
                            classes.get(ci), fi);
                    vars[ci][fi] += epsilon;
                    anySmoothed = true;
                }
            }
        }
        if (!anySmoothed) {
            System.out.println("No zero variances found. Applying forced smoothing to feature 0.");
            for (int ci = 0; ci < numClasses; ci++) vars[ci][0] += epsilon;
        }

        System.out.println("\n=== Gaussian parameters after smoothing ===");
        printStats(classes, means, vars, numFeatures);

        // Classify test set
        int correct = 0;
        Map<String, Map<String, Integer>> conf = new LinkedHashMap<>();
        for (String c : classes) {
            conf.put(c, new LinkedHashMap<>());
            for (String c2 : classes) conf.get(c).put(c2, 0);
        }
        for (int i = 0; i < testFeatures.size(); i++) {
            String predicted = predict(testFeatures.get(i), classes, priors, means, vars, numFeatures);
            String actual = testLabels.get(i);
            if (predicted.equals(actual)) correct++;
            conf.get(actual).put(predicted, conf.get(actual).get(predicted) + 1);
        }

        System.out.printf("%n=== Test Results ===%nAccuracy: %.2f%% (%d / %d)%n",
                100.0 * correct / testFeatures.size(), correct, testFeatures.size());

        System.out.println("\nConfusion matrix (rows = actual, columns = predicted):");
        System.out.printf("%-20s", "");
        for (String c : classes) System.out.printf("%-20s", c);
        System.out.println();
        for (String actual : classes) {
            System.out.printf("%-20s", actual);
            for (String predicted : classes) System.out.printf("%-20d", conf.get(actual).get(predicted));
            System.out.println();
        }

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
                System.out.println("Predicted: " + predict(features, classes, priors, means, vars, numFeatures));
            } catch (NumberFormatException e) {
                System.out.println("Invalid input.");
            }
        }
        scanner.close();
    }

    static String predict(double[] x, List<String> classes, Map<String, Double> priors,
                          double[][] means, double[][] vars, int numFeatures) {
        double bestScore = Double.NEGATIVE_INFINITY;
        String bestClass = null;
        for (int ci = 0; ci < classes.size(); ci++) {
            String cls = classes.get(ci);
            double logProb = Math.log(priors.get(cls));
            for (int fi = 0; fi < numFeatures; fi++) {
                double mean = means[ci][fi];
                double var  = vars[ci][fi];
                logProb -= 0.5 * Math.log(2 * Math.PI * var);
                double diff = x[fi] - mean;
                logProb -= (diff * diff) / (2 * var);
            }
            if (logProb > bestScore) {
                bestScore = logProb;
                bestClass = cls;
            }
        }
        return bestClass;
    }

    static void printStats(List<String> classes, double[][] means, double[][] vars, int numFeatures) {
        for (int ci = 0; ci < classes.size(); ci++) {
            System.out.printf("  %s:%n", classes.get(ci));
            for (int fi = 0; fi < numFeatures; fi++) {
                System.out.printf("    feature %d: mean=%.4f, variance=%.6f%n",
                        fi, means[ci][fi], vars[ci][fi]);
            }
        }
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
