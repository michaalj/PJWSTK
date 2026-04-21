-- ============================================================
-- 09_triggers.sql  |  PL/SQL  |  Oracle SQL
-- 15 triggers: BEFORE/AFTER row-level → statement-level →
-- :NEW/:OLD → audit → compound → cascade → restriction.
-- Each trigger followed by test DML.
-- ============================================================

-- ============================================================
-- TRIGGER 1: BEFORE INSERT – validate boarding pass
-- Demonstrates: BEFORE INSERT, :NEW values, RAISE_APPLICATION_ERROR
-- Validates: reservation exists, reservation not cancelled,
--            no duplicate boarding pass for reservation
-- ============================================================
CREATE OR REPLACE TRIGGER trg_validate_boarding_pass
    BEFORE INSERT ON Boarding_Pass
    FOR EACH ROW
DECLARE
    v_res_status  Reservation.Status%TYPE;
    v_res_count   NUMBER;
    v_bp_exists   NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_res_count
    FROM Reservation WHERE Id = :NEW.Reservation_id;

    IF v_res_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20101,
            'Reservation ' || :NEW.Reservation_id || ' does not exist.');
    END IF;

    SELECT Status INTO v_res_status
    FROM Reservation WHERE Id = :NEW.Reservation_id;

    IF v_res_status = 'cancelled' THEN
        RAISE_APPLICATION_ERROR(-20102,
            'Cannot issue boarding pass for a cancelled reservation.');
    END IF;

    SELECT COUNT(*) INTO v_bp_exists
    FROM Boarding_Pass WHERE Reservation_id = :NEW.Reservation_id;

    IF v_bp_exists > 0 THEN
        RAISE_APPLICATION_ERROR(-20103,
            'Boarding pass already exists for reservation ' || :NEW.Reservation_id);
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Boarding pass validated for reservation ' || :NEW.Reservation_id
    );
END trg_validate_boarding_pass;
/

-- Test
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate)
    VALUES (999, '1A', 'X01');   -- fail: reservation does not exist

INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate)
    VALUES (5, '22F', 'C05');    -- success (reservation 5 is confirmed)
ROLLBACK;

-- ============================================================
-- TRIGGER 2: BEFORE INSERT OR UPDATE – salary cap by position
-- Demonstrates: INSERTING/UPDATING conditional, :NEW and :OLD
-- ============================================================
CREATE OR REPLACE TRIGGER trg_salary_cap
    BEFORE INSERT OR UPDATE OF Salary ON Employee
    FOR EACH ROW
DECLARE
    v_position_title Position.Title%TYPE;
    v_max_salary     NUMBER;
BEGIN
    SELECT Title INTO v_position_title
    FROM Position WHERE Id = :NEW.Position_id;

    CASE v_position_title
        WHEN 'Cabin Crew'       THEN v_max_salary := 12000;
        WHEN 'Check-in Agent'   THEN v_max_salary := 8000;
        WHEN 'Captain'          THEN v_max_salary := 30000;
        ELSE                         v_max_salary := 999999;
    END CASE;

    IF :NEW.Salary > v_max_salary THEN
        RAISE_APPLICATION_ERROR(-20110,
            'Salary ' || :NEW.Salary ||
            ' exceeds cap ' || v_max_salary ||
            ' for position ' || v_position_title);
    END IF;

    IF UPDATING AND :NEW.Salary < :OLD.Salary THEN
        RAISE_APPLICATION_ERROR(-20111,
            'Salary reduction is not allowed. ' ||
            'Current: ' || :OLD.Salary || ', Proposed: ' || :NEW.Salary);
    END IF;
END trg_salary_cap;
/

-- Test
UPDATE Employee SET Salary = 50000 WHERE Id = 4;    -- fail: Cabin Crew cap
UPDATE Employee SET Salary = 5000  WHERE Id = 4;    -- fail: reduction
UPDATE Employee SET Salary = 7000  WHERE Id = 4;    -- success
ROLLBACK;

-- ============================================================
-- TRIGGER 3: BEFORE INSERT – validate person data
-- Demonstrates: PESEL length check, gender validation, duplicate check
-- ============================================================
CREATE OR REPLACE TRIGGER trg_validate_person
    BEFORE INSERT ON Person
    FOR EACH ROW
DECLARE
    v_last_name_count NUMBER;
BEGIN
    IF :NEW.Pesel IS NULL OR LENGTH(TRIM(:NEW.Pesel)) != 11 THEN
        RAISE_APPLICATION_ERROR(-20120,
            'PESEL must be exactly 11 characters. Provided: ' ||
            NVL(:NEW.Pesel, 'NULL'));
    END IF;

    IF :NEW.Gender IS NULL OR :NEW.Gender NOT IN ('M','F','O') THEN
        RAISE_APPLICATION_ERROR(-20121,
            'Gender must be M, F or O. Provided: ' || NVL(:NEW.Gender,'NULL'));
    END IF;

    IF :NEW.Date_of_birth > TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20122, 'Date of birth cannot be in the future.');
    END IF;

    SELECT COUNT(*) INTO v_last_name_count
    FROM Person WHERE Last_name = :NEW.Last_name;

    IF v_last_name_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'INFO: Another person with surname ' ||
            :NEW.Last_name || ' already exists.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        :NEW.First_name || ' ' || :NEW.Last_name || ' added successfully.'
    );
END trg_validate_person;
/

-- Test
INSERT INTO Person VALUES ('12345678901','Test','User', DATE '2003-01-01','M');   -- success
INSERT INTO Person VALUES ('1234567890', 'Bad', 'Pesel',DATE '2003-01-01','M');   -- fail: short PESEL
INSERT INTO Person VALUES ('11111111111','Bad','Gender', DATE '2003-01-01','X');   -- fail: gender
INSERT INTO Person VALUES ('22222222222','Future','Person',DATE '2099-01-01','M'); -- fail: future DOB
ROLLBACK;

-- ============================================================
-- TRIGGER 4: BEFORE INSERT – prevent overbooking
-- Demonstrates: capacity check via query in trigger
-- ============================================================
CREATE OR REPLACE TRIGGER trg_prevent_overbooking
    BEFORE INSERT ON Reservation
    FOR EACH ROW
DECLARE
    v_booked    NUMBER;
    v_capacity  NUMBER;
BEGIN
    SELECT COUNT(r.Id)
    INTO   v_booked
    FROM   Reservation r
    WHERE  r.Flight_id = :NEW.Flight_id
      AND  r.Status != 'cancelled';

    SELECT at2.Max_passengers
    INTO   v_capacity
    FROM   Flight        f
    JOIN   Aircraft      a   ON a.Id   = f.Aircraft_id
    JOIN   AircraftType  at2 ON at2.Id = a.AircraftType_id
    WHERE  f.Id = :NEW.Flight_id;

    IF v_booked >= v_capacity THEN
        RAISE_APPLICATION_ERROR(-20130,
            'Flight ' || :NEW.Flight_id ||
            ' is fully booked (' || v_booked || '/' || v_capacity || ').');
    END IF;
END trg_prevent_overbooking;
/

-- Test (flight 1 has 3 reservations, 787-9 holds 294)
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (7, 1, 'economy', 'confirmed');  -- should succeed
ROLLBACK;

-- ============================================================
-- TRIGGER 5: AFTER UPDATE – audit flight status changes
-- Demonstrates: AFTER trigger, :OLD vs :NEW, INSERT into audit table
-- ============================================================
CREATE OR REPLACE TRIGGER trg_audit_flight_status
    AFTER UPDATE OF FlightStatus_id ON Flight
    FOR EACH ROW
DECLARE
    v_old_name FlightStatus.Name%TYPE;
    v_new_name FlightStatus.Name%TYPE;
BEGIN
    SELECT Name INTO v_old_name FROM FlightStatus WHERE Id = :OLD.FlightStatus_id;
    SELECT Name INTO v_new_name FROM FlightStatus WHERE Id = :NEW.FlightStatus_id;

    IF v_old_name != v_new_name THEN
        INSERT INTO FlightStatusAudit (Flight_id, Old_status, New_status)
        VALUES (:NEW.Id, v_old_name, v_new_name);

        DBMS_OUTPUT.PUT_LINE(
            'AUDIT: Flight ' || :NEW.Id ||
            ' status changed from ' || v_old_name ||
            ' to ' || v_new_name
        );
    END IF;
END trg_audit_flight_status;
/

-- Test
UPDATE Flight SET FlightStatus_id = 3 WHERE Id = 3;   -- scheduled -> airborne
SELECT * FROM FlightStatusAudit;
ROLLBACK;

-- ============================================================
-- TRIGGER 6: BEFORE INSERT – auto-set status to 'diverted' on emergency landing
-- Demonstrates: cross-table update from trigger, business automation
-- ============================================================
CREATE OR REPLACE TRIGGER trg_auto_emergency_status
    BEFORE INSERT ON EmergencyLanding
    FOR EACH ROW
DECLARE
    v_diverted_id FlightStatus.Id%TYPE;
BEGIN
    SELECT Id INTO v_diverted_id
    FROM FlightStatus WHERE Name = 'diverted';

    UPDATE Flight
    SET    FlightStatus_id = v_diverted_id
    WHERE  Id = :NEW.Flight_id;

    DBMS_OUTPUT.PUT_LINE(
        'Flight ' || :NEW.Flight_id ||
        ' automatically set to DIVERTED due to emergency landing.'
    );
END trg_auto_emergency_status;
/

-- Test
INSERT INTO EmergencyLanding (Landed_at, Reason, Airport_id, Flight_id)
    VALUES (SYSDATE, 'Engine fire warning', 2, 3);
SELECT Id, FlightStatus_id FROM Flight WHERE Id = 3;
ROLLBACK;

-- ============================================================
-- TRIGGER 7: BEFORE INSERT – validate passport expiry for reservation
-- Demonstrates: FK traversal in trigger, date validation
-- ============================================================
CREATE OR REPLACE TRIGGER trg_validate_passport_expiry
    BEFORE INSERT ON Reservation
    FOR EACH ROW
DECLARE
    v_passport_expiry  Passport.Expiry_date%TYPE;
    v_departure_time   Flight.Departure_time%TYPE;
    v_passport_id      Passenger.Passport_id%TYPE;
    v_seat_class       Reservation.Seat_class%TYPE := :NEW.Seat_class;
BEGIN
    SELECT f.Departure_time INTO v_departure_time
    FROM Flight f WHERE f.Id = :NEW.Flight_id;

    SELECT pa.Passport_id INTO v_passport_id
    FROM Passenger pa WHERE pa.Id = :NEW.Passenger_id;

    IF v_passport_id IS NOT NULL THEN
        SELECT pp.Expiry_date INTO v_passport_expiry
        FROM Passport pp WHERE pp.Id = v_passport_id;

        IF v_passport_expiry < TRUNC(v_departure_time) THEN
            RAISE_APPLICATION_ERROR(-20140,
                'Passport expired on ' ||
                TO_CHAR(v_passport_expiry,'DD-MON-YYYY') ||
                '. Flight departs ' ||
                TO_CHAR(v_departure_time,'DD-MON-YYYY') || '.');
        END IF;
    END IF;
END trg_validate_passport_expiry;
/

-- Test (passport 4 expires 2026-09-14, flights depart 2025 so all valid)
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (4, 1, 'economy', 'pending');   -- should succeed
ROLLBACK;

-- ============================================================
-- TRIGGER 8: BEFORE INSERT – prevent assigning crew twice to a flight
-- Demonstrates: uniqueness check using trigger (beyond PK)
-- ============================================================
CREATE OR REPLACE TRIGGER trg_prevent_double_crew
    BEFORE INSERT ON FlightCrew
    FOR EACH ROW
DECLARE
    v_existing NUMBER;
    v_emp_name VARCHAR2(80);
BEGIN
    SELECT COUNT(*) INTO v_existing
    FROM FlightCrew
    WHERE Employee_id = :NEW.Employee_id
      AND Flight_id   = :NEW.Flight_id;

    IF v_existing > 0 THEN
        SELECT pe.First_name || ' ' || pe.Last_name
        INTO   v_emp_name
        FROM   Employee e
        JOIN   Person   pe ON pe.Pesel = e.Person_pesel
        WHERE  e.Id = :NEW.Employee_id;

        RAISE_APPLICATION_ERROR(-20150,
            v_emp_name || ' is already assigned to flight ' || :NEW.Flight_id);
    END IF;
END trg_prevent_double_crew;
/

-- Test
INSERT INTO FlightCrew VALUES (1, 1, 'Co-Captain');   -- fail: employee 1 already on flight 1
INSERT INTO FlightCrew VALUES (5, 1, 'Ground Escort'); -- success: new assignment
ROLLBACK;

-- ============================================================
-- TRIGGER 9: AFTER INSERT – log payment to audit table
-- Demonstrates: AFTER INSERT, audit logging, SYSDATE
-- ============================================================
CREATE TABLE PaymentLog (
    Id              NUMBER          GENERATED ALWAYS AS IDENTITY,
    Payment_id      NUMBER          NOT NULL,
    Reservation_id  NUMBER          NOT NULL,
    Amount          NUMBER(9,2)     NOT NULL,
    Currency        CHAR(3)         NOT NULL,
    Status          VARCHAR2(20)    NOT NULL,
    Logged_at       DATE            DEFAULT SYSDATE NOT NULL,
    Logged_by       VARCHAR2(50)    DEFAULT USER NOT NULL,
    CONSTRAINT pk_paymentlog PRIMARY KEY (Id)
);

CREATE OR REPLACE TRIGGER trg_log_payment
    AFTER INSERT ON Payment
    FOR EACH ROW
BEGIN
    INSERT INTO PaymentLog (Payment_id, Reservation_id, Amount, Currency, Status)
    VALUES (:NEW.Id, :NEW.Reservation_id, :NEW.Amount, :NEW.Currency, :NEW.Status);

    DBMS_OUTPUT.PUT_LINE(
        'Payment #' || :NEW.Id ||
        ' logged: ' || :NEW.Amount || ' ' || :NEW.Currency ||
        ' [' || :NEW.Status || ']'
    );
END trg_log_payment;
/

-- Test
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (5, 'wire_transfer', 3200.00, 'EUR', 'completed');
SELECT * FROM PaymentLog;
ROLLBACK;

-- ============================================================
-- TRIGGER 10: BEFORE INSERT – validate maintenance date logic
-- Demonstrates: multi-condition validation, business rule enforcement
-- ============================================================
CREATE OR REPLACE TRIGGER trg_validate_maintenance
    BEFORE INSERT OR UPDATE ON AircraftMaintenance
    FOR EACH ROW
BEGIN
    IF :NEW.Next_service_date IS NOT NULL AND
       :NEW.Next_service_date <= :NEW.Service_date THEN
        RAISE_APPLICATION_ERROR(-20160,
            'Next service date must be after service date.');
    END IF;

    IF :NEW.Service_date < DATE '2000-01-01' THEN
        RAISE_APPLICATION_ERROR(-20161,
            'Service date cannot be before year 2000.');
    END IF;

    IF UPDATING THEN
        IF :NEW.Service_date < :OLD.Service_date THEN
            RAISE_APPLICATION_ERROR(-20162,
                'Cannot move service date backwards.');
        END IF;
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Maintenance record validated for aircraft ' || :NEW.Aircraft_id
    );
END trg_validate_maintenance;
/

-- Test
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status)
    VALUES (4, 3, DATE '2025-08-01', DATE '2025-07-01', 'scheduled');  -- fail: next < service
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status)
    VALUES (4, 5, DATE '2025-09-01', DATE '2026-03-01', 'scheduled');  -- success
ROLLBACK;

-- ============================================================
-- TRIGGER 11: BEFORE DELETE – restrict aircraft deletion
-- Demonstrates: referential protection beyond DB constraints,
--               conditional restriction based on business rules
-- ============================================================
CREATE OR REPLACE TRIGGER trg_restrict_aircraft_delete
    BEFORE DELETE ON Aircraft
    FOR EACH ROW
DECLARE
    v_active_flights NUMBER;
    v_pending_maint  NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_active_flights
    FROM Flight
    WHERE Aircraft_id = :OLD.Id
      AND Departure_time > SYSDATE;

    IF v_active_flights > 0 THEN
        RAISE_APPLICATION_ERROR(-20170,
            'Cannot delete aircraft ' || :OLD.Registration_no ||
            ': has ' || v_active_flights || ' future flight(s) scheduled.');
    END IF;

    SELECT COUNT(*) INTO v_pending_maint
    FROM AircraftMaintenance
    WHERE Aircraft_id = :OLD.Id
      AND Status IN ('scheduled','in_progress');

    IF v_pending_maint > 0 THEN
        RAISE_APPLICATION_ERROR(-20171,
            'Cannot delete aircraft ' || :OLD.Registration_no ||
            ': has pending maintenance record.');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Aircraft ' || :OLD.Registration_no || ' cleared for deletion.'
    );
END trg_restrict_aircraft_delete;
/

-- Test
DELETE FROM Aircraft WHERE Id = 1;   -- fail: has future flights
DELETE FROM Aircraft WHERE Id = 4;   -- fail: has pending maintenance
ROLLBACK;

-- ============================================================
-- TRIGGER 12: AFTER UPDATE – cascade reservation status
-- Demonstrates: cascading business logic triggered by status change
-- ============================================================
CREATE OR REPLACE TRIGGER trg_cascade_reservation
    AFTER UPDATE OF Status ON Flight
    FOR EACH ROW
BEGIN
    IF :NEW.FlightStatus_id != :OLD.FlightStatus_id THEN
        DECLARE
            v_new_status_name FlightStatus.Name%TYPE;
        BEGIN
            SELECT Name INTO v_new_status_name
            FROM FlightStatus WHERE Id = :NEW.FlightStatus_id;

            IF v_new_status_name = 'cancelled' THEN
                UPDATE Reservation
                SET    Status = 'cancelled'
                WHERE  Flight_id = :NEW.Id
                  AND  Status NOT IN ('cancelled');

                DBMS_OUTPUT.PUT_LINE(
                    'Flight ' || :NEW.Id || ' cancelled: ' ||
                    SQL%ROWCOUNT || ' reservation(s) cancelled.'
                );
            END IF;
        END;
    END IF;
END trg_cascade_reservation;
/

-- Test
UPDATE Flight SET FlightStatus_id = 5 WHERE Id = 3;   -- set to 'cancelled'
SELECT Id, Status FROM Reservation WHERE Flight_id = 3;
ROLLBACK;

-- ============================================================
-- TRIGGER 13: Statement-level AFTER – report count of new purchases
-- Demonstrates: statement-level trigger (no FOR EACH ROW)
-- ============================================================
CREATE OR REPLACE TRIGGER trg_purchase_batch_report
    AFTER INSERT ON Onboard_Purchase
BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'Batch purchase insert completed at ' ||
        TO_CHAR(SYSDATE, 'DD-MON-YYYY HH24:MI:SS')
    );
END trg_purchase_batch_report;
/

-- Test (statement-level fires once per statement, not per row)
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price)
    VALUES (2, 7, 1, 2.00);
ROLLBACK;

-- ============================================================
-- TRIGGER 14: COMPOUND TRIGGER – multi-timing flight audit
-- Demonstrates: compound trigger with BEFORE STATEMENT,
--               BEFORE EACH ROW, AFTER EACH ROW, AFTER STATEMENT
-- ============================================================
CREATE OR REPLACE TRIGGER trg_compound_flight_audit
    FOR UPDATE ON Flight
    COMPOUND TRIGGER

    v_update_count  NUMBER := 0;
    v_start_time    DATE;

    BEFORE STATEMENT IS
    BEGIN
        v_start_time  := SYSDATE;
        v_update_count := 0;
        DBMS_OUTPUT.PUT_LINE('--- Flight update batch started ---');
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE(
            'About to update flight ' || :OLD.Id
        );
    END BEFORE EACH ROW;

    AFTER EACH ROW IS
    BEGIN
        v_update_count := v_update_count + 1;
        DBMS_OUTPUT.PUT_LINE(
            'Flight ' || :NEW.Id || ' updated successfully.'
        );
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE(
            '--- Batch complete: ' || v_update_count || ' row(s) updated in ' ||
            ROUND((SYSDATE - v_start_time) * 86400, 3) || 's ---'
        );
    END AFTER STATEMENT;

END trg_compound_flight_audit;
/

-- Test
UPDATE Flight SET FlightStatus_id = 4 WHERE Id IN (1, 2);
ROLLBACK;

-- ============================================================
-- TRIGGER 15: BEFORE INSERT – auto-release parking slot on landing
-- Demonstrates: complex cross-table automation, business workflow
-- ============================================================
CREATE OR REPLACE TRIGGER trg_auto_parking_release
    BEFORE UPDATE OF FlightStatus_id ON Flight
    FOR EACH ROW
DECLARE
    v_new_status_name FlightStatus.Name%TYPE;
    v_slots_released  NUMBER;
BEGIN
    SELECT Name INTO v_new_status_name
    FROM FlightStatus WHERE Id = :NEW.FlightStatus_id;

    IF v_new_status_name = 'landed' THEN
        UPDATE AircraftParking
        SET    Parked_until = SYSDATE
        WHERE  Aircraft_id  = :OLD.Aircraft_id
          AND  Flight_id    = :OLD.Id
          AND  Parked_until IS NULL;

        v_slots_released := SQL%ROWCOUNT;

        IF v_slots_released > 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'Aircraft ' || :OLD.Aircraft_id ||
                ' landed: ' || v_slots_released ||
                ' parking slot(s) released.'
            );
        END IF;
    END IF;
END trg_auto_parking_release;
/

-- Test
UPDATE Flight SET FlightStatus_id = 4 WHERE Id = 1;   -- landed
SELECT * FROM AircraftParking WHERE Aircraft_id = 1;
ROLLBACK;
