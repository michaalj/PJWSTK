# AirCore – Airline Database System
## Project Requirements

### Project Description

Design an Entity-Relationship diagram for a commercial airline management system. The system must store and manage information about passengers, employees, aircraft, and maintenance operations, while supporting the full lifecycle of a flight — from scheduling and reservation through boarding, in-flight services, and emergency handling.

---

### Functional Requirements

#### 1. People

The system must store personal data for all individuals involved in airline operations. For every person the following must be known: first name, last name, gender, and date of birth.

#### 2. Passengers

Every passenger is a person. The system must be able to identify passengers and associate them with their travel documents. International travel requires a valid passport; domestic travel does not. The system must track passport validity.

Each passenger may make one or more reservations. A reservation corresponds to a specific seat class on a specific flight. Once a reservation is confirmed and the passenger checks in, a boarding pass is issued. The boarding pass holds the assigned seat number, departure gate, and boarding time.

During check-in, a passenger may register one or more pieces of checked luggage. Each bag is linked to the passenger's boarding pass.

During the flight, a passenger may purchase one or more products available on board. Each purchase is linked to the boarding pass and records the product, quantity, and the price at the time of purchase.

Reservations require payment. Each payment records the method, amount, currency, and status. The system must support international transactions — currency is therefore mandatory.

#### 3. Employees

Every employee is a person. In addition to personal data, the system must store the following for each employee: salary, employment type, position, hire date, and — if applicable — termination date.

Each employee may be assigned to exactly one position. Positions define the role within the organisation (e.g. Captain, First Officer, Cabin Crew, Aircraft Technician).

Each employee may hold many competences. A competence is the result of completing a training course and includes the result, completion date, and validity expiry date. Trainings that are still in progress must also be recordable — completion and validity fields remain empty until the training is finished.

Certain training courses are required for certain positions. The system must record which trainings are mandatory for which positions, and how frequently they must be renewed.

Each flight must be staffed by multiple employees, each assigned a specific crew role for that flight.

#### 4. Aircraft

The system distinguishes between aircraft types (model, fuel capacity, maximum passenger capacity) and individual aircraft (registration number, manufacture date, operational status, total flight hours, total cycles).

Each aircraft belongs to exactly one aircraft type. An aircraft type may describe many individual aircraft.

Before every departure, the aircraft assigned to the flight must have undergone a maintenance check and must have sufficient fuel. The system must track the maintenance history of each aircraft.

Aircraft maintenance is performed by external maintenance companies. A single aircraft may be serviced by multiple companies. A single company may service multiple aircraft. Each maintenance record captures the service date, the next scheduled service date, the current status, and technical notes.

#### 5. Flights

A flight connects two distinct airports and is operated by one aircraft. The system must store the departure time and, once known, the arrival time. Each flight has a status (e.g. scheduled, boarding, airborne, landed, cancelled, diverted).

The system must store the network of routes between cities, including origin airport, destination airport, and scheduled departure and arrival times.

#### 6. Airports and Parking

Each airport is identified by its IATA code and stores the city and country. Airports contain individual parking slots for aircraft. Before departure, the system must be able to determine whether the destination airport has at least one free parking slot available upon arrival.

The system tracks aircraft parking history — which aircraft occupied which slot, from when, and until when. A parking record may optionally be linked to the flight that caused the aircraft to be parked at that location.

#### 7. Emergency Landings

During a flight, a technical failure or other emergency may force the aircraft to land at an airport other than its planned destination. The system must record each such event, including the flight involved, the airport where the emergency landing occurred, the timestamp, and the reason for the diversion. A single flight may generate more than one emergency landing event.

---

### Non-Functional Requirements

- All surrogate primary keys must be auto-generated using sequences.
- All foreign key columns must be indexed.
- Data integrity must be enforced at the database level through CHECK constraints, UNIQUE constraints, and NOT NULL declarations.
- The system must support multiple currencies for payment processing.
- The schema must conform to Third Normal Form (3NF).
- All identifiers, column names, and constraint names must follow a consistent naming convention in English.
