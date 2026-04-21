/**
 * Global configuration constants for the CyberData Search Engine.
 *
 * <p>Defines capacity limits used by the custom hash map and word storage structures.
 * Adjust these values if indexing larger document corpora.</p>
 *
 * <p><b>Constraint:</b> No external collection classes may be used (List, Map, Set, etc.).
 * All data structures are custom-implemented.</p>
 */
public class SizeConfig {

    /** Maximum number of elements stored in the dictionary hash table. */
    public static final int MAX_ELEMENTS = 30_000;

    /** Maximum number of unique words tracked across all documents. */
    public static final int MAX_WORDS = 30_000;

    /**
     * A prime number used as the hash table modulus.
     * Choosing a prime reduces hash collisions significantly.
     * 19 137 is prime and provides good distribution for Polish vocabulary.
     */
    public static final int HASH_TABLE_SIZE = 19_137;

    private SizeConfig() {
        // Utility class — do not instantiate.
    }
}
