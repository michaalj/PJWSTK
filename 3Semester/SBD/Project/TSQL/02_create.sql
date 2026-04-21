-- ============================================================
-- 02_create.sql  |  T-SQL  |  SQL Server
-- DDL: CREATE TABLE with IDENTITY columns + all constraints.
-- No separate sequences file – IDENTITY(1,1) handles auto-increment.
-- GO separates batches; constraints applied inline and via ALTER.
-- ============================================================

CREATE TABLE Person (
    Pesel           CHAR(11)        NOT NULL,
    First_name      NVARCHAR(40)    NOT NULL,
    Last_name       NVARCHAR(40)    NOT NULL,
    Date_of_birth   DATE            NOT NULL,
    Gender          CHAR(1)         NOT NULL,
    CONSTRAINT pk_person          PRIMARY KEY (Pesel),
    CONSTRAINT chk_person_gender  CHECK (Gender IN ('M','F','O'))
);
GO

CREATE TABLE Passport (
    Id              INT             NOT NULL IDENTITY(1,1),
    Expiry_date     DATE            NOT NULL,
    Person_pesel    CHAR(11)        NOT NULL,
    CONSTRAINT pk_passport          PRIMARY KEY (Id),
    CONSTRAINT uq_passport_person   UNIQUE (Person_pesel),
    CONSTRAINT chk_passport_expiry  CHECK (Expiry_date > '2000-01-01')
);
GO

CREATE TABLE Position (
    Id              INT             NOT NULL IDENTITY(1,1),
    Title           NVARCHAR(80)    NOT NULL,
    CONSTRAINT pk_position      PRIMARY KEY (Id),
    CONSTRAINT uq_position_title UNIQUE (Title)
);
GO

CREATE TABLE EmploymentType (
    Id              INT             NOT NULL IDENTITY(1,1),
    Title           NVARCHAR(80)    NOT NULL,
    CONSTRAINT pk_employmenttype        PRIMARY KEY (Id),
    CONSTRAINT uq_employmenttype_title  UNIQUE (Title)
);
GO

CREATE TABLE Employee (
    Id                  INT             NOT NULL IDENTITY(1,1),
    Salary              DECIMAL(10,2)   NOT NULL,
    Hire_date           DATE            NOT NULL,
    Termination_date    DATE            NULL,
    Person_pesel        CHAR(11)        NOT NULL,
    Position_id         INT             NOT NULL,
    EmploymentType_id   INT             NOT NULL,
    CONSTRAINT pk_employee          PRIMARY KEY (Id),
    CONSTRAINT uq_employee_person   UNIQUE (Person_pesel),
    CONSTRAINT chk_employee_salary  CHECK (Salary > 0),
    CONSTRAINT chk_employee_term    CHECK (Termination_date IS NULL
                                       OR Termination_date >= Hire_date)
);
GO

CREATE TABLE Training (
    Id              INT             NOT NULL IDENTITY(1,1),
    Description     NVARCHAR(200)   NOT NULL,
    Start_date      DATE            NOT NULL,
    End_date        DATE            NULL,
    CONSTRAINT pk_training          PRIMARY KEY (Id),
    CONSTRAINT chk_training_dates   CHECK (End_date IS NULL OR End_date >= Start_date)
);
GO

CREATE TABLE RequiredTraining (
    Training_id         INT         NOT NULL,
    Position_id         INT         NOT NULL,
    Mandatory           CHAR(1)     NOT NULL,
    Frequency_months    INT         NULL,
    CONSTRAINT pk_requiredtraining      PRIMARY KEY (Training_id, Position_id),
    CONSTRAINT chk_reqtraining_mand     CHECK (Mandatory IN ('Y','N')),
    CONSTRAINT chk_reqtraining_freq     CHECK (Frequency_months IS NULL
                                            OR Frequency_months > 0)
);
GO

CREATE TABLE Competence (
    Id                  INT             NOT NULL IDENTITY(1,1),
    Employee_id         INT             NOT NULL,
    Training_id         INT             NOT NULL,
    Result              NVARCHAR(20)    NULL,
    Completion_date     DATE            NULL,
    Valid_until         DATE            NULL,
    CONSTRAINT pk_competence        PRIMARY KEY (Id),
    CONSTRAINT uq_competence        UNIQUE (Employee_id, Training_id, Completion_date),
    CONSTRAINT chk_competence_res   CHECK (Result IS NULL
                                       OR Result IN ('pass','fail','in_progress'))
);
GO

CREATE TABLE Passenger (
    Id              INT         NOT NULL IDENTITY(1,1),
    Person_pesel    CHAR(11)    NOT NULL,
    Passport_id     INT         NULL,
    CONSTRAINT pk_passenger PRIMARY KEY (Id)
);
GO

CREATE TABLE Airport (
    Id              INT             NOT NULL IDENTITY(1,1),
    Name            NVARCHAR(60)    NOT NULL,
    Iata_code       CHAR(3)         NOT NULL,
    City            NVARCHAR(50)    NOT NULL,
    Country         NVARCHAR(50)    NOT NULL,
    CONSTRAINT pk_airport           PRIMARY KEY (Id),
    CONSTRAINT uq_airport_iata      UNIQUE (Iata_code),
    CONSTRAINT chk_airport_iata     CHECK (Iata_code LIKE '[A-Z][A-Z][A-Z]')
);
GO

CREATE TABLE ParkingSlot (
    Id              INT             NOT NULL IDENTITY(1,1),
    Slot_code       NVARCHAR(10)    NOT NULL,
    Airport_id      INT             NOT NULL,
    CONSTRAINT pk_parkingslot       PRIMARY KEY (Id),
    CONSTRAINT uq_parkingslot_code  UNIQUE (Slot_code, Airport_id)
);
GO

CREATE TABLE AircraftType (
    Id                      INT             NOT NULL IDENTITY(1,1),
    Model                   NVARCHAR(50)    NOT NULL,
    Fuel_capacity_liters    INT             NOT NULL,
    Max_passengers          INT             NOT NULL,
    CONSTRAINT pk_aircrafttype      PRIMARY KEY (Id),
    CONSTRAINT chk_actype_fuel      CHECK (Fuel_capacity_liters > 0),
    CONSTRAINT chk_actype_pax       CHECK (Max_passengers > 0)
);
GO

CREATE TABLE Aircraft (
    Id                  INT             NOT NULL IDENTITY(1,1),
    Registration_no     NVARCHAR(20)    NOT NULL,
    Manufacture_date    DATE            NOT NULL,
    Status              NVARCHAR(20)    NOT NULL DEFAULT 'active',
    AircraftType_id     INT             NOT NULL,
    Total_flight_hours  DECIMAL(8,1)    NOT NULL DEFAULT 0,
    Total_cycles        INT             NOT NULL DEFAULT 0,
    CONSTRAINT pk_aircraft          PRIMARY KEY (Id),
    CONSTRAINT uq_aircraft_reg      UNIQUE (Registration_no),
    CONSTRAINT chk_aircraft_status  CHECK (Status IN ('active','maintenance','retired','stored')),
    CONSTRAINT chk_aircraft_hours   CHECK (Total_flight_hours >= 0),
    CONSTRAINT chk_aircraft_cycles  CHECK (Total_cycles >= 0)
);
GO

CREATE TABLE FlightStatus (
    Id              INT             NOT NULL IDENTITY(1,1),
    Name            NVARCHAR(20)    NOT NULL,
    CONSTRAINT pk_flightstatus      PRIMARY KEY (Id),
    CONSTRAINT uq_flightstatus_name UNIQUE (Name),
    CONSTRAINT chk_flightstatus     CHECK (Name IN (
        'scheduled','boarding','airborne','landed','cancelled','diverted'))
);
GO

CREATE TABLE Flight (
    Id                  INT             NOT NULL IDENTITY(1,1),
    Departure_time      DATETIME        NOT NULL,
    Arrival_time        DATETIME        NULL,
    Airport_origin_id   INT             NOT NULL,
    Airport_dest_id     INT             NOT NULL,
    Aircraft_id         INT             NOT NULL,
    FlightStatus_id     INT             NOT NULL,
    CONSTRAINT pk_flight            PRIMARY KEY (Id),
    CONSTRAINT chk_flight_airports  CHECK (Airport_origin_id <> Airport_dest_id),
    CONSTRAINT chk_flight_times     CHECK (Arrival_time IS NULL
                                       OR Arrival_time > Departure_time)
);
GO

CREATE TABLE FlightCrew (
    Employee_id     INT             NOT NULL,
    Flight_id       INT             NOT NULL,
    Role            NVARCHAR(40)    NOT NULL,
    CONSTRAINT pk_flightcrew PRIMARY KEY (Employee_id, Flight_id)
);
GO

CREATE TABLE EmergencyLanding (
    Id              INT             NOT NULL IDENTITY(1,1),
    Landed_at       DATETIME        NOT NULL DEFAULT GETDATE(),
    Reason          NVARCHAR(255)   NOT NULL,
    Airport_id      INT             NOT NULL,
    Flight_id       INT             NOT NULL,
    CONSTRAINT pk_emergencylanding PRIMARY KEY (Id)
);
GO

CREATE TABLE AircraftParking (
    ParkingSlot_id  INT             NOT NULL,
    Aircraft_id     INT             NOT NULL,
    Parked_from     DATETIME        NOT NULL,
    Parked_until    DATETIME        NULL,
    Flight_id       INT             NULL,
    CONSTRAINT pk_aircraftparking       PRIMARY KEY (ParkingSlot_id, Aircraft_id),
    CONSTRAINT uq_aircraftparking_time  UNIQUE (ParkingSlot_id, Parked_from),
    CONSTRAINT chk_parking_dates        CHECK (Parked_until IS NULL
                                           OR Parked_until > Parked_from)
);
GO

CREATE TABLE MaintenanceCompany (
    Id              INT             NOT NULL IDENTITY(1,1),
    Name            NVARCHAR(100)   NOT NULL,
    Location        NVARCHAR(50)    NOT NULL,
    CONSTRAINT pk_maintenancecompany    PRIMARY KEY (Id),
    CONSTRAINT uq_maintenancecompany    UNIQUE (Name)
);
GO

CREATE TABLE AircraftMaintenance (
    Company_id          INT             NOT NULL,
    Aircraft_id         INT             NOT NULL,
    Service_date        DATE            NOT NULL,
    Next_service_date   DATE            NULL,
    Status              NVARCHAR(20)    NOT NULL DEFAULT 'scheduled',
    Description         NVARCHAR(MAX)   NULL,
    CONSTRAINT pk_aircraftmaintenance   PRIMARY KEY (Company_id, Aircraft_id),
    CONSTRAINT chk_maint_dates          CHECK (Next_service_date IS NULL
                                           OR Next_service_date > Service_date),
    CONSTRAINT chk_maint_status         CHECK (Status IN (
        'scheduled','in_progress','completed','cancelled'))
);
GO

CREATE TABLE Product (
    Id              INT             NOT NULL IDENTITY(1,1),
    Name            NVARCHAR(50)    NOT NULL,
    Price           DECIMAL(9,2)    NOT NULL,
    Category        NVARCHAR(20)    NOT NULL,
    CONSTRAINT pk_product       PRIMARY KEY (Id),
    CONSTRAINT chk_product_price CHECK (Price >= 0)
);
GO

CREATE TABLE Reservation (
    Id              INT             NOT NULL IDENTITY(1,1),
    Reserved_at     DATETIME        NOT NULL DEFAULT GETDATE(),
    Seat_class      NVARCHAR(20)    NOT NULL,
    Passenger_id    INT             NOT NULL,
    Flight_id       INT             NOT NULL,
    Status          NVARCHAR(20)    NOT NULL DEFAULT 'pending',
    CONSTRAINT pk_reservation           PRIMARY KEY (Id),
    CONSTRAINT chk_reservation_class    CHECK (Seat_class IN (
        'economy','premium_economy','business','first')),
    CONSTRAINT chk_reservation_status   CHECK (Status IN (
        'pending','confirmed','cancelled','checked_in'))
);
GO

CREATE TABLE Payment (
    Id              INT             NOT NULL IDENTITY(1,1),
    Paid_at         DATETIME        NOT NULL DEFAULT GETDATE(),
    Method          NVARCHAR(50)    NOT NULL,
    Amount          DECIMAL(9,2)    NOT NULL,
    Currency        CHAR(3)         NOT NULL DEFAULT 'PLN',
    Status          NVARCHAR(20)    NOT NULL DEFAULT 'pending',
    Reservation_id  INT             NOT NULL,
    CONSTRAINT pk_payment           PRIMARY KEY (Id),
    CONSTRAINT chk_payment_amount   CHECK (Amount > 0),
    CONSTRAINT chk_payment_status   CHECK (Status IN (
        'pending','completed','refunded','failed')),
    CONSTRAINT chk_payment_currency CHECK (Currency LIKE '[A-Z][A-Z][A-Z]')
);
GO

CREATE TABLE Boarding_Pass (
    Id              INT             NOT NULL IDENTITY(1,1),
    Seat_no         NVARCHAR(3)     NOT NULL,
    Gate            NVARCHAR(3)     NOT NULL,
    Boarding_time   DATETIME        NULL,
    Reservation_id  INT             NOT NULL,
    CONSTRAINT pk_boardingpass      PRIMARY KEY (Id),
    CONSTRAINT uq_boardingpass_res  UNIQUE (Reservation_id)
);
GO

CREATE TABLE Luggage (
    Id                  INT             NOT NULL IDENTITY(1,1),
    Description         NVARCHAR(20)    NOT NULL,
    Weight_kg           DECIMAL(5,2)    NOT NULL,
    Boarding_Pass_id    INT             NOT NULL,
    CONSTRAINT pk_luggage           PRIMARY KEY (Id),
    CONSTRAINT chk_luggage_weight   CHECK (Weight_kg > 0 AND Weight_kg < 500)
);
GO

CREATE TABLE Onboard_Purchase (
    Id                  INT             NOT NULL IDENTITY(1,1),
    Boarding_Pass_id    INT             NOT NULL,
    Product_id          INT             NOT NULL,
    Quantity            INT             NOT NULL,
    Unit_price          DECIMAL(9,2)    NOT NULL,
    Purchased_at        DATETIME        NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_onboardpurchase   PRIMARY KEY (Id),
    CONSTRAINT chk_purchase_qty     CHECK (Quantity > 0),
    CONSTRAINT chk_purchase_price   CHECK (Unit_price >= 0)
);
GO

-- ============================================================
-- FOREIGN KEY CONSTRAINTS
-- ============================================================

ALTER TABLE Passport         ADD CONSTRAINT fk_passport_person       FOREIGN KEY (Person_pesel)      REFERENCES Person (Pesel);
ALTER TABLE Employee         ADD CONSTRAINT fk_employee_person        FOREIGN KEY (Person_pesel)      REFERENCES Person (Pesel);
ALTER TABLE Employee         ADD CONSTRAINT fk_employee_position      FOREIGN KEY (Position_id)       REFERENCES Position (Id);
ALTER TABLE Employee         ADD CONSTRAINT fk_employee_emptype       FOREIGN KEY (EmploymentType_id) REFERENCES EmploymentType (Id);
ALTER TABLE RequiredTraining ADD CONSTRAINT fk_reqtrain_training      FOREIGN KEY (Training_id)       REFERENCES Training (Id);
ALTER TABLE RequiredTraining ADD CONSTRAINT fk_reqtrain_position      FOREIGN KEY (Position_id)       REFERENCES Position (Id);
ALTER TABLE Competence       ADD CONSTRAINT fk_competence_employee    FOREIGN KEY (Employee_id)       REFERENCES Employee (Id);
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
GO

-- ============================================================
-- NON-CLUSTERED INDEXES on FK columns
-- SQL Server does not auto-create indexes on FK columns.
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
GO
