# GUI — Lab 06: Swing Basics & Layout Managers

First steps into Graphical User Interfaces using Java's AWT and Swing libraries.

## Demonstrated Concepts

### Task 1 — Custom Painting (`java.awt.Graphics`)
- Overrides `paintComponent(Graphics g)` on a `JPanel` to draw two diagonal lines forming an X.
- Uses `getWidth()` / `getHeight()` so lines respond correctly to window resizing.

### Task 2 — Component Customisation (`JTextArea`)
- Builds a simple text editor with a dark background and green monospaced font (Bold + Italic).
- Demonstrates multi-attribute styling (Color, Font, size) and `JScrollPane` for overflow handling.

### Task 3 — Layout Managers
- Interactive explorer letting the user choose a layout via `JOptionPane`.
- Covers `BorderLayout` (cardinal positions), `FlowLayout` (left/center/right), and `GridLayout` (rows × columns).

## Set Up and Run

```bash
cd 06/Main
javac -d bin src/task1/*.java src/task2/*.java src/task3/*.java

java -cp bin task1.DiagonalLineWindow
java -cp bin task2.SimpleTextEditor
java -cp bin task3.LayoutTester
```

## Structure

```
06/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── task1/
│       │   └── DiagonalLineWindow.java
│       ├── task2/
│       │   └── SimpleTextEditor.java
│       └── task3/
│           └── LayoutTester.java
└── README.md
```
