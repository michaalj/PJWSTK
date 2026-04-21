# MPP 3 – Single-Layer Perceptron Network for Language Detection

## Description
Detects the natural language of a text document using a one-layer network of K perceptrons  
(one per language). Feature representation: 26-dimensional vector of letter-frequency proportions  
(only ASCII a–z letters are counted).

## Directory Structure
```
Main/
├── TrainingFiles/
│   ├── english/   (File1.txt … File10.txt)
│   ├── polish/    (File1.txt … File10.txt)
│   └── spanish/   (File1.txt … File10.txt)
├── TestFiles/
│   ├── english/
│   ├── polish/
│   └── spanish/
└── src/
    └── Main.java
```

## Features
- Automatically discovers languages from `TrainingFiles/` subdirectory names
- Converts each `.txt` file to a 26-dim letter-frequency vector
- Trains K binary perceptrons (one per language) with the delta rule
- Tests on `TestFiles/` and reports accuracy
- Interactive text prompt: paste any text and get the detected language

## How to Run
1. Open `Main/` in VS Code with the Java Extension Pack installed
2. Run `Main.java` from `src/`
3. Training and testing run automatically
4. Paste text at the `>` prompt for interactive detection; type `q` to quit

## Algorithm
- **Feature:** proportion of each of the 26 ASCII letters (non-letter characters ignored)
- **Network:** one perceptron per language with step activation (0/1)
- **Learning rule:** delta rule, learning rate 0.01
- **Classification:** perceptron with the highest net activation wins
- No ML libraries used

## Example Output
```
Languages detected: [english, polish, spanish]
Training samples: 30
Test samples:     30
Training completed after 48 epoch(s).

=== Test Results ===
Correctly classified: 29 / 30
Accuracy: 96.67%
```
