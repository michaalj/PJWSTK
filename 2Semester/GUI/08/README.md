# GUI — Lab 08: Concurrency, File I/O, and Custom Rendering

Integrates background threads with Swing, implements diverse `ActionListener` patterns, performs regex-based text processing, and renders images with correct aspect-ratio scaling.

## Demonstrated Concepts

### Task 1 — Swing Thread Safety (`CountdownApp`)
- A background `Thread` counts down without freezing the UI.
- `putClientProperty` passes a `JTextField` reference to an external listener.
- `SwingUtilities.invokeLater()` safely pushes all UI updates back to the Event Dispatch Thread.

### Task 2 — Listener Architectures (`CityChangerApp`)
- Inline lambdas for concise bindings (Enter key on `JTextField`).
- External `TitleChangeListener` class for more complex logic injected via constructor.

### Task 3 — Regex & Sets (`WordExtractorApp`)
- `Pattern.compile("[\\p{L}0-9]+")` extracts alphanumeric words, stripping punctuation.
- `LinkedHashSet` removes duplicates while preserving original insertion order.

### Task 4 — Auto-Scaling Image Carousel (`SlideShowApp`)
- `JFileChooser` scans a user-selected directory for `.jpg` and `.png` files.
- `javax.swing.Timer` advances slides every 5 seconds on the EDT.
- `paintComponent` calculates `Math.min(panelW / imgW, panelH / imgH)` to scale images proportionally.
- A thumbnail strip highlights the active slide with a blue border.

## Set Up and Run

```bash
cd 08/Main
javac -d bin src/task1/*.java src/task2/*.java src/task3/*.java src/task4/*.java

java -cp bin task1.CountdownApp
java -cp bin task2.CityChangerApp
java -cp bin task3.WordExtractorApp
java -cp bin task4.SlideShowApp        # opens a folder picker dialog
```

## Structure

```
08/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── lib/
│   └── src/
│       ├── task1/
│       │   ├── CountdownApp.java
│       │   └── MyActionListener.java
│       ├── task2/
│       │   ├── CityChangerApp.java
│       │   └── TitleChangeListener.java
│       ├── task3/
│       │   └── WordExtractorApp.java
│       └── task4/
│           └── SlideShowApp.java
└── README.md
```
