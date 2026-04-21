-- ============================================================
-- 05_queries.sql  |  PL/SQL  |  Oracle SQL
-- 20 SELECT queries: simple → joins → aggregations →
-- subqueries → CTEs → temp tables → window functions.
-- ============================================================

-- ============================================================
-- SECTION 1: BASIC SELECT & FILTERING  (Q01–Q04)
-- ============================================================

-- Q01: Simple SELECT – all active aircraft with their type
-- Demonstrates: basic SELECT, JOIN, WHERE filter
SELECT
    a.Registration_no,
    a.Manufacture_date,
    a.Status,
    at2.Model,
    at2.Max_passengers
FROM Aircraft     a
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id
WHERE a.Status = 'active'
ORDER BY a.Registration_no;

-- Q02: Passengers with valid passports only
-- Demonstrates: DATE comparison with SYSDATE, NVL, CASE
SELECT
    pe.First_name,
    pe.Last_name,
    pp.Expiry_date,
    CASE
        WHEN pp.Expiry_date >= TRUNC(SYSDATE) THEN 'valid'
        ELSE 'expired'
    END                     AS passport_status,
    TRUNC(pp.Expiry_date - SYSDATE) AS days_remaining
FROM Passenger  pa
JOIN Person     pe ON pe.Pesel = pa.Person_pesel
JOIN Passport   pp ON pp.Id    = pa.Passport_id
ORDER BY pp.Expiry_date;

-- Q03: Flights scheduled in the next 7 days
-- Demonstrates: date arithmetic, multi-table JOIN, ordering
SELECT
    f.Id                                        AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code      AS route,
    f.Departure_time,
    a.Registration_no,
    fs.Name                                     AS status
FROM Flight       f
JOIN Airport      ao ON ao.Id = f.Airport_origin_id
JOIN Airport      ad ON ad.Id = f.Airport_dest_id
JOIN Aircraft     a  ON a.Id  = f.Aircraft_id
JOIN FlightStatus fs ON fs.Id = f.FlightStatus_id
WHERE f.Departure_time BETWEEN SYSDATE AND SYSDATE + 7
ORDER BY f.Departure_time;

-- Q04: Employees whose training is expiring within 90 days
-- Demonstrates: NULL handling, BETWEEN with dates
SELECT
    pe.First_name || ' ' || pe.Last_name        AS full_name,
    pos.Title                                   AS position,
    t.Description                               AS training,
    c.Valid_until,
    TRUNC(c.Valid_until - SYSDATE)              AS days_until_expiry
FROM Competence      c
JOIN Employee        e   ON e.Id     = c.Employee_id
JOIN Person          pe  ON pe.Pesel = e.Person_pesel
JOIN Position        pos ON pos.Id   = e.Position_id
JOIN Training        t   ON t.Id     = c.Training_id
WHERE c.Valid_until IS NOT NULL
  AND c.Valid_until BETWEEN SYSDATE AND SYSDATE + 90
ORDER BY c.Valid_until;

-- ============================================================
-- SECTION 2: JOINS & AGGREGATIONS  (Q05–Q08)
-- ============================================================

-- Q05: Passenger manifest for flight id = 1
-- Demonstrates: multi-table JOIN, GROUP BY, COUNT
SELECT
    bp.Seat_no,
    pe.First_name,
    pe.Last_name,
    r.Seat_class,
    CASE WHEN pp.Expiry_date >= TRUNC(SYSDATE) THEN 'valid' ELSE 'expired' END AS passport_status,
    COUNT(l.Id)                                 AS luggage_count
FROM Boarding_Pass  bp
JOIN Reservation    r   ON r.Id              = bp.Reservation_id
JOIN Passenger      pa  ON pa.Id             = r.Passenger_id
JOIN Person         pe  ON pe.Pesel          = pa.Person_pesel
LEFT JOIN Passport  pp  ON pp.Id             = pa.Passport_id
LEFT JOIN Luggage   l   ON l.Boarding_Pass_id = bp.Id
WHERE r.Flight_id = 1
GROUP BY bp.Seat_no, pe.First_name, pe.Last_name,
         r.Seat_class, pp.Expiry_date
ORDER BY bp.Seat_no;

-- Q06: Revenue per flight from in-flight purchases
-- Demonstrates: aggregation, SUM, ROUND, multi-level JOIN
SELECT
    r.Flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code      AS route,
    f.Departure_time,
    COUNT(DISTINCT bp.Id)                        AS passengers_with_purchases,
    SUM(op.Quantity * op.Unit_price)             AS total_revenue,
    ROUND(AVG(op.Unit_price), 2)                 AS avg_item_price
FROM Onboard_Purchase op
JOIN Boarding_Pass    bp ON bp.Id              = op.Boarding_Pass_id
JOIN Reservation      r  ON r.Id               = bp.Reservation_id
JOIN Flight           f  ON f.Id               = r.Flight_id
JOIN Airport          ao ON ao.Id              = f.Airport_origin_id
JOIN Airport          ad ON ad.Id              = f.Airport_dest_id
GROUP BY r.Flight_id, ao.Iata_code, ad.Iata_code, f.Departure_time
ORDER BY total_revenue DESC;

-- Q07: Employee competency summary with HAVING filter
-- Demonstrates: GROUP BY, HAVING, conditional COUNT
SELECT
    pe.First_name || ' ' || pe.Last_name        AS full_name,
    pos.Title                                   AS position,
    COUNT(c.Id)                                 AS total_trainings,
    COUNT(CASE WHEN c.Completion_date IS NOT NULL THEN 1 END) AS completed,
    COUNT(CASE WHEN c.Completion_date IS NULL     THEN 1 END) AS pending,
    ROUND(COUNT(CASE WHEN c.Completion_date IS NOT NULL THEN 1 END)
          * 100.0 / NULLIF(COUNT(c.Id), 0), 1)  AS completion_pct
FROM Employee    e
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
LEFT JOIN Competence c ON c.Employee_id = e.Id
GROUP BY pe.First_name, pe.Last_name, pos.Title
HAVING COUNT(c.Id) > 0
ORDER BY completion_pct DESC;

-- Q08: Aircraft load factor – passengers booked vs capacity
-- Demonstrates: aggregation, NULLIF, ROUND, percentage
SELECT
    f.Id                                        AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code      AS route,
    at2.Model,
    at2.Max_passengers,
    COUNT(r.Id)                                 AS booked,
    ROUND(COUNT(r.Id) * 100.0 / NULLIF(at2.Max_passengers, 0), 1) AS load_pct
FROM Flight       f
JOIN Aircraft     a   ON a.Id   = f.Aircraft_id
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id
JOIN Airport      ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport      ad  ON ad.Id  = f.Airport_dest_id
LEFT JOIN Reservation r ON r.Flight_id = f.Id AND r.Status != 'cancelled'
GROUP BY f.Id, ao.Iata_code, ad.Iata_code, at2.Model, at2.Max_passengers
ORDER BY load_pct DESC;

-- ============================================================
-- SECTION 3: SUBQUERIES & EXISTS  (Q09–Q11)
-- ============================================================

-- Q09: Passengers who have never made a reservation
-- Demonstrates: NOT EXISTS correlated subquery
SELECT
    pe.First_name,
    pe.Last_name,
    pe.Pesel
FROM Passenger pa
JOIN Person    pe ON pe.Pesel = pa.Person_pesel
WHERE NOT EXISTS (
    SELECT 1 FROM Reservation r WHERE r.Passenger_id = pa.Id
)
ORDER BY pe.Last_name;

-- Q10: Flights with above-average passenger count
-- Demonstrates: scalar subquery in WHERE, aggregation comparison
SELECT
    f.Id                                        AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code      AS route,
    COUNT(r.Id)                                 AS passenger_count
FROM Flight       f
JOIN Airport      ao ON ao.Id = f.Airport_origin_id
JOIN Airport      ad ON ad.Id = f.Airport_dest_id
LEFT JOIN Reservation r ON r.Flight_id = f.Id AND r.Status != 'cancelled'
GROUP BY f.Id, ao.Iata_code, ad.Iata_code
HAVING COUNT(r.Id) > (
    SELECT AVG(cnt) FROM (
        SELECT COUNT(r2.Id) AS cnt
        FROM Flight f2
        LEFT JOIN Reservation r2 ON r2.Flight_id = f2.Id AND r2.Status != 'cancelled'
        GROUP BY f2.Id
    )
)
ORDER BY passenger_count DESC;

-- Q11: Captains who have NOT flown in the last 30 days
-- Demonstrates: NOT EXISTS, date arithmetic, role filter
SELECT
    pe.First_name || ' ' || pe.Last_name        AS full_name,
    e.Hire_date,
    TRUNC(MONTHS_BETWEEN(SYSDATE, e.Hire_date) / 12) AS years_of_service
FROM Employee    e
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
WHERE pos.Title = 'Captain'
  AND NOT EXISTS (
      SELECT 1
      FROM FlightCrew fc
      JOIN Flight     f ON f.Id = fc.Flight_id
      WHERE fc.Employee_id = e.Id
        AND fc.Role        = 'Captain'
        AND f.Departure_time >= SYSDATE - 30
  )
ORDER BY e.Hire_date;

-- ============================================================
-- SECTION 4: CTE (Common Table Expressions)  (Q12–Q14)
-- ============================================================

-- Q12: Recursive-style CTE – flight revenue ranking per route
-- Demonstrates: WITH clause, CTE, RANK in CTE
WITH flight_revenue AS (
    SELECT
        r.Flight_id,
        ao.Iata_code || ' -> ' || ad.Iata_code  AS route,
        SUM(op.Quantity * op.Unit_price)         AS revenue
    FROM Onboard_Purchase op
    JOIN Boarding_Pass    bp ON bp.Id  = op.Boarding_Pass_id
    JOIN Reservation      r  ON r.Id   = bp.Reservation_id
    JOIN Flight           f  ON f.Id   = r.Flight_id
    JOIN Airport          ao ON ao.Id  = f.Airport_origin_id
    JOIN Airport          ad ON ad.Id  = f.Airport_dest_id
    GROUP BY r.Flight_id, ao.Iata_code, ad.Iata_code
),
route_totals AS (
    SELECT
        route,
        SUM(revenue)  AS total_route_revenue,
        COUNT(*)      AS flight_count,
        AVG(revenue)  AS avg_per_flight
    FROM flight_revenue
    GROUP BY route
)
SELECT
    fr.Flight_id,
    fr.route,
    fr.revenue,
    rt.total_route_revenue,
    rt.flight_count,
    ROUND(rt.avg_per_flight, 2)                  AS avg_per_flight
FROM flight_revenue fr
JOIN route_totals   rt ON rt.route = fr.route
ORDER BY rt.total_route_revenue DESC, fr.revenue DESC;

-- Q13: CTE – employee seniority and training compliance report
-- Demonstrates: multiple CTEs chained
WITH employee_base AS (
    SELECT
        e.Id,
        pe.First_name || ' ' || pe.Last_name     AS full_name,
        pos.Title                                 AS position,
        TRUNC(MONTHS_BETWEEN(SYSDATE, e.Hire_date) / 12) AS years_service
    FROM Employee e
    JOIN Person   pe  ON pe.Pesel = e.Person_pesel
    JOIN Position pos ON pos.Id   = e.Position_id
),
training_summary AS (
    SELECT
        c.Employee_id,
        COUNT(*)                                                    AS total,
        COUNT(CASE WHEN c.Completion_date IS NOT NULL THEN 1 END)   AS done,
        COUNT(CASE WHEN c.Completion_date IS NULL     THEN 1 END)   AS pending
    FROM Competence c
    GROUP BY c.Employee_id
)
SELECT
    eb.full_name,
    eb.position,
    eb.years_service,
    NVL(ts.total,   0)                           AS total_trainings,
    NVL(ts.done,    0)                           AS completed,
    NVL(ts.pending, 0)                           AS pending,
    CASE
        WHEN NVL(ts.pending, 0) = 0 THEN 'compliant'
        ELSE 'non-compliant'
    END                                          AS compliance_status
FROM employee_base       eb
LEFT JOIN training_summary ts ON ts.Employee_id = eb.Id
ORDER BY eb.years_service DESC;

-- Q14: CTE – top spending passengers
-- Demonstrates: CTE with aggregation, ordering within CTE
WITH passenger_spending AS (
    SELECT
        pa.Id                                    AS passenger_id,
        pe.First_name || ' ' || pe.Last_name     AS full_name,
        COUNT(DISTINCT r.Id)                     AS flights_booked,
        SUM(op.Quantity * op.Unit_price)         AS total_onboard_spend,
        SUM(py.Amount)                           AS total_ticket_spend
    FROM Passenger        pa
    JOIN Person           pe  ON pe.Pesel          = pa.Person_pesel
    LEFT JOIN Reservation  r  ON r.Passenger_id    = pa.Id
    LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
    LEFT JOIN Onboard_Purchase op ON op.Boarding_Pass_id = bp.Id
    LEFT JOIN Payment      py ON py.Reservation_id = r.Id AND py.Status = 'completed'
    GROUP BY pa.Id, pe.First_name, pe.Last_name
)
SELECT
    full_name,
    flights_booked,
    NVL(total_onboard_spend, 0)                  AS onboard_spend,
    NVL(total_ticket_spend,  0)                  AS ticket_spend,
    NVL(total_onboard_spend, 0)
    + NVL(total_ticket_spend, 0)                 AS grand_total
FROM passenger_spending
ORDER BY grand_total DESC;

-- ============================================================
-- SECTION 5: GLOBAL TEMPORARY TABLE  (Q15)
-- ============================================================

-- Q15: Global Temporary Table – session-scoped flight summary
-- Demonstrates: CREATE GLOBAL TEMPORARY TABLE, INSERT INTO from SELECT,
--               ON COMMIT DELETE ROWS vs PRESERVE ROWS semantics,
--               use of temp table as intermediate result.

-- Create the temporary table structure (run once per session)
-- ON COMMIT DELETE ROWS: data cleared after each COMMIT
-- ON COMMIT PRESERVE ROWS: data survives COMMIT, cleared at session end
CREATE GLOBAL TEMPORARY TABLE TempFlightSummary (
    Flight_id           NUMBER,
    Route               VARCHAR2(20),
    Departure_time      DATE,
    Passenger_count     NUMBER,
    Revenue             NUMBER(10,2),
    Load_factor_pct     NUMBER(5,1)
) ON COMMIT PRESERVE ROWS;

-- Populate the temporary table with current session data
INSERT INTO TempFlightSummary (
    Flight_id, Route, Departure_time,
    Passenger_count, Revenue, Load_factor_pct
)
SELECT
    f.Id,
    ao.Iata_code || '->' || ad.Iata_code,
    f.Departure_time,
    COUNT(DISTINCT r.Id),
    NVL(SUM(op.Quantity * op.Unit_price), 0),
    ROUND(COUNT(DISTINCT r.Id) * 100.0 / NULLIF(at2.Max_passengers, 0), 1)
FROM Flight           f
JOIN Aircraft         a   ON a.Id   = f.Aircraft_id
JOIN AircraftType     at2 ON at2.Id = a.AircraftType_id
JOIN Airport          ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport          ad  ON ad.Id  = f.Airport_dest_id
LEFT JOIN Reservation  r  ON r.Flight_id        = f.Id AND r.Status != 'cancelled'
LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
LEFT JOIN Onboard_Purchase op ON op.Boarding_Pass_id = bp.Id
GROUP BY f.Id, ao.Iata_code, ad.Iata_code,
         f.Departure_time, at2.Max_passengers;

-- Query the temporary table – data visible only in this session
SELECT * FROM TempFlightSummary ORDER BY Revenue DESC;

-- Join temp table with live data for enriched report
SELECT
    t.Flight_id,
    t.Route,
    t.Departure_time,
    t.Passenger_count,
    t.Revenue,
    t.Load_factor_pct,
    CASE
        WHEN t.Load_factor_pct >= 90 THEN 'high'
        WHEN t.Load_factor_pct >= 60 THEN 'moderate'
        ELSE 'low'
    END                                         AS load_category,
    fs.Name                                     AS flight_status
FROM TempFlightSummary t
JOIN Flight            f  ON f.Id  = t.Flight_id
JOIN FlightStatus      fs ON fs.Id = f.FlightStatus_id
ORDER BY t.Load_factor_pct DESC;

-- ============================================================
-- SECTION 6: WINDOW / ANALYTIC FUNCTIONS  (Q16–Q20)
-- ============================================================

-- Q16: RANK() + DENSE_RANK() – employee seniority per position
-- Demonstrates: PARTITION BY, RANK, DENSE_RANK
SELECT
    pos.Title                                   AS position,
    pe.First_name || ' ' || pe.Last_name        AS full_name,
    e.Hire_date,
    e.Salary,
    RANK() OVER (
        PARTITION BY e.Position_id ORDER BY e.Hire_date ASC
    )                                           AS seniority_rank,
    DENSE_RANK() OVER (
        PARTITION BY e.Position_id ORDER BY e.Salary DESC
    )                                           AS salary_rank
FROM Employee    e
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
ORDER BY pos.Title, seniority_rank;

-- Q17: ROW_NUMBER() + LAG() / LEAD() – flight departure gaps per route
-- Demonstrates: ROW_NUMBER, LAG, LEAD, date arithmetic in window
SELECT
    f.Id                                        AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code      AS route,
    f.Departure_time,
    ROW_NUMBER() OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY f.Departure_time
    )                                           AS flight_seq,
    LAG(f.Departure_time) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY f.Departure_time
    )                                           AS prev_departure,
    LEAD(f.Departure_time) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY f.Departure_time
    )                                           AS next_departure,
    ROUND(
        (f.Departure_time - LAG(f.Departure_time) OVER (
            PARTITION BY f.Airport_origin_id, f.Airport_dest_id
            ORDER BY f.Departure_time)
        ) * 24 * 60
    )                                           AS mins_since_prev
FROM Flight  f
JOIN Airport ao ON ao.Id = f.Airport_origin_id
JOIN Airport ad ON ad.Id = f.Airport_dest_id
ORDER BY route, f.Departure_time;

-- Q18: SUM() OVER – running revenue total per flight (cumulative)
-- Demonstrates: ROWS BETWEEN frame, running total
SELECT
    op.Id                                       AS purchase_id,
    r.Flight_id,
    p.Name                                      AS product,
    op.Quantity * op.Unit_price                 AS line_total,
    SUM(op.Quantity * op.Unit_price) OVER (
        PARTITION BY r.Flight_id
        ORDER BY op.Id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                           AS running_total
FROM Onboard_Purchase op
JOIN Product          p  ON p.Id  = op.Product_id
JOIN Boarding_Pass    bp ON bp.Id  = op.Boarding_Pass_id
JOIN Reservation      r  ON r.Id   = bp.Reservation_id
ORDER BY r.Flight_id, op.Id;

-- Q19: NTILE(4) + PERCENT_RANK() – passenger loyalty segmentation
-- Demonstrates: NTILE, PERCENT_RANK, CUME_DIST
SELECT
    full_name,
    flights_booked,
    NTILE(4) OVER (ORDER BY flights_booked DESC)    AS quartile,
    CASE NTILE(4) OVER (ORDER BY flights_booked DESC)
        WHEN 1 THEN 'Platinum'
        WHEN 2 THEN 'Gold'
        WHEN 3 THEN 'Silver'
        ELSE        'Standard'
    END                                             AS loyalty_tier,
    ROUND(PERCENT_RANK() OVER (
        ORDER BY flights_booked DESC) * 100, 1)     AS percent_rank,
    ROUND(CUME_DIST()   OVER (
        ORDER BY flights_booked DESC) * 100, 1)     AS cumulative_dist_pct
FROM (
    SELECT
        pe.First_name || ' ' || pe.Last_name    AS full_name,
        COUNT(r.Id)                             AS flights_booked
    FROM Passenger   pa
    JOIN Person      pe ON pe.Pesel        = pa.Person_pesel
    LEFT JOIN Reservation r ON r.Passenger_id = pa.Id
    GROUP BY pe.First_name, pe.Last_name, pe.Pesel
)
ORDER BY flights_booked DESC;

-- Q20: FIRST_VALUE() / LAST_VALUE() + AVG() moving average
-- Demonstrates: FIRST_VALUE, LAST_VALUE, moving AVG with frame,
--               combining multiple analytic functions in one query
SELECT
    r.Flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code      AS route,
    f.Departure_time,
    SUM(op.Quantity * op.Unit_price)             AS flight_revenue,
    ROUND(AVG(SUM(op.Quantity * op.Unit_price)) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY f.Departure_time
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2)                                        AS moving_avg_3_flights,
    FIRST_VALUE(r.Flight_id) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY SUM(op.Quantity * op.Unit_price) DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                            AS best_revenue_flight,
    LAST_VALUE(r.Flight_id) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY SUM(op.Quantity * op.Unit_price) DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                            AS worst_revenue_flight
FROM Onboard_Purchase op
JOIN Boarding_Pass    bp ON bp.Id  = op.Boarding_Pass_id
JOIN Reservation      r  ON r.Id   = bp.Reservation_id
JOIN Flight           f  ON f.Id   = r.Flight_id
JOIN Airport          ao ON ao.Id  = f.Airport_origin_id
JOIN Airport          ad ON ad.Id  = f.Airport_dest_id
GROUP BY r.Flight_id, f.Departure_time,
         f.Airport_origin_id, f.Airport_dest_id,
         ao.Iata_code, ad.Iata_code
ORDER BY route, f.Departure_time;
