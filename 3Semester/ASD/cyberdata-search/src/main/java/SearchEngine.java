import org.javatuples.Pair;

import java.io.*;
import java.util.Scanner;

/**
 * Core search engine for the CyberData document retrieval system.
 *
 * <p>Responsibilities:
 * <ol>
 *   <li>Parse and index documents into inverted index files (one {@code .idx} file per keyword).</li>
 *   <li>Retrieve documents by exact keyword match.</li>
 *   <li>Retrieve documents containing <em>all</em> of a set of keywords.</li>
 *   <li>Rank documents by the number of matching keywords from a given list.</li>
 *   <li>Rank documents by profile convergence score using a log₁₀-weighted frequency model.</li>
 * </ol>
 * </p>
 *
 * <p><b>Constraint:</b> No Java collection classes (List, Map, Set, etc.) are used.
 * All data structures are arrays and the custom {@link MDictionary} hash table.</p>
 *
 * <p><b>Index file format</b> (one file per keyword, e.g. {@code indices/rakieta.idx}):
 * <pre>
 *   &lt;count&gt;\t&lt;documentName.txt&gt;
 *   &lt;count&gt;\t&lt;documentName.txt&gt;
 *   ...
 * </pre>
 * Each line records how many times the keyword appeared in that document.</p>
 */
public class SearchEngine {

    // -----------------------------------------------------------------------
    // Directory constants
    // -----------------------------------------------------------------------

    private static final String DIR_FILES    = "files";
    private static final String DIR_INDICES  = "indices";
    private static final String DIR_PROFILES = "profiles";

    // -----------------------------------------------------------------------
    // Tokenisation
    // -----------------------------------------------------------------------

    /**
     * Regular expression that splits text on anything that is not a letter
     * (including Polish diacritics) or a digit. Punctuation, whitespace, and
     * special characters are all treated as delimiters.
     */
    private static final String WORD_DELIMITER = "[^a-zA-Z0-9ąćęłńóśżźĄĆŁŃÓĘŚŻŹ]+";

    /** Minimum token length — single-character tokens are ignored. */
    private static final int MIN_TOKEN_LENGTH = 2;

    // -----------------------------------------------------------------------
    // File I/O helpers
    // -----------------------------------------------------------------------

    /**
     * Reads all documents in the {@code files/} directory, lemmatises every
     * token via the morphology tool, and returns a deduplicated array of
     * base-form words found across all documents.
     *
     * <p>This is used once at start-up to build the global vocabulary set.</p>
     *
     * @param directory the folder containing document files (unused parameter
     *                  kept for API compatibility — the constant {@code DIR_FILES} is used)
     * @param mt        the morphology tool for lemmatisation
     * @return deduplicated array of lemmatised words
     */
    public String[] readFiles(String directory, MorfologyTool mt) {
        File folder = new File(DIR_FILES);
        File[] fileList = folder.listFiles();
        if (fileList == null) return new String[0];

        // Temporary storage using a simple string array with manual dedup.
        // Size upper-bound: SizeConfig.MAX_WORDS unique lemmas across all docs.
        String[] vocabulary  = new String[SizeConfig.MAX_WORDS];
        int      vocabSize   = 0;

        for (File file : fileList) {
            String text = readTextFromFile(file);
            String[] tokens = text.split(WORD_DELIMITER);

            for (String token : tokens) {
                if (token.length() < MIN_TOKEN_LENGTH) continue;

                String lemma = mt.getConcept(token.toLowerCase());
                if (lemma == null || lemma.isEmpty()) continue;

                if (!containsString(vocabulary, vocabSize, lemma)) {
                    if (vocabSize < vocabulary.length) {
                        vocabulary[vocabSize++] = lemma;
                    }
                }
            }
        }
        return copyOf(vocabulary, vocabSize);
    }

    /**
     * Parses a single document file into an array of lowercase tokens.
     * No morphological analysis is applied here — lemmatisation happens
     * in the caller ({@link SearchApplication}).
     *
     * @param file the document file to parse
     * @return array of raw lowercase tokens
     */
    public String[] readFile(File file) {
        String text = readTextFromFile(file);
        String[] tokens = text.toLowerCase().split(WORD_DELIMITER);

        // Filter out tokens that are too short
        int validCount = 0;
        for (String token : tokens) {
            if (token.length() >= MIN_TOKEN_LENGTH) validCount++;
        }

        String[] result = new String[validCount];
        int idx = 0;
        for (String token : tokens) {
            if (token.length() >= MIN_TOKEN_LENGTH) {
                result[idx++] = token;
            }
        }
        return result;
    }

    /**
     * Reads and merges all keyword profile files from the {@code profiles/} directory
     * into a single deduplicated keyword array that populates the global {@link MDictionary}.
     *
     * @return merged array of all profile keywords (deduplicated)
     */
    public String[] readProfiles() {
        File folder = new File(DIR_PROFILES);
        File[] profileFiles = folder.listFiles();
        if (profileFiles == null) return new String[0];

        String[] combined = new String[0];
        for (File file : profileFiles) {
            String[] profileWords = readProfileFile(file);
            combined = merge(combined, profileWords);
        }
        return combined;
    }

    /**
     * Reads the keyword profile for a named domain (e.g. "militaria", "sport", "it").
     * The profile file must exist at {@code profiles/<profileName>.txt}.
     *
     * @param profileName the profile domain name (without extension)
     * @return array of keywords defined in that profile
     */
    public String[] readProfile(String profileName) {
        File file = new File(DIR_PROFILES + "/" + profileName + ".txt");
        return readProfileFile(file);
    }

    // -----------------------------------------------------------------------
    // Indexing
    // -----------------------------------------------------------------------

    /**
     * Writes frequency data for a single document to the inverted index.
     *
     * <p>For each (keyword, count) pair, appends one line to
     * {@code indices/<keyword>.idx} in the format:
     * <pre>count\tdocumentName.txt</pre>
     * </p>
     *
     * <p><b>Complexity:</b> O(k) where k = number of keywords that appeared
     * in this document (i.e. the length of {@code wordsWithCounts}).</p>
     *
     * @param documentFile  the document being indexed
     * @param wordsWithCounts keyword–frequency pairs from the dictionary
     */
    public void makeIndex(File documentFile, Pair<String, Integer>[] wordsWithCounts) {
        ensureDirectoryExists(DIR_INDICES);

        for (Pair<String, Integer> entry : wordsWithCounts) {
            String keyword = entry.getValue0();
            int    count   = entry.getValue1();

            File indexFile = new File(DIR_INDICES + "/" + keyword + ".idx");
            try (PrintWriter writer = new PrintWriter(new FileOutputStream(indexFile, true))) {
                // Format: <count><TAB><documentName>
                writer.println(count + "\t" + documentFile.getName());
            } catch (IOException e) {
                System.err.println("[ERROR] Failed to write index for keyword '"
                        + keyword + "': " + e.getMessage());
            }
        }
    }

    // -----------------------------------------------------------------------
    // Search operations
    // -----------------------------------------------------------------------

    /**
     * Returns the names of all documents that contain the specified keyword.
     *
     * <p>Reads the corresponding index file ({@code indices/<word>.idx}) and
     * extracts document names from each line.</p>
     *
     * @param word the keyword to search for
     * @return array of document filenames containing that keyword
     */
    public String[] getDocsContainingWord(String word) {
        File indexFile = new File(DIR_INDICES + "/" + word + ".idx");
        if (!indexFile.exists()) return new String[0];

        Pair<String, Integer>[] entries = readIndexFile(indexFile);
        String[] result = new String[entries.length];
        for (int i = 0; i < entries.length; i++) {
            result[i] = entries[i].getValue0();   // getValue0() = document name
        }
        return result;
    }

    /**
     * Returns the names of documents that contain <em>all</em> of the specified keywords.
     *
     * <p><b>Algorithm:</b>
     * For each keyword, read its index file and record every document found.
     * A document is included in the result only if it appeared in <em>every</em>
     * keyword's index, i.e. its tally equals {@code words.length}.</p>
     *
     * <p><b>Complexity:</b> O(docs × words)</p>
     *
     * @param words array of keywords that must all be present
     * @return array of document filenames containing all specified keywords
     */
    public String[] getDocsContainingWords(String[] words) {
        // docName → matchCount (how many of the requested keywords appear in it)
        Pair<String, Integer>[] docMatchCounts = new Pair[0];

        for (String word : words) {
            File indexFile = new File(DIR_INDICES + "/" + word + ".idx");
            if (!indexFile.exists()) continue;

            Pair<String, Integer>[] entries = readIndexFile(indexFile);
            for (Pair<String, Integer> entry : entries) {
                String docName = entry.getValue0();
                // Increment the match counter for this document
                int found = incrementMatchCount(docMatchCounts, docName);
                if (found == -1) {
                    // First time we see this document
                    docMatchCounts = appendPair(docMatchCounts, Pair.with(docName, 1));
                }
            }
        }

        // Keep only documents that matched every requested keyword
        int resultCount = 0;
        for (Pair<String, Integer> entry : docMatchCounts) {
            if (entry.getValue1() == words.length) resultCount++;
        }

        String[] result = new String[resultCount];
        int idx = 0;
        for (Pair<String, Integer> entry : docMatchCounts) {
            if (entry.getValue1() == words.length) {
                result[idx++] = entry.getValue0();
            }
        }
        return result;
    }

    /**
     * Returns the top {@code n} documents ranked by the number of distinct
     * keywords from {@code words} that appear in each document.
     *
     * <p><b>Algorithm:</b>
     * Build the same docName → matchCount map as {@link #getDocsContainingWords},
     * then apply counting sort (O(docs)) for descending rank order.</p>
     *
     * <p><b>Complexity:</b> O(docs × words) + O(docs) for counting sort</p>
     *
     * @param words array of keywords to match
     * @param n     maximum number of results to return
     * @return array of strings in the format {@code "<count>. <docName>"}
     */
    public String[] getDocsWithMaxMatchingWords(String[] words, int n) {
        // Build docName → distinct keyword match count
        Pair<String, Integer>[] docMatchCounts = new Pair[0];

        for (String word : words) {
            File indexFile = new File(DIR_INDICES + "/" + word + ".idx");
            if (!indexFile.exists()) continue;

            Pair<String, Integer>[] entries = readIndexFile(indexFile);
            for (Pair<String, Integer> entry : entries) {
                String docName = entry.getValue0();
                int found = incrementMatchCount(docMatchCounts, docName);
                if (found == -1) {
                    docMatchCounts = appendPair(docMatchCounts, Pair.with(docName, 1));
                }
            }
        }

        // Sort descending by match count using counting sort
        Pair<String, Integer>[] sorted = sortByCountDescending(docMatchCounts);

        // Cap n to available results
        int limit = Math.min(n, sorted.length);
        String[] result = new String[limit];
        for (int i = 0; i < limit; i++) {
            result[i] = sorted[i].getValue1() + ". " + sorted[i].getValue0();
        }
        return result;
    }

    /**
     * Returns the top {@code n} documents ranked by their convergence score
     * relative to the named keyword profile.
     *
     * <p><b>Scoring model:</b>
     * For each keyword {@code w} in the profile, and for each document {@code d}
     * in {@code w}'s index file with frequency {@code f}:
     * <pre>
     *   convergence[d] += log₁₀(f + 1)
     * </pre>
     * After summing, the raw score is normalised to a percentage:
     * <pre>
     *   score[d] = (convergence[d] / profile.length) × 100
     * </pre>
     * </p>
     *
     * <p><b>Complexity:</b> O(docs × profile.length)</p>
     *
     * @param n           maximum number of results to return
     * @param profileName domain name of the profile (e.g. "militaria")
     * @return array of (filePath, score) pairs sorted by score descending
     */
    @SuppressWarnings("unchecked")
    public Pair<String, Double>[] getDocsClosestToProfile(int n, String profileName) {
        String[] profileKeywords = readProfile(profileName);

        Pair<String, Double>[] docScores = new Pair[0];

        for (String keyword : profileKeywords) {
            File indexFile = new File(DIR_INDICES + "/" + keyword + ".idx");
            if (!indexFile.exists()) continue;

            Pair<String, Integer>[] entries = readIndexFile(indexFile);
            for (Pair<String, Integer> entry : entries) {
                String docName = entry.getValue0();
                int    freq    = entry.getValue1();

                // log₁₀(freq + 1) ensures zero occurrences contribute 0
                double contribution = Math.log10(freq + 1);
                String fullPath = DIR_FILES + "/" + docName;

                int found = incrementConvergenceScore(docScores, fullPath, contribution);
                if (found == -1) {
                    docScores = appendDoublePair(docScores, Pair.with(fullPath, contribution));
                }
            }
        }

        // Normalise to percentage
        int profileSize = profileKeywords.length;
        for (int i = 0; i < docScores.length; i++) {
            double normalised = (docScores[i].getValue1() / profileSize) * 100.0;
            // Round to one decimal place for readability
            normalised = Math.round(normalised * 10.0) / 10.0;
            docScores[i] = docScores[i].setAt1(normalised);
        }

        // Sort descending by score (insertion sort — stable, good for nearly-sorted data)
        Pair<String, Double>[] sorted = sortByScoreDescending(docScores);

        int limit = Math.min(n, sorted.length);
        return copyOfRange(sorted, 0, limit);
    }

    // -----------------------------------------------------------------------
    // Private — file reading
    // -----------------------------------------------------------------------

    /**
     * Reads the entire text content of a file into a single String.
     *
     * @param file the file to read
     * @return the file content as a String, or an empty string on error
     */
    private String readTextFromFile(File file) {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader br = new BufferedReader(
                new InputStreamReader(new FileInputStream(file), "UTF-8"))) {
            String line;
            while ((line = br.readLine()) != null) {
                sb.append(line).append(' ');
            }
        } catch (IOException e) {
            System.err.println("[ERROR] Cannot read file '" + file.getName() + "': " + e.getMessage());
        }
        return sb.toString();
    }

    /**
     * Reads a profile keyword file and returns its words as an array.
     * Each line of the file is a keyword (may contain spaces for multi-word terms).
     *
     * @param file the profile file
     * @return array of keywords (one per line)
     */
    private String[] readProfileFile(File file) {
        String[] result = new String[0];
        try (BufferedReader br = new BufferedReader(
                new InputStreamReader(new FileInputStream(file), "UTF-8"))) {
            String line;
            while ((line = br.readLine()) != null) {
                line = line.trim();
                if (!line.isEmpty()) {
                    result = appendString(result, line);
                }
            }
        } catch (IOException e) {
            System.err.println("[ERROR] Cannot read profile file '" + file.getName() + "': " + e.getMessage());
        }
        return result;
    }

    /**
     * Parses an index file into an array of (documentName, frequency) pairs.
     *
     * <p>Expected line format: {@code <frequency><TAB><documentName>}</p>
     *
     * @param file the {@code .idx} file to parse
     * @return array of (docName, frequency) pairs
     */
    @SuppressWarnings("unchecked")
    private Pair<String, Integer>[] readIndexFile(File file) {
        Pair<String, Integer>[] result = new Pair[0];
        try (Scanner scanner = new Scanner(
                new InputStreamReader(new FileInputStream(file), "UTF-8"))) {
            while (scanner.hasNextLine()) {
                String line = scanner.nextLine().trim();
                String[] parts = line.split("\t");
                if (parts.length == 2) {
                    try {
                        int    frequency = Integer.parseInt(parts[0].trim());
                        String docName   = parts[1].trim();
                        result = appendPair(result, Pair.with(docName, frequency));
                    } catch (NumberFormatException e) {
                        System.err.println("[WARN] Malformed index line in '"
                                + file.getName() + "': " + line);
                    }
                }
            }
        } catch (IOException e) {
            System.err.println("[ERROR] Cannot read index file '"
                    + file.getName() + "': " + e.getMessage());
        }
        return result;
    }

    // -----------------------------------------------------------------------
    // Private — sorting algorithms
    // -----------------------------------------------------------------------

    /**
     * Sorts an array of (docName, count) pairs in <em>descending</em> order of count
     * using <b>counting sort</b>.
     *
     * <p><b>Complexity:</b> O(n + k) where k = max count − min count.
     * In practice k ≤ number of profile keywords, so effectively O(n).</p>
     *
     * @param pairs the pairs to sort
     * @return a new array sorted descending by count
     */
    @SuppressWarnings("unchecked")
    private Pair<String, Integer>[] sortByCountDescending(Pair<String, Integer>[] pairs) {
        if (pairs.length <= 1) return pairs;

        // Find min and max counts
        int min = pairs[0].getValue1();
        int max = pairs[0].getValue1();
        for (Pair<String, Integer> p : pairs) {
            if (p.getValue1() < min) min = p.getValue1();
            if (p.getValue1() > max) max = p.getValue1();
        }

        int range = max - min + 1;
        int[] bucket = new int[range];

        // Count occurrences of each value
        for (Pair<String, Integer> p : pairs) {
            bucket[p.getValue1() - min]++;
        }

        // Accumulate counts in reverse → positions for descending output
        for (int i = range - 2; i >= 0; i--) {
            bucket[i] += bucket[i + 1];
        }

        // Build output (stable)
        Pair<String, Integer>[] output = new Pair[pairs.length];
        for (int i = 0; i < pairs.length; i++) {
            int pos = bucket[pairs[i].getValue1() - min] - 1;
            output[pos] = pairs[i];
            bucket[pairs[i].getValue1() - min]--;
        }
        return output;
    }

    /**
     * Sorts an array of (docName, score) pairs in <em>descending</em> order of score
     * using <b>insertion sort</b>.
     *
     * <p>Insertion sort is chosen here because:
     * <ul>
     *   <li>scores are floating-point (counting sort not applicable)</li>
     *   <li>the document corpus is bounded and insertion sort is cache-friendly</li>
     *   <li>O(n²) worst case, but O(n log n) on average for real-world data</li>
     * </ul>
     * </p>
     *
     * @param pairs the pairs to sort
     * @return the same array, sorted in-place, descending by score
     */
    private Pair<String, Double>[] sortByScoreDescending(Pair<String, Double>[] pairs) {
        for (int i = 1; i < pairs.length; i++) {
            Pair<String, Double> key = pairs[i];
            int j = i - 1;
            while (j >= 0 && pairs[j].getValue1() < key.getValue1()) {
                pairs[j + 1] = pairs[j];
                j--;
            }
            pairs[j + 1] = key;
        }
        return pairs;
    }

    // -----------------------------------------------------------------------
    // Private — array utilities (replacing forbidden Collection classes)
    // -----------------------------------------------------------------------

    /**
     * Merges two string arrays into one (concatenation, no deduplication).
     *
     * @param a first array
     * @param b second array
     * @return new array containing all elements of {@code a} followed by all of {@code b}
     */
    private String[] merge(String[] a, String[] b) {
        String[] result = new String[a.length + b.length];
        System.arraycopy(a, 0, result, 0, a.length);
        System.arraycopy(b, 0, result, a.length, b.length);
        return result;
    }

    /**
     * Appends a single string to an array, returning a new array of length + 1.
     *
     * @param array original array
     * @param value the string to append
     * @return new array with {@code value} at the end
     */
    private String[] appendString(String[] array, String value) {
        String[] result = new String[array.length + 1];
        System.arraycopy(array, 0, result, 0, array.length);
        result[array.length] = value;
        return result;
    }

    /**
     * Returns a copy of the first {@code length} elements of {@code array}.
     *
     * @param array  source array
     * @param length number of elements to copy
     * @return new array of the specified length
     */
    private String[] copyOf(String[] array, int length) {
        String[] result = new String[length];
        System.arraycopy(array, 0, result, 0, Math.min(array.length, length));
        return result;
    }

    /**
     * Appends a (String, Integer) pair to an array, returning a new array of length + 1.
     */
    @SuppressWarnings("unchecked")
    private Pair<String, Integer>[] appendPair(Pair<String, Integer>[] array,
                                               Pair<String, Integer> value) {
        Pair<String, Integer>[] result = new Pair[array.length + 1];
        System.arraycopy(array, 0, result, 0, array.length);
        result[array.length] = value;
        return result;
    }

    /**
     * Appends a (String, Double) pair to an array, returning a new array of length + 1.
     */
    @SuppressWarnings("unchecked")
    private Pair<String, Double>[] appendDoublePair(Pair<String, Double>[] array,
                                                    Pair<String, Double> value) {
        Pair<String, Double>[] result = new Pair[array.length + 1];
        System.arraycopy(array, 0, result, 0, array.length);
        result[array.length] = value;
        return result;
    }

    /**
     * Returns a subrange copy of a (String, Double) pair array.
     */
    @SuppressWarnings("unchecked")
    private Pair<String, Double>[] copyOfRange(Pair<String, Double>[] array, int from, int to) {
        Pair<String, Double>[] result = new Pair[to - from];
        System.arraycopy(array, from, result, 0, to - from);
        return result;
    }

    /**
     * Checks whether a string exists in the first {@code size} elements of {@code array}.
     *
     * @param array  the array to search
     * @param size   number of valid elements to consider
     * @param target the string to find
     * @return {@code true} if found
     */
    private boolean containsString(String[] array, int size, String target) {
        for (int i = 0; i < size; i++) {
            if (target.equals(array[i])) return true;
        }
        return false;
    }

    /**
     * Finds {@code docName} in the pairs array and increments its count by 1.
     *
     * @param pairs   the tracking array
     * @param docName the document to look up
     * @return the index if found, -1 if not found
     */
    private int incrementMatchCount(Pair<String, Integer>[] pairs, String docName) {
        for (int i = 0; i < pairs.length; i++) {
            if (pairs[i].getValue0().equals(docName)) {
                pairs[i] = pairs[i].setAt1(pairs[i].getValue1() + 1);
                return i;
            }
        }
        return -1;
    }

    /**
     * Finds {@code docPath} in the convergence array and adds {@code delta} to its score.
     *
     * @param pairs   the convergence tracking array
     * @param docPath the full document path to look up
     * @param delta   the score contribution to add
     * @return the index if found, -1 if not found
     */
    private int incrementConvergenceScore(Pair<String, Double>[] pairs,
                                          String docPath, double delta) {
        for (int i = 0; i < pairs.length; i++) {
            if (pairs[i].getValue0().equals(docPath)) {
                pairs[i] = pairs[i].setAt1(pairs[i].getValue1() + delta);
                return i;
            }
        }
        return -1;
    }

    /**
     * Creates the directory at the given path if it does not already exist.
     *
     * @param dirPath the directory path to create
     */
    private void ensureDirectoryExists(String dirPath) {
        File dir = new File(dirPath);
        if (!dir.exists()) {
            dir.mkdirs();
        }
    }
}
