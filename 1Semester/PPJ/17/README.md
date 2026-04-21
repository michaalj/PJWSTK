# Java Algorithmic Calendars and Advanced Recursion

This project contains a single Java program that demonstrates raw algorithmic implementations without relying on high-level built-in libraries. It covers historical date calculations, method overloading, and advanced string-accumulator recursion.

The implementation is organized in one `Main.java` file and divided into three distinct tasks.

## Tasks

### Task 1 - Algorithmic Calendar Generation (`printMonth`)

A method that takes a month and year as integers and prints a formatted calendar. 
Instead of using modern Java Time APIs, this solution calculates the exact day of the week by counting the total number of days that have passed since January 1st, 1 AD.

This task demonstrates:
* **Mathematical Date Calculation:** Utilizing leap year algorithms and historical day aggregation to calculate the modulo 7 offset for the week.
* **Nested Loops:** Efficiently summing days across years and months.
* **Modern Switch Statements:** Using arrow syntax (`->`) to return the days of specific months cleanly.

### Task 2 - Overloaded Recursive Palindrome Check (`isPalindrome`)

A method that validates whether an array of characters forms a palindrome using pure recursion. 

This task demonstrates:
* **Method Overloading:** The public API accepts only a `char[]`, which then internally calls a private recursive method with a starting `index` of 0.
* **Case-Insensitive Recursion:** Comparing mirrored indices (`index` and `length - 1 - index`) while ignoring letter casing.

### Task 3 - Recursive String Accumulator (`printPalindrome`)

An elegant algorithm that transforms a palindrome string by rebuilding it from the outside-in, effectively swapping the halves and skipping the exact middle character for odd-length words (e.g., "kajak" -> "akka", "Anna" -> "nAan").

This task demonstrates:
* **The Accumulator Pattern:** Passing a `String res` state through recursive calls to build the result without complex `substring` operations.
* **Implicit Middle Dropping:** The base case condition `index > arr.length / 2 - 1` automatically ignores the center character of odd-length arrays while perfectly bisecting even-length arrays.

## Structure

```text
17/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       └── Main.java
└── README.md