# Lab 09 – Internationalization & Database

## Tasks

### Task 1 – Travel Agency with i18n and H2 Database
**Source:** `src/main/java/task1/`

Reads travel offer files from the `data/` directory (tab-separated, one offer per line), translates country names and place types to the requested locale, formats prices accordingly, stores all offers in an embedded H2 database, and shows a Swing GUI table with a locale selector.

**Data file format (tab-separated):**
```
source_locale  country  departure_date  return_date  place  price  currency
```

**Example `data/offers_pl.txt`:**
```
pl_PL	Włochy	2015-07-10	2015-07-30	morze	4000,10	PLN
```

**Build & Run:**
```bash
mvn compile exec:java
```

**Expected console output (sample data):**
```
Japonia 2015-09-01 2015-10-01 jezioro 10 000,2 PLN
Włochy 2015-07-10 2015-07-30 morze 4 000,1 PLN
Stany Zjednoczone Ameryki 2015-07-10 2015-08-30 góry 5 400,2 USD
Japan 2015-09-01 2015-10-01 lake 10,000.2 PLN
Italy 2015-07-10 2015-07-30 sea 4,000.1 PLN
United States 2015-07-10 2015-08-30 mountains 5,400.2 USD
```

## Project Structure
```
data/          – offer data files (one file per contractor)
src/main/java/
  task1/       – Main.java, TravelData.java, TravelOffer.java, Database.java
pom.xml        – Maven build file (H2 dependency included)
```

## Dependencies
- H2 Database 2.2.224 (embedded, no installation needed)
