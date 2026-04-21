-- ============================================================
-- 08_procedures.sql  |  PL/SQL  |  Oracle SQL
-- 15 procedures: simple SELECT → IN/OUT params → cursor →
-- exception handling → transactions → dynamic SQL → advanced.
-- Each procedure is followed by a test call.
-- ============================================================

-- ============================================================
-- PROCEDURE 1: Simple – print flight info by id
-- Demonstrates: IN parameter, SELECT INTO, DBMS_OUTPUT
-- ============================================================
CREATE OR REPLACE PROCEDURE GetFlightInfo (
    p_flight_id IN Flight.Id%TYPE
) IS
    v_route         VARCHAR2(20);
    v_departure     Flight.Departure_time%TYPE;
    v_arrival       Flight.Arrival_time%TYPE;
    v_status        FlightStatus.Name%TYPE;
    v_aircraft      Aircraft.Registration_no%TYPE;
    v_count         NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM Flight WHERE Id = p_flight_id;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Flight ' || p_flight_id || ' does not exist.');
        RETURN;
    END IF;

    SELECT ao.Iata_code || ' -> ' || ad.Iata_code,
           f.Departure_time, f.Arrival_time,
           fs.Name, a.Registration_no
    INTO   v_route, v_departure, v_arrival, v_status, v_aircraft
    FROM   Flight       f
    JOIN   Airport      ao ON ao.Id = f.Airport_origin_id
    JOIN   Airport      ad ON ad.Id = f.Airport_dest_id
    JOIN   FlightStatus fs ON fs.Id = f.FlightStatus_id
    JOIN   Aircraft     a  ON a.Id  = f.Aircraft_id
    WHERE  f.Id = p_flight_id;

    DBMS_OUTPUT.PUT_LINE(
        'Flight: '    || p_flight_id ||
        ' | Route: '  || v_route ||
        ' | Departs: '|| TO_CHAR(v_departure, 'DD-MON-YYYY HH24:MI') ||
        ' | Arrives: '|| NVL(TO_CHAR(v_arrival, 'DD-MON-YYYY HH24:MI'), 'N/A') ||
        ' | Status: ' || v_status ||
        ' | Aircraft: ' || v_aircraft
    );
END GetFlightInfo;
/

-- Test
CALL GetFlightInfo(1);
CALL GetFlightInfo(99);

-- ============================================================
-- PROCEDURE 2: IN + OUT parameter – get passenger count for flight
-- Demonstrates: OUT parameter, returning value to caller
-- ============================================================
CREATE OR REPLACE PROCEDURE GetPassengerCount (
    p_flight_id   IN  Flight.Id%TYPE,
    p_count       OUT NUMBER,
    p_status      OUT VARCHAR2
) IS
BEGIN
    SELECT COUNT(r.Id)
    INTO   p_count
    FROM   Reservation r
    WHERE  r.Flight_id = p_flight_id
      AND  r.Status != 'cancelled';

    IF p_count = 0 THEN
        p_status := 'no passengers';
    ELSIF p_count < 50 THEN
        p_status := 'low load';
    ELSIF p_count < 150 THEN
        p_status := 'moderate load';
    ELSE
        p_status := 'high load';
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_count  := 0;
        p_status := 'flight not found';
END GetPassengerCount;
/

-- Test
DECLARE
    v_count  NUMBER;
    v_status VARCHAR2(50);
BEGIN
    GetPassengerCount(1, v_count, v_status);
    DBMS_OUTPUT.PUT_LINE('Flight 1 | Count: ' || v_count || ' | Status: ' || v_status);
    GetPassengerCount(3, v_count, v_status);
    DBMS_OUTPUT.PUT_LINE('Flight 3 | Count: ' || v_count || ' | Status: ' || v_status);
END;
/

-- ============================================================
-- PROCEDURE 3: IN OUT parameter – standardise flight status name
-- Demonstrates: IN OUT parameter (read and write in one param)
-- ============================================================
CREATE OR REPLACE PROCEDURE NormaliseStatus (
    p_status IN OUT VARCHAR2
) IS
BEGIN
    p_status := LOWER(TRIM(p_status));

    IF p_status NOT IN ('scheduled','boarding','airborne','landed','cancelled','diverted') THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Invalid status: ' || p_status ||
            '. Allowed: scheduled, boarding, airborne, landed, cancelled, diverted');
    END IF;

    p_status := INITCAP(p_status);
END NormaliseStatus;
/

-- Test
DECLARE
    v_s VARCHAR2(30) := '  LANDED  ';
BEGIN
    NormaliseStatus(v_s);
    DBMS_OUTPUT.PUT_LINE('Normalised status: ' || v_s);
END;
/

-- ============================================================
-- PROCEDURE 4: Using cursor – print all passengers between two booking IDs
-- Demonstrates: explicit cursor with parameters inside procedure
-- ============================================================
CREATE OR REPLACE PROCEDURE ListPassengersByReservation (
    p_from_id IN Reservation.Id%TYPE,
    p_to_id   IN Reservation.Id%TYPE
) IS
    CURSOR cur_pax IS
        SELECT pe.First_name, pe.Last_name,
               pa.Id AS passenger_id,
               r.Id  AS reservation_id,
               r.Seat_class, r.Status
        FROM   Reservation r
        JOIN   Passenger   pa ON pa.Id     = r.Passenger_id
        JOIN   Person      pe ON pe.Pesel  = pa.Person_pesel
        WHERE  r.Id BETWEEN p_from_id AND p_to_id
        ORDER  BY r.Id;

    v_rec   cur_pax%ROWTYPE;
    v_count NUMBER := 0;
BEGIN
    IF p_from_id > p_to_id THEN
        RAISE_APPLICATION_ERROR(-20002, 'p_from_id must be <= p_to_id');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Passengers for reservations ' || p_from_id || ' to ' || p_to_id || ':'
    );
    OPEN cur_pax;
    LOOP
        FETCH cur_pax INTO v_rec;
        EXIT WHEN cur_pax%NOTFOUND;
        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE(
            '  Res#' || v_rec.reservation_id ||
            ' | Pax#' || v_rec.passenger_id ||
            ' | ' || v_rec.First_name || ' ' || v_rec.Last_name ||
            ' | ' || v_rec.Seat_class ||
            ' | ' || v_rec.Status
        );
    END LOOP;
    CLOSE cur_pax;
    DBMS_OUTPUT.PUT_LINE('Total: ' || v_count || ' passengers found.');
END ListPassengersByReservation;
/

-- Test
CALL ListPassengersByReservation(1, 4);

-- ============================================================
-- PROCEDURE 5: Exception handling – add new aircraft with validation
-- Demonstrates: user-defined exceptions, RAISE, EXCEPTION block
-- ============================================================
CREATE OR REPLACE PROCEDURE AddAircraft (
    p_registration  IN Aircraft.Registration_no%TYPE,
    p_manufacture   IN Aircraft.Manufacture_date%TYPE,
    p_status        IN Aircraft.Status%TYPE,
    p_type_id       IN Aircraft.AircraftType_id%TYPE
) IS
    ex_duplicate_reg  EXCEPTION;
    ex_invalid_status EXCEPTION;
    ex_future_date    EXCEPTION;
    PRAGMA EXCEPTION_INIT(ex_duplicate_reg, -1);     -- ORA-00001 unique violation

    v_type_count NUMBER;
    v_reg_count  NUMBER;
BEGIN
    -- Validate status
    IF p_status NOT IN ('active','maintenance','retired','stored') THEN
        RAISE ex_invalid_status;
    END IF;

    -- Validate manufacture date
    IF p_manufacture > TRUNC(SYSDATE) THEN
        RAISE ex_future_date;
    END IF;

    -- Validate aircraft type exists
    SELECT COUNT(*) INTO v_type_count
    FROM AircraftType WHERE Id = p_type_id;
    IF v_type_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003,
            'AircraftType id ' || p_type_id || ' does not exist.');
    END IF;

    INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id)
    VALUES (p_registration, p_manufacture, p_status, p_type_id);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Aircraft ' || p_registration || ' added successfully.');

EXCEPTION
    WHEN ex_duplicate_reg THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: Registration ' || p_registration || ' already exists.');
    WHEN ex_invalid_status THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Invalid status "' || p_status || '".');
    WHEN ex_future_date THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Manufacture date cannot be in the future.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END AddAircraft;
/

-- Test
CALL AddAircraft('SP-NEW', DATE '2023-01-01', 'active',      1);  -- success
CALL AddAircraft('SP-LRA', DATE '2020-01-01', 'active',      1);  -- duplicate reg
CALL AddAircraft('SP-XX1', DATE '2023-01-01', 'flying',      1);  -- invalid status
CALL AddAircraft('SP-XX2', DATE '2099-01-01', 'active',      1);  -- future date
CALL AddAircraft('SP-XX3', DATE '2023-01-01', 'active',    999);  -- invalid type
ROLLBACK;

-- ============================================================
-- PROCEDURE 6: Transaction – make a reservation with payment
-- Demonstrates: SAVEPOINT, ROLLBACK TO, COMMIT, multi-table insert
-- ============================================================
CREATE OR REPLACE PROCEDURE MakeReservation (
    p_passenger_id  IN Reservation.Passenger_id%TYPE,
    p_flight_id     IN Reservation.Flight_id%TYPE,
    p_seat_class    IN Reservation.Seat_class%TYPE,
    p_amount        IN Payment.Amount%TYPE,
    p_currency      IN Payment.Currency%TYPE,
    p_method        IN Payment.Method%TYPE
) IS
    v_res_id        Reservation.Id%TYPE;
    v_pax_count     NUMBER;
    v_max_pax       NUMBER;
    v_flight_count  NUMBER;
    v_pax_exists    NUMBER;
BEGIN
    SAVEPOINT sp_reservation_start;

    -- Validate flight exists
    SELECT COUNT(*) INTO v_flight_count FROM Flight WHERE Id = p_flight_id;
    IF v_flight_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Flight ' || p_flight_id || ' not found.');
    END IF;

    -- Validate passenger exists
    SELECT COUNT(*) INTO v_pax_exists FROM Passenger WHERE Id = p_passenger_id;
    IF v_pax_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'Passenger ' || p_passenger_id || ' not found.');
    END IF;

    -- Check capacity
    SELECT at2.Max_passengers
    INTO   v_max_pax
    FROM   Flight f
    JOIN   Aircraft a ON a.Id = f.Aircraft_id
    JOIN   AircraftType at2 ON at2.Id = a.AircraftType_id
    WHERE  f.Id = p_flight_id;

    SELECT COUNT(*) INTO v_pax_count
    FROM   Reservation WHERE Flight_id = p_flight_id AND Status != 'cancelled';

    IF v_pax_count >= v_max_pax THEN
        RAISE_APPLICATION_ERROR(-20012, 'Flight ' || p_flight_id || ' is fully booked.');
    END IF;

    -- Insert reservation
    INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (p_passenger_id, p_flight_id, p_seat_class, 'confirmed')
    RETURNING Id INTO v_res_id;

    -- Insert payment
    INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (v_res_id, p_method, p_amount, p_currency, 'completed');

    COMMIT;
    DBMS_OUTPUT.PUT_LINE(
        'Reservation #' || v_res_id || ' created for passenger ' ||
        p_passenger_id || ' on flight ' || p_flight_id
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_reservation_start;
        DBMS_OUTPUT.PUT_LINE('Reservation failed: ' || SQLERRM);
END MakeReservation;
/

-- Test
CALL MakeReservation(3, 2, 'economy', 299.00, 'PLN', 'blik');
CALL MakeReservation(99, 1, 'economy', 299.00, 'PLN', 'blik');   -- bad passenger
CALL MakeReservation(1,  99, 'economy', 299.00, 'PLN', 'blik');  -- bad flight
ROLLBACK;

-- ============================================================
-- PROCEDURE 7: Procedure calling another procedure
-- Demonstrates: procedure composition, shared logic
-- ============================================================
CREATE OR REPLACE PROCEDURE PrintFlightReport (
    p_flight_id IN Flight.Id%TYPE
) IS
    v_count   NUMBER;
    v_status  VARCHAR2(50);
BEGIN
    -- Reuse existing procedure
    GetFlightInfo(p_flight_id);
    GetPassengerCount(p_flight_id, v_count, v_status);

    DBMS_OUTPUT.PUT_LINE(
        'Passenger count: ' || v_count || ' | Load: ' || v_status
    );

    -- Print crew
    FOR rec IN (
        SELECT pe.First_name || ' ' || pe.Last_name AS name, fc.Role
        FROM   FlightCrew fc
        JOIN   Employee   e  ON e.Id     = fc.Employee_id
        JOIN   Person     pe ON pe.Pesel = e.Person_pesel
        WHERE  fc.Flight_id = p_flight_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('  Crew: ' || rec.Role || ' – ' || rec.name);
    END LOOP;
END PrintFlightReport;
/

-- Test
CALL PrintFlightReport(1);

-- ============================================================
-- PROCEDURE 8: BULK COLLECT + FORALL – batch update salaries
-- Demonstrates: BULK COLLECT into arrays, FORALL DML
-- ============================================================
CREATE OR REPLACE PROCEDURE ApplySalaryRaise (
    p_position_id   IN Position.Id%TYPE,
    p_raise_pct     IN NUMBER   -- percentage, e.g. 10 for 10%
) IS
    TYPE t_emp_id  IS TABLE OF Employee.Id%TYPE;
    TYPE t_salary  IS TABLE OF Employee.Salary%TYPE;

    v_ids       t_emp_id;
    v_salaries  t_salary;
BEGIN
    IF p_raise_pct <= 0 OR p_raise_pct > 50 THEN
        RAISE_APPLICATION_ERROR(-20020,
            'Raise percentage must be between 1 and 50.');
    END IF;

    SELECT Id, ROUND(Salary * (1 + p_raise_pct / 100), 2)
    BULK COLLECT INTO v_ids, v_salaries
    FROM Employee
    WHERE Position_id = p_position_id
      AND (Termination_date IS NULL OR Termination_date > SYSDATE);

    IF v_ids.COUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No active employees found for position ' || p_position_id);
        RETURN;
    END IF;

    FORALL i IN 1..v_ids.COUNT
        UPDATE Employee
        SET    Salary = v_salaries(i)
        WHERE  Id     = v_ids(i);

    DBMS_OUTPUT.PUT_LINE(
        'Salary raised by ' || p_raise_pct || '% for ' ||
        v_ids.COUNT || ' employees in position ' || p_position_id
    );
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Rolled back (demo only).');
END ApplySalaryRaise;
/

-- Test
CALL ApplySalaryRaise(4, 10);   -- Cabin Crew, 10% raise
CALL ApplySalaryRaise(1, 60);   -- invalid pct

-- ============================================================
-- PROCEDURE 9: Dynamic SQL – flexible employee search
-- Demonstrates: EXECUTE IMMEDIATE, dynamic WHERE clause building
-- ============================================================
CREATE OR REPLACE PROCEDURE SearchEmployees (
    p_position_title  IN VARCHAR2 DEFAULT NULL,
    p_min_salary      IN NUMBER   DEFAULT NULL,
    p_max_salary      IN NUMBER   DEFAULT NULL,
    p_employment_type IN VARCHAR2 DEFAULT NULL
) IS
    v_sql     VARCHAR2(2000);
    v_cursor  SYS_REFCURSOR;
    v_id      Employee.Id%TYPE;
    v_name    VARCHAR2(80);
    v_pos     Position.Title%TYPE;
    v_salary  Employee.Salary%TYPE;
BEGIN
    v_sql :=
        'SELECT e.Id, pe.First_name || '' '' || pe.Last_name, ' ||
        '       pos.Title, e.Salary ' ||
        'FROM Employee e ' ||
        'JOIN Person   pe  ON pe.Pesel = e.Person_pesel ' ||
        'JOIN Position pos ON pos.Id   = e.Position_id ' ||
        'JOIN EmploymentType et ON et.Id = e.EmploymentType_id ' ||
        'WHERE 1=1 ';

    IF p_position_title IS NOT NULL THEN
        v_sql := v_sql || 'AND pos.Title = ''' || p_position_title || ''' ';
    END IF;
    IF p_min_salary IS NOT NULL THEN
        v_sql := v_sql || 'AND e.Salary >= ' || p_min_salary || ' ';
    END IF;
    IF p_max_salary IS NOT NULL THEN
        v_sql := v_sql || 'AND e.Salary <= ' || p_max_salary || ' ';
    END IF;
    IF p_employment_type IS NOT NULL THEN
        v_sql := v_sql || 'AND et.Title = ''' || p_employment_type || ''' ';
    END IF;
    v_sql := v_sql || 'ORDER BY e.Salary DESC';

    OPEN v_cursor FOR v_sql;
    LOOP
        FETCH v_cursor INTO v_id, v_name, v_pos, v_salary;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            v_id || ' | ' || v_name || ' | ' || v_pos ||
            ' | ' || TO_CHAR(v_salary, 'FM999G999D00')
        );
    END LOOP;
    CLOSE v_cursor;
END SearchEmployees;
/

-- Test
CALL SearchEmployees('Captain', NULL, NULL, NULL);
CALL SearchEmployees(NULL, 8000, NULL, 'full-time');
CALL SearchEmployees(NULL, NULL, 7000, NULL);

-- ============================================================
-- PROCEDURE 10: Audit – log flight status change
-- Demonstrates: DML inside procedure, audit table usage
-- ============================================================

-- Audit table for flight status changes
CREATE TABLE FlightStatusAudit (
    Id              NUMBER          GENERATED ALWAYS AS IDENTITY,
    Flight_id       NUMBER          NOT NULL,
    Old_status      VARCHAR2(20),
    New_status      VARCHAR2(20)    NOT NULL,
    Changed_by      VARCHAR2(50)    DEFAULT USER NOT NULL,
    Changed_at      DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pk_flightstatusaudit PRIMARY KEY (Id)
);

CREATE OR REPLACE PROCEDURE UpdateFlightStatus (
    p_flight_id   IN Flight.Id%TYPE,
    p_new_status  IN FlightStatus.Name%TYPE
) IS
    v_old_status_id   Flight.FlightStatus_id%TYPE;
    v_new_status_id   FlightStatus.Id%TYPE;
    v_old_status_name FlightStatus.Name%TYPE;
    v_flight_count    NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_flight_count FROM Flight WHERE Id = p_flight_id;
    IF v_flight_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20030, 'Flight ' || p_flight_id || ' not found.');
    END IF;

    SELECT FlightStatus_id INTO v_old_status_id
    FROM Flight WHERE Id = p_flight_id;

    SELECT Name INTO v_old_status_name
    FROM FlightStatus WHERE Id = v_old_status_id;

    SELECT Id INTO v_new_status_id
    FROM FlightStatus WHERE Name = p_new_status;

    UPDATE Flight SET FlightStatus_id = v_new_status_id WHERE Id = p_flight_id;

    INSERT INTO FlightStatusAudit (Flight_id, Old_status, New_status)
    VALUES (p_flight_id, v_old_status_name, p_new_status);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE(
        'Flight ' || p_flight_id ||
        ': ' || v_old_status_name || ' -> ' || p_new_status
    );
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: Status "' || p_new_status || '" not recognised.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END UpdateFlightStatus;
/

-- Test
CALL UpdateFlightStatus(3, 'boarding');
CALL UpdateFlightStatus(3, 'invalid_status');
SELECT * FROM FlightStatusAudit;

-- ============================================================
-- PROCEDURE 11: Check-in – issue boarding pass
-- Demonstrates: conditional logic, compound validation, RETURNING
-- ============================================================
CREATE OR REPLACE PROCEDURE CheckInPassenger (
    p_reservation_id IN  Reservation.Id%TYPE,
    p_seat_no        IN  Boarding_Pass.Seat_no%TYPE,
    p_gate           IN  Boarding_Pass.Gate%TYPE,
    p_boarding_time  IN  Boarding_Pass.Boarding_time%TYPE,
    p_bp_id          OUT Boarding_Pass.Id%TYPE
) IS
    v_res_status    Reservation.Status%TYPE;
    v_flight_id     Reservation.Flight_id%TYPE;
    v_existing_bp   NUMBER;
    v_seat_taken    NUMBER;
    v_dep_time      Flight.Departure_time%TYPE;
BEGIN
    SELECT r.Status, r.Flight_id, f.Departure_time
    INTO   v_res_status, v_flight_id, v_dep_time
    FROM   Reservation r
    JOIN   Flight      f ON f.Id = r.Flight_id
    WHERE  r.Id = p_reservation_id;

    IF v_res_status = 'cancelled' THEN
        RAISE_APPLICATION_ERROR(-20040, 'Cannot check in a cancelled reservation.');
    END IF;
    IF v_res_status = 'checked_in' THEN
        RAISE_APPLICATION_ERROR(-20041, 'Already checked in.');
    END IF;
    IF p_boarding_time >= v_dep_time THEN
        RAISE_APPLICATION_ERROR(-20042, 'Boarding time must be before departure.');
    END IF;

    SELECT COUNT(*) INTO v_existing_bp
    FROM Boarding_Pass WHERE Reservation_id = p_reservation_id;
    IF v_existing_bp > 0 THEN
        RAISE_APPLICATION_ERROR(-20043, 'Boarding pass already issued.');
    END IF;

    SELECT COUNT(*) INTO v_seat_taken
    FROM   Boarding_Pass bp
    JOIN   Reservation   r ON r.Id = bp.Reservation_id
    WHERE  r.Flight_id = v_flight_id AND bp.Seat_no = p_seat_no;
    IF v_seat_taken > 0 THEN
        RAISE_APPLICATION_ERROR(-20044, 'Seat ' || p_seat_no || ' already taken.');
    END IF;

    INSERT INTO Boarding_Pass (Seat_no, Gate, Boarding_time, Reservation_id)
    VALUES (p_seat_no, p_gate, p_boarding_time, p_reservation_id)
    RETURNING Id INTO p_bp_id;

    UPDATE Reservation SET Status = 'checked_in' WHERE Id = p_reservation_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Boarding pass #' || p_bp_id || ' issued for seat ' || p_seat_no);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20045, 'Reservation ' || p_reservation_id || ' not found.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Check-in failed: ' || SQLERRM);
END CheckInPassenger;
/

-- Test
DECLARE
    v_bp NUMBER;
BEGIN
    CheckInPassenger(5, '22F', 'C05',
        TO_DATE('2025-06-16 13:30','YYYY-MM-DD HH24:MI'), v_bp);
    DBMS_OUTPUT.PUT_LINE('Boarding pass id: ' || v_bp);
END;
/
ROLLBACK;

-- ============================================================
-- PROCEDURE 12: Calculate flight revenue summary
-- Demonstrates: complex aggregation into OUT params, NVL
-- ============================================================
CREATE OR REPLACE PROCEDURE GetFlightRevenueSummary (
    p_flight_id         IN  Flight.Id%TYPE,
    p_ticket_revenue    OUT NUMBER,
    p_onboard_revenue   OUT NUMBER,
    p_total_revenue     OUT NUMBER,
    p_passenger_count   OUT NUMBER
) IS
BEGIN
    SELECT NVL(SUM(py.Amount), 0), COUNT(DISTINCT r.Id)
    INTO   p_ticket_revenue, p_passenger_count
    FROM   Reservation r
    LEFT JOIN Payment  py ON py.Reservation_id = r.Id AND py.Status = 'completed'
    WHERE  r.Flight_id = p_flight_id
      AND  r.Status != 'cancelled';

    SELECT NVL(SUM(op.Quantity * op.Unit_price), 0)
    INTO   p_onboard_revenue
    FROM   Onboard_Purchase op
    JOIN   Boarding_Pass    bp ON bp.Id  = op.Boarding_Pass_id
    JOIN   Reservation       r ON r.Id   = bp.Reservation_id
    WHERE  r.Flight_id = p_flight_id;

    p_total_revenue := p_ticket_revenue + p_onboard_revenue;
END GetFlightRevenueSummary;
/

-- Test
DECLARE
    v_ticket  NUMBER;
    v_onboard NUMBER;
    v_total   NUMBER;
    v_pax     NUMBER;
BEGIN
    GetFlightRevenueSummary(1, v_ticket, v_onboard, v_total, v_pax);
    DBMS_OUTPUT.PUT_LINE(
        'Flight 1 | Passengers: ' || v_pax ||
        ' | Ticket revenue: ' || v_ticket ||
        ' | Onboard revenue: ' || v_onboard ||
        ' | Total: ' || v_total
    );
END;
/

-- ============================================================
-- PROCEDURE 13: Maintenance scheduling
-- Demonstrates: conditional COMMIT/ROLLBACK, multi-table update
-- ============================================================
CREATE OR REPLACE PROCEDURE ScheduleMaintenance (
    p_aircraft_id   IN AircraftMaintenance.Aircraft_id%TYPE,
    p_company_id    IN AircraftMaintenance.Company_id%TYPE,
    p_service_date  IN AircraftMaintenance.Service_date%TYPE
) IS
    v_ac_count     NUMBER;
    v_co_count     NUMBER;
    v_exists       NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_ac_count FROM Aircraft WHERE Id = p_aircraft_id;
    IF v_ac_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20050, 'Aircraft not found.');
    END IF;

    SELECT COUNT(*) INTO v_co_count FROM MaintenanceCompany WHERE Id = p_company_id;
    IF v_co_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20051, 'Maintenance company not found.');
    END IF;

    IF p_service_date < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20052, 'Service date cannot be in the past.');
    END IF;

    SELECT COUNT(*) INTO v_exists
    FROM AircraftMaintenance
    WHERE Aircraft_id = p_aircraft_id AND Company_id = p_company_id;

    IF v_exists > 0 THEN
        UPDATE AircraftMaintenance
        SET    Service_date = p_service_date, Status = 'scheduled'
        WHERE  Aircraft_id = p_aircraft_id AND Company_id = p_company_id;
        DBMS_OUTPUT.PUT_LINE('Maintenance record updated.');
    ELSE
        INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Status)
        VALUES (p_company_id, p_aircraft_id, p_service_date, 'scheduled');
        DBMS_OUTPUT.PUT_LINE('New maintenance record created.');
    END IF;

    UPDATE Aircraft SET Status = 'maintenance' WHERE Id = p_aircraft_id;
    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Scheduling failed: ' || SQLERRM);
END ScheduleMaintenance;
/

-- Test
CALL ScheduleMaintenance(3, 4, TRUNC(SYSDATE) + 14);
CALL ScheduleMaintenance(99, 1, TRUNC(SYSDATE) + 14);  -- bad aircraft
ROLLBACK;

-- ============================================================
-- PROCEDURE 14: Aggregate report using BULK COLLECT + processing
-- Demonstrates: complex analytics in PL/SQL, collection iteration
-- ============================================================
CREATE OR REPLACE PROCEDURE PrintMonthlyRevenueReport IS
    TYPE t_route    IS TABLE OF VARCHAR2(20);
    TYPE t_revenue  IS TABLE OF NUMBER;
    TYPE t_flights  IS TABLE OF NUMBER;

    v_routes    t_route;
    v_revenues  t_revenue;
    v_flights   t_flights;
    v_total     NUMBER := 0;
BEGIN
    SELECT
        ao.Iata_code || '->' || ad.Iata_code,
        NVL(SUM(op.Quantity * op.Unit_price), 0),
        COUNT(DISTINCT f.Id)
    BULK COLLECT INTO v_routes, v_revenues, v_flights
    FROM Flight           f
    JOIN Airport          ao ON ao.Id = f.Airport_origin_id
    JOIN Airport          ad ON ad.Id = f.Airport_dest_id
    LEFT JOIN Reservation  r  ON r.Flight_id = f.Id
    LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
    LEFT JOIN Onboard_Purchase op ON op.Boarding_Pass_id = bp.Id
    WHERE f.Departure_time >= ADD_MONTHS(TRUNC(SYSDATE,'MM'), -1)
    GROUP BY ao.Iata_code, ad.Iata_code
    ORDER BY 2 DESC;

    DBMS_OUTPUT.PUT_LINE('=== Monthly Revenue Report ===');
    FOR i IN 1..v_routes.COUNT LOOP
        v_total := v_total + v_revenues(i);
        DBMS_OUTPUT.PUT_LINE(
            RPAD(v_routes(i), 12) ||
            ' | Flights: ' || v_flights(i) ||
            ' | Revenue: ' || TO_CHAR(v_revenues(i), 'FM999G999D00')
        );
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('TOTAL: ' || TO_CHAR(v_total, 'FM999G999D00'));
END PrintMonthlyRevenueReport;
/

CALL PrintMonthlyRevenueReport();

-- ============================================================
-- PROCEDURE 15: Advanced – full passenger onboarding workflow
-- Demonstrates: procedure orchestration, multiple exceptions,
--               nested transaction management, out parameter chain
-- ============================================================
CREATE OR REPLACE PROCEDURE OnboardPassenger (
    p_person_pesel   IN Person.Pesel%TYPE,
    p_flight_id      IN Flight.Id%TYPE,
    p_seat_class     IN Reservation.Seat_class%TYPE,
    p_amount         IN Payment.Amount%TYPE,
    p_currency       IN Payment.Currency%TYPE,
    p_seat_no        IN Boarding_Pass.Seat_no%TYPE,
    p_gate           IN Boarding_Pass.Gate%TYPE,
    p_boarding_time  IN Boarding_Pass.Boarding_time%TYPE,
    p_bp_id          OUT Boarding_Pass.Id%TYPE
) IS
    v_passenger_id   Passenger.Id%TYPE;
    v_res_id         Reservation.Id%TYPE;
    v_pax_count      NUMBER;
    v_status         VARCHAR2(50);
BEGIN
    SAVEPOINT sp_onboard_start;

    -- Resolve passenger from PESEL
    SELECT pa.Id INTO v_passenger_id
    FROM   Passenger pa
    WHERE  pa.Person_pesel = p_person_pesel;

    -- Make the reservation and pay
    MakeReservation(v_passenger_id, p_flight_id, p_seat_class,
                    p_amount, p_currency, 'credit_card');

    -- Get the reservation just created
    SELECT MAX(Id) INTO v_res_id
    FROM Reservation
    WHERE Passenger_id = v_passenger_id AND Flight_id = p_flight_id;

    -- Check in (issues boarding pass)
    CheckInPassenger(v_res_id, p_seat_no, p_gate, p_boarding_time, p_bp_id);

    DBMS_OUTPUT.PUT_LINE(
        'Passenger ' || p_person_pesel || ' fully onboarded.' ||
        ' Boarding pass: #' || p_bp_id
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_onboard_start;
        RAISE_APPLICATION_ERROR(-20060,
            'Person with PESEL ' || p_person_pesel || ' is not a registered passenger.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_onboard_start;
        DBMS_OUTPUT.PUT_LINE('Onboarding failed: ' || SQLERRM);
END OnboardPassenger;
/

-- Test
DECLARE
    v_bp NUMBER;
BEGIN
    OnboardPassenger(
        '93042801234', 2, 'economy', 259.00, 'PLN',
        '18A', 'A05',
        TO_DATE('2025-06-15 09:45','YYYY-MM-DD HH24:MI'),
        v_bp
    );
    DBMS_OUTPUT.PUT_LINE('BP id: ' || v_bp);
END;
/
ROLLBACK;
