-- ============================================================
-- 07_triggers.sql  |  T-SQL  |  SQL Server
-- 15 triggers: AFTER INSERT/UPDATE/DELETE → INSTEAD OF →
-- inserted/deleted tables → audit → business logic → views.
-- T-SQL key differences vs PL/SQL:
--   inserted / deleted virtual tables (not :NEW / :OLD)
--   INSTEAD OF triggers (unique to SQL Server / no Oracle equiv)
--   No FOR EACH ROW – all triggers are set-based by default
--   RAISERROR / THROW for errors
--   No compound trigger – use AFTER with @@ROWCOUNT
-- ============================================================

-- Audit tables used by triggers
CREATE TABLE FlightStatusAudit (
    Id              INT             NOT NULL IDENTITY(1,1),
    Flight_id       INT             NOT NULL,
    Old_status      NVARCHAR(20),
    New_status      NVARCHAR(20)    NOT NULL,
    Changed_by      NVARCHAR(50)    NOT NULL DEFAULT SUSER_NAME(),
    Changed_at      DATETIME        NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_flightstatusaudit PRIMARY KEY (Id)
);
GO

CREATE TABLE PaymentLog (
    Id              INT             NOT NULL IDENTITY(1,1),
    Payment_id      INT             NOT NULL,
    Reservation_id  INT             NOT NULL,
    Amount          DECIMAL(9,2)    NOT NULL,
    Currency        CHAR(3)         NOT NULL,
    Status          NVARCHAR(20)    NOT NULL,
    Logged_at       DATETIME        NOT NULL DEFAULT GETDATE(),
    Logged_by       NVARCHAR(50)    NOT NULL DEFAULT SUSER_NAME(),
    CONSTRAINT pk_paymentlog PRIMARY KEY (Id)
);
GO

CREATE TABLE SalaryHistory (
    Id              INT             NOT NULL IDENTITY(1,1),
    Employee_id     INT             NOT NULL,
    Old_salary      DECIMAL(10,2),
    New_salary      DECIMAL(10,2)   NOT NULL,
    Changed_at      DATETIME        NOT NULL DEFAULT GETDATE(),
    Changed_by      NVARCHAR(50)    NOT NULL DEFAULT SUSER_NAME(),
    CONSTRAINT pk_salaryhistory PRIMARY KEY (Id)
);
GO

-- ============================================================
-- TRIGGER 1: AFTER INSERT – validate boarding pass
-- T-SQL: uses inserted virtual table (set-based, not row-level)
-- ============================================================
CREATE OR ALTER TRIGGER trg_validate_boarding_pass
    ON Boarding_Pass
    AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Check reservation exists
    IF EXISTS (
        SELECT 1 FROM inserted i
        WHERE NOT EXISTS (SELECT 1 FROM Reservation r WHERE r.Id = i.Reservation_id)
    )
    BEGIN
        ROLLBACK;
        THROW 50101, 'Reservation does not exist.', 1;
    END;

    -- Check reservation not cancelled
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN Reservation r ON r.Id = i.Reservation_id
        WHERE r.Status = 'cancelled'
    )
    BEGIN
        ROLLBACK;
        THROW 50102, 'Cannot issue boarding pass for a cancelled reservation.', 1;
    END;

    -- Check no duplicate boarding pass for reservation
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Boarding_Pass bp ON bp.Reservation_id = i.Reservation_id
        WHERE bp.Id != i.Id
    )
    BEGIN
        ROLLBACK;
        THROW 50103, 'Boarding pass already exists for this reservation.', 1;
    END;
END;
GO

-- Test
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate)
    VALUES (999, '1A', 'X01');   -- fail: reservation does not exist

INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate)
    VALUES (5, '22F', 'C05');    -- success
ROLLBACK;

-- ============================================================
-- TRIGGER 2: AFTER INSERT OR UPDATE – salary cap by position
-- T-SQL: separate triggers for INSERT and UPDATE are cleaner,
--        but combined shown here using TRIGGER type check.
-- ============================================================
CREATE OR ALTER TRIGGER trg_salary_cap
    ON Employee
    AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Cap check: Cabin Crew max 12000, Check-in Agent max 8000
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Position pos ON pos.Id = i.Position_id
        WHERE (pos.Title = 'Cabin Crew'     AND i.Salary > 12000)
           OR (pos.Title = 'Check-in Agent' AND i.Salary > 8000)
    )
    BEGIN
        ROLLBACK;
        THROW 50110, 'Salary exceeds the cap for this position.', 1;
    END;

    -- On UPDATE: salary must not decrease
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted  d ON d.Id = i.Id
        WHERE i.Salary < d.Salary
    )
    BEGIN
        ROLLBACK;
        THROW 50111, 'Salary reduction is not allowed.', 1;
    END;
END;
GO

-- Test
UPDATE Employee SET Salary = 50000 WHERE Id = 4;   -- fail: cap
UPDATE Employee SET Salary = 5000  WHERE Id = 4;   -- fail: reduction
UPDATE Employee SET Salary = 7000  WHERE Id = 4;   -- success
ROLLBACK;

-- ============================================================
-- TRIGGER 3: INSTEAD OF INSERT – validate person before inserting
-- INSTEAD OF: intercepts INSERT, performs validation,
--             then manually inserts if valid.
-- Unique to T-SQL – no Oracle equivalent.
-- ============================================================
CREATE OR ALTER TRIGGER trg_validate_person
    ON Person
    INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted WHERE LEN(Pesel) != 11)
    BEGIN
        THROW 50120, 'PESEL must be exactly 11 characters.', 1;
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM inserted WHERE Gender NOT IN ('M','F','O'))
    BEGIN
        THROW 50121, 'Gender must be M, F or O.', 1;
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM inserted WHERE Date_of_birth > CAST(GETDATE() AS DATE))
    BEGIN
        THROW 50122, 'Date of birth cannot be in the future.', 1;
        RETURN;
    END;

    -- Warn about duplicate surname (do not block)
    IF EXISTS (
        SELECT 1 FROM inserted i
        WHERE EXISTS (SELECT 1 FROM Person p WHERE p.Last_name = i.Last_name)
    )
        PRINT 'INFO: Another person with the same surname already exists.';

    -- Perform the actual insert
    INSERT INTO Person (Pesel, First_name, Last_name, Date_of_birth, Gender)
    SELECT Pesel, First_name, Last_name, Date_of_birth, Gender
    FROM   inserted;

    PRINT 'Person added successfully.';
END;
GO

-- Test
INSERT INTO Person VALUES ('12345678901','Test','User',  '2003-01-01','M'); -- success
INSERT INTO Person VALUES ('1234567890', 'Bad', 'Pesel', '2003-01-01','M'); -- fail: PESEL
INSERT INTO Person VALUES ('11111111111','Bad', 'Gender','2003-01-01','X'); -- fail: gender
ROLLBACK;

-- ============================================================
-- TRIGGER 4: AFTER INSERT – prevent overbooking
-- ============================================================
CREATE OR ALTER TRIGGER trg_prevent_overbooking
    ON Reservation
    AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN (
            SELECT r.Flight_id, COUNT(*) AS booked
            FROM   Reservation r
            WHERE  r.Status != 'cancelled'
            GROUP  BY r.Flight_id
        ) cnt ON cnt.Flight_id = i.Flight_id
        JOIN Flight        f   ON f.Id   = i.Flight_id
        JOIN Aircraft      a   ON a.Id   = f.Aircraft_id
        JOIN AircraftType  at2 ON at2.Id = a.AircraftType_id
        WHERE cnt.booked > at2.Max_passengers
    )
    BEGIN
        ROLLBACK;
        THROW 50130, 'Flight is fully booked. Reservation rejected.', 1;
    END;
END;
GO

-- Test
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (7, 1, 'economy', 'confirmed');   -- should succeed (well below 294)
ROLLBACK;

-- ============================================================
-- TRIGGER 5: AFTER UPDATE – audit flight status changes
-- Demonstrates: inserted and deleted tables for change tracking
-- ============================================================
CREATE OR ALTER TRIGGER trg_audit_flight_status
    ON Flight
    AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(FlightStatus_id)
    BEGIN
        INSERT INTO FlightStatusAudit (Flight_id, Old_status, New_status)
        SELECT
            i.Id,
            fs_old.Name,
            fs_new.Name
        FROM inserted i
        JOIN deleted  d       ON d.Id  = i.Id
        JOIN FlightStatus fs_old ON fs_old.Id = d.FlightStatus_id
        JOIN FlightStatus fs_new ON fs_new.Id = i.FlightStatus_id
        WHERE fs_old.Id != fs_new.Id;

        PRINT 'Flight status change(s) audited: ' + CAST(@@ROWCOUNT AS NVARCHAR) + ' row(s).';
    END;
END;
GO

-- Test
UPDATE Flight SET FlightStatus_id = 3 WHERE Id = 3;
SELECT * FROM FlightStatusAudit;
ROLLBACK;

-- ============================================================
-- TRIGGER 6: AFTER INSERT – auto-set flight to 'diverted' on emergency
-- ============================================================
CREATE OR ALTER TRIGGER trg_auto_emergency_status
    ON EmergencyLanding
    AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE f
    SET    f.FlightStatus_id = fs.Id
    FROM   Flight       f
    JOIN   inserted     i  ON i.Flight_id = f.Id
    JOIN   FlightStatus fs ON fs.Name = 'diverted';

    PRINT 'Flight(s) automatically set to DIVERTED: ' + CAST(@@ROWCOUNT AS NVARCHAR);
END;
GO

-- Test
INSERT INTO EmergencyLanding (Landed_at, Reason, Airport_id, Flight_id)
    VALUES (GETDATE(), 'Engine fire warning', 2, 3);
SELECT Id, FlightStatus_id FROM Flight WHERE Id = 3;
ROLLBACK;

-- ============================================================
-- TRIGGER 7: AFTER INSERT – validate passport expiry for reservation
-- ============================================================
CREATE OR ALTER TRIGGER trg_validate_passport_expiry
    ON Reservation
    AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM   inserted         i
        JOIN   Flight           f  ON f.Id  = i.Flight_id
        JOIN   Passenger        pa ON pa.Id  = i.Passenger_id
        JOIN   Passport         pp ON pp.Id  = pa.Passport_id
        WHERE  pp.Expiry_date < CAST(f.Departure_time AS DATE)
    )
    BEGIN
        ROLLBACK;
        THROW 50140, 'Passenger passport is expired for the flight departure date.', 1;
    END;
END;
GO

-- Test
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (4, 1, 'economy', 'pending');   -- passport 4 expires 2026, flight 2025 – OK
ROLLBACK;

-- ============================================================
-- TRIGGER 8: INSTEAD OF INSERT – prevent assigning crew twice
-- Demonstrates: INSTEAD OF with conditional INSERT
-- ============================================================
CREATE OR ALTER TRIGGER trg_prevent_double_crew
    ON FlightCrew
    INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN FlightCrew fc ON fc.Employee_id = i.Employee_id
                          AND fc.Flight_id   = i.Flight_id
    )
    BEGIN
        THROW 50150, 'Employee is already assigned to this flight.', 1;
        RETURN;
    END;

    INSERT INTO FlightCrew (Employee_id, Flight_id, Role)
    SELECT Employee_id, Flight_id, Role FROM inserted;

    PRINT 'Crew member(s) assigned: ' + CAST(@@ROWCOUNT AS NVARCHAR);
END;
GO

-- Test
INSERT INTO FlightCrew VALUES (1, 1, 'Co-Captain');  -- fail: employee 1 already on flight 1
INSERT INTO FlightCrew VALUES (5, 1, 'Ground Escort'); -- success
ROLLBACK;

-- ============================================================
-- TRIGGER 9: AFTER INSERT – log all payment inserts
-- ============================================================
CREATE OR ALTER TRIGGER trg_log_payment
    ON Payment
    AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO PaymentLog (Payment_id, Reservation_id, Amount, Currency, Status)
    SELECT Id, Reservation_id, Amount, Currency, Status
    FROM   inserted;

    PRINT 'Payment(s) logged: ' + CAST(@@ROWCOUNT AS NVARCHAR);
END;
GO

-- Test
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (5, 'wire_transfer', 3200.00, 'EUR', 'completed');
SELECT * FROM PaymentLog;
ROLLBACK;

-- ============================================================
-- TRIGGER 10: AFTER INSERT OR UPDATE – validate maintenance dates
-- ============================================================
CREATE OR ALTER TRIGGER trg_validate_maintenance
    ON AircraftMaintenance
    AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM inserted
        WHERE Next_service_date IS NOT NULL
          AND Next_service_date <= Service_date
    )
    BEGIN
        ROLLBACK;
        THROW 50160, 'Next service date must be after service date.', 1;
    END;

    IF EXISTS (
        SELECT 1 FROM inserted
        WHERE Service_date < '2000-01-01'
    )
    BEGIN
        ROLLBACK;
        THROW 50161, 'Service date cannot be before year 2000.', 1;
    END;
END;
GO

-- Test
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status)
    VALUES (4, 3, '2025-08-01', '2025-07-01', 'scheduled');  -- fail: next < service
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status)
    VALUES (4, 5, '2025-09-01', '2026-03-01', 'scheduled');  -- success
ROLLBACK;

-- ============================================================
-- TRIGGER 11: INSTEAD OF DELETE – restrict aircraft deletion
-- Demonstrates: INSTEAD OF DELETE – prevents deletion with message
-- ============================================================
CREATE OR ALTER TRIGGER trg_restrict_aircraft_delete
    ON Aircraft
    INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Block if aircraft has future scheduled flights
    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN Flight  f ON f.Aircraft_id = d.Id
        WHERE f.Departure_time > GETDATE()
    )
    BEGIN
        THROW 50170, 'Cannot delete aircraft with future flights scheduled.', 1;
        RETURN;
    END;

    -- Block if pending maintenance
    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN AircraftMaintenance am ON am.Aircraft_id = d.Id
        WHERE am.Status IN ('scheduled','in_progress')
    )
    BEGIN
        THROW 50171, 'Cannot delete aircraft with pending maintenance.', 1;
        RETURN;
    END;

    -- Safe to delete
    DELETE Aircraft WHERE Id IN (SELECT Id FROM deleted);
    PRINT 'Aircraft deleted: ' + CAST(@@ROWCOUNT AS NVARCHAR) + ' row(s).';
END;
GO

-- Test
DELETE FROM Aircraft WHERE Id = 1;   -- fail: future flights
DELETE FROM Aircraft WHERE Id = 4;   -- fail: pending maintenance
ROLLBACK;

-- ============================================================
-- TRIGGER 12: AFTER UPDATE – cascade cancellation to reservations
-- ============================================================
CREATE OR ALTER TRIGGER trg_cascade_reservation
    ON Flight
    AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(FlightStatus_id)
    BEGIN
        UPDATE r
        SET    r.Status = 'cancelled'
        FROM   Reservation r
        JOIN   inserted    i  ON i.Id = r.Flight_id
        JOIN   FlightStatus fs ON fs.Id = i.FlightStatus_id
        WHERE  fs.Name = 'cancelled'
          AND  r.Status != 'cancelled';

        IF @@ROWCOUNT > 0
            PRINT 'Reservations cancelled: ' + CAST(@@ROWCOUNT AS NVARCHAR);
    END;
END;
GO

-- Test
UPDATE Flight SET FlightStatus_id = 5 WHERE Id = 3;   -- cancelled
SELECT Id, Status FROM Reservation WHERE Flight_id = 3;
ROLLBACK;

-- ============================================================
-- TRIGGER 13: AFTER INSERT – statement-level purchase report
-- T-SQL triggers are always statement-level (no FOR EACH ROW)
-- ============================================================
CREATE OR ALTER TRIGGER trg_purchase_batch_report
    ON Onboard_Purchase
    AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    PRINT 'Onboard purchase batch completed at ' +
          CONVERT(NVARCHAR, GETDATE(), 120) +
          ' | Rows inserted: ' + CAST(@@ROWCOUNT AS NVARCHAR);
END;
GO

-- Test
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price)
    VALUES (2, 7, 1, 2.00);
ROLLBACK;

-- ============================================================
-- TRIGGER 14: AFTER UPDATE – salary history audit log
-- Demonstrates: inserted+deleted to track before/after values
-- ============================================================
CREATE OR ALTER TRIGGER trg_salary_history
    ON Employee
    AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(Salary)
    BEGIN
        INSERT INTO SalaryHistory (Employee_id, Old_salary, New_salary)
        SELECT i.Id, d.Salary, i.Salary
        FROM   inserted i
        JOIN   deleted  d ON d.Id = i.Id
        WHERE  d.Salary != i.Salary;

        IF @@ROWCOUNT > 0
            PRINT 'Salary change(s) logged: ' + CAST(@@ROWCOUNT AS NVARCHAR);
    END;
END;
GO

-- Test
UPDATE Employee SET Salary = 13000 WHERE Id = 2;
SELECT * FROM SalaryHistory;
ROLLBACK;

-- ============================================================
-- TRIGGER 15: INSTEAD OF INSERT on a VIEW
-- Demonstrates: INSTEAD OF INSERT on v_active_aircraft –
-- allows INSERT through a view that joins multiple tables.
-- T-SQL: INSTEAD OF triggers on views are the standard way
--        to make non-updatable views insertable.
-- ============================================================

-- Recreate view without GROUP BY so INSTEAD OF trigger can fire
CREATE OR ALTER VIEW v_aircraft_insert AS
SELECT
    a.Id,
    a.Registration_no,
    a.Manufacture_date,
    a.Status,
    at2.Model                   AS type_model,
    a.AircraftType_id
FROM Aircraft     a
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id;
GO

CREATE OR ALTER TRIGGER trg_instead_reservation
    ON v_aircraft_insert
    INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Resolve AircraftType_id from Model name if not provided
    DECLARE @TypeId INT;
    SELECT @TypeId = at2.Id
    FROM   inserted i
    JOIN   AircraftType at2 ON at2.Model = i.type_model;

    IF @TypeId IS NULL
    BEGIN
        THROW 50180, 'Aircraft type model not found.', 1;
        RETURN;
    END;

    INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id)
    SELECT Registration_no, Manufacture_date, Status, @TypeId
    FROM   inserted;

    PRINT 'Aircraft inserted via view: ' + CAST(@@ROWCOUNT AS NVARCHAR) + ' row(s).';
END;
GO

-- Test: Insert through the view, trigger resolves AircraftType_id from Model name
INSERT INTO v_aircraft_insert (Registration_no, Manufacture_date, Status, type_model, AircraftType_id)
    VALUES ('SP-TST', '2024-01-01', 'active', 'Boeing 787-9', 0);  -- 0 ignored; trigger uses Model
ROLLBACK;
