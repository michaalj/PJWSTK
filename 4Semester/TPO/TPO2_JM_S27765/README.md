# TPO2 - Weather & Exchange Rate Service with GUI

## Description

A desktop application (Swing + JavaFX) that fetches weather data and exchange rates for any country and city. The user enters a country, city, and currency; the app displays the current weather, exchange rate, NBP rate, and opens the city's Wikipedia page in a built-in browser.

## Project Structure

```
src/zad1/
├── Main.java                  # Entry point — creates Service and launches GUI
├── Service.java               # HTTP client: weather & exchange rates (REST APIs)
└── InterfejsUzytkownika.java  # GUI: Swing + JavaFX WebView (Wikipedia)
lib/
└── json-20240303.jar          # org.json library for JSON parsing
```

## APIs Used

| API | Purpose |
|-----|---------|
| `restcountries.com/v3.1` | Currency and country code from country name |
| `openweathermap.org/data/2.5/weather` | Current weather (temperature, feels like, humidity) |
| `v6.exchangerate-api.com` | Currency exchange rates |
| `api.nbp.pl` | NBP (Polish National Bank) rates (tables A, B, C) |

## GUI Flow

1. On startup an info dialog appears — the app supports English names only.
2. Click **"Change location!"** to open a dialog with Country, City, and Currency fields.
3. On confirm, the bottom area displays:
   - Country and currency info
   - Weather forecast (temperature, feels like, humidity, description)
   - Exchange rate for the chosen currency
   - NBP rate (PLN per unit of chosen currency)
   - Wikipedia page for the city (JavaFX WebView)

## Running

Requires Java 1.8 with bundled JavaFX (JDK 8) and `json-20240303.jar` on the classpath.

```
javac -cp lib/json-20240303.jar src/zad1/*.java -d bin
java -cp lib/json-20240303.jar:bin zad1.Main
```

## Requirements

- Java 1.8 (JDK 8 with JavaFX)
- Internet access (external APIs)

## Author

Michał Jarek, s27765
