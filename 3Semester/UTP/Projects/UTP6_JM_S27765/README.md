# UTP6_JM_S27765

**Author:** Jarek Michał S27765  
**Course:** Advanced Java Technologies (UTP) — PJWSTK, Semester 3

## Description

This project implements a simple macroeconomic modeling framework in Java. A `Controller` loads economic data from a TSV file, runs a model class (via reflection), and optionally executes Groovy scripts for additional computations. Results are output as a TSV table.

## Project Structure

```
src/
├── Main.java          # Entry point
├── Controller.java    # Orchestrates data loading, model execution, scripting
├── Bind.java          # @Bind annotation — marks model fields for data binding
└── Model1.java        # Economic model
lib/
└── groovy-all-2.4.5.jar  # Groovy script engine
```

## Input Files (placed in `~/Modeling/`)

### `data/data2.txt`

Tab-separated file — first column is variable name, remaining columns are yearly values.  
If fewer values than years are provided, the last value is repeated.

```
LATA	2015	2016	2017	2018	2019
twKI	1.03	1.05	1.07	1.07	1.07
twKS	1.04
...
```

### `scripts/script1.groovy`

Groovy script executed after the model run. All model result arrays are available as variables.

```groovy
ZDEKS = new double[LL]
for (i = 0; i < LL; i++) {
  ZDEKS[i] = EKS[i]/PKB[i];
}
```

## Controller API

| Method | Description |
|--------|-------------|
| `Controller(modelName)` | Loads model class `UTP.projekt03.models.<modelName>` via reflection |
| `readDataFrom(path)` | Reads TSV data file and returns `this` |
| `runModel()` | Binds data to model fields, calls `run()`, reads results, returns `this` |
| `runScriptFromFile(path)` | Executes a Groovy script with all result arrays in scope |
| `getResultsAsTsv()` | Returns all results as a tab-separated string |

## How @Bind Works

Fields in model classes annotated with `@Bind` are automatically populated from the data file before `run()` is called, and read back into results after `run()` completes. The special field `LL` (int) receives the number of years.

## Requirements

- Java 8+
- `groovy-all-2.4.5.jar` on classpath
- `~/Modeling/data/` and `~/Modeling/scripts/` directories with input files

## Note on Groovy 2.4.5 + Java 9+

Groovy 2.4.5 requires `--add-opens` flags on Java 9+. The `.vscode/launch.json` is pre-configured. For manual compilation and run:

```bash
javac -cp lib/groovy-all-2.4.5.jar -d bin \
  src/Bind.java src/Model1.java src/Controller.java src/Main.java

java -cp bin:lib/groovy-all-2.4.5.jar \
  --add-opens java.base/java.lang=ALL-UNNAMED \
  --add-opens java.base/java.io=ALL-UNNAMED \
  --add-opens java.base/java.util=ALL-UNNAMED \
  Main
```
