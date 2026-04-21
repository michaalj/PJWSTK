# CyberData Search Engine

> A from-scratch inverted-index document retrieval system with Polish morphological analysis, custom hash-map, and log₁₀-weighted profile matching — built without any Java collection classes.

---

## Table of Contents

1. [Overview](#overview)
2. [Features](#features)
3. [Architecture](#architecture)
4. [Tech Stack](#tech-stack)
5. [Project Structure](#project-structure)
6. [Setup & Installation](#setup--installation)
7. [Usage](#usage)
8. [Complexity Analysis](#complexity-analysis)
9. [Key Design Decisions](#key-design-decisions)

---

## Overview

CyberData Search Engine indexes Polish-language text documents and allows employees to query them by keyword, keyword set, or thematic profile (e.g. "militaria", "sport", "IT").

Each document is tokenised, lemmatised (base-form normalisation via `MorfologyTool`), and its keyword frequencies are written to individual **inverted index** files. At query time, those index files are read to rank documents by relevance.

---

## Features

| Feature | Method | Complexity |
|---|---|---|
| Index a document | `makeIndex()` | O(keywords in doc) |
| Docs containing a word | `getDocsContainingWord()` | O(docs) |
| Docs containing **all** words | `getDocsContainingWords()` | O(docs × words) |
| Top-n docs by keyword match count | `getDocsWithMaxMatchingWords()` | O(docs × words) + O(docs) |
| Top-n docs by profile convergence | `getDocsClosestToProfile()` | O(docs × profile length) |

---

## Architecture

```
SearchApplication          ← entry point / orchestrator
│
├── MorfologyTool          ← external JAR: Polish lemmatiser
│
├── MDictionary            ← custom open-addressing hash table
│   ├── Add(word)          ← register keyword, O(1) avg
│   ├── Find(word)         ← look up + increment count, O(1) avg
│   ├── Reset()            ← zero counts between documents
│   └── getAppearedWordsWithCount()
│
└── SearchEngine           ← indexing + search logic
    ├── readFile()         ← tokenise document
    ├── readProfiles()     ← load keyword profiles
    ├── makeIndex()        ← write inverted index files
    ├── getDocsContainingWord()
    ├── getDocsContainingWords()
    ├── getDocsWithMaxMatchingWords()   ← counting sort
    └── getDocsClosestToProfile()      ← log₁₀ scoring + insertion sort
```

### Inverted Index Format

Each keyword gets its own file: `indices/<keyword>.idx`

```
3	Krwawy scenariusz Kijowa coraz bliżej.txt
1	Rosjanie w trybie paniki.txt
```

Each line: `<frequency><TAB><documentFilename>`

### Profile Scoring Model

For each keyword `w` in a profile and each document `d`:

```
score[d] += log₁₀(frequency(w, d) + 1)
```

Normalised percentage:

```
finalScore[d] = (score[d] / profileSize) × 100
```

---

## Tech Stack

| Component | Technology |
|---|---|
| Language | Java 21 |
| Build tool | Apache Maven 3.9+ |
| Morphology | MorfologyTool.jar (Polish lemmatiser) |
| Tuples | javatuples 1.2 |
| Data structures | Custom (no `java.util.*` collections) |
| Sorting | Counting sort (integer counts) · Insertion sort (double scores) |

---

## Project Structure

```
cyberdata-search/
├── src/
│   └── main/
│       └── java/
│           ├── SearchApplication.java   ← main entry point
│           ├── SearchEngine.java        ← indexing & search
│           ├── MDictionary.java         ← custom hash-map dictionary
│           └── SizeConfig.java          ← global size constants
├── files/                               ← input documents (.txt)
├── profiles/                            ← keyword profiles (it.txt, militaria.txt, sport.txt)
├── indices/                             ← generated at runtime — DO NOT COMMIT
├── lib/
│   └── MorfologyTool.jar               ← vendored Polish lemmatiser
├── pom.xml
├── .gitignore
└── README.md
```

---

## Setup & Installation

### Prerequisites

- Java 21+ ([Adoptium](https://adoptium.net/) or any OpenJDK distribution)
- Apache Maven 3.9+

### Steps

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/cyberdata-search.git
cd cyberdata-search

# 2. Create the indices output directory
mkdir -p indices

# 3. Build the project (compiles + packages a fat JAR)
mvn clean package

# 4. Run the application
java -jar target/search-engine-1.0.0-jar-with-dependencies.jar
```

> **Note:** The `MorfologyTool.jar` is vendored in `lib/` and declared as a `system`-scoped Maven dependency. No manual classpath setup is needed when using the fat JAR.

---

## Usage

The application runs through four demonstrations automatically on startup:

```
-------- Keywords in dictionary -------
rakieta
armia
artyleria
...

--------- Files containing rakieta --------
Krwawy scenariusz Kijowa coraz bliżej.txt
...

--------- Files containing armia artyleria front wojsko --------
Czas w ms = 0.97
Krwawy scenariusz Kijowa coraz bliżej.txt
...

--------- Files containing max of: armia artyleria front generał wojsko broń bitwa atakować --------
5. Najlepsza szansa Ukrainy. Udana ofensywa może zakończyć wojnę z Rosją.txt
4. Krwawy scenariusz Kijowa coraz bliżej.txt
...

-------- Files closest to the profile: 'militaria' --------
Czas w ms = 6.65
files/smutny koniec ukraińskiej kontrofensywy.txt: 44.2
files/Najlepsza szansa Ukrainy...: 34.8
...
```

To search a different profile, change `profileName` in `SearchApplication.java`:

```java
String profileName = "sport";   // or "it", "militaria"
```

---

## Complexity Analysis

| Operation | Time | Space |
|---|---|---|
| `makeIndex` | O(k) — k = keywords per doc | O(1) per call |
| `getDocsContainingWord` | O(d) — d = docs containing word | O(d) |
| `getDocsContainingWords` | O(d × w) | O(d) |
| `getDocsWithMaxMatchingWords` | O(d × w) + O(d) counting sort | O(d) |
| `getDocsClosestToProfile` | O(d × p) — p = profile length | O(d) |
| `MDictionary.Add / Find` | O(1) average (open addressing) | O(capacity) |

---

## Key Design Decisions

**Custom hash map in `MDictionary`**
Open-addressing with linear probing replaces the original O(n) linear-scan array. Average-case O(1) lookup/insert, no `HashMap` import required.

**Counting sort for integer rankings**
`getDocsWithMaxMatchingWords` uses counting sort (O(n)) instead of a comparison sort (O(n log n)), respecting the assignment's performance requirements.

**Insertion sort for floating-point scores**
`getDocsClosestToProfile` uses insertion sort on floating-point convergence scores where counting sort is not applicable.

**`System.arraycopy` over `Arrays.copyOf`**
Manual array growth uses `System.arraycopy` where allowed, keeping dependencies on `java.util.Arrays` minimal.

**Profile reading line-by-line**
Profile files are read one line at a time (each line = one keyword, possibly multi-word like "baza danych"). This correctly handles multi-word concepts that a regex split would break apart.

---

*Assignment: Algorithms & Data Structures — CyberData project, 2023/2024*
