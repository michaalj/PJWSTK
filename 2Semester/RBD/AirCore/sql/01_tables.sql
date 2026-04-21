-- ============================================================
-- 01_tables.sql
-- DDL – table definitions only.
-- All constraints are in 02_constraints.sql.
-- All sequences + triggers are in 03_sequences.sql.
-- ============================================================

-- PERSON 
CREATE TABLE Person (
    Pesel           CHAR(11)        NOT NULL,
    First_name      VARCHAR2(40)    NOT NULL,
    Last_name       VARCHAR2(40)    NOT NULL,
    Date_of_birth   DATE            NOT NULL,
    Gender          CHAR(1)         NOT NULL,
    CONSTRAINT pk_person PRIMARY KEY (Pesel)
);

-- PASSPORT
-- NULL allowed on Passenger – domestic flights have no passport.
CREATE TABLE Passport (
    Id              NUMBER          NOT NULL,
    Expiry_date     DATE            NOT NULL,
    Person_pesel    CHAR(11)        NOT NULL,
    CONSTRAINT pk_passport PRIMARY KEY (Id)
);
 
-- POSITION  (job title lookup)
CREATE TABLE Position (
    Id              NUMBER          NOT NULL,
    Title           VARCHAR2(80)    NOT NULL,
    CONSTRAINT pk_position PRIMARY KEY (Id)
);

 
-- EMPLOYMENT_TYPE  (full-time, contract, etc.)
CREATE TABLE EmploymentType (
    Id              NUMBER          NOT NULL,
    Title           VARCHAR2(80)    NOT NULL,
    CONSTRAINT pk_employmenttype PRIMARY KEY (Id)
);

 
-- EMPLOYEE
-- Termination_date: NULL = currently employed.
CREATE TABLE Employee (
    Id                  NUMBER          NOT NULL,
    Salary              NUMBER(10,2)    NOT NULL,
    Hire_date           DATE            NOT NULL,
    Termination_date    DATE            NULL,
    Person_pesel        CHAR(11)        NOT NULL,
    Position_id         NUMBER          NOT NULL,
    EmploymentType_id   NUMBER          NOT NULL,
    CONSTRAINT pk_employee PRIMARY KEY (Id)
);

 
-- TRAINING
-- End_date NULL = training still in progress or not yet done.
CREATE TABLE Training (
    Id              NUMBER          NOT NULL,
    Description     VARCHAR2(200)   NOT NULL,
    Start_date      DATE            NOT NULL,
    End_date        DATE            NULL,
    CONSTRAINT pk_training PRIMARY KEY (Id)
);

 
-- REQUIRED_TRAINING  (M:N  Position <-> Training)
-- Mandatory: 'Y' / 'N'
-- Frequency_months: NULL = one-time only
CREATE TABLE RequiredTraining (
    Training_id         NUMBER          NOT NULL,
    Position_id         NUMBER          NOT NULL,
    Mandatory           CHAR(1)         NOT NULL,
    Frequency_months    NUMBER          NULL,
    CONSTRAINT pk_requiredtraining PRIMARY KEY (Training_id, Position_id)
);

 
-- COMPETENCE  (Employee <-> Training  M:N with result)
-- Surrogate PK allows the same employee to repeat a training.
-- Completion_date / Valid_until / Result: NULL while in progress.
CREATE TABLE Competence (
    Id                  NUMBER          NOT NULL,
    Employee_id         NUMBER          NOT NULL,
    Training_id         NUMBER          NOT NULL,
    Result              VARCHAR2(20)    NULL,
    Completion_date     DATE            NULL,
    Valid_until         DATE            NULL,
    CONSTRAINT pk_competence PRIMARY KEY (Id)
);

 
-- PASSENGER 
-- Passport_id: NULL allowed – domestic flights.
CREATE TABLE Passenger (
    Id              NUMBER          NOT NULL,
    Person_pesel    CHAR(11)        NOT NULL,
    Passport_id     NUMBER          NULL,
    CONSTRAINT pk_passenger PRIMARY KEY (Id)
);

 
-- AIRPORT
CREATE TABLE Airport (
    Id              NUMBER          NOT NULL,
    Name            VARCHAR2(60)    NOT NULL,
    Iata_code       CHAR(3)         NOT NULL,
    City            VARCHAR2(50)    NOT NULL,
    Country         VARCHAR2(50)    NOT NULL,
    CONSTRAINT pk_airport PRIMARY KEY (Id)
);

 
-- PARKING_SLOT
CREATE TABLE ParkingSlot (
    Id              NUMBER          NOT NULL,
    Slot_code       VARCHAR2(10)    NOT NULL,
    Airport_id      NUMBER          NOT NULL,
    CONSTRAINT pk_parkingslot PRIMARY KEY (Id)
);

 
-- AIRCRAFT_TYPE
CREATE TABLE AircraftType (
    Id                      NUMBER          NOT NULL,
    Model                   VARCHAR2(50)    NOT NULL,
    Fuel_capacity_liters    NUMBER          NOT NULL,
    Max_passengers          NUMBER          NOT NULL,
    CONSTRAINT pk_aircrafttype PRIMARY KEY (Id)
);

 
-- AIRCRAFT  (individual airframe)
-- Total_flight_hours / Total_cycles: default 0, updated after ops.
CREATE TABLE Aircraft (
    Id                  NUMBER          NOT NULL,
    Registration_no     VARCHAR2(20)    NOT NULL,
    Manufacture_date    DATE            NOT NULL,
    Status              VARCHAR2(20)    NOT NULL,
    AircraftType_id     NUMBER          NOT NULL,
    Total_flight_hours  NUMBER(8,1)     DEFAULT 0   NOT NULL,
    Total_cycles        NUMBER          DEFAULT 0   NOT NULL,
    CONSTRAINT pk_aircraft PRIMARY KEY (Id)
);

 
-- FLIGHT_STATUS  (lookup: scheduled, boarding, airborne …)
CREATE TABLE FlightStatus (
    Id              NUMBER          NOT NULL,
    Name            VARCHAR2(20)    NOT NULL,
    CONSTRAINT pk_flightstatus PRIMARY KEY (Id)
);

 
-- FLIGHT
-- Arrival_time NULL = not yet determined (cancelled / diverted).
CREATE TABLE Flight (
    Id                  NUMBER          NOT NULL,
    Departure_time      DATE            NOT NULL,
    Arrival_time        DATE            NULL,
    Airport_origin_id   NUMBER          NOT NULL,
    Airport_dest_id     NUMBER          NOT NULL,
    Aircraft_id         NUMBER          NOT NULL,
    FlightStatus_id     NUMBER          NOT NULL,
    CONSTRAINT pk_flight PRIMARY KEY (Id)
);

 
-- FLIGHT_CREW  (Employee <-> Flight  M:N)
CREATE TABLE FlightCrew (
    Employee_id     NUMBER          NOT NULL,
    Flight_id       NUMBER          NOT NULL,
    Role            VARCHAR2(40)    NOT NULL,
    CONSTRAINT pk_flightcrew PRIMARY KEY (Employee_id, Flight_id)
);

 
-- EMERGENCY_LANDING
CREATE TABLE EmergencyLanding (
    Id              NUMBER          NOT NULL,
    Landed_at       DATE            NOT NULL,
    Reason          VARCHAR2(255)   NOT NULL,
    Airport_id      NUMBER          NOT NULL,
    Flight_id       NUMBER          NOT NULL,
    CONSTRAINT pk_emergencylanding PRIMARY KEY (Id)
);

 
-- AIRCRAFT_PARKING  (which aircraft is on which slot, when)
-- Flight_id NULL = parked outside of active flight rotation.
-- Parked_until NULL = still parked.
CREATE TABLE AircraftParking (
    ParkingSlot_id  NUMBER          NOT NULL,
    Aircraft_id     NUMBER          NOT NULL,
    Parked_from     DATE            NOT NULL,
    Parked_until    DATE            NULL,
    Flight_id       NUMBER          NULL,
    CONSTRAINT pk_aircraftparking PRIMARY KEY (ParkingSlot_id, Aircraft_id)
);

 
-- MAINTENANCE_COMPANY
CREATE TABLE MaintenanceCompany (
    Id              NUMBER          NOT NULL,
    Name            VARCHAR2(100)   NOT NULL,
    Location        VARCHAR2(50)    NOT NULL,
    CONSTRAINT pk_maintenancecompany PRIMARY KEY (Id)
);

 
-- AIRCRAFT_MAINTENANCE  (Aircraft <-> MaintenanceCompany M:N)
-- Next_service_date NULL = not yet scheduled.
-- Description CLOB NULL = filled after completion.
CREATE TABLE AircraftMaintenance (
    Company_id          NUMBER          NOT NULL,
    Aircraft_id         NUMBER          NOT NULL,
    Service_date        DATE            NOT NULL,
    Next_service_date   DATE            NULL,
    Status              VARCHAR2(20)    NOT NULL,
    Description         CLOB            NULL,
    CONSTRAINT pk_aircraftmaintenance PRIMARY KEY (Company_id, Aircraft_id)
);

 
-- PRODUCT  (in-flight catalogue)
CREATE TABLE Product (
    Id              NUMBER          NOT NULL,
    Name            VARCHAR2(50)    NOT NULL,
    Price           NUMBER(9,2)     NOT NULL,
    Category        VARCHAR2(20)    NOT NULL,
    CONSTRAINT pk_product PRIMARY KEY (Id)
);

 
-- RESERVATION  (Passenger books a seat on a Flight)
-- Status: pending → confirmed → checked_in / cancelled.
CREATE TABLE Reservation (
    Id              NUMBER          NOT NULL,
    Reserved_at     DATE            DEFAULT SYSDATE     NOT NULL,
    Seat_class      VARCHAR2(20)    NOT NULL,
    Passenger_id    NUMBER          NOT NULL,
    Flight_id       NUMBER          NOT NULL,
    Status          VARCHAR2(20)    DEFAULT 'pending'   NOT NULL,
    CONSTRAINT pk_reservation PRIMARY KEY (Id)
);

 
-- PAYMENT  (one Reservation may have multiple partial payments)
-- Paid_at / Status / Currency always required at insert.
CREATE TABLE Payment (
    Id              NUMBER          NOT NULL,
    Paid_at         DATE            DEFAULT SYSDATE     NOT NULL,
    Method          VARCHAR2(50)    NOT NULL,
    Amount          NUMBER(9,2)     NOT NULL,
    Currency        CHAR(3)         DEFAULT 'PLN'       NOT NULL,
    Status          VARCHAR2(20)    DEFAULT 'pending'   NOT NULL,
    Reservation_id  NUMBER          NOT NULL,
    CONSTRAINT pk_payment PRIMARY KEY (Id)
);

 
-- BOARDING_PASS  (issued per Reservation)
-- Boarding_time NULL = not yet assigned (early web check-in).
-- Passenger_id / Flight_id intentionally removed – derive via
-- Reservation JOIN.
CREATE TABLE Boarding_Pass (
    Id              NUMBER          NOT NULL,
    Seat_no         VARCHAR2(3)     NOT NULL,
    Gate            VARCHAR2(3)     NOT NULL,
    Boarding_time   DATE            NULL,
    Reservation_id  NUMBER          NOT NULL,
    CONSTRAINT pk_boardingpass PRIMARY KEY (Id)
);

 
-- LUGGAGE  (checked bags linked to a boarding pass)
CREATE TABLE Luggage (
    Id                  NUMBER          NOT NULL,
    Description         VARCHAR2(20)    NOT NULL,
    Weight_kg           NUMBER(5,2)     NOT NULL,
    Boarding_Pass_id    NUMBER          NOT NULL,
    CONSTRAINT pk_luggage PRIMARY KEY (Id)
);

 
-- ONBOARD_PURCHASE  (in-flight sales per boarding pass)
-- Purchased_at defaults to current timestamp.
CREATE TABLE Onboard_Purchase (
    Id                  NUMBER          NOT NULL,
    Boarding_Pass_id    NUMBER          NOT NULL,
    Product_id          NUMBER          NOT NULL,
    Quantity            NUMBER          NOT NULL,
    Unit_price          NUMBER(9,2)     NOT NULL,
    Purchased_at        DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pk_onboardpurchase PRIMARY KEY (Id)
);
