# TPO1 - File Processing & Encoding Conversion

## Description

Recursively walks a given directory, reads all files encoded in CP1250 (Windows Polish encoding) and merges their contents into a single output file written in UTF-8. All I/O is handled through Java NIO (FileChannel, ByteBuffer).

## Project Structure

```
src/zad1/
├── Main.java     # Entry point — defines source directory and output file
└── Futil.java    # Directory processing logic (NIO FileChannel, walkFileTree)
```

## How It Works

1. `Main.java` points to `~/TPO1dir` as the source directory and `TPO1res.txt` as the output file.
2. `Futil.processDir()` uses `Files.walkFileTree()` for recursive traversal.
3. Each file is read via `FileChannel` into a `ByteBuffer`, decoded from CP1250 to a `CharBuffer`, re-encoded to UTF-8, and appended to the output file.

## Running

1. Create the directory `~/TPO1dir` and place CP1250-encoded text files inside.
2. Run `Main.main()`.
3. The result will appear in `TPO1res.txt` in the working directory.

## Requirements

- Java 1.8+
- IDE: IntelliJ IDEA or Eclipse

## Author

Michał Jarek, s27765
