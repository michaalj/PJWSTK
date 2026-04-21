-- ============================================================
-- 09_queries.sql 
-- Q01-Q12  Operational and reporting queries
-- Q13-Q20  Window / analytic functions
-- ============================================================

-- Q01: Full passenger manifest for a flight (via Reservation + Boarding_Pass)
SELECT
    bp.Seat_no,
    pe.First_name,
    pe.Last_name,
    pe.Pesel,
    pp.Expiry_date                                      AS passport_expiry,
    CASE WHEN pp.Expiry_date >= TRUNC(SYSDATE)
         THEN 'valid' ELSE 'expired' END                AS passport_status,
    r.Seat_class,
    COUNT(l.Id)                                         AS luggage_count
FROM Boarding_Pass  bp
JOIN Reservation    r   ON r.Id              = bp.Reservation_id
JOIN Passenger      pa  ON pa.Id             = r.Passenger_id
JOIN Person         pe  ON pe.Pesel          = pa.Person_pesel
LEFT JOIN Passport  pp  ON pp.Id             = pa.Passport_id
LEFT JOIN Luggage   l   ON l.Boarding_Pass_id = bp.Id
WHERE r.Flight_id = 1
GROUP BY bp.Seat_no, pe.First_name, pe.Last_name, pe.Pesel,
         pp.Expiry_date, r.Seat_class
ORDER BY bp.Seat_no;

-- Q02: Crew roster for a flight with seniority
SELECT
    fc.Role                                             AS crew_role,
    pe.First_name,
    pe.Last_name,
    pos.Title                                           AS official_position,
    et.Title                                            AS employment_type,
    TRUNC(MONTHS_BETWEEN(SYSDATE, e.Hire_date) / 12)   AS years_of_service
FROM FlightCrew     fc
JOIN Employee       e   ON e.Id     = fc.Employee_id
JOIN Person         pe  ON pe.Pesel = e.Person_pesel
JOIN Position       pos ON pos.Id   = e.Position_id
JOIN EmploymentType et  ON et.Id    = e.EmploymentType_id
WHERE fc.Flight_id = 1
ORDER BY fc.Role;

-- Q03: Employees with pending trainings (compliance report)
SELECT
    e.Id                                                AS employee_id,
    pe.First_name || ' ' || pe.Last_name               AS full_name,
    pos.Title                                           AS position,
    t.Description                                       AS pending_training,
    t.Start_date,
    TRUNC(SYSDATE) - t.Start_date                       AS days_outstanding
FROM Competence  c
JOIN Employee    e   ON e.Id     = c.Employee_id
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
JOIN Training    t   ON t.Id     = c.Training_id
WHERE c.Completion_date IS NULL
ORDER BY days_outstanding DESC;

-- Q04: Pre-flight parking check at destination airport
SELECT
    f.Id                                                AS flight_id,
    f.Departure_time,
    ad.Iata_code                                        AS destination,
    ad.City,
    ps.Slot_code,
    CASE
        WHEN EXISTS (
            SELECT 1 FROM AircraftParking pk
            WHERE pk.ParkingSlot_id = ps.Id
              AND pk.Parked_until IS NULL
        ) THEN 'occupied'
        ELSE 'available'
    END                                                 AS slot_status
FROM Flight      f
JOIN Airport     ad ON ad.Id = f.Airport_dest_id
JOIN ParkingSlot ps ON ps.Airport_id = ad.Id
WHERE f.Id = 3
ORDER BY ps.Slot_code;

-- Q05: Aircraft due for maintenance within 30 days
SELECT
    a.Id                                                AS aircraft_id,
    a.Registration_no,
    at2.Model,
    am.Next_service_date,
    am.Next_service_date - TRUNC(SYSDATE)               AS days_until_service,
    mc.Name                                             AS maintenance_company,
    am.Status
FROM AircraftMaintenance am
JOIN Aircraft            a   ON a.Id   = am.Aircraft_id
JOIN AircraftType        at2 ON at2.Id = a.AircraftType_id
JOIN MaintenanceCompany  mc  ON mc.Id  = am.Company_id
WHERE am.Next_service_date
      BETWEEN TRUNC(SYSDATE) AND TRUNC(SYSDATE) + 30
ORDER BY am.Next_service_date;

-- Q06: All emergency landings with full route context
SELECT
    el.Id                                               AS emergency_id,
    el.Landed_at,
    f.Id                                                AS flight_id,
    ao.Iata_code                                        AS origin,
    ad.Iata_code                                        AS planned_dest,
    ae.Iata_code                                        AS diverted_to,
    ae.City                                             AS diverted_city,
    el.Reason
FROM EmergencyLanding el
JOIN Flight   f  ON f.Id  = el.Flight_id
JOIN Airport  ao ON ao.Id = f.Airport_origin_id
JOIN Airport  ad ON ad.Id = f.Airport_dest_id
JOIN Airport  ae ON ae.Id = el.Airport_id
ORDER BY el.Landed_at DESC;

-- Q07: Passengers who have made more than one reservation
SELECT
    pe.First_name || ' ' || pe.Last_name               AS full_name,
    pe.Pesel,
    COUNT(r.Id)                                         AS reservations_made,
    COUNT(bp.Id)                                        AS flights_taken
FROM Reservation    r
JOIN Passenger      pa  ON pa.Id     = r.Passenger_id
JOIN Person         pe  ON pe.Pesel  = pa.Person_pesel
LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
GROUP BY pe.First_name, pe.Last_name, pe.Pesel
HAVING COUNT(r.Id) > 1
ORDER BY reservations_made DESC;

-- Q08: In-flight revenue by product category
SELECT
    p.Category,
    p.Name                                              AS product_name,
    SUM(op.Quantity)                                    AS units_sold,
    SUM(op.Quantity * op.Unit_price)                    AS total_revenue,
    ROUND(AVG(op.Unit_price), 2)                        AS avg_unit_price
FROM Onboard_Purchase op
JOIN Product p ON p.Id = op.Product_id
GROUP BY p.Category, p.Name
ORDER BY total_revenue DESC;

-- Q09: Revenue per payment method and currency
SELECT
    Method,
    Currency,
    COUNT(Id)                                           AS payment_count,
    SUM(Amount)                                         AS total_amount,
    ROUND(AVG(Amount), 2)                               AS avg_amount
FROM Payment
WHERE Status = 'completed'
GROUP BY Method, Currency
ORDER BY total_amount DESC;

-- Q10: Employee competency completion rate
SELECT
    e.Id                                                AS employee_id,
    pe.First_name || ' ' || pe.Last_name               AS full_name,
    pos.Title                                           AS position,
    COUNT(c.Id)                                         AS total_trainings,
    COUNT(CASE WHEN c.Completion_date IS NOT NULL THEN 1 END) AS completed,
    COUNT(CASE WHEN c.Completion_date IS NULL     THEN 1 END) AS pending,
    ROUND(
        COUNT(CASE WHEN c.Completion_date IS NOT NULL THEN 1 END)
        * 100 / NULLIF(COUNT(c.Id), 0), 1
    )                                                   AS completion_pct
FROM Employee    e
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
LEFT JOIN Competence c ON c.Employee_id = e.Id
GROUP BY e.Id, pe.First_name, pe.Last_name, pos.Title
ORDER BY completion_pct DESC;

-- Q11: Luggage summary per flight
SELECT
    r.Flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    COUNT(DISTINCT bp.Id)                               AS passengers_with_baggage,
    COUNT(l.Id)                                         AS total_bags,
    ROUND(SUM(l.Weight_kg), 2)                          AS total_weight_kg,
    ROUND(AVG(l.Weight_kg), 2)                          AS avg_bag_weight_kg
FROM Luggage        l
JOIN Boarding_Pass  bp ON bp.Id           = l.Boarding_Pass_id
JOIN Reservation    r  ON r.Id            = bp.Reservation_id
JOIN Flight         f  ON f.Id            = r.Flight_id
JOIN Airport        ao ON ao.Id           = f.Airport_origin_id
JOIN Airport        ad ON ad.Id           = f.Airport_dest_id
GROUP BY r.Flight_id, ao.Iata_code, ad.Iata_code
ORDER BY r.Flight_id;

-- Q12: Flights with seat occupancy above 50%
SELECT
    f.Id                                                AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    at2.Model,
    at2.Max_passengers,
    COUNT(r.Id)                                         AS booked,
    ROUND(COUNT(r.Id) * 100
          / NULLIF(at2.Max_passengers, 0), 1)           AS load_factor_pct
FROM Flight       f
JOIN Aircraft     a   ON a.Id   = f.Aircraft_id
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id
JOIN Airport      ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport      ad  ON ad.Id  = f.Airport_dest_id
LEFT JOIN Reservation r ON r.Flight_id = f.Id
    AND r.Status NOT IN ('cancelled')
GROUP BY f.Id, ao.Iata_code, ad.Iata_code,
         at2.Model, at2.Max_passengers
HAVING COUNT(r.Id) > at2.Max_passengers * 0.5
ORDER BY load_factor_pct DESC;

-- ============================================================
-- WINDOW / ANALYTIC FUNCTIONS  Q13-Q20
-- ============================================================

-- Q13: RANK() + DENSE_RANK() – employee seniority per position
SELECT
    pos.Title                                           AS position,
    pe.First_name || ' ' || pe.Last_name               AS full_name,
    e.Hire_date,
    RANK() OVER (
        PARTITION BY e.Position_id
        ORDER BY e.Hire_date ASC
    )                                                   AS seniority_rank,
    DENSE_RANK() OVER (
        PARTITION BY e.Position_id
        ORDER BY e.Hire_date ASC
    )                                                   AS dense_rank
FROM Employee    e
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
ORDER BY pos.Title, seniority_rank;

-- Q14: ROW_NUMBER() – ordered seat map per flight
SELECT
    r.Flight_id,
    bp.Seat_no,
    pe.First_name || ' ' || pe.Last_name               AS passenger,
    r.Seat_class,
    ROW_NUMBER() OVER (
        PARTITION BY r.Flight_id
        ORDER BY bp.Seat_no
    )                                                   AS seat_order
FROM Boarding_Pass  bp
JOIN Reservation    r  ON r.Id   = bp.Reservation_id
JOIN Passenger      pa ON pa.Id  = r.Passenger_id
JOIN Person         pe ON pe.Pesel = pa.Person_pesel
ORDER BY r.Flight_id, seat_order;

-- Q15: SUM() OVER – running revenue total per flight
SELECT
    op.Id                                               AS purchase_id,
    r.Flight_id,
    p.Name                                              AS product,
    op.Quantity * op.Unit_price                         AS line_total,
    SUM(op.Quantity * op.Unit_price) OVER (
        PARTITION BY r.Flight_id
        ORDER BY op.Id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                                   AS running_revenue
FROM Onboard_Purchase op
JOIN Product        p  ON p.Id              = op.Product_id
JOIN Boarding_Pass  bp ON bp.Id             = op.Boarding_Pass_id
JOIN Reservation    r  ON r.Id              = bp.Reservation_id
ORDER BY r.Flight_id, op.Id;

-- Q16: LAG() / LEAD() – gap between consecutive departures on the same route
SELECT
    f.Id                                                AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    f.Departure_time,
    LAG(f.Departure_time) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY f.Departure_time
    )                                                   AS prev_departure,
    LEAD(f.Departure_time) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY f.Departure_time
    )                                                   AS next_departure,
    ROUND(
        (f.Departure_time -
         LAG(f.Departure_time) OVER (
             PARTITION BY f.Airport_origin_id, f.Airport_dest_id
             ORDER BY f.Departure_time
         )
        ) * 24 * 60
    )                                                   AS mins_since_prev
FROM Flight  f
JOIN Airport ao ON ao.Id = f.Airport_origin_id
JOIN Airport ad ON ad.Id = f.Airport_dest_id
ORDER BY route, f.Departure_time;

-- Q17: NTILE(4) – employee service quartiles
SELECT
    pe.First_name || ' ' || pe.Last_name               AS full_name,
    pos.Title                                           AS position,
    TRUNC(MONTHS_BETWEEN(SYSDATE, e.Hire_date) / 12)   AS years_of_service,
    NTILE(4) OVER (ORDER BY e.Hire_date ASC)            AS quartile,
    CASE NTILE(4) OVER (ORDER BY e.Hire_date ASC)
        WHEN 1 THEN 'Most senior'
        WHEN 2 THEN 'Senior'
        WHEN 3 THEN 'Mid-level'
        WHEN 4 THEN 'Junior'
    END                                                 AS quartile_label
FROM Employee    e
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
ORDER BY years_of_service DESC;

-- Q18: AVG() OVER – 3-flight moving average revenue per route
SELECT
    r.Flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    f.Departure_time,
    SUM(op.Quantity * op.Unit_price)                    AS flight_revenue,
    ROUND(
        AVG(SUM(op.Quantity * op.Unit_price)) OVER (
            PARTITION BY f.Airport_origin_id, f.Airport_dest_id
            ORDER BY f.Departure_time
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    )                                                   AS moving_avg_3
FROM Onboard_Purchase op
JOIN Boarding_Pass  bp ON bp.Id  = op.Boarding_Pass_id
JOIN Reservation    r  ON r.Id   = bp.Reservation_id
JOIN Flight         f  ON f.Id   = r.Flight_id
JOIN Airport        ao ON ao.Id  = f.Airport_origin_id
JOIN Airport        ad ON ad.Id  = f.Airport_dest_id
GROUP BY r.Flight_id, f.Departure_time,
         f.Airport_origin_id, f.Airport_dest_id,
         ao.Iata_code, ad.Iata_code
ORDER BY route, f.Departure_time;

-- Q19: FIRST_VALUE() / LAST_VALUE() – best and worst revenue flight per route
SELECT DISTINCT
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    FIRST_VALUE(r.Flight_id) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY SUM(op.Quantity * op.Unit_price) DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                                   AS top_revenue_flight,
    LAST_VALUE(r.Flight_id) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
        ORDER BY SUM(op.Quantity * op.Unit_price) DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                                   AS lowest_revenue_flight,
    MAX(SUM(op.Quantity * op.Unit_price)) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
    )                                                   AS max_revenue,
    MIN(SUM(op.Quantity * op.Unit_price)) OVER (
        PARTITION BY f.Airport_origin_id, f.Airport_dest_id
    )                                                   AS min_revenue
FROM Onboard_Purchase op
JOIN Boarding_Pass  bp ON bp.Id  = op.Boarding_Pass_id
JOIN Reservation    r  ON r.Id   = bp.Reservation_id
JOIN Flight         f  ON f.Id   = r.Flight_id
JOIN Airport        ao ON ao.Id  = f.Airport_origin_id
JOIN Airport        ad ON ad.Id  = f.Airport_dest_id
GROUP BY r.Flight_id, f.Airport_origin_id, f.Airport_dest_id,
         ao.Iata_code, ad.Iata_code;

-- Q20: PERCENT_RANK() + CUME_DIST() – passenger loyalty tier segmentation
SELECT
    full_name,
    flights_taken,
    ROUND(PERCENT_RANK() OVER (
        ORDER BY flights_taken DESC
    ) * 100, 1)                                         AS percent_rank,
    ROUND(CUME_DIST() OVER (
        ORDER BY flights_taken DESC
    ) * 100, 1)                                         AS cumulative_dist_pct,
    CASE
        WHEN CUME_DIST() OVER (ORDER BY flights_taken DESC) <= 0.25
            THEN 'Platinum'
        WHEN CUME_DIST() OVER (ORDER BY flights_taken DESC) <= 0.50
            THEN 'Gold'
        WHEN CUME_DIST() OVER (ORDER BY flights_taken DESC) <= 0.75
            THEN 'Silver'
        ELSE 'Standard'
    END                                                 AS loyalty_tier
FROM (
    SELECT
        pe.First_name || ' ' || pe.Last_name           AS full_name,
        COUNT(bp.Id)                                    AS flights_taken
    FROM Reservation    r
    JOIN Passenger      pa ON pa.Id    = r.Passenger_id
    JOIN Person         pe ON pe.Pesel = pa.Person_pesel
    LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
    GROUP BY pe.First_name, pe.Last_name, pe.Pesel
)
ORDER BY flights_taken DESC;
