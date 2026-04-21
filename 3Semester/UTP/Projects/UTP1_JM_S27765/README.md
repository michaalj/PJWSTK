# Countries Table — UTP Assignment 1

**Author:** Michał Jarek (S27765)  
**Course:** Advanced Java Technologies (UTP) — Semester 3, PJWSTK  

## Overview

A Java Swing desktop application that reads country data from a tab-delimited text file and displays it in a sortable GUI table. Each row shows the country name, capital, population, and national flag image. Countries with a population exceeding 20 million are highlighted in red.

## Features

- Reads country data from `data/countries.txt` (tab-delimited format)
- Loads and scales flag images from the `data/` directory
- Displays data in a scrollable `JTable`
- Highlights population values above 20,000,000 in red
- Renders flag images directly in the table cell

## Project Structure

```
UTP1_JM_S27765/
├── data/
│   ├── countries.txt       # Tab-delimited country data (Name, Capital, Population, Flag path)
│   └── *.png               # Country flag images (ISO 3166-1 alpha-2 codes)
├── src/
│   └── zad1/
│       ├── Main.java        # Entry point — creates the table and launches the GUI
│       └── CountryTable.java # Reads data file and builds the JTable with custom renderers
└── bin/                    # Compiled class files
```

## Data Format

`countries.txt` is a tab-separated file with a header row:

```
Name    Capital    Population    Flag
France  Paris      68042591      data/fr.png
...
```

## Requirements

- Java 8 or higher
- Java Swing (included in the JDK)

## Running the Application

Compile and run from the project root:

```bash
javac -d bin src/zad1/*.java
java -cp bin zad1.Main
```

The application window will open centered on screen, displaying the full countries table.

## Classes

### `Main`

Entry point. Creates a `CountryTable` instance, loads the data file, and launches the Swing GUI on the Event Dispatch Thread.

### `CountryTable`

Responsible for parsing the data file and constructing the `JTable`. Contains two custom cell renderers:

- `above20Million()` — colors population values above 20,000,000 in red
- `flagColumn()` — renders scaled flag images in the fourth column
