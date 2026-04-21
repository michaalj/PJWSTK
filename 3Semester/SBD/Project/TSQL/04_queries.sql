-- ============================================================
-- 04_queries.sql  |  T-SQL  |  SQL Server
-- 20 SELECT queries: simple → joins → aggregations →
-- subqueries → CTEs → temp tables → window functions.
-- T-SQL differences vs PL/SQL noted in comments.
-- ============================================================

-- ============================================================
-- SECTION 1: BASIC SELECT & FILTERING  (Q01-Q04)
-- ============================================================

-- Q01: Active aircraft with type details
-- T-SQL: identical syntax to Oracle for basic SELECT/JOIN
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

-- Q02: Passengers with passport status
-- T-SQL: GETDATE() instead of SYSDATE, DATEDIFF instead of date arithmetic
SELECT
    pe.First_name,
    pe.Last_name,
    pp.Expiry_date,
    CASE
        WHEN pp.Expiry_date >= CAST(GETDATE() AS DATE) THEN 'valid'
        ELSE 'expired'
    END                             AS passport_status,
    DATEDIFF(DAY, GETDATE(), pp.Expiry_date) AS days_remaining
FROM Passenger  pa
JOIN Person     pe ON pe.Pesel = pa.Person_pesel
JOIN Passport   pp ON pp.Id    = pa.Passport_id
ORDER BY pp.Expiry_date;

-- Q03: Flights in the next 7 days
-- T-SQL: DATEADD instead of date + number arithmetic
SELECT
    f.Id                                        AS flight_id,
    ao.Iata_code + ' -> ' + ad.Iata_code        AS route,
    f.Departure_time,
    a.Registration_no,
    fs.Name                                     AS status
FROM Flight       f
JOIN Airport      ao ON ao.Id = f.Airport_origin_id
JOIN Airport      ad ON ad.Id = f.Airport_dest_id
JOIN Aircraft     a  ON a.Id  = f.Aircraft_id
JOIN FlightStatus fs ON fs.Id = f.FlightStatus_id
WHERE f.Departure_time BETWEEN GETDATE() AND DATEADD(DAY, 7, GETDATE())
ORDER BY f.Departure_time;

-- Q04: Employees with training expiring within 90 days
-- T-SQL: ISNULL instead of NVL, DATEADD for date calculation
SELECT
    pe.First_name + ' ' + pe.Last_name          AS full_name,
    pos.Title                                   AS position,
    t.Description                               AS training,
    c.Valid_until,
    DATEDIFF(DAY, GETDATE(), c.Valid_until)      AS days_until_expiry
FROM Competence      c
JOIN Employee        e   ON e.Id     = c.Employee_id
JOIN Person          pe  ON pe.Pesel = e.Person_pesel
JOIN Position        pos ON pos.Id   = e.Position_id
JOIN Training        t   ON t.Id     = c.Training_id
WHERE c.Valid_until IS NOT NULL
  AND c.Valid_until BETWEEN GETDATE() AND DATEADD(DAY, 90, GETDATE())
ORDER BY c.Valid_until;

-- ============================================================
-- SECTION 2: JOINS & AGGREGATIONS  (Q05-Q08)
-- ============================================================

-- Q05: Passenger manifest for flight id = 1
SELECT
    bp.Seat_no,
    pe.First_name,
    pe.Last_name,
    r.Seat_class,
    CASE WHEN pp.Expiry_date >= CAST(GETDATE() AS DATE) THEN 'valid'
         ELSE 'expired' END                     AS passport_status,
    COUNT(l.Id)                                 AS luggage_count
FROM Boarding_Pass  bp
JOIN Reservation    r   ON r.Id               = bp.Reservation_id
JOIN Passenger      pa  ON pa.Id              = r.Passenger_id
JOIN Person         pe  ON pe.Pesel           = pa.Person_pesel
LEFT JOIN Passport  pp  ON pp.Id              = pa.Passport_id
LEFT JOIN Luggage   l   ON l.Boarding_Pass_id = bp.Id
WHERE r.Flight_id = 1
GROUP BY bp.Seat_no, pe.First_name, pe.Last_name,
         r.Seat_class, pp.Expiry_date
ORDER BY bp.Seat_no;

-- Q06: Revenue per flight from in-flight purchases
SELECT
    r.Flight_id,
    ao.Iata_code + ' -> ' + ad.Iata_code        AS route,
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

-- Q07: Employee competency summary with HAVING
SELECT
    pe.First_name + ' ' + pe.Last_name          AS full_name,
    pos.Title                                   AS position,
    COUNT(c.Id)                                 AS total_trainings,
    SUM(CASE WHEN c.Completion_date IS NOT NULL THEN 1 ELSE 0 END) AS completed,
    SUM(CASE WHEN c.Completion_date IS NULL     THEN 1 ELSE 0 END) AS pending,
    ROUND(
        CAST(SUM(CASE WHEN c.Completion_date IS NOT NULL THEN 1 ELSE 0 END)
             AS FLOAT) * 100
        / NULLIF(COUNT(c.Id), 0), 1
    )                                           AS completion_pct
FROM Employee    e
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
LEFT JOIN Competence c ON c.Employee_id = e.Id
GROUP BY pe.First_name, pe.Last_name, pos.Title
HAVING COUNT(c.Id) > 0
ORDER BY completion_pct DESC;

-- Q08: Aircraft load factor
SELECT
    f.Id                                        AS flight_id,
    ao.Iata_code + ' -> ' + ad.Iata_code        AS route,
    at2.Model,
    at2.Max_passengers,
    COUNT(r.Id)                                 AS booked,
    ROUND(CAST(COUNT(r.Id) AS FLOAT) * 100
          / NULLIF(at2.Max_passengers, 0), 1)   AS load_pct
FROM Flight       f
JOIN Aircraft     a   ON a.Id   = f.Aircraft_id
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id
JOIN Airport      ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport      ad  ON ad.Id  = f.Airport_dest_id
LEFT JOIN Reservation r ON r.Flight_id = f.Id AND r.Status != 'cancelled'
GROUP BY f.Id, ao.Iata_code, ad.Iata_code,
         at2.Model, at2.Max_passengers
ORDER BY load_pct DESC;

-- ============================================================
-- SECTION 3: SUBQUERIES & EXISTS  (Q09-Q11)
-- ============================================================

-- Q09: Passengers who have never made a reservation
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
-- T-SQL: CTE used inside subquery works identically
SELECT
    f.Id                                        AS flight_id,
    ao.Iata_code + ' -> ' + ad.Iata_code        AS route,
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
        LEFT JOIN Reservation r2 ON r2.Flight_id = f2.Id
            AND r2.Status != 'cancelled'
        GROUP BY f2.Id
    ) sub
)
ORDER BY passenger_count DESC;

-- Q11: Captains who have NOT flown in the last 30 days
-- T-SQL: DATEADD(DAY, -30, GETDATE()) instead of SYSDATE - 30
SELECT
    pe.First_name + ' ' + pe.Last_name          AS full_name,
    e.Hire_date,
    DATEDIFF(YEAR, e.Hire_date, GETDATE())       AS years_of_service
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
        AND f.Departure_time >= DATEADD(DAY, -30, GETDATE())
  )
ORDER BY e.Hire_date;

-- ============================================================
-- SECTION 4: CTE (Common Table Expressions)  (Q12-Q14)
-- ============================================================

-- Q12: CTE – flight revenue ranking per route
WITH flight_revenue AS (
    SELECT
        r.Flight_id,
        ao.Iata_code + ' -> ' + ad.Iata_code    AS route,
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

-- Q13: Multiple CTEs – employee seniority and training compliance
WITH employee_base AS (
    SELECT
        e.Id,
        pe.First_name + ' ' + pe.Last_name       AS full_name,
        pos.Title                                 AS position,
        DATEDIFF(YEAR, e.Hire_date, GETDATE())    AS years_service
    FROM Employee e
    JOIN Person   pe  ON pe.Pesel = e.Person_pesel
    JOIN Position pos ON pos.Id   = e.Position_id
),
training_summary AS (
    SELECT
        c.Employee_id,
        COUNT(*)                                                            AS total,
        SUM(CASE WHEN c.Completion_date IS NOT NULL THEN 1 ELSE 0 END)     AS done,
        SUM(CASE WHEN c.Completion_date IS NULL     THEN 1 ELSE 0 END)     AS pending
    FROM Competence c
    GROUP BY c.Employee_id
)
SELECT
    eb.full_name,
    eb.position,
    eb.years_service,
    ISNULL(ts.total,   0)                        AS total_trainings,
    ISNULL(ts.done,    0)                        AS completed,
    ISNULL(ts.pending, 0)                        AS pending,
    CASE
        WHEN ISNULL(ts.pending, 0) = 0 THEN 'compliant'
        ELSE 'non-compliant'
    END                                          AS compliance_status
FROM employee_base       eb
LEFT JOIN training_summary ts ON ts.Employee_id = eb.Id
ORDER BY eb.years_service DESC;

-- Q14: CTE – top spending passengers
WITH passenger_spending AS (
    SELECT
        pa.Id                                    AS passenger_id,
        pe.First_name + ' ' + pe.Last_name       AS full_name,
        COUNT(DISTINCT r.Id)                     AS flights_booked,
        ISNULL(SUM(op.Quantity * op.Unit_price), 0) AS total_onboard_spend,
        ISNULL(SUM(py.Amount), 0)                AS total_ticket_spend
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
    total_onboard_spend,
    total_ticket_spend,
    total_onboard_spend + total_ticket_spend     AS grand_total
FROM passenger_spending
ORDER BY grand_total DESC;

-- ============================================================
-- SECTION 5: TEMPORARY TABLES  (Q15)
-- T-SQL temporary tables:
--   #temp  = local temp table (visible to current session/procedure)
--   ##temp = global temp table (visible to all sessions)
-- Stored in tempdb automatically.
-- Dropped automatically when session ends or explicitly with DROP.
-- Difference from PL/SQL: no DDL needed before use in stored procs,
-- simpler syntax, no ON COMMIT clause.
-- ============================================================

-- Q15a: Local temporary table – session-scoped flight summary
-- Create and populate
IF OBJECT_ID('tempdb..#FlightSummary') IS NOT NULL
    DROP TABLE #FlightSummary;

CREATE TABLE #FlightSummary (
    Flight_id           INT,
    Route               NVARCHAR(20),
    Departure_time      DATETIME,
    Passenger_count     INT,
    Revenue             DECIMAL(10,2),
    Load_factor_pct     DECIMAL(5,1)
);

INSERT INTO #FlightSummary (
    Flight_id, Route, Departure_time,
    Passenger_count, Revenue, Load_factor_pct
)
SELECT
    f.Id,
    ao.Iata_code + '->' + ad.Iata_code,
    f.Departure_time,
    COUNT(DISTINCT r.Id),
    ISNULL(SUM(op.Quantity * op.Unit_price), 0),
    ROUND(
        CAST(COUNT(DISTINCT r.Id) AS FLOAT) * 100
        / NULLIF(at2.Max_passengers, 0), 1
    )
FROM Flight           f
JOIN Aircraft         a   ON a.Id   = f.Aircraft_id
JOIN AircraftType     at2 ON at2.Id = a.AircraftType_id
JOIN Airport          ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport          ad  ON ad.Id  = f.Airport_dest_id
LEFT JOIN Reservation  r  ON r.Flight_id = f.Id AND r.Status != 'cancelled'
LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
LEFT JOIN Onboard_Purchase op ON op.Boarding_Pass_id = bp.Id
GROUP BY f.Id, ao.Iata_code, ad.Iata_code,
         f.Departure_time, at2.Max_passengers;

-- Query the temp table
SELECT * FROM #FlightSummary ORDER BY Revenue DESC;

-- Join temp table with live data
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
FROM #FlightSummary t
JOIN Flight         f  ON f.Id  = t.Flight_id
JOIN FlightStatus   fs ON fs.Id = f.FlightStatus_id
ORDER BY t.Load_factor_pct DESC;

-- Q15b: Global temporary table – shared across sessions
-- Useful for passing data between sessions or debugging
IF OBJECT_ID('tempdb..##SharedAircraftStats') IS NOT NULL
    DROP TABLE ##SharedAircraftStats;

SELECT
    a.Id                                        AS aircraft_id,
    a.Registration_no,
    at2.Model,
    a.Total_flight_hours,
    a.Total_cycles,
    COUNT(f.Id)                                 AS flights_operated
INTO ##SharedAircraftStats
FROM Aircraft     a
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id
LEFT JOIN Flight  f   ON f.Aircraft_id = a.Id
GROUP BY a.Id, a.Registration_no, at2.Model,
         a.Total_flight_hours, a.Total_cycles;

-- Any session can now query ##SharedAircraftStats
SELECT * FROM ##SharedAircraftStats ORDER BY flights_operated DESC;

DROP TABLE IF EXISTS ##SharedAircraftStats;

-- ============================================================
-- SECTION 6: WINDOW / ANALYTIC FUNCTIONS  (Q16-Q20)
-- T-SQL and Oracle share identical window function syntax.
-- ============================================================

-- Q16: RANK() + DENSE_RANK() – employee seniority per position
SELECT
    pos.Title                                   AS position,
    pe.First_name + ' ' + pe.Last_name          AS full_name,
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

-- Q17: ROW_NUMBER() + LAG() / LEAD() – departure gaps per route
SELECT
    f.Id                                        AS flight_id,
    ao.Iata_code + ' -> ' + ad.Iata_code        AS route,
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
    DATEDIFF(
        MINUTE,
        LAG(f.Departure_time) OVER (
            PARTITION BY f.Airport_origin_id, f.Airport_dest_id
            ORDER BY f.Departure_time
        ),
        f.Departure_time
    )                                           AS mins_since_prev
FROM Flight  f
JOIN Airport ao ON ao.Id = f.Airport_origin_id
JOIN Airport ad ON ad.Id = f.Airport_dest_id
ORDER BY route, f.Departure_time;

-- Q18: SUM() OVER – running revenue total per flight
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
        pe.First_name + ' ' + pe.Last_name      AS full_name,
        COUNT(r.Id)                             AS flights_booked
    FROM Passenger   pa
    JOIN Person      pe ON pe.Pesel        = pa.Person_pesel
    LEFT JOIN Reservation r ON r.Passenger_id = pa.Id
    GROUP BY pe.First_name, pe.Last_name, pe.Pesel
) sub
ORDER BY flights_booked DESC;

-- Q20: PIVOT – product sales by category (T-SQL exclusive feature)
-- T-SQL PIVOT transposes rows to columns.
-- Equivalent in Oracle requires conditional aggregation.
SELECT *
FROM (
    SELECT
        p.Category,
        p.Name  AS product_name,
        op.Quantity * op.Unit_price AS revenue
    FROM Onboard_Purchase op
    JOIN Product p ON p.Id = op.Product_id
) src
PIVOT (
    SUM(revenue)
    FOR Category IN ([beverage], [food], [duty-free], [merch])
) pvt
ORDER BY product_name;
