# Lab 05 – Anagrams

## Tasks

### Task 1 – Finding Anagrams
**Source:** `src/task1/`

Reads words from `~/allwords.txt`, groups them into anagram sets, and outputs groups sorted by size (descending), then alphabetically by the first word. Looks up specific words from `~/wordsToFind.txt` and prints their anagram lists.

**Setup:** Place both files in your home directory:
- `~/allwords.txt` – space-separated word list
- `~/wordsToFind.txt` – space-separated words to look up

**Expected output (for sample data):**
```
[evil, levi, live, veil, vile]
[andes, danes, deans, sedan]
[gals, lags, slag]
[streets, testers]
[uprising]
************************
evil: [levi, live, veil, vile]
streets: [testers]
uprising: []
```

**Run:** Execute `task1.Main`

## Project Structure
```
src/
  task1/  – Anagrams.java, Main.java
```
