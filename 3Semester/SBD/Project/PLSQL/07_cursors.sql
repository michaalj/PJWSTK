-- ============================================================
-- 07_cursors.sql  |  PL/SQL  |  Oracle SQL
-- 15 cursors: implicit → explicit OPEN/FETCH/CLOSE →
-- FOR loop → parameterised → %ROWTYPE → %TYPE →
-- %NOTFOUND/%ROWCOUNT → nested → BULK COLLECT → REF CURSOR.
-- Each cursor is wrapped in an anonymous PL/SQL block.
-- ============================================================

-- ============================================================
-- CURSOR 1: Implicit cursor – SQL%ROWCOUNT after DML
-- Demonstrates: implicit cursor attributes after UPDATE
-- ============================================================
BEGIN
    UPDATE Flight
    SET    FlightStatus_id = 4          -- 'landed'
    WHERE  Departure_time < SYSDATE
      AND  FlightStatus_id = 1;         -- 'scheduled'

    DBMS_OUTPUT.PUT_LINE(
        'Flights automatically marked as landed: ' || SQL%ROWCOUNT
    );
    ROLLBACK;
END;
/

-- ============================================================
-- CURSOR 2: Explicit cursor – OPEN / FETCH / CLOSE (basic)
-- Demonstrates: cursor lifecycle, manual fetch loop
-- ============================================================
DECLARE
    CURSOR cur_flights IS
        SELECT f.Id, ao.Iata_code || ' -> ' || ad.Iata_code AS route,
               f.Departure_time
        FROM   Flight  f
        JOIN   Airport ao ON ao.Id = f.Airport_origin_id
        JOIN   Airport ad ON ad.Id = f.Airport_dest_id
        ORDER  BY f.Departure_time;

    v_id             Flight.Id%TYPE;
    v_route          VARCHAR2(20);
    v_departure      Flight.Departure_time%TYPE;
BEGIN
    OPEN cur_flights;
    LOOP
        FETCH cur_flights INTO v_id, v_route, v_departure;
        EXIT WHEN cur_flights%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            'Flight ' || v_id || ' | ' || v_route ||
            ' | Departs: ' || TO_CHAR(v_departure, 'DD-MON-YYYY HH24:MI')
        );
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Total rows fetched: ' || cur_flights%ROWCOUNT);
    CLOSE cur_flights;
END;
/

-- ============================================================
-- CURSOR 3: Cursor FOR loop (no OPEN/FETCH/CLOSE needed)
-- Demonstrates: implicit open/close, cleaner syntax, %ROWTYPE access
-- ============================================================
BEGIN
    FOR rec IN (
        SELECT pe.First_name, pe.Last_name, pos.Title, e.Salary
        FROM   Employee     e
        JOIN   Person       pe  ON pe.Pesel = e.Person_pesel
        JOIN   Position     pos ON pos.Id   = e.Position_id
        ORDER  BY e.Salary DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            rec.First_name || ' ' || rec.Last_name ||
            ' | ' || rec.Title ||
            ' | Salary: ' || TO_CHAR(rec.Salary, 'FM999G999D00')
        );
    END LOOP;
END;
/

-- ============================================================
-- CURSOR 4: Parameterised cursor
-- Demonstrates: cursor with formal parameter, reusability
-- ============================================================
DECLARE
    CURSOR cur_passengers_on_flight (p_flight_id Flight.Id%TYPE) IS
        SELECT pe.First_name, pe.Last_name, bp.Seat_no, r.Seat_class
        FROM   Boarding_Pass  bp
        JOIN   Reservation    r  ON r.Id   = bp.Reservation_id
        JOIN   Passenger      pa ON pa.Id  = r.Passenger_id
        JOIN   Person         pe ON pe.Pesel = pa.Person_pesel
        WHERE  r.Flight_id = p_flight_id
        ORDER  BY bp.Seat_no;

    v_rec cur_passengers_on_flight%ROWTYPE;
BEGIN
    -- Reuse the same cursor definition for two different flights
    FOR v_flight_id IN 1..2 LOOP
        DBMS_OUTPUT.PUT_LINE('=== Flight ' || v_flight_id || ' ===');
        OPEN cur_passengers_on_flight(v_flight_id);
        LOOP
            FETCH cur_passengers_on_flight INTO v_rec;
            EXIT WHEN cur_passengers_on_flight%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(
                '  Seat ' || v_rec.Seat_no || ' | ' ||
                v_rec.First_name || ' ' || v_rec.Last_name ||
                ' | ' || v_rec.Seat_class
            );
        END LOOP;
        CLOSE cur_passengers_on_flight;
    END LOOP;
END;
/

-- ============================================================
-- CURSOR 5: %ROWTYPE – cursor row anchored to table definition
-- Demonstrates: %ROWTYPE for row variable, dot-notation access
-- ============================================================
DECLARE
    CURSOR cur_aircraft IS
        SELECT * FROM Aircraft WHERE Status = 'active';

    v_ac Aircraft%ROWTYPE;
BEGIN
    OPEN cur_aircraft;
    LOOP
        FETCH cur_aircraft INTO v_ac;
        EXIT WHEN cur_aircraft%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            'ID: ' || v_ac.Id ||
            ' | Reg: ' || v_ac.Registration_no ||
            ' | Hours: ' || v_ac.Total_flight_hours ||
            ' | Cycles: ' || v_ac.Total_cycles
        );
    END LOOP;
    CLOSE cur_aircraft;
END;
/

-- ============================================================
-- CURSOR 6: %TYPE – column-anchored variable declarations
-- Demonstrates: %TYPE for individual column variables
-- ============================================================
DECLARE
    CURSOR cur_reservations IS
        SELECT r.Id, r.Seat_class, r.Status, py.Amount, py.Currency
        FROM   Reservation r
        LEFT JOIN Payment py ON py.Reservation_id = r.Id
                             AND py.Status = 'completed';

    v_id        Reservation.Id%TYPE;
    v_class     Reservation.Seat_class%TYPE;
    v_status    Reservation.Status%TYPE;
    v_amount    Payment.Amount%TYPE;
    v_currency  Payment.Currency%TYPE;
BEGIN
    OPEN cur_reservations;
    LOOP
        FETCH cur_reservations INTO v_id, v_class, v_status, v_amount, v_currency;
        EXIT WHEN cur_reservations%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            'Res#' || v_id || ' | ' || v_class ||
            ' | ' || v_status ||
            ' | Paid: ' || NVL(TO_CHAR(v_amount), 'not paid') ||
            ' ' || NVL(v_currency, '')
        );
    END LOOP;
    CLOSE cur_reservations;
END;
/

-- ============================================================
-- CURSOR 7: %NOTFOUND and %ROWCOUNT together
-- Demonstrates: cursor attributes, counting processed rows
-- ============================================================
DECLARE
    CURSOR cur_expiring IS
        SELECT pe.First_name, pe.Last_name,
               c.Training_id, c.Valid_until
        FROM   Competence c
        JOIN   Employee   e  ON e.Id     = c.Employee_id
        JOIN   Person     pe ON pe.Pesel = e.Person_pesel
        WHERE  c.Valid_until IS NOT NULL
          AND  c.Valid_until < SYSDATE + 180;

    v_first     Person.First_name%TYPE;
    v_last      Person.Last_name%TYPE;
    v_tid       Competence.Training_id%TYPE;
    v_until     Competence.Valid_until%TYPE;
    v_count     NUMBER := 0;
BEGIN
    OPEN cur_expiring;
    LOOP
        FETCH cur_expiring INTO v_first, v_last, v_tid, v_until;
        EXIT WHEN cur_expiring%NOTFOUND;
        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE(
            v_first || ' ' || v_last ||
            ' | Training #' || v_tid ||
            ' expires: ' || TO_CHAR(v_until, 'DD-MON-YYYY')
        );
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Total expiring: ' || cur_expiring%ROWCOUNT);
    CLOSE cur_expiring;
END;
/

-- ============================================================
-- CURSOR 8: Cursor FOR LOOP with UPDATE using CURRENT OF
-- Demonstrates: FOR UPDATE clause, WHERE CURRENT OF
-- ============================================================
DECLARE
    CURSOR cur_maintenance IS
        SELECT am.Aircraft_id, am.Company_id, am.Next_service_date
        FROM   AircraftMaintenance am
        WHERE  am.Status = 'completed'
          AND  am.Next_service_date IS NULL
        FOR UPDATE OF Next_service_date;
BEGIN
    FOR rec IN cur_maintenance LOOP
        UPDATE AircraftMaintenance
        SET    Next_service_date = rec.Next_service_date + 180
        WHERE  CURRENT OF cur_maintenance;

        DBMS_OUTPUT.PUT_LINE(
            'Set next service for aircraft ' || rec.Aircraft_id ||
            ' to: ' || TO_CHAR(SYSDATE + 180, 'DD-MON-YYYY')
        );
    END LOOP;
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Changes rolled back (demo only).');
END;
/

-- ============================================================
-- CURSOR 9: Nested cursors – flights and their crew members
-- Demonstrates: cursor inside cursor loop, hierarchical output
-- ============================================================
DECLARE
    CURSOR cur_flights IS
        SELECT f.Id, ao.Iata_code || '->' || ad.Iata_code AS route
        FROM   Flight  f
        JOIN   Airport ao ON ao.Id = f.Airport_origin_id
        JOIN   Airport ad ON ad.Id = f.Airport_dest_id
        WHERE  f.Id IN (1, 3);

    CURSOR cur_crew (p_flight_id Flight.Id%TYPE) IS
        SELECT pe.First_name || ' ' || pe.Last_name AS name, fc.Role
        FROM   FlightCrew fc
        JOIN   Employee   e  ON e.Id     = fc.Employee_id
        JOIN   Person     pe ON pe.Pesel = e.Person_pesel
        WHERE  fc.Flight_id = p_flight_id;
BEGIN
    FOR f_rec IN cur_flights LOOP
        DBMS_OUTPUT.PUT_LINE('Flight ' || f_rec.Id || ' | Route: ' || f_rec.route);
        FOR c_rec IN cur_crew(f_rec.Id) LOOP
            DBMS_OUTPUT.PUT_LINE('    ' || c_rec.Role || ': ' || c_rec.name);
        END LOOP;
    END LOOP;
END;
/

-- ============================================================
-- CURSOR 10: BULK COLLECT – fetch all rows into collection
-- Demonstrates: BULK COLLECT INTO, TYPE TABLE OF, FORALL concept
-- ============================================================
DECLARE
    TYPE t_flight_id   IS TABLE OF Flight.Id%TYPE;
    TYPE t_route       IS TABLE OF VARCHAR2(20);
    TYPE t_departure   IS TABLE OF Flight.Departure_time%TYPE;

    v_ids       t_flight_id;
    v_routes    t_route;
    v_departures t_departure;
BEGIN
    SELECT f.Id,
           ao.Iata_code || '->' || ad.Iata_code,
           f.Departure_time
    BULK COLLECT INTO v_ids, v_routes, v_departures
    FROM   Flight  f
    JOIN   Airport ao ON ao.Id = f.Airport_origin_id
    JOIN   Airport ad ON ad.Id = f.Airport_dest_id;

    DBMS_OUTPUT.PUT_LINE('Fetched ' || v_ids.COUNT || ' flights in one call:');
    FOR i IN 1..v_ids.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE(
            '  [' || i || '] Flight ' || v_ids(i) ||
            ' | ' || v_routes(i) ||
            ' | ' || TO_CHAR(v_departures(i), 'DD-MON-YYYY HH24:MI')
        );
    END LOOP;
END;
/

-- ============================================================
-- CURSOR 11: BULK COLLECT with LIMIT – batch processing
-- Demonstrates: LIMIT clause, processing in chunks (memory-safe)
-- ============================================================
DECLARE
    CURSOR cur_all_passengers IS
        SELECT pa.Id, pe.First_name, pe.Last_name
        FROM   Passenger pa
        JOIN   Person    pe ON pe.Pesel = pa.Person_pesel;

    TYPE t_id    IS TABLE OF Passenger.Id%TYPE;
    TYPE t_fname IS TABLE OF Person.First_name%TYPE;
    TYPE t_lname IS TABLE OF Person.Last_name%TYPE;

    v_ids    t_id;
    v_fnames t_fname;
    v_lnames t_lname;

    v_batch_size CONSTANT NUMBER := 3;
    v_total      NUMBER := 0;
BEGIN
    OPEN cur_all_passengers;
    LOOP
        FETCH cur_all_passengers
        BULK COLLECT INTO v_ids, v_fnames, v_lnames
        LIMIT v_batch_size;

        EXIT WHEN v_ids.COUNT = 0;
        v_total := v_total + v_ids.COUNT;

        DBMS_OUTPUT.PUT_LINE('--- Batch of ' || v_ids.COUNT || ' ---');
        FOR i IN 1..v_ids.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE(
                '  Passenger #' || v_ids(i) ||
                ': ' || v_fnames(i) || ' ' || v_lnames(i)
            );
        END LOOP;

        EXIT WHEN cur_all_passengers%NOTFOUND;
    END LOOP;
    CLOSE cur_all_passengers;
    DBMS_OUTPUT.PUT_LINE('Total processed: ' || v_total);
END;
/

-- ============================================================
-- CURSOR 12: SYS_REFCURSOR – weakly typed REF CURSOR
-- Demonstrates: REF CURSOR, dynamic query selection, DBMS_SQL concept
-- ============================================================
DECLARE
    v_cursor    SYS_REFCURSOR;
    v_id        NUMBER;
    v_name      VARCHAR2(100);
    v_extra     VARCHAR2(100);
    v_entity    VARCHAR2(20) := 'employee';   -- change to 'passenger' or 'flight'
BEGIN
    IF v_entity = 'employee' THEN
        OPEN v_cursor FOR
            SELECT e.Id,
                   pe.First_name || ' ' || pe.Last_name,
                   pos.Title
            FROM   Employee  e
            JOIN   Person    pe  ON pe.Pesel = e.Person_pesel
            JOIN   Position  pos ON pos.Id   = e.Position_id;
    ELSIF v_entity = 'passenger' THEN
        OPEN v_cursor FOR
            SELECT pa.Id,
                   pe.First_name || ' ' || pe.Last_name,
                   NVL(TO_CHAR(pp.Expiry_date,'DD-MON-YYYY'),'no passport')
            FROM   Passenger pa
            JOIN   Person    pe ON pe.Pesel = pa.Person_pesel
            LEFT JOIN Passport pp ON pp.Id  = pa.Passport_id;
    ELSE
        OPEN v_cursor FOR
            SELECT f.Id,
                   ao.Iata_code || '->' || ad.Iata_code,
                   fs.Name
            FROM   Flight  f
            JOIN   Airport ao ON ao.Id = f.Airport_origin_id
            JOIN   Airport ad ON ad.Id = f.Airport_dest_id
            JOIN   FlightStatus fs ON fs.Id = f.FlightStatus_id;
    END IF;

    LOOP
        FETCH v_cursor INTO v_id, v_name, v_extra;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_id || ' | ' || v_name || ' | ' || v_extra);
    END LOOP;
    CLOSE v_cursor;
END;
/

-- ============================================================
-- CURSOR 13: Cursor with exception handling
-- Demonstrates: EXCEPTION block inside cursor processing loop
-- ============================================================
DECLARE
    CURSOR cur_products IS
        SELECT p.Id, p.Name, p.Price, p.Category
        FROM   Product p
        ORDER  BY p.Price DESC;

    v_rec  cur_products%ROWTYPE;
    v_tax  NUMBER;
BEGIN
    OPEN cur_products;
    LOOP
        FETCH cur_products INTO v_rec;
        EXIT WHEN cur_products%NOTFOUND;
        BEGIN
            IF v_rec.Category = 'duty-free' THEN
                v_tax := v_rec.Price * 0.23;
            ELSIF v_rec.Category IN ('food','beverage') THEN
                v_tax := v_rec.Price * 0.08;
            ELSE
                v_tax := v_rec.Price * 0.23;
            END IF;

            DBMS_OUTPUT.PUT_LINE(
                v_rec.Name || ' | Base: ' || v_rec.Price ||
                ' | Tax: ' || ROUND(v_tax, 2) ||
                ' | Total: ' || ROUND(v_rec.Price + v_tax, 2)
            );
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE(
                    'Error processing product ' || v_rec.Id || ': ' || SQLERRM
                );
        END;
    END LOOP;
    CLOSE cur_products;
END;
/

-- ============================================================
-- CURSOR 14: Cursor generating a summary report with totals
-- Demonstrates: running totals inside cursor loop, subtotal logic
-- ============================================================
DECLARE
    CURSOR cur_revenue_by_category IS
        SELECT p.Category,
               p.Name,
               SUM(op.Quantity * op.Unit_price) AS revenue,
               SUM(op.Quantity)                 AS units
        FROM   Onboard_Purchase op
        JOIN   Product          p ON p.Id = op.Product_id
        GROUP  BY p.Category, p.Name
        ORDER  BY p.Category, revenue DESC;

    v_prev_category  Product.Category%TYPE := NULL;
    v_cat_total      NUMBER := 0;
    v_grand_total    NUMBER := 0;
    v_rec            cur_revenue_by_category%ROWTYPE;
BEGIN
    OPEN cur_revenue_by_category;
    LOOP
        FETCH cur_revenue_by_category INTO v_rec;

        IF cur_revenue_by_category%NOTFOUND OR
           (v_prev_category IS NOT NULL AND v_prev_category != v_rec.Category)
        THEN
            IF v_prev_category IS NOT NULL THEN
                DBMS_OUTPUT.PUT_LINE(
                    '  SUBTOTAL [' || v_prev_category || ']: ' ||
                    TO_CHAR(v_cat_total, 'FM999G999D00')
                );
                v_grand_total := v_grand_total + v_cat_total;
                v_cat_total   := 0;
            END IF;
        END IF;

        EXIT WHEN cur_revenue_by_category%NOTFOUND;

        IF v_prev_category IS NULL OR v_prev_category != v_rec.Category THEN
            DBMS_OUTPUT.PUT_LINE('Category: ' || UPPER(v_rec.Category));
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            '  ' || v_rec.Name ||
            ' | Units: ' || v_rec.units ||
            ' | Revenue: ' || TO_CHAR(v_rec.revenue, 'FM999G999D00')
        );

        v_cat_total     := v_cat_total + v_rec.revenue;
        v_prev_category := v_rec.Category;
    END LOOP;
    CLOSE cur_revenue_by_category;

    DBMS_OUTPUT.PUT_LINE('GRAND TOTAL: ' || TO_CHAR(v_grand_total, 'FM999G999D00'));
END;
/

-- ============================================================
-- CURSOR 15: Advanced – cursor with dynamic SQL (OPEN FOR string)
-- Demonstrates: dynamic query string, flexible column ordering
-- ============================================================
DECLARE
    v_cursor     SYS_REFCURSOR;
    v_sort_col   VARCHAR2(30) := 'Salary';      -- changeable: Hire_date, Salary
    v_sort_dir   VARCHAR2(4)  := 'DESC';
    v_sql        VARCHAR2(500);
    v_id         Employee.Id%TYPE;
    v_name       VARCHAR2(80);
    v_position   Position.Title%TYPE;
    v_salary     Employee.Salary%TYPE;
    v_hire_date  Employee.Hire_date%TYPE;
BEGIN
    v_sql :=
        'SELECT e.Id, pe.First_name || '' '' || pe.Last_name, ' ||
        '       pos.Title, e.Salary, e.Hire_date ' ||
        'FROM Employee e ' ||
        'JOIN Person   pe  ON pe.Pesel = e.Person_pesel ' ||
        'JOIN Position pos ON pos.Id   = e.Position_id ' ||
        'ORDER BY ' || v_sort_col || ' ' || v_sort_dir;

    OPEN v_cursor FOR v_sql;

    DBMS_OUTPUT.PUT_LINE('Employees sorted by ' || v_sort_col || ' ' || v_sort_dir || ':');
    LOOP
        FETCH v_cursor INTO v_id, v_name, v_position, v_salary, v_hire_date;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            v_id || ' | ' || v_name ||
            ' | ' || v_position ||
            ' | ' || TO_CHAR(v_salary, 'FM999G999D00') ||
            ' | Hired: ' || TO_CHAR(v_hire_date, 'DD-MON-YYYY')
        );
    END LOOP;
    CLOSE v_cursor;
END;
/
