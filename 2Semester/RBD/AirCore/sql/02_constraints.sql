-- ============================================================
-- 02_constraints.sql
-- All FK, UNIQUE, and CHECK constraints.
-- Separated from DDL for clarity and academic review.
-- ============================================================

 
-- PERSON
ALTER TABLE Person
    ADD CONSTRAINT chk_person_gender
        CHECK (Gender IN ('M', 'F', 'O'));

 
-- PASSPORT
ALTER TABLE Passport
    ADD CONSTRAINT fk_passport_person
        FOREIGN KEY (Person_pesel) REFERENCES Person (Pesel);

ALTER TABLE Passport
    ADD CONSTRAINT uq_passport_person
        UNIQUE (Person_pesel);

ALTER TABLE Passport
    ADD CONSTRAINT chk_passport_expiry
        CHECK (Expiry_date > DATE '2000-01-01');

 
-- POSITION
ALTER TABLE Position
    ADD CONSTRAINT uq_position_title
        UNIQUE (Title);

 
-- EMPLOYMENT_TYPE
ALTER TABLE EmploymentType
    ADD CONSTRAINT uq_employmenttype_title
        UNIQUE (Title);

 
-- EMPLOYEE
ALTER TABLE Employee
    ADD CONSTRAINT fk_employee_person
        FOREIGN KEY (Person_pesel) REFERENCES Person (Pesel);

ALTER TABLE Employee
    ADD CONSTRAINT fk_employee_position
        FOREIGN KEY (Position_id) REFERENCES Position (Id);

ALTER TABLE Employee
    ADD CONSTRAINT fk_employee_employmenttype
        FOREIGN KEY (EmploymentType_id) REFERENCES EmploymentType (Id);

ALTER TABLE Employee
    ADD CONSTRAINT uq_employee_person
        UNIQUE (Person_pesel);

ALTER TABLE Employee
    ADD CONSTRAINT chk_employee_salary
        CHECK (Salary > 0);

ALTER TABLE Employee
    ADD CONSTRAINT chk_employee_termination
        CHECK (Termination_date IS NULL OR Termination_date >= Hire_date);

 
-- TRAINING
ALTER TABLE Training
    ADD CONSTRAINT chk_training_dates
        CHECK (End_date IS NULL OR End_date >= Start_date);

 
-- REQUIRED_TRAINING
ALTER TABLE RequiredTraining
    ADD CONSTRAINT fk_reqtraining_training
        FOREIGN KEY (Training_id) REFERENCES Training (Id);

ALTER TABLE RequiredTraining
    ADD CONSTRAINT fk_reqtraining_position
        FOREIGN KEY (Position_id) REFERENCES Position (Id);

ALTER TABLE RequiredTraining
    ADD CONSTRAINT chk_reqtraining_mandatory
        CHECK (Mandatory IN ('Y', 'N'));

ALTER TABLE RequiredTraining
    ADD CONSTRAINT chk_reqtraining_frequency
        CHECK (Frequency_months IS NULL OR Frequency_months > 0);

 
-- COMPETENCE
ALTER TABLE Competence
    ADD CONSTRAINT fk_competence_employee
        FOREIGN KEY (Employee_id) REFERENCES Employee (Id) ON DELETE CASCADE;

ALTER TABLE Competence
    ADD CONSTRAINT fk_competence_training
        FOREIGN KEY (Training_id) REFERENCES Training (Id);

ALTER TABLE Competence
    ADD CONSTRAINT uq_competence
        UNIQUE (Employee_id, Training_id, Completion_date);

ALTER TABLE Competence
    ADD CONSTRAINT chk_competence_result
        CHECK (Result IS NULL OR Result IN ('pass', 'fail', 'in_progress'));

 
-- PASSENGER
ALTER TABLE Passenger
    ADD CONSTRAINT fk_passenger_person
        FOREIGN KEY (Person_pesel) REFERENCES Person (Pesel);

ALTER TABLE Passenger
    ADD CONSTRAINT fk_passenger_passport
        FOREIGN KEY (Passport_id) REFERENCES Passport (Id);

 
-- AIRPORT
ALTER TABLE Airport
    ADD CONSTRAINT uq_airport_iata
        UNIQUE (Iata_code);

ALTER TABLE Airport
    ADD CONSTRAINT chk_airport_iata_format
        CHECK (REGEXP_LIKE(Iata_code, '^[A-Z]{3}$'));

 
-- PARKING_SLOT
ALTER TABLE ParkingSlot
    ADD CONSTRAINT fk_parkingslot_airport
        FOREIGN KEY (Airport_id) REFERENCES Airport (Id);

ALTER TABLE ParkingSlot
    ADD CONSTRAINT uq_parkingslot_code
        UNIQUE (Slot_code, Airport_id);

 
-- AIRCRAFT_TYPE
ALTER TABLE AircraftType
    ADD CONSTRAINT chk_aircrafttype_fuel
        CHECK (Fuel_capacity_liters > 0);

ALTER TABLE AircraftType
    ADD CONSTRAINT chk_aircrafttype_pax
        CHECK (Max_passengers > 0);

 
-- AIRCRAFT
ALTER TABLE Aircraft
    ADD CONSTRAINT fk_aircraft_type
        FOREIGN KEY (AircraftType_id) REFERENCES AircraftType (Id);

ALTER TABLE Aircraft
    ADD CONSTRAINT uq_aircraft_registration
        UNIQUE (Registration_no);

ALTER TABLE Aircraft
    ADD CONSTRAINT chk_aircraft_status
        CHECK (Status IN ('active', 'maintenance', 'retired', 'stored'));

ALTER TABLE Aircraft
    ADD CONSTRAINT chk_aircraft_hours
        CHECK (Total_flight_hours >= 0);

ALTER TABLE Aircraft
    ADD CONSTRAINT chk_aircraft_cycles
        CHECK (Total_cycles >= 0);

 
-- FLIGHT_STATUS
ALTER TABLE FlightStatus
    ADD CONSTRAINT uq_flightstatus_name
        UNIQUE (Name);

ALTER TABLE FlightStatus
    ADD CONSTRAINT chk_flightstatus_name
        CHECK (Name IN (
            'scheduled', 'boarding', 'airborne',
            'landed', 'cancelled', 'diverted'
        ));

 
-- FLIGHT
ALTER TABLE Flight
    ADD CONSTRAINT fk_flight_origin
        FOREIGN KEY (Airport_origin_id) REFERENCES Airport (Id);

ALTER TABLE Flight
    ADD CONSTRAINT fk_flight_dest
        FOREIGN KEY (Airport_dest_id) REFERENCES Airport (Id);

ALTER TABLE Flight
    ADD CONSTRAINT fk_flight_aircraft
        FOREIGN KEY (Aircraft_id) REFERENCES Aircraft (Id);

ALTER TABLE Flight
    ADD CONSTRAINT fk_flight_status
        FOREIGN KEY (FlightStatus_id) REFERENCES FlightStatus (Id);

ALTER TABLE Flight
    ADD CONSTRAINT chk_flight_airports
        CHECK (Airport_origin_id <> Airport_dest_id);

ALTER TABLE Flight
    ADD CONSTRAINT chk_flight_times
        CHECK (Arrival_time IS NULL OR Arrival_time > Departure_time);

 
-- FLIGHT_CREW
ALTER TABLE FlightCrew
    ADD CONSTRAINT fk_flightcrew_employee
        FOREIGN KEY (Employee_id) REFERENCES Employee (Id);

ALTER TABLE FlightCrew
    ADD CONSTRAINT fk_flightcrew_flight
        FOREIGN KEY (Flight_id) REFERENCES Flight (Id);

 
-- EMERGENCY_LANDING
ALTER TABLE EmergencyLanding
    ADD CONSTRAINT fk_emergencylanding_airport
        FOREIGN KEY (Airport_id) REFERENCES Airport (Id);

ALTER TABLE EmergencyLanding
    ADD CONSTRAINT fk_emergencylanding_flight
        FOREIGN KEY (Flight_id) REFERENCES Flight (Id);

 
-- AIRCRAFT_PARKING
 
ALTER TABLE AircraftParking
    ADD CONSTRAINT fk_aircraftparking_slot
        FOREIGN KEY (ParkingSlot_id) REFERENCES ParkingSlot (Id);

ALTER TABLE AircraftParking
    ADD CONSTRAINT fk_aircraftparking_aircraft
        FOREIGN KEY (Aircraft_id) REFERENCES Aircraft (Id);

ALTER TABLE AircraftParking
    ADD CONSTRAINT fk_aircraftparking_flight
        FOREIGN KEY (Flight_id) REFERENCES Flight (Id);

ALTER TABLE AircraftParking
    ADD CONSTRAINT uq_aircraftparking_slot_time
        UNIQUE (ParkingSlot_id, Parked_from);

ALTER TABLE AircraftParking
    ADD CONSTRAINT chk_aircraftparking_dates
        CHECK (Parked_until IS NULL OR Parked_until > Parked_from);

 
-- MAINTENANCE_COMPANY
ALTER TABLE MaintenanceCompany
    ADD CONSTRAINT uq_maintenancecompany_name
        UNIQUE (Name);

 
-- AIRCRAFT_MAINTENANCE
ALTER TABLE AircraftMaintenance
    ADD CONSTRAINT fk_maintenance_company
        FOREIGN KEY (Company_id) REFERENCES MaintenanceCompany (Id);

ALTER TABLE AircraftMaintenance
    ADD CONSTRAINT fk_maintenance_aircraft
        FOREIGN KEY (Aircraft_id) REFERENCES Aircraft (Id);

ALTER TABLE AircraftMaintenance
    ADD CONSTRAINT chk_maintenance_dates
        CHECK (Next_service_date IS NULL OR Next_service_date > Service_date);

ALTER TABLE AircraftMaintenance
    ADD CONSTRAINT chk_maintenance_status
        CHECK (Status IN ('scheduled', 'in_progress', 'completed', 'cancelled'));

 
-- PRODUCT
ALTER TABLE Product
    ADD CONSTRAINT chk_product_price
        CHECK (Price >= 0);

 
-- RESERVATION
ALTER TABLE Reservation
    ADD CONSTRAINT fk_reservation_passenger
        FOREIGN KEY (Passenger_id) REFERENCES Passenger (Id);

ALTER TABLE Reservation
    ADD CONSTRAINT fk_reservation_flight
        FOREIGN KEY (Flight_id) REFERENCES Flight (Id);

ALTER TABLE Reservation
    ADD CONSTRAINT chk_reservation_seat_class
        CHECK (Seat_class IN (
            'economy', 'premium_economy', 'business', 'first'
        ));

ALTER TABLE Reservation
    ADD CONSTRAINT chk_reservation_status
        CHECK (Status IN (
            'pending', 'confirmed', 'cancelled', 'checked_in'
        ));

 
-- PAYMENT
ALTER TABLE Payment
    ADD CONSTRAINT fk_payment_reservation
        FOREIGN KEY (Reservation_id) REFERENCES Reservation (Id);

ALTER TABLE Payment
    ADD CONSTRAINT chk_payment_amount
        CHECK (Amount > 0);

ALTER TABLE Payment
    ADD CONSTRAINT chk_payment_status
        CHECK (Status IN ('pending', 'completed', 'refunded', 'failed'));

ALTER TABLE Payment
    ADD CONSTRAINT chk_payment_currency
        CHECK (REGEXP_LIKE(Currency, '^[A-Z]{3}$'));

 
-- BOARDING_PASS
ALTER TABLE Boarding_Pass
    ADD CONSTRAINT fk_boardingpass_reservation
        FOREIGN KEY (Reservation_id) REFERENCES Reservation (Id);

ALTER TABLE Boarding_Pass
    ADD CONSTRAINT uq_boardingpass_reservation
        UNIQUE (Reservation_id);

 
-- LUGGAGE
ALTER TABLE Luggage
    ADD CONSTRAINT fk_luggage_boardingpass
        FOREIGN KEY (Boarding_Pass_id) REFERENCES Boarding_Pass (Id);

ALTER TABLE Luggage
    ADD CONSTRAINT chk_luggage_weight
        CHECK (Weight_kg > 0 AND Weight_kg < 500);

 
-- ONBOARD_PURCHASE
ALTER TABLE Onboard_Purchase
    ADD CONSTRAINT fk_purchase_boardingpass
        FOREIGN KEY (Boarding_Pass_id) REFERENCES Boarding_Pass (Id);

ALTER TABLE Onboard_Purchase
    ADD CONSTRAINT fk_purchase_product
        FOREIGN KEY (Product_id) REFERENCES Product (Id);

ALTER TABLE Onboard_Purchase
    ADD CONSTRAINT chk_purchase_quantity
        CHECK (Quantity > 0);

ALTER TABLE Onboard_Purchase
    ADD CONSTRAINT chk_purchase_price
        CHECK (Unit_price >= 0);
