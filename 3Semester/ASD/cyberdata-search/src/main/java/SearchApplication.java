import org.javatuples.Pair;

import java.io.File;

/**
 * Entry point for the CyberData Document Search Engine.
 *
 * <p>This class orchestrates the full pipeline:
 * <ol>
 *   <li>Load all keyword profiles into the global {@link MDictionary}.</li>
 *   <li>Index every document in the {@code files/} folder.</li>
 *   <li>Demonstrate the four search operations with sample queries.</li>
 * </ol>
 * </p>
 *
 * <p><b>Note:</b> This class must not be modified beyond the sections marked
 * {@code // to do}, as required by the assignment specification.</p>
 */
public class SearchApplication {

    public static void main(String[] args) {

        MorfologyTool morphologyTool = new MorfologyTool();
        SearchEngine  searchEngine   = new SearchEngine();

        // --- Step 1: Load all profile keywords into the global dictionary ---
        String[]     profileKeywords = searchEngine.readProfiles();
        MDictionary  dictionary      = new MDictionary();

        for (String keyword : profileKeywords) {
            dictionary.Add(keyword);
        }

        System.out.println("-------- Keywords in dictionary -------");
        for (String keyword : dictionary.getWords()) {
            System.out.println(keyword);
        }

        // --- Step 2: Build the global vocabulary from all documents ---
        String[] vocabulary = searchEngine.readFiles("files", morphologyTool);
        for (String word : vocabulary) {
            System.out.println(word);
        }

        // --- Step 3: Index each document ---
        File folder = new File("files");
        for (final File documentFile : folder.listFiles()) {

            // Parse document into raw tokens
            String[] tokens = searchEngine.readFile(documentFile);

            // Reset occurrence counts before processing each new document
            dictionary.Reset();

            // For each token: lemmatise it and check if it is a known keyword
            for (String token : tokens) {
                if (token.trim().length() > 1) {
                    // to do: check whether the word exists in the dictionary (mDict object)
                    dictionary.Find(morphologyTool.getConcept(token.toLowerCase()));
                }
            }

            // Retrieve keywords that appeared in this document with their counts
            Pair<String, Integer>[] appearedKeywords = dictionary.getAppearedWordsWithCount();

            // Write the inverted index entries for this document
            searchEngine.makeIndex(documentFile, appearedKeywords);
        }

        // --- Step 4: Search demonstrations ---

        // 4a. Documents containing a single keyword
        String singleWord = "rakieta";
        System.out.println("--------- Files containing " + singleWord + " --------");
        for (String file : searchEngine.getDocsContainingWord(singleWord)) {
            System.out.println(file);
        }

        // 4b. Documents containing ALL of the specified keywords
        String[] multipleWords = new String[]{"armia", "artyleria", "front", "wojsko"};
        System.out.print("--------- Files containing ");
        for (String w : multipleWords) System.out.print(w + " ");
        System.out.println("--------");

        long   start   = System.nanoTime();
        String[] containsAll = searchEngine.getDocsContainingWords(multipleWords);
        long   end     = System.nanoTime();
        double elapsedMs = (end - start * 1.0) / 1_000_000;

        System.out.println("Czas w ms = " + elapsedMs);
        for (String file : containsAll) System.out.println(file);

        // 4c. Top-n documents ranked by number of matching keywords
        String[] rankWords = new String[]{
            "armia", "artyleria", "front", "generał", "wojsko", "broń", "bitwa", "atakować"
        };
        System.out.print("--------- Files containing max of: ");
        for (String w : rankWords) System.out.print(w + " ");
        System.out.println(" --------");

        for (String file : searchEngine.getDocsWithMaxMatchingWords(rankWords, 6)) {
            System.out.println(file);
        }

        // 4d. Top-n documents by profile convergence score
        String profileName = "militaria";
        System.out.println("-------- Files closest to the profile: '" + profileName + "' --------");

        start = System.nanoTime();
        Pair<String, Double>[] closestDocs = searchEngine.getDocsClosestToProfile(10, profileName);
        end   = System.nanoTime();
        elapsedMs = (end - start * 1.0) / 1_000_000;

        System.out.println("Czas w ms = " + elapsedMs);
        for (Pair<String, Double> pair : closestDocs) {
            System.out.println(pair.getValue0() + ": " + pair.getValue1());
        }
    }
}
