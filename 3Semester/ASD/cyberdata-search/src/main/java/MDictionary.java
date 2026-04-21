import org.javatuples.Pair;

/**
 * A custom hash-map based dictionary for storing keyword profiles and counting
 * their occurrences within a document.
 *
 * <p>This class implements an open-addressing hash table with linear probing.
 * It replaces the naive O(n) linear-scan array from the original implementation
 * with an O(1) average-case lookup and insert.</p>
 *
 * <p><b>Constraint:</b> No external collection classes (List, Map, Set, etc.) are used.
 * All data structures are implemented from scratch.</p>
 *
 * <p><b>Design:</b>
 * <ul>
 *   <li>{@code keys[i]}   — the keyword stored at bucket {@code i}</li>
 *   <li>{@code counts[i]} — the occurrence count for that keyword</li>
 *   <li>{@code occupied[i]} — whether bucket {@code i} is in use</li>
 * </ul>
 * </p>
 */
public class MDictionary {

    // -----------------------------------------------------------------------
    // Internal hash-table storage (open addressing, linear probing)
    // -----------------------------------------------------------------------

    private final String[]  keys;
    private final int[]     counts;
    private final boolean[] occupied;
    private final int       capacity;

    /** Number of unique keywords currently stored in the dictionary. */
    private int size;

    // -----------------------------------------------------------------------
    // Constructors
    // -----------------------------------------------------------------------

    /**
     * Creates a dictionary with the default capacity defined in {@link SizeConfig}.
     */
    public MDictionary() {
        this(SizeConfig.HASH_TABLE_SIZE);
    }

    /**
     * Creates a dictionary with the specified capacity.
     *
     * @param capacity number of hash-table buckets (should be prime for best distribution)
     */
    public MDictionary(int capacity) {
        this.capacity = capacity;
        this.keys     = new String[capacity];
        this.counts   = new int[capacity];
        this.occupied = new boolean[capacity];
        this.size     = 0;
    }

    // -----------------------------------------------------------------------
    // Public API  (names kept as required by SearchApplication contract)
    // -----------------------------------------------------------------------

    /**
     * Clears the dictionary and releases all stored data.
     * Useful before re-loading a new document's keyword frequency set.
     */
    public void Empty() {
        for (int i = 0; i < capacity; i++) {
            keys[i]     = null;
            counts[i]   = 0;
            occupied[i] = false;
        }
        size = 0;
    }

    /**
     * Resets occurrence counts to zero (retains the keyword set).
     * Call this between documents to reuse the same keyword dictionary.
     */
    public void Reset() {
        for (int i = 0; i < capacity; i++) {
            counts[i] = 0;
        }
    }

    /**
     * Adds a keyword to the dictionary with an initial count of zero.
     * If the keyword already exists, this is a no-op.
     *
     * @param word the keyword to register
     * @return the computed hash bucket index, or -1 if the table is full
     */
    public int Add(String word) {
        if (word == null || word.isEmpty()) return -1;
        int bucket = findBucket(word);
        if (bucket == -1) return -1;          // table full

        if (!occupied[bucket]) {
            keys[bucket]     = word;
            counts[bucket]   = 0;
            occupied[bucket] = true;
            size++;
        }
        return bucket;
    }

    /**
     * Looks up the word in the dictionary and, if found, increments its count by 1.
     * If the word is not a registered keyword, nothing happens.
     *
     * <p>This is the primary method called during document indexing.</p>
     *
     * @param word the word (lemma) to look up
     * @return the bucket index if found, -1 otherwise
     */
    public int Find(String word) {
        if (word == null || word.isEmpty()) return -1;
        int bucket = findBucket(word);
        if (bucket == -1 || !occupied[bucket]) return -1;

        counts[bucket]++;
        return bucket;
    }

    /**
     * Looks up the word and increments its count by {@code n}.
     * If the word is not present, it is added with count {@code n}.
     *
     * @param word the keyword
     * @param n    the amount to add
     * @return the new total count for this word
     */
    public int FindAndAdd(String word, int n) {
        if (word == null || word.isEmpty()) return -1;
        int bucket = findBucket(word);
        if (bucket == -1) return -1;

        if (occupied[bucket]) {
            counts[bucket] += n;
        } else {
            keys[bucket]     = word;
            counts[bucket]   = n;
            occupied[bucket] = true;
            size++;
        }
        return counts[bucket];
    }

    /**
     * Returns all registered keywords (regardless of count).
     *
     * @return array of keyword strings
     */
    public String[] getWords() {
        String[] result = new String[size];
        int idx = 0;
        for (int i = 0; i < capacity; i++) {
            if (occupied[i]) {
                result[idx++] = keys[i];
            }
        }
        return result;
    }

    /**
     * Returns only those keywords that appeared at least once in the current document
     * (i.e. whose count &gt; 0 after a {@link #Find} pass).
     *
     * @return array of keywords with positive occurrence counts
     */
    public String[] getAppearedWords() {
        int matchCount = countOccurred();
        String[] result = new String[matchCount];
        int idx = 0;
        for (int i = 0; i < capacity; i++) {
            if (occupied[i] && counts[i] > 0) {
                result[idx++] = keys[i];
            }
        }
        return result;
    }

    /**
     * Returns keyword–count pairs for all keywords that appeared at least once.
     * Used by {@link SearchEngine#makeIndex} to write the inverted index files.
     *
     * @return array of (keyword, occurrenceCount) pairs
     */
    @SuppressWarnings("unchecked")
    public Pair<String, Integer>[] getAppearedWordsWithCount() {
        int matchCount = countOccurred();
        Pair<String, Integer>[] result = new Pair[matchCount];
        int idx = 0;
        for (int i = 0; i < capacity; i++) {
            if (occupied[i] && counts[i] > 0) {
                result[idx++] = Pair.with(keys[i], counts[i]);
            }
        }
        return result;
    }

    // -----------------------------------------------------------------------
    // Private helpers
    // -----------------------------------------------------------------------

    /**
     * Computes the primary hash bucket for a word using Java's built-in
     * {@code hashCode()} modulo the table capacity.
     *
     * @param word the word to hash
     * @return a bucket index in [0, capacity)
     */
    private int primaryHash(String word) {
        return Math.abs(word.hashCode()) % capacity;
    }

    /**
     * Finds the bucket for {@code word} using linear probing.
     * Returns the existing bucket if the word is already present,
     * or the first empty bucket if it is not.
     * Returns -1 if the table is full.
     *
     * @param word keyword to locate or insert
     * @return bucket index, or -1 if the table is full
     */
    private int findBucket(String word) {
        int start = primaryHash(word);
        int probe = start;

        for (int step = 0; step < capacity; step++) {
            if (!occupied[probe]) {
                return probe;                       // empty slot → insert here
            }
            if (keys[probe].equals(word)) {
                return probe;                       // found existing entry
            }
            probe = (probe + 1) % capacity;        // linear probing
        }
        return -1;                                  // table is full
    }

    /**
     * Counts how many keywords have a positive occurrence count.
     *
     * @return the number of keywords that appeared at least once
     */
    private int countOccurred() {
        int count = 0;
        for (int i = 0; i < capacity; i++) {
            if (occupied[i] && counts[i] > 0) count++;
        }
        return count;
    }
}
