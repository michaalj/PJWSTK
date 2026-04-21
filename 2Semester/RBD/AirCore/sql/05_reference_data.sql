-- ============================================================
-- 05_reference_data.sql 
-- Static lookup / reference data.
-- IDs omitted - triggers populate from sequences.
-- ============================================================

-- FLIGHT_STATUS
INSERT INTO FlightStatus (Name) VALUES ('scheduled');
INSERT INTO FlightStatus (Name) VALUES ('boarding');
INSERT INTO FlightStatus (Name) VALUES ('airborne');
INSERT INTO FlightStatus (Name) VALUES ('landed');
INSERT INTO FlightStatus (Name) VALUES ('cancelled');
INSERT INTO FlightStatus (Name) VALUES ('diverted');

-- POSITION
INSERT INTO Position (Title) VALUES ('Captain');
INSERT INTO Position (Title) VALUES ('First Officer');
INSERT INTO Position (Title) VALUES ('Purser');
INSERT INTO Position (Title) VALUES ('Cabin Crew');
INSERT INTO Position (Title) VALUES ('Ground Operations Manager');
INSERT INTO Position (Title) VALUES ('Aircraft Technician');
INSERT INTO Position (Title) VALUES ('Check-in Agent');

-- EMPLOYMENT_TYPE
INSERT INTO EmploymentType (Title) VALUES ('full-time');
INSERT INTO EmploymentType (Title) VALUES ('part-time');
INSERT INTO EmploymentType (Title) VALUES ('contract');
INSERT INTO EmploymentType (Title) VALUES ('seasonal');

-- AIRCRAFT_TYPE
INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers)
    VALUES ('Boeing 787-9',     126920, 294);
INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers)
    VALUES ('Boeing 737 MAX 8',  25816, 189);
INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers)
    VALUES ('Embraer E195-E2',   13986, 130);
INSERT INTO AircraftType (Model, Fuel_capacity_liters, Max_passengers)
    VALUES ('Boeing 787-8',     101000, 248);

-- AIRPORT
INSERT INTO Airport (Name, Iata_code, City, Country)
    VALUES ('Warsaw Chopin Airport',        'WAW', 'Warsaw',    'Poland');
INSERT INTO Airport (Name, Iata_code, City, Country)
    VALUES ('Krakow John Paul II Airport',  'KRK', 'Krakow',    'Poland');
INSERT INTO Airport (Name, Iata_code, City, Country)
    VALUES ('Gdansk Lech Walesa Airport',   'GDN', 'Gdansk',    'Poland');
INSERT INTO Airport (Name, Iata_code, City, Country)
    VALUES ('Frankfurt Airport',            'FRA', 'Frankfurt', 'Germany');
INSERT INTO Airport (Name, Iata_code, City, Country)
    VALUES ('London Heathrow Airport',      'LHR', 'London',    'UK');
INSERT INTO Airport (Name, Iata_code, City, Country)
    VALUES ('Charles de Gaulle Airport',    'CDG', 'Paris',     'France');

-- PARKING_SLOT  (WAW = airport_id 1)
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A01', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A02', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A03', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('B01', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('B02', 1);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A01', 2);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A02', 2);
INSERT INTO ParkingSlot (Slot_code, Airport_id) VALUES ('A01', 3);

-- MAINTENANCE_COMPANY
INSERT INTO MaintenanceCompany (Name, Location)
    VALUES ('Lufthansa Technik',        'Hamburg, Germany');
INSERT INTO MaintenanceCompany (Name, Location)
    VALUES ('ST Engineering',           'Singapore');
INSERT INTO MaintenanceCompany (Name, Location)
    VALUES ('Haeco',                    'Hong Kong');
INSERT INTO MaintenanceCompany (Name, Location)
    VALUES ('LOT Aircraft Maintenance', 'Warsaw, Poland');

-- PRODUCT
INSERT INTO Product (Name, Price, Category) VALUES ('Mineral Water 0.5L',   2.50, 'beverage');
INSERT INTO Product (Name, Price, Category) VALUES ('Orange Juice 0.25L',   3.00, 'beverage');
INSERT INTO Product (Name, Price, Category) VALUES ('Coffee',               3.50, 'beverage');
INSERT INTO Product (Name, Price, Category) VALUES ('Beer 0.33L',           5.00, 'beverage');
INSERT INTO Product (Name, Price, Category) VALUES ('Sandwich Chicken',     7.00, 'food');
INSERT INTO Product (Name, Price, Category) VALUES ('Sandwich Veggie',      6.50, 'food');
INSERT INTO Product (Name, Price, Category) VALUES ('Chocolate Bar',        2.00, 'food');
INSERT INTO Product (Name, Price, Category) VALUES ('Perfume Chanel No5',  85.00, 'duty-free');
INSERT INTO Product (Name, Price, Category) VALUES ('Whisky 0.2L',         18.00, 'duty-free');
INSERT INTO Product (Name, Price, Category) VALUES ('LOT Tote Bag',        12.00, 'merch');

-- TRAINING
INSERT INTO Training (Description, Start_date, End_date)
    VALUES ('Boeing 787 Type Rating',         DATE '2020-01-10', DATE '2020-02-28');
INSERT INTO Training (Description, Start_date, End_date)
    VALUES ('Emergency Procedures Refresher', DATE '2023-06-01', DATE '2023-06-05');
INSERT INTO Training (Description, Start_date, End_date)
    VALUES ('Crew Resource Management',       DATE '2022-09-12', DATE '2022-09-14');
INSERT INTO Training (Description, Start_date, End_date)
    VALUES ('Airbus A320 Type Rating',        DATE '2024-03-01', NULL);
INSERT INTO Training (Description, Start_date, End_date)
    VALUES ('Dangerous Goods Awareness',      DATE '2023-11-15', DATE '2023-11-16');

-- REQUIRED_TRAINING  (Captain must have B787 Type Rating – mandatory, every 12 months)
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months)
    VALUES (1, 1, 'Y', 12);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months)
    VALUES (2, 1, 'Y', 24);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months)
    VALUES (3, 1, 'Y', 36);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months)
    VALUES (2, 2, 'Y', 24);
INSERT INTO RequiredTraining (Training_id, Position_id, Mandatory, Frequency_months)
    VALUES (5, 4, 'Y', NULL);

COMMIT;
