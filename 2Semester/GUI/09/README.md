# GUI — Lab 09: Custom Models, Renderers, and Editable Tables

Focuses on advanced Swing data components (`JList` and `JTable`): separating data logic from presentation with custom models, and controlling rendering with custom cell renderers.

## Demonstrated Concepts

### Task 1 — Custom List Rendering
- `AbstractListModel` generates temperature conversions (−70°C to 60°C) on the fly via formula — no pre-stored strings.
- `DefaultListCellRenderer` colour-codes rows: red for > 25°C, blue for < 6°C, black otherwise. Selection state overrides custom colours correctly.

### Task 2 — Interactive Table with Images
- `Book` constructor pre-scales cover `ImageIcon` to `rowHeight`, avoiding recalculation inside the hot `getValueAt()` loop.
- `AbstractTableModel` locks all columns except `Price` via `isCellEditable`; `setValueAt` + `fireTableCellUpdated` write edits back to the model.
- `removeRow()` and `addDummyRow()` fire correct table events to keep the view in sync.

## Set Up and Run

> **Note:** `task2.LibraryApp` reads `book.csv` from the working directory — run the commands from inside the `09/Main/` folder.

```bash
cd 09/Main
javac -d bin src/task1/*.java src/task2/*.java

java -cp bin task1.TemperatureApp
java -cp bin task2.LibraryApp
```

`book.csv` row format: `Author;Title;Price;image.jpg`

## Structure

```
09/
├── Main/
│   ├── .vscode/
│   │   └── settings.json
│   ├── book.csv
│   ├── lib/
│   └── src/
│       ├── task1/
│       │   ├── ConvListModel.java
│       │   └── TemperatureApp.java
│       └── task2/
│           ├── Book.java
│           ├── BookTableModel.java
│           └── LibraryApp.java
└── README.md
```
