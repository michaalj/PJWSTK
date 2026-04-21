-- ============================================================
-- 02_create.sql  |  PL/SQL  |  Oracle SQL
-- DDL: CREATE TABLE + all FK, CHECK, UNIQUE constraints.
-- PKs are NUMBER NOT NULL; auto-increment via sequences
-- and BEFORE INSERT triggers defined in 03_sequences.sql.
-- ============================================================

-- ------------------------------------------------------------
-- PERSON  (ISA super-type for Employee and Passenger)
-- ------------------------------------------------------------
CREATE TABLE Person (
    Pesel           CHAR(11)        NOT NULL,
    First_name      VARCHAR2(40)    NOT NULL,
    Last_name       VARCHAR2(40)    NOT NULL,
    Date_of_birth   DATE            NOT NULL,
    Gender          CHAR(1)         NOT NULL,
    CONSTRAINT pk_person          PRIMARY KEY (Pesel),
    CONSTRAINT chk_person_gender  CHECK (Gender IN ('M', 'F', 'O'))
);

-- ------------------------------------------------------------
-- PASSPORT
-- ------------------------------------------------------------
CREATE TABLE Passport (
    Id              NUMBER          NOT NULL,
    Expiry_date     DATE            NOT NULL,
    Person_pesel    CHAR(11)        NOT NULL,
    CONSTRAINT pk_passport         PRIMARY KEY (Id),
    CONSTRAINT uq_passport_person  UNIQUE (Person_pesel),
    CONSTRAINT chk_passport_expiry CHECK (Expiry_date > DATE '2000-01-01')
);

-- ------------------------------------------------------------
-- POSITION  (job title lookup)
-- ------------------------------------------------------------
CREATE TABLE Position (
    Id              NUMBER          NOT NULL,
    Title           VARCHAR2(80)    NOT NULL,
    CONSTRAINT pk_position       PRIMARY KEY (Id),
    CONSTRAINT uq_position_title UNIQUE (Title)
);

-- ------------------------------------------------------------
-- EMPLOYMENT_TYPE
-- ------------------------------------------------------------
CREATE TABLE EmploymentType (
    Id              NUMBER          NOT NULL,
    Title           VARCHAR2(80)    NOT NULL,
    CONSTRAINT pk_employmenttype       PRIMARY KEY (Id),
    CONSTRAINT uq_employmenttype_title UNIQUE (Title)
);

-- ------------------------------------------------------------
-- EMPLOYEE  (sub-type of Person)
-- ------------------------------------------------------------
CREATE TABLE Employee (
    Id                  NUMBER          NOT NULL,
    Salary              NUMBER(10,2)    NOT NULL,
    Hire_date           DATE            NOT NULL,
    Termination_date    DATE            NULL,
    Person_pesel        CHAR(11)        NOT NULL,
    Position_id         NUMBER          NOT NULL,
    EmploymentType_id   NUMBER          NOT NULL,
    CONSTRAINT pk_employee           PRIMARY KEY (Id),
    CONSTRAINT uq_employee_person    UNIQUE (Person_pesel),
    CONSTRAINT chk_employee_salary   CHECK (Salary > 0),
    CONSTRAINT chk_employee_term     CHECK (Termination_date IS NULL
                                         OR Termination_date >= Hire_date)
);

-- ------------------------------------------------------------
-- TRAINING
-- ------------------------------------------------------------
CREATE TABLE Training (
    Id              NUMBER          NOT NULL,
    Description     VARCHAR2(200)   NOT NULL,
    Start_date      DATE            NOT NULL,
    End_date        DATE            NULL,
    CONSTRAINT pk_training       PRIMARY KEY (Id),
    CONSTRAINT chk_training_dates CHECK (End_date IS NULL OR End_date >= Start_date)
);

-- ------------------------------------------------------------
-- REQUIRED_TRAINING  (Position <-> Training  M:N)
-- ------------------------------------------------------------
CREATE TABLE RequiredTraining (
    Training_id         NUMBER      NOT NULL,
    Position_id         NUMBER      NOT NULL,
    Mandatory           CHAR(1)     NOT NULL,
    Frequency_months    NUMBER      NULL,
    CONSTRAINT pk_requiredtraining      PRIMARY KEY (Training_id, Position_id),
    CONSTRAINT chk_reqtraining_mand     CHECK (Mandatory IN ('Y', 'N')),
    CONSTRAINT chk_reqtraining_freq     CHECK (Frequency_months IS NULL
                                            OR Frequency_months > 0)
);

-- ------------------------------------------------------------
-- COMPETENCE  (Employee <-> Training  M:N with result)
-- Surrogate PK allows repeated training (refresher courses).
-- ------------------------------------------------------------
CREATE TABLE Competence (
    Id                  NUMBER          NOT NULL,
    Employee_id         NUMBER          NOT NULL,
    Training_id         NUMBER          NOT NULL,
    Result              VARCHAR2(20)    NULL,
    Completion_date     DATE            NULL,
    Valid_until         DATE            NULL,
    CONSTRAINT pk_competence       PRIMARY KEY (Id),
    CONSTRAINT uq_competence       UNIQUE (Employee_id, Training_id, Completion_date),
    CONSTRAINT chk_competence_res  CHECK (Result IS NULL
                                      OR Result IN ('pass', 'fail', 'in_progress'))
);

-- ------------------------------------------------------------
-- PASSENGER  (sub-type of Person)
-- Passport_id NULL = domestic flight passenger.
-- ------------------------------------------------------------
CREATE TABLE Passenger (
    Id              NUMBER      NOT NULL,
    Person_pesel    CHAR(11)    NOT NULL,
    Passport_id     NUMBER      NULL,
    CONSTRAINT pk_passenger PRIMARY KEY (Id)
);

-- ------------------------------------------------------------
-- AIRPORT
-- ------------------------------------------------------------
CREATE TABLE Airport (
    Id              NUMBER          NOT NULL,
    Name            VARCHAR2(60)    NOT NULL,
    Iata_code       CHAR(3)         NOT NULL,
    City            VARCHAR2(50)    NOT NULL,
    Country         VARCHAR2(50)    NOT NULL,
    CONSTRAINT pk_airport          PRIMARY KEY (Id),
    CONSTRAINT uq_airport_iata     UNIQUE (Iata_code),
    CONSTRAINT chk_airport_iata    CHECK (REGEXP_LIKE(Iata_code, '^[A-Z]{3}$'))
);

-- ------------------------------------------------------------
-- PARKING_SLOT
-- ------------------------------------------------------------
CREATE TABLE ParkingSlot (
    Id              NUMBER          NOT NULL,
    Slot_code       VARCHAR2(10)    NOT NULL,
    Airport_id      NUMBER          NOT NULL,
    CONSTRAINT pk_parkingslot      PRIMARY KEY (Id),
    CONSTRAINT uq_parkingslot_code UNIQUE (Slot_code, Airport_id)
);

-- ------------------------------------------------------------
-- AIRCRAFT_TYPE  (model-level data shared across aircraft)
-- ------------------------------------------------------------
CREATE TABLE AircraftType (
    Id                      NUMBER          NOT NULL,
    Model                   VARCHAR2(50)    NOT NULL,
    Fuel_capacity_liters    NUMBER          NOT NULL,
    Max_passengers          NUMBER          NOT NULL,
    CONSTRAINT pk_aircrafttype      PRIMARY KEY (Id),
    CONSTRAINT chk_actype_fuel      CHECK (Fuel_capacity_liters > 0),
    CONSTRAINT chk_actype_pax       CHECK (Max_passengers > 0)
);

-- ------------------------------------------------------------
-- AIRCRAFT  (individual airframe)
-- ------------------------------------------------------------
CREATE TABLE Aircraft (
    Id                  NUMBER          NOT NULL,
    Registration_no     VARCHAR2(20)    NOT NULL,
    Manufacture_date    DATE            NOT NULL,
    Status              VARCHAR2(20)    DEFAULT 'active'  NOT NULL,
    AircraftType_id     NUMBER          NOT NULL,
    Total_flight_hours  NUMBER(8,1)     DEFAULT 0        NOT NULL,
    Total_cycles        NUMBER          DEFAULT 0        NOT NULL,
    CONSTRAINT pk_aircraft          PRIMARY KEY (Id),
    CONSTRAINT uq_aircraft_reg      UNIQUE (Registration_no),
    CONSTRAINT chk_aircraft_status  CHECK (Status IN ('active','maintenance','retired','stored')),
    CONSTRAINT chk_aircraft_hours   CHECK (Total_flight_hours >= 0),
    CONSTRAINT chk_aircraft_cycles  CHECK (Total_cycles >= 0)
);

-- ------------------------------------------------------------
-- FLIGHT_STATUS  (lookup)
-- ------------------------------------------------------------
CREATE TABLE FlightStatus (
    Id              NUMBER          NOT NULL,
    Name            VARCHAR2(20)    NOT NULL,
    CONSTRAINT pk_flightstatus      PRIMARY KEY (Id),
    CONSTRAINT uq_flightstatus_name UNIQUE (Name),
    CONSTRAINT chk_flightstatus     CHECK (Name IN (
        'scheduled','boarding','airborne','landed','cancelled','diverted'))
);

-- ------------------------------------------------------------
-- FLIGHT
-- ------------------------------------------------------------
CREATE TABLE Flight (
    Id                  NUMBER          NOT NULL,
    Departure_time      DATE            NOT NULL,
    Arrival_time        DATE            NULL,
    Airport_origin_id   NUMBER          NOT NULL,
    Airport_dest_id     NUMBER          NOT NULL,
    Aircraft_id         NUMBER          NOT NULL,
    FlightStatus_id     NUMBER          NOT NULL,
    CONSTRAINT pk_flight            PRIMARY KEY (Id),
    CONSTRAINT chk_flight_airports  CHECK (Airport_origin_id <> Airport_dest_id),
    CONSTRAINT chk_flight_times     CHECK (Arrival_time IS NULL
                                       OR Arrival_time > Departure_time)
);

-- ------------------------------------------------------------
-- FLIGHT_CREW  (Employee <-> Flight  M:N)
-- ------------------------------------------------------------
CREATE TABLE FlightCrew (
    Employee_id     NUMBER          NOT NULL,
    Flight_id       NUMBER          NOT NULL,
    Role            VARCHAR2(40)    NOT NULL,
    CONSTRAINT pk_flightcrew PRIMARY KEY (Employee_id, Flight_id)
);

-- ------------------------------------------------------------
-- EMERGENCY_LANDING
-- ------------------------------------------------------------
CREATE TABLE EmergencyLanding (
    Id              NUMBER          NOT NULL,
    Landed_at       DATE            NOT NULL,
    Reason          VARCHAR2(255)   NOT NULL,
    Airport_id      NUMBER          NOT NULL,
    Flight_id       NUMBER          NOT NULL,
    CONSTRAINT pk_emergencylanding PRIMARY KEY (Id)
);

-- ------------------------------------------------------------
-- AIRCRAFT_PARKING
-- Flight_id NULL = parked outside active flight rotation.
-- ------------------------------------------------------------
CREATE TABLE AircraftParking (
    ParkingSlot_id  NUMBER      NOT NULL,
    Aircraft_id     NUMBER      NOT NULL,
    Parked_from     DATE        NOT NULL,
    Parked_until    DATE        NULL,
    Flight_id       NUMBER      NULL,
    CONSTRAINT pk_aircraftparking       PRIMARY KEY (ParkingSlot_id, Aircraft_id),
    CONSTRAINT uq_aircraftparking_time  UNIQUE (ParkingSlot_id, Parked_from),
    CONSTRAINT chk_aircraftparking_dates CHECK (Parked_until IS NULL
                                             OR Parked_until > Parked_from)
);

-- ------------------------------------------------------------
-- MAINTENANCE_COMPANY
-- ------------------------------------------------------------
CREATE TABLE MaintenanceCompany (
    Id              NUMBER          NOT NULL,
    Name            VARCHAR2(100)   NOT NULL,
    Location        VARCHAR2(50)    NOT NULL,
    CONSTRAINT pk_maintenancecompany   PRIMARY KEY (Id),
    CONSTRAINT uq_maintenancecompany   UNIQUE (Name)
);

-- ------------------------------------------------------------
-- AIRCRAFT_MAINTENANCE  (Aircraft <-> MaintenanceCompany  M:N)
-- ------------------------------------------------------------
CREATE TABLE AircraftMaintenance (
    Company_id          NUMBER          NOT NULL,
    Aircraft_id         NUMBER          NOT NULL,
    Service_date        DATE            NOT NULL,
    Next_service_date   DATE            NULL,
    Status              VARCHAR2(20)    DEFAULT 'scheduled'  NOT NULL,
    Description         CLOB            NULL,
    CONSTRAINT pk_aircraftmaintenance   PRIMARY KEY (Company_id, Aircraft_id),
    CONSTRAINT chk_maintenance_dates    CHECK (Next_service_date IS NULL
                                           OR Next_service_date > Service_date),
    CONSTRAINT chk_maintenance_status   CHECK (Status IN (
        'scheduled','in_progress','completed','cancelled'))
);

-- ------------------------------------------------------------
-- PRODUCT
-- ------------------------------------------------------------
CREATE TABLE Product (
    Id              NUMBER          NOT NULL,
    Name            VARCHAR2(50)    NOT NULL,
    Price           NUMBER(9,2)     NOT NULL,
    Category        VARCHAR2(20)    NOT NULL,
    CONSTRAINT pk_product       PRIMARY KEY (Id),
    CONSTRAINT chk_product_price CHECK (Price >= 0)
);

-- ------------------------------------------------------------
-- RESERVATION
-- ------------------------------------------------------------
CREATE TABLE Reservation (
    Id              NUMBER          NOT NULL,
    Reserved_at     DATE            DEFAULT SYSDATE     NOT NULL,
    Seat_class      VARCHAR2(20)    NOT NULL,
    Passenger_id    NUMBER          NOT NULL,
    Flight_id       NUMBER          NOT NULL,
    Status          VARCHAR2(20)    DEFAULT 'pending'   NOT NULL,
    CONSTRAINT pk_reservation           PRIMARY KEY (Id),
    CONSTRAINT chk_reservation_class    CHECK (Seat_class IN (
        'economy','premium_economy','business','first')),
    CONSTRAINT chk_reservation_status   CHECK (Status IN (
        'pending','confirmed','cancelled','checked_in'))
);

-- ------------------------------------------------------------
-- PAYMENT
-- ------------------------------------------------------------
CREATE TABLE Payment (
    Id              NUMBER          NOT NULL,
    Paid_at         DATE            DEFAULT SYSDATE     NOT NULL,
    Method          VARCHAR2(50)    NOT NULL,
    Amount          NUMBER(9,2)     NOT NULL,
    Currency        CHAR(3)         DEFAULT 'PLN'       NOT NULL,
    Status          VARCHAR2(20)    DEFAULT 'pending'   NOT NULL,
    Reservation_id  NUMBER          NOT NULL,
    CONSTRAINT pk_payment           PRIMARY KEY (Id),
    CONSTRAINT chk_payment_amount   CHECK (Amount > 0),
    CONSTRAINT chk_payment_status   CHECK (Status IN (
        'pending','completed','refunded','failed')),
    CONSTRAINT chk_payment_currency CHECK (REGEXP_LIKE(Currency, '^[A-Z]{3}$'))
);

-- ------------------------------------------------------------
-- BOARDING_PASS
-- Boarding_time NULL = not yet assigned (early web check-in).
-- ------------------------------------------------------------
CREATE TABLE Boarding_Pass (
    Id              NUMBER          NOT NULL,
    Seat_no         VARCHAR2(3)     NOT NULL,
    Gate            VARCHAR2(3)     NOT NULL,
    Boarding_time   DATE            NULL,
    Reservation_id  NUMBER          NOT NULL,
    CONSTRAINT pk_boardingpass          PRIMARY KEY (Id),
    CONSTRAINT uq_boardingpass_res      UNIQUE (Reservation_id)
);

-- ------------------------------------------------------------
-- LUGGAGE
-- ------------------------------------------------------------
CREATE TABLE Luggage (
    Id                  NUMBER          NOT NULL,
    Description         VARCHAR2(20)    NOT NULL,
    Weight_kg           NUMBER(5,2)     NOT NULL,
    Boarding_Pass_id    NUMBER          NOT NULL,
    CONSTRAINT pk_luggage           PRIMARY KEY (Id),
    CONSTRAINT chk_luggage_weight   CHECK (Weight_kg > 0 AND Weight_kg < 500)
);

-- ------------------------------------------------------------
-- ONBOARD_PURCHASE
-- ------------------------------------------------------------
CREATE TABLE Onboard_Purchase (
    Id                  NUMBER          NOT NULL,
    Boarding_Pass_id    NUMBER          NOT NULL,
    Product_id          NUMBER          NOT NULL,
    Quantity            NUMBER          NOT NULL,
    Unit_price          NUMBER(9,2)     NOT NULL,
    Purchased_at        DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pk_onboardpurchase       PRIMARY KEY (Id),
    CONSTRAINT chk_purchase_qty         CHECK (Quantity > 0),
    CONSTRAINT chk_purchase_price       CHECK (Unit_price >= 0)
);

-- ============================================================
-- FOREIGN KEY CONSTRAINTS
-- ============================================================

ALTER TABLE Passport         ADD CONSTRAINT fk_passport_person       FOREIGN KEY (Person_pesel)      REFERENCES Person (Pesel);
ALTER TABLE Employee         ADD CONSTRAINT fk_employee_person        FOREIGN KEY (Person_pesel)      REFERENCES Person (Pesel);
ALTER TABLE Employee         ADD CONSTRAINT fk_employee_position      FOREIGN KEY (Position_id)       REFERENCES Position (Id);
ALTER TABLE Employee         ADD CONSTRAINT fk_employee_emptype       FOREIGN KEY (EmploymentType_id) REFERENCES EmploymentType (Id);
ALTER TABLE RequiredTraining ADD CONSTRAINT fk_reqtrain_training      FOREIGN KEY (Training_id)       REFERENCES Training (Id);
ALTER TABLE RequiredTraining ADD CONSTRAINT fk_reqtrain_position      FOREIGN KEY (Position_id)       REFERENCES Position (Id);
ALTER TABLE Competence       ADD CONSTRAINT fk_competence_employee    FOREIGN KEY (Employee_id)       REFERENCES Employee (Id) ON DELETE CASCADE;
ALTER TABLE Competence       ADD CONSTRAINT fk_competence_training    FOREIGN KEY (Training_id)       REFERENCES Training (Id);
ALTER TABLE Passenger        ADD CONSTRAINT fk_passenger_person       FOREIGN KEY (Person_pesel)      REFERENCES Person (Pesel);
ALTER TABLE Passenger        ADD CONSTRAINT fk_passenger_passport     FOREIGN KEY (Passport_id)       REFERENCES Passport (Id);
ALTER TABLE ParkingSlot      ADD CONSTRAINT fk_parkingslot_airport    FOREIGN KEY (Airport_id)        REFERENCES Airport (Id);
ALTER TABLE Aircraft         ADD CONSTRAINT fk_aircraft_type          FOREIGN KEY (AircraftType_id)   REFERENCES AircraftType (Id);
ALTER TABLE Flight           ADD CONSTRAINT fk_flight_origin          FOREIGN KEY (Airport_origin_id) REFERENCES Airport (Id);
ALTER TABLE Flight           ADD CONSTRAINT fk_flight_dest            FOREIGN KEY (Airport_dest_id)   REFERENCES Airport (Id);
ALTER TABLE Flight           ADD CONSTRAINT fk_flight_aircraft        FOREIGN KEY (Aircraft_id)       REFERENCES Aircraft (Id);
ALTER TABLE Flight           ADD CONSTRAINT fk_flight_status          FOREIGN KEY (FlightStatus_id)   REFERENCES FlightStatus (Id);
ALTER TABLE FlightCrew       ADD CONSTRAINT fk_flightcrew_employee    FOREIGN KEY (Employee_id)       REFERENCES Employee (Id);
ALTER TABLE FlightCrew       ADD CONSTRAINT fk_flightcrew_flight      FOREIGN KEY (Flight_id)         REFERENCES Flight (Id);
ALTER TABLE EmergencyLanding ADD CONSTRAINT fk_emergency_airport      FOREIGN KEY (Airport_id)        REFERENCES Airport (Id);
ALTER TABLE EmergencyLanding ADD CONSTRAINT fk_emergency_flight       FOREIGN KEY (Flight_id)         REFERENCES Flight (Id);
ALTER TABLE AircraftParking  ADD CONSTRAINT fk_parking_slot           FOREIGN KEY (ParkingSlot_id)    REFERENCES ParkingSlot (Id);
ALTER TABLE AircraftParking  ADD CONSTRAINT fk_parking_aircraft       FOREIGN KEY (Aircraft_id)       REFERENCES Aircraft (Id);
ALTER TABLE AircraftParking  ADD CONSTRAINT fk_parking_flight         FOREIGN KEY (Flight_id)         REFERENCES Flight (Id);
ALTER TABLE AircraftMaintenance ADD CONSTRAINT fk_maint_company       FOREIGN KEY (Company_id)        REFERENCES MaintenanceCompany (Id);
ALTER TABLE AircraftMaintenance ADD CONSTRAINT fk_maint_aircraft      FOREIGN KEY (Aircraft_id)       REFERENCES Aircraft (Id);
ALTER TABLE Reservation      ADD CONSTRAINT fk_reservation_passenger  FOREIGN KEY (Passenger_id)      REFERENCES Passenger (Id);
ALTER TABLE Reservation      ADD CONSTRAINT fk_reservation_flight     FOREIGN KEY (Flight_id)         REFERENCES Flight (Id);
ALTER TABLE Payment          ADD CONSTRAINT fk_payment_reservation    FOREIGN KEY (Reservation_id)    REFERENCES Reservation (Id);
ALTER TABLE Boarding_Pass    ADD CONSTRAINT fk_boardingpass_res       FOREIGN KEY (Reservation_id)    REFERENCES Reservation (Id);
ALTER TABLE Luggage          ADD CONSTRAINT fk_luggage_boardingpass   FOREIGN KEY (Boarding_Pass_id)  REFERENCES Boarding_Pass (Id);
ALTER TABLE Onboard_Purchase ADD CONSTRAINT fk_purchase_boardingpass  FOREIGN KEY (Boarding_Pass_id)  REFERENCES Boarding_Pass (Id);
ALTER TABLE Onboard_Purchase ADD CONSTRAINT fk_purchase_product       FOREIGN KEY (Product_id)        REFERENCES Product (Id);

-- ============================================================
-- INDEXES on FK columns (Oracle does not auto-index FKs)
-- ============================================================

CREATE INDEX idx_passport_person        ON Passport         (Person_pesel);
CREATE INDEX idx_employee_person        ON Employee         (Person_pesel);
CREATE INDEX idx_employee_position      ON Employee         (Position_id);
CREATE INDEX idx_employee_emptype       ON Employee         (EmploymentType_id);
CREATE INDEX idx_reqtrain_training      ON RequiredTraining (Training_id);
CREATE INDEX idx_reqtrain_position      ON RequiredTraining (Position_id);
CREATE INDEX idx_competence_employee    ON Competence       (Employee_id);
CREATE INDEX idx_competence_training    ON Competence       (Training_id);
CREATE INDEX idx_passenger_person       ON Passenger        (Person_pesel);
CREATE INDEX idx_passenger_passport     ON Passenger        (Passport_id);
CREATE INDEX idx_parkingslot_airport    ON ParkingSlot      (Airport_id);
CREATE INDEX idx_aircraft_type          ON Aircraft         (AircraftType_id);
CREATE INDEX idx_flight_origin          ON Flight           (Airport_origin_id);
CREATE INDEX idx_flight_dest            ON Flight           (Airport_dest_id);
CREATE INDEX idx_flight_aircraft        ON Flight           (Aircraft_id);
CREATE INDEX idx_flight_status          ON Flight           (FlightStatus_id);
CREATE INDEX idx_flight_departure       ON Flight           (Departure_time);
CREATE INDEX idx_flightcrew_employee    ON FlightCrew       (Employee_id);
CREATE INDEX idx_flightcrew_flight      ON FlightCrew       (Flight_id);
CREATE INDEX idx_emergency_airport      ON EmergencyLanding (Airport_id);
CREATE INDEX idx_emergency_flight       ON EmergencyLanding (Flight_id);
CREATE INDEX idx_parking_aircraft       ON AircraftParking  (Aircraft_id);
CREATE INDEX idx_parking_flight         ON AircraftParking  (Flight_id);
CREATE INDEX idx_maint_company          ON AircraftMaintenance (Company_id);
CREATE INDEX idx_maint_aircraft         ON AircraftMaintenance (Aircraft_id);
CREATE INDEX idx_reservation_passenger  ON Reservation      (Passenger_id);
CREATE INDEX idx_reservation_flight     ON Reservation      (Flight_id);
CREATE INDEX idx_reservation_status     ON Reservation      (Status);
CREATE INDEX idx_payment_reservation    ON Payment          (Reservation_id);
CREATE INDEX idx_payment_status         ON Payment          (Status);
CREATE INDEX idx_boardingpass_res       ON Boarding_Pass    (Reservation_id);
CREATE INDEX idx_luggage_boardingpass   ON Luggage          (Boarding_Pass_id);
CREATE INDEX idx_purchase_boardingpass  ON Onboard_Purchase (Boarding_Pass_id);
CREATE INDEX idx_purchase_product       ON Onboard_Purchase (Product_id);
