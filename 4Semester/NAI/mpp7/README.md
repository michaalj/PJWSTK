# MPP 7 – Huffman Coding

## Description
Computes Huffman codes for any input string and displays the codes, encoded string, and its length in bits.

## Features
- Builds a Huffman tree from character frequencies in the input string
- Prints character codes in lexicographic order
- Prints the fully encoded binary string
- Prints the total length of the encoded string in bits
- Supports repeated input; type `q` to quit

## How to Run
1. Open `Main/` in VS Code with the Java Extension Pack installed
2. Run `Main.java` from `src/`
3. Enter any string at the prompt
4. Type `q` to quit

## Algorithm
- **Tree construction:** min-heap (PriorityQueue) of nodes sorted by frequency; ties broken alphabetically
- **Encoding:** recursive tree traversal — left edge = `0`, right edge = `1`
- **Output order:** lexicographic (TreeMap)
- No ML libraries used

## Example Output
```
Please enter the string to encode (or type 'q' to quit):
hello world
Huffman Codes: { =01,  d=1001, e=1010, h=1011, l=11, o=100, r=0001, w=0000}
Encoded String: 10111010110011001000100010010110011
Encoded Length in bits: 35
```
