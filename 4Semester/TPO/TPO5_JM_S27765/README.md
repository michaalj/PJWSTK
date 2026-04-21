# TPO5 - Car Search Web Application (Servlets)

## Description

A Java EE servlet-based web application deployed on Apache Tomcat. Allows searching cars from `Cars.txt` by type (personal, commercial, F1). Follows an MVC architecture with logic and presentation split across three separate servlets. Tomcat setup instructions are in `../tpo_note_05.txt`.

## MVC Architecture

```
Browser (index.jsp)
      | POST /carRequest?type=<type>
      v
CarRequestServlet    ← accepts request, sets "type" attribute
      | forward /carSearch
      v
CarSearchServlet     ← fetches data from CarsInFile, sets "cars" attribute
      | forward /carDisplay
      v
CarDisplayServlet    ← generates HTML table with results
      |
      v
Browser (car table)
```

## Project Structure

```
src/main/
├── java/com/example/tpo5/
│   ├── Car.java               # POJO: type, brand, year, fuelConsumption (double)
│   ├── CarsInFile.java        # Loads Cars.txt, filters by type (Stream API)
│   ├── CarRequestServlet.java # Entry servlet (/carRequest)
│   ├── CarSearchServlet.java  # Search servlet (/carSearch)
│   └── CarDisplayServlet.java # Display servlet (/carDisplay)
├── resources/
│   └── Cars.txt               # Data: type,brand,year,consumption — 33 records
└── webapp/
    ├── index.jsp              # Search form
    └── WEB-INF/web.xml        # Servlet mappings
pom.xml                        # Maven WAR, Java 1.8, javax.servlet-api 4.0.1
```

## Car Types in Cars.txt

- `osobowy` — 11 records (Toyota, Honda, BMW, ...)
- `dostawczy` — 11 records (Mercedes, Ford, Fiat, ...)
- `F1` — 11 records (Ferrari, Mercedes, Red Bull, ...)

## Deployment

```bash
# Build
mvn clean package

# Copy to Tomcat
cp target/TPO5_JM_S27765.war $CATALINA_HOME/webapps/

# Start Tomcat
$CATALINA_HOME/bin/startup.sh
```

Application available at: `http://localhost:8080/TPO5_JM_S27765/`

## Requirements

- Java 1.8+
- Apache Maven 3.x
- Apache Tomcat 9.x

## Author

Michał Jarek, s27765
