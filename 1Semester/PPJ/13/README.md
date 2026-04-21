# Java Algorithms: Number Theory and Constrained Games

This project contains a single Java program that demonstrates array state manipulation, number theory mathematical implementations (Armstrong numbers), and a console-based implementation of the Tic-Tac-Toe game.

The implementation is organized in one `Main.java` file and divided into four clearly separated tasks.

## Tasks

### Task 1 - Continuous Array Swapping

The program initializes a `long` array with consecutive values. It enters a loop that randomly picks two indices and swaps their values. The loop continues to run as long as *any* two adjacent elements in the array are consecutive numbers (absolute difference is 1). It finally prints the fully shuffled array.

### Task 2 - Armstrong Numbers in a Fixed Array

The program iterates through a predefined integer array and applies a mathematical algorithm to check if a number is Narcissistic (an Armstrong number), where the sum of its own digits each raised to the power of the number of digits equals the number itself.

### Task 3 - Exact Size Array Allocation for Target Search

The program seeks out all Armstrong numbers between 100 and 10,000,000. It dynamically calculates the required size of the destination array via a two-pass algorithm: 
1. The first pass counts the occurrences.
2. The second pass extracts the data and fills a new array perfectly matched to the required size.

### Task 4 - Tic-Tac-Toe Game

A fully functional, interactive console-based Tic-Tac-Toe game created using primitive variables and a single 1D `byte` array for the board. 

The program includes:
* random assignment of symbols (X or O) to the players,
* alternating turns driven by the modulo operator (`turn % 2`),
* input validation preventing players from selecting already occupied fields,
* sequential line-checking algorithms to determine horizontal, vertical, or diagonal wins,
* a draw condition if the board fills up without a winner.

## Structure

```text
13/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── Main.java
│       └── TicTacToe.java
└── README.md