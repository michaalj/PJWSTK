# Java Regular Expressions (RegEx) and Text Parsing

This project demonstrates using Java's built-in `java.util.regex` package (`Pattern` and `Matcher` classes) to parse, validate, and extract specific data structures from strings and text files. 

## Tasks

### Task 1 - Dynamic Date Validation
Constructs a Regular Expression to strictly validate dates in a `yyyy-mm-dd` format.
* The regex `\d{4}-(0?[1-9]|1[0-2])-(0?[1-9]|[12]\d|3[01])` ensures that both single-digit (e.g., `5`) and double-digit (e.g., `05`) months and days are correctly evaluated, while rejecting mathematically impossible months (e.g., `18`).

### Task 2 - Hexadecimal String Checker
Encapsulates regex matching logic inside a reusable static method `isHexadecimal(String input)`.
* Validates whether a provided string consists exclusively of characters within the `[0-9A-Fa-f]` range.

### Task 3 - Substring Pair Extraction
Scans a localized text string to find occurrences of number pairs.
* Employs the `Matcher.find()` loop alongside the `\b\d+[ -]\d+\b` pattern to locate sequences of numbers joined by either a space or a hyphen (e.g., "1975-1998").

### Task 4 - Formatted Sequence Matching
Validates a specific repeating character pattern (letter followed by a dot) regardless of casing.
* Uses the grouped quantifier `([A-Za-z]\.){4}` to cleanly match combinations like `A.B.C.D.` or `X.y.Z.w.`.

### Task 5 - Server Log IPv4 Parsing & Bitwise Hex Conversion
Reads raw text from a simulated server log (`serverLog.txt`) to extract IPv4 addresses and convert them into hexadecimal formats.
* **Extraction:** Uses grouped regular expressions `(\d{1,3})` to isolate each of the 4 octets of the IP address.
* **Manual Bitwise Conversion:** Implements a custom `decToHex` method that parses strings to integers mathematically, and then converts the base-10 integer to a base-16 hex string using raw bitwise shifting (`>>= 4`) and bit masking (`& 0b1111`) instead of standard library wrappers, joining the output with colons (`ab:5e:6a:a1`).

## Structure

```text
27/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── files/
│   │   └── serverLog.txt
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md