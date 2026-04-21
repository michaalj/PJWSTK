# MPP 5 – k-Means Clustering

## Description
Runs the k-means clustering algorithm on the Iris dataset, ignoring the class label during clustering.

## Features
- Loads data from `iris_training.txt` (decision attribute is ignored during clustering)
- Prompts for `k` at runtime
- Prints the sum of squared distances (SSQ) to centroids after every iteration
- On convergence, prints cluster compositions and entropy by species

## How to Run
1. Open `Main/` in VS Code with the Java Extension Pack installed
2. Run `Main.java` from `src/`
3. Enter `k` when prompted

## Algorithm
- **Initialisation:** k random distinct data points chosen as initial centroids (seed 42)
- **Assignment:** each point assigned to nearest centroid (squared Euclidean distance)
- **Update:** centroid = mean of assigned points; empty clusters re-seeded randomly
- **Convergence:** stops when no assignment changes
- **Entropy:** H = −Σ pᵢ log₂ pᵢ over species within each cluster
- No ML libraries used

## Example Output
```
Enter k (number of clusters): 3

Iteration 1: SSQ = 97.3251
Iteration 2: SSQ = 78.9412
Iteration 3: SSQ = 78.8510
Iteration 4: SSQ = 78.8510

=== Final Clusters ===
Cluster 1 (50 points): {Iris-setosa=50}
  Entropy (by species): 0.0000 bits
Cluster 2 (39 points): {Iris-versicolor=36, Iris-virginica=3}
  Entropy (by species): 0.3960 bits
Cluster 3 (31 points): {Iris-versicolor=14, Iris-virginica=28}
  Entropy (by species): 0.8631 bits
```
