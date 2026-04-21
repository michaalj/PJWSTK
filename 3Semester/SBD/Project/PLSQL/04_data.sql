-- ============================================================
-- 04_data.sql  |  PL/SQL  |  Oracle SQL
-- INSERT statements: reference → core → transactional data.
-- IDs omitted where triggers auto-populate from sequences.
-- DATE literals use Oracle ANSI syntax: DATE 'YYYY-MM-DD'.
-- ============================================================

-- ------------------------------------------------------------
-- REFERENCE / LOOKUP DATA
-- ------------------------------------------------------------

INSERT INTO FlightStatus (Name) VALUES ('scheduled');
INSERT INTO FlightStatus (Name) VALUES ('boarding');
INSERT INTO FlightStatus (Name) VALUES ('airborne');
INSERT INTO FlightStatus (Name) VALUES ('landed');
INSERT INTO FlightStatus (Name) VALUES ('cancelled');
INSERT INTO FlightStatus (Name) VALUES ('diverted');

INSERT INTO Position (Title) VALUES ('Captain');
INSERT INTO Position (Title) VALUES ('First Officer');
INSERT INTO Position (Title) VALUES ('Purser');
INSERT INTO Position (Title) VALUES ('Cabin Crew');
INSERT INTO Position (Title) VALUES ('Ground Operations Manager');
INSERT INTO Position (Title) VALUES ('Aircraft Technician');
INSERT INTO Position (Title) VALUES ('Check-in Agent');

INSERT INTO EmploymentType (Title) VALUES ('full-time');
INSERT INTO EmploymentType (Title) VALUES ('part-time');
INSERT INTO EmploymentType (Title) VALUES ('contract');
INSERT INTO EmploymentType (Title) VALUES ('seasonal');

INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers) VALUES ('Boeing 787-9',     126920, 294);
INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers) VALUES ('Boeing 737 MAX 8',  25816, 189);
INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers) VALUES ('Embraer E195-E2',   13986, 130);
INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers) VALUES ('Boeing 787-8',     101000, 248);
INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers) VALUES ('Airbus A320neo',    26730, 180);

INSERT INTO Airport (Name, Iata_code, City, Country) VALUES ('Warsaw Chopin Airport',       'WAW', 'Warsaw',    'Poland');
INSERT INTO Airport (Name, Iata_code, City, Country) VALUES ('Krakow John Paul II Airport', 'KRK', 'Krakow',    'Poland');
INSERT INTO Airport (Name, Iata_code, City, Country) VALUES ('Gdansk Lech Walesa Airport',  'GDN', 'Gdansk',    'Poland');
INSERT INTO Airport (Name, Iata_code, City, Country) VALUES ('Frankfurt Airport',            'FRA', 'Frankfurt', 'Germany');
INSERT INTO Airport (Name, Iata_code, City, Country) VALUES ('London Heathrow Airport',      'LHR', 'London',    'UK');
INSERT INTO Airport (Name, Iata_code, City, Country) VALUES ('Charles de Gaulle Airport',    'CDG', 'Paris',     'France');
INSERT INTO Airport (Name, Iata_code, City, Country) VALUES ('Amsterdam Schiphol Airport',   'AMS', 'Amsterdam', 'Netherlands');

INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A01', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A02', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A03', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('B01', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('B02', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A01', 2);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A02', 2);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A01', 3);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A01', 4);

INSERT INTO MaintenanceCompany (Name, Location) VALUES ('Lufthansa Technik',        'Hamburg, Germany');
INSERT INTO MaintenanceCompany (Name, Location) VALUES ('ST Engineering',           'Singapore');
INSERT INTO MaintenanceCompany (Name, Location) VALUES ('Haeco',                    'Hong Kong');
INSERT INTO MaintenanceCompany (Name, Location) VALUES ('AirCore Maintenance',      'Warsaw, Poland');

INSERT INTO Product (Name, Price, Category) VALUES ('Mineral Water 0.5L',   2.50,  'beverage');
INSERT INTO Product (Name, Price, Category) VALUES ('Orange Juice 0.25L',   3.00,  'beverage');
INSERT INTO Product (Name, Price, Category) VALUES ('Coffee',               3.50,  'beverage');
INSERT INTO Product (Name, Price, Category) VALUES ('Beer 0.33L',           5.00,  'beverage');
INSERT INTO Product (Name, Price, Category) VALUES ('Sandwich Chicken',     7.00,  'food');
INSERT INTO Product (Name, Price, Category) VALUES ('Sandwich Veggie',      6.50,  'food');
INSERT INTO Product (Name, Price, Category) VALUES ('Chocolate Bar',        2.00,  'food');
INSERT INTO Product (Name, Price, Category) VALUES ('Perfume 50ml',        85.00,  'duty-free');
INSERT INTO Product (Name, Price, Category) VALUES ('Whisky 0.2L',         18.00,  'duty-free');
INSERT INTO Product (Name, Price, Category) VALUES ('AirCore Tote Bag',    12.00,  'merch');

INSERT INTO Training (Description, Start_date, End_date) VALUES ('Boeing 787 Type Rating',         DATE '2020-01-10', DATE '2020-02-28');
INSERT INTO Training (Description, Start_date, End_date) VALUES ('Emergency Procedures Refresher', DATE '2023-06-01', DATE '2023-06-05');
INSERT INTO Training (Description, Start_date, End_date) VALUES ('Crew Resource Management',       DATE '2022-09-12', DATE '2022-09-14');
INSERT INTO Training (Description, Start_date, End_date) VALUES ('Airbus A320 Type Rating',        DATE '2024-03-01', NULL);
INSERT INTO Training (Description, Start_date, End_date) VALUES ('Dangerous Goods Awareness',      DATE '2023-11-15', DATE '2023-11-16');
INSERT INTO Training (Description, Start_date, End_date) VALUES ('First Aid Certification',        DATE '2023-04-10', DATE '2023-04-11');

INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months) VALUES (1, 1, 'Y', 12);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months) VALUES (2, 1, 'Y', 24);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months) VALUES (3, 1, 'Y', 36);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months) VALUES (2, 2, 'Y', 24);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months) VALUES (5, 4, 'Y', NULL);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months) VALUES (6, 4, 'Y', 24);

-- ------------------------------------------------------------
-- CORE ENTITY DATA
-- ------------------------------------------------------------

INSERT INTO Person VALUES ('78040512345', 'Adam',      'Kowalski',    DATE '1978-04-05', 'M');
INSERT INTO Person VALUES ('85091023456', 'Maria',     'Nowak',       DATE '1985-09-10', 'F');
INSERT INTO Person VALUES ('72031534567', 'Piotr',     'Wisniewski',  DATE '1972-03-15', 'M');
INSERT INTO Person VALUES ('90062045678', 'Anna',      'Wojcik',      DATE '1990-06-20', 'F');
INSERT INTO Person VALUES ('68112556789', 'Tomasz',    'Kowalczyk',   DATE '1968-11-25', 'M');
INSERT INTO Person VALUES ('95030167890', 'Jakub',     'Zielinski',   DATE '1995-03-01', 'M');
INSERT INTO Person VALUES ('88121278901', 'Katarzyna', 'Szymanska',   DATE '1988-12-12', 'F');
INSERT INTO Person VALUES ('01050189012', 'Michal',    'Dabrowski',   DATE '2001-05-01', 'M');
INSERT INTO Person VALUES ('76091490123', 'Ewa',       'Lewandowska', DATE '1976-09-14', 'F');
INSERT INTO Person VALUES ('93042801234', 'Marcin',    'Wrobel',      DATE '1993-04-28', 'M');
INSERT INTO Person VALUES ('84073011122', 'Karol',     'Majewski',    DATE '1984-07-30', 'M');
INSERT INTO Person VALUES ('91051533344', 'Joanna',    'Kaminska',    DATE '1991-05-15', 'F');

-- PASSPORT  (auto id: 1..7)
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2029-03-01', '95030167890');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2027-12-12', '88121278901');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2031-05-01', '01050189012');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2026-09-14', '76091490123');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2028-04-28', '93042801234');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2030-01-20', '84073011122');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2027-08-10', '91051533344');

-- EMPLOYEE  (auto id: 1..7)
-- position_id: 1=Captain 2=FO 3=Purser 4=CabinCrew 5=GroundOps 6=Technician 7=CheckIn
-- employmenttype_id: 1=full-time 3=contract
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('78040512345', 1, 1, 18000.00, DATE '2005-06-01');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('85091023456', 2, 1, 12000.00, DATE '2010-03-15');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('72031534567', 3, 1,  9500.00, DATE '1998-09-01');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('90062045678', 4, 3,  6200.00, DATE '2018-01-10');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('68112556789', 5, 1,  8800.00, DATE '1995-04-20');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('84073011122', 6, 1,  7500.00, DATE '2012-08-01');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('91051533344', 7, 2,  4800.00, DATE '2020-03-01');

-- COMPETENCE  (auto id)
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (1,1,'pass',DATE '2020-02-28',DATE '2021-02-28');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (1,2,'pass',DATE '2023-06-05',DATE '2025-06-05');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (1,3,'pass',DATE '2022-09-14',DATE '2025-09-14');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (2,1,'pass',DATE '2020-02-28',DATE '2021-02-28');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (2,2,'pass',DATE '2023-06-05',DATE '2025-06-05');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (3,3,'pass',DATE '2022-09-14',DATE '2025-09-14');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (3,5,'pass',DATE '2023-11-16',NULL);
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (4,2,'pass',DATE '2023-06-05',DATE '2025-06-05');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (4,5,'pass',DATE '2023-11-16',NULL);
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (4,6,'pass',DATE '2023-04-11',DATE '2025-04-11');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until) VALUES (2,4,NULL,NULL,NULL);

-- PASSENGER  (auto id: 1..7)
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('95030167890', 1);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('88121278901', 2);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('01050189012', 3);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('76091490123', 4);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('93042801234', 5);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('84073011122', 6);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('91051533344', 7);

-- AIRCRAFT  (auto id: 1..5)
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id) VALUES ('SP-LRA', DATE '2015-03-12', 'active',       1);
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id) VALUES ('SP-LVB', DATE '2019-07-22', 'active',       2);
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id) VALUES ('SP-LNC', DATE '2021-11-05', 'active',       3);
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id) VALUES ('SP-LRD', DATE '2013-06-18', 'maintenance',  4);
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id) VALUES ('SP-LXE', DATE '2022-02-14', 'active',       5);

-- ------------------------------------------------------------
-- TRANSACTIONAL DATA
-- ------------------------------------------------------------

-- FLIGHT  (auto id: 1..6)
-- flightstatus_id: 1=scheduled 2=boarding 3=airborne 4=landed 5=cancelled 6=diverted
INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-15 06:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-06-15 08:15','YYYY-MM-DD HH24:MI'), 1, 4, 1, 4);
INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-15 10:30','YYYY-MM-DD HH24:MI'), TO_DATE('2025-06-15 12:00','YYYY-MM-DD HH24:MI'), 1, 2, 2, 4);
INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-16 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-06-16 16:45','YYYY-MM-DD HH24:MI'), 1, 5, 1, 1);
INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-17 08:00','YYYY-MM-DD HH24:MI'), NULL,                                             1, 6, 4, 5);
INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-18 09:15','YYYY-MM-DD HH24:MI'), TO_DATE('2025-06-18 11:30','YYYY-MM-DD HH24:MI'), 4, 1, 2, 4);
INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-19 07:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-06-19 09:00','YYYY-MM-DD HH24:MI'), 1, 7, 5, 4);

-- FLIGHT_CREW
INSERT INTO FlightCrew VALUES (1, 1, 'Captain');
INSERT INTO FlightCrew VALUES (2, 1, 'First Officer');
INSERT INTO FlightCrew VALUES (3, 1, 'Purser');
INSERT INTO FlightCrew VALUES (4, 1, 'Cabin Crew');
INSERT INTO FlightCrew VALUES (1, 3, 'Captain');
INSERT INTO FlightCrew VALUES (2, 3, 'First Officer');
INSERT INTO FlightCrew VALUES (3, 3, 'Purser');
INSERT INTO FlightCrew VALUES (4, 3, 'Cabin Crew');
INSERT INTO FlightCrew VALUES (2, 5, 'Captain');
INSERT INTO FlightCrew VALUES (4, 5, 'Cabin Crew');
INSERT INTO FlightCrew VALUES (1, 6, 'Captain');
INSERT INTO FlightCrew VALUES (2, 6, 'First Officer');

-- EMERGENCY_LANDING
INSERT INTO EmergencyLanding (Landed_at, Reason, Airport_id, Flight_id)
    VALUES (TO_DATE('2025-06-15 11:20','YYYY-MM-DD HH24:MI'), 'Bird strike – engine warning, diverted to GDN', 3, 2);

-- AIRCRAFT_PARKING
INSERT INTO AircraftParking (ParkingSlot_id, Aircraft_id, Parked_from, Parked_until, Flight_id)
    VALUES (1, 1, TO_DATE('2025-06-14 22:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-06-15 05:30','YYYY-MM-DD HH24:MI'), 1);
INSERT INTO AircraftParking (ParkingSlot_id, Aircraft_id, Parked_from, Parked_until, Flight_id)
    VALUES (2, 2, TO_DATE('2025-06-14 23:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-06-15 10:00','YYYY-MM-DD HH24:MI'), 2);
INSERT INTO AircraftParking (ParkingSlot_id, Aircraft_id, Parked_from, Parked_until, Flight_id)
    VALUES (3, 5, TO_DATE('2025-06-18 20:00','YYYY-MM-DD HH24:MI'), NULL, NULL);

-- AIRCRAFT_MAINTENANCE
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status, Description)
    VALUES (1, 1, DATE '2025-05-01', DATE '2025-11-01', 'completed',   'Full A-check completed. No anomalies detected.');
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status, Description)
    VALUES (4, 2, DATE '2025-06-14', DATE '2025-12-14', 'completed',   'Routine 6-month B-check.');
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status, Description)
    VALUES (2, 3, DATE '2025-04-20', DATE '2026-04-20', 'completed',   'Annual C-check at ST Engineering.');
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status, Description)
    VALUES (1, 4, DATE '2025-06-20', NULL,               'in_progress', NULL);

-- RESERVATION  (auto id: 1..8)
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status) VALUES (1, 1, 'business',        'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status) VALUES (2, 1, 'economy',          'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status) VALUES (3, 1, 'economy',          'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status) VALUES (4, 2, 'economy',          'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status) VALUES (5, 3, 'first',            'confirmed');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status) VALUES (1, 3, 'economy',          'confirmed');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status) VALUES (6, 6, 'premium_economy',  'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status) VALUES (7, 6, 'economy',          'checked_in');

-- PAYMENT  (auto id: 1..8)
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status) VALUES (1, 'credit_card',  1200.00, 'EUR', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status) VALUES (2, 'credit_card',   320.00, 'PLN', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status) VALUES (3, 'blik',          320.00, 'PLN', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status) VALUES (4, 'credit_card',   180.00, 'PLN', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status) VALUES (5, 'wire_transfer', 2800.00,'GBP', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status) VALUES (6, 'credit_card',   450.00, 'PLN', 'pending');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status) VALUES (7, 'credit_card',   580.00, 'EUR', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status) VALUES (8, 'blik',          290.00, 'PLN', 'completed');

-- BOARDING_PASS  (auto id: 1..6)
-- Only checked_in reservations get a boarding pass
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (1, '2A',  'B12', TO_DATE('2025-06-15 05:20','YYYY-MM-DD HH24:MI'));
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (2, '12B', 'B12', TO_DATE('2025-06-15 05:20','YYYY-MM-DD HH24:MI'));
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (3, '14C', 'B12', TO_DATE('2025-06-15 05:20','YYYY-MM-DD HH24:MI'));
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (4, '5A',  'A04', TO_DATE('2025-06-15 09:50','YYYY-MM-DD HH24:MI'));
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (7, '8C',  'C01', TO_DATE('2025-06-19 06:20','YYYY-MM-DD HH24:MI'));
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (8, '9D',  'C01', TO_DATE('2025-06-19 06:20','YYYY-MM-DD HH24:MI'));

-- LUGGAGE  (auto id)
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Black trolley',   23.50, 1);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Blue backpack',    8.20, 1);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Red suitcase',    18.00, 2);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Grey duffel bag', 14.30, 3);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Laptop bag',       5.10, 4);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Sports bag',      12.40, 5);

-- ONBOARD_PURCHASE  (auto id)
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price) VALUES (1, 3, 1,  3.50);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price) VALUES (1, 8, 1, 85.00);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price) VALUES (2, 5, 1,  7.00);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price) VALUES (3, 4, 2,  5.00);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price) VALUES (4, 1, 1,  2.50);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price) VALUES (5, 9, 1, 18.00);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price) VALUES (5, 3, 2,  3.50);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price) VALUES (6, 6, 1,  6.50);

COMMIT;
