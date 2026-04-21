-- ============================================================
-- 06_views.sql  |  PL/SQL  |  Oracle SQL
-- 15 views: simple lookups → multi-join → aggregation →
-- analytical → view on view → window functions in views.
-- ============================================================

-- ------------------------------------------------------------
-- VIEW 1: Simple lookup – all airports with slot count
-- Demonstrates: basic SELECT with aggregate
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_airports AS
SELECT
    a.Id,
    a.Name,
    a.Iata_code,
    a.City,
    a.Country,
    COUNT(ps.Id)    AS total_slots
FROM Airport     a
LEFT JOIN ParkingSlot ps ON ps.Airport_id = a.Id
GROUP BY a.Id, a.Name, a.Iata_code, a.City, a.Country;

-- ------------------------------------------------------------
-- VIEW 2: Simple lookup – active aircraft with type details
-- Demonstrates: JOIN two tables, WHERE filter
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_active_aircraft AS
SELECT
    a.Id,
    a.Registration_no,
    a.Manufacture_date,
    a.Status,
    a.Total_flight_hours,
    a.Total_cycles,
    at2.Model,
    at2.Fuel_capacity_liters,
    at2.Max_passengers
FROM Aircraft     a
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id
WHERE a.Status = 'active';

-- ------------------------------------------------------------
-- VIEW 3: Employee full profile
-- Demonstrates: multi-table JOIN, calculated column, MONTHS_BETWEEN
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_employee_details AS
SELECT
    e.Id                                                        AS employee_id,
    p.Pesel,
    p.First_name,
    p.Last_name,
    p.Gender,
    p.Date_of_birth,
    TRUNC(MONTHS_BETWEEN(SYSDATE, p.Date_of_birth) / 12)       AS age,
    pos.Title                                                   AS position,
    et.Title                                                    AS employment_type,
    e.Salary,
    e.Hire_date,
    e.Termination_date,
    TRUNC(MONTHS_BETWEEN(SYSDATE, e.Hire_date) / 12)           AS years_of_service,
    COUNT(CASE WHEN c.Completion_date IS NOT NULL THEN 1 END)   AS completed_trainings,
    COUNT(CASE WHEN c.Completion_date IS NULL     THEN 1 END)   AS pending_trainings
FROM Employee       e
JOIN Person         p   ON p.Pesel         = e.Person_pesel
JOIN Position       pos ON pos.Id          = e.Position_id
JOIN EmploymentType et  ON et.Id           = e.EmploymentType_id
LEFT JOIN Competence c  ON c.Employee_id   = e.Id
GROUP BY e.Id, p.Pesel, p.First_name, p.Last_name, p.Gender,
         p.Date_of_birth, pos.Title, et.Title,
         e.Salary, e.Hire_date, e.Termination_date;

-- ------------------------------------------------------------
-- VIEW 4: Passenger details with passport status
-- Demonstrates: LEFT JOIN, CASE, COUNT, date comparison
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_passenger_details AS
SELECT
    pa.Id                                               AS passenger_id,
    pe.Pesel,
    pe.First_name,
    pe.Last_name,
    pe.Date_of_birth,
    pe.Gender,
    pp.Expiry_date                                      AS passport_expiry,
    CASE
        WHEN pp.Expiry_date IS NULL           THEN 'no passport'
        WHEN pp.Expiry_date >= TRUNC(SYSDATE) THEN 'valid'
        ELSE 'expired'
    END                                                 AS passport_status,
    COUNT(DISTINCT r.Id)                                AS total_reservations,
    COUNT(DISTINCT bp.Id)                               AS flights_taken
FROM Passenger      pa
JOIN Person         pe  ON pe.Pesel        = pa.Person_pesel
LEFT JOIN Passport  pp  ON pp.Id           = pa.Passport_id
LEFT JOIN Reservation r  ON r.Passenger_id = pa.Id
LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
GROUP BY pa.Id, pe.Pesel, pe.First_name, pe.Last_name,
         pe.Date_of_birth, pe.Gender, pp.Expiry_date;

-- ------------------------------------------------------------
-- VIEW 5: Flight operational summary
-- Demonstrates: complex multi-table JOIN, aggregation, duration calc
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_flight_summary AS
SELECT
    f.Id                                                AS flight_id,
    fs.Name                                             AS status,
    f.Departure_time,
    f.Arrival_time,
    ao.Iata_code                                        AS origin_iata,
    ao.City                                             AS origin_city,
    ad.Iata_code                                        AS dest_iata,
    ad.City                                             AS dest_city,
    at2.Model                                           AS aircraft_model,
    a.Registration_no,
    ROUND((f.Arrival_time - f.Departure_time) * 24, 2) AS flight_hours,
    COUNT(DISTINCT r.Passenger_id)                      AS passenger_count,
    COUNT(DISTINCT fc.Employee_id)                      AS crew_count
FROM Flight           f
JOIN FlightStatus     fs  ON fs.Id  = f.FlightStatus_id
JOIN Airport          ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport          ad  ON ad.Id  = f.Airport_dest_id
JOIN Aircraft         a   ON a.Id   = f.Aircraft_id
JOIN AircraftType     at2 ON at2.Id = a.AircraftType_id
LEFT JOIN Reservation  r  ON r.Flight_id  = f.Id
LEFT JOIN FlightCrew   fc ON fc.Flight_id = f.Id
GROUP BY f.Id, fs.Name, f.Departure_time, f.Arrival_time,
         ao.Iata_code, ao.City, ad.Iata_code, ad.City,
         at2.Model, a.Registration_no;

-- ------------------------------------------------------------
-- VIEW 6: Aircraft maintenance status with health indicator
-- Demonstrates: CASE multi-branch, date arithmetic
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_aircraft_maintenance_status AS
SELECT
    a.Id                                                AS aircraft_id,
    a.Registration_no,
    at2.Model,
    a.Total_flight_hours,
    a.Total_cycles,
    mc.Name                                             AS maintenance_company,
    am.Service_date,
    am.Next_service_date,
    am.Status,
    CASE
        WHEN am.Next_service_date IS NULL               THEN 'no date set'
        WHEN am.Next_service_date < TRUNC(SYSDATE)      THEN 'overdue'
        WHEN am.Next_service_date <= TRUNC(SYSDATE) + 30 THEN 'due soon'
        ELSE 'ok'
    END                                                 AS service_health,
    am.Next_service_date - TRUNC(SYSDATE)               AS days_until_service
FROM AircraftMaintenance am
JOIN Aircraft            a   ON a.Id   = am.Aircraft_id
JOIN AircraftType        at2 ON at2.Id = a.AircraftType_id
JOIN MaintenanceCompany  mc  ON mc.Id  = am.Company_id;

-- ------------------------------------------------------------
-- VIEW 7: Available parking slots (real-time occupancy)
-- Demonstrates: EXISTS subquery inside view, slot-level granularity
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_available_parking AS
SELECT
    ap.Id                                               AS airport_id,
    ap.Iata_code,
    ap.City,
    ps.Id                                               AS slot_id,
    ps.Slot_code,
    CASE
        WHEN EXISTS (
            SELECT 1 FROM AircraftParking pk
            WHERE pk.ParkingSlot_id = ps.Id
              AND pk.Parked_until IS NULL
        ) THEN 'occupied'
        ELSE 'available'
    END                                                 AS slot_status
FROM Airport     ap
JOIN ParkingSlot ps ON ps.Airport_id = ap.Id;

-- ------------------------------------------------------------
-- VIEW 8: In-flight revenue per flight
-- Demonstrates: aggregation, COUNT DISTINCT through joins
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_onboard_revenue_per_flight AS
SELECT
    f.Id                                                AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    f.Departure_time,
    SUM(op.Quantity * op.Unit_price)                    AS total_revenue,
    COUNT(DISTINCT bp.Id)                               AS paying_passengers,
    COUNT(op.Id)                                        AS transaction_count
FROM Onboard_Purchase op
JOIN Boarding_Pass    bp ON bp.Id  = op.Boarding_Pass_id
JOIN Reservation      r  ON r.Id   = bp.Reservation_id
JOIN Flight           f  ON f.Id   = r.Flight_id
JOIN Airport          ao ON ao.Id  = f.Airport_origin_id
JOIN Airport          ad ON ad.Id  = f.Airport_dest_id
GROUP BY f.Id, ao.Iata_code, ad.Iata_code, f.Departure_time;

-- ------------------------------------------------------------
-- VIEW 9: Pending trainings (HR compliance)
-- Demonstrates: WHERE IS NULL filter, seniority calculation
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_pending_trainings AS
SELECT
    e.Id                                                AS employee_id,
    pe.First_name,
    pe.Last_name,
    pos.Title                                           AS position,
    t.Id                                                AS training_id,
    t.Description                                       AS training,
    t.Start_date,
    TRUNC(SYSDATE) - t.Start_date                       AS days_in_progress
FROM Competence  c
JOIN Employee    e   ON e.Id     = c.Employee_id
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
JOIN Training    t   ON t.Id     = c.Training_id
WHERE c.Completion_date IS NULL;

-- ------------------------------------------------------------
-- VIEW 10: Route statistics – flights per origin-dest pair
-- Demonstrates: aggregation, ROUND, AVG with CASE for nulls
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_route_statistics AS
SELECT
    ao.Iata_code                                        AS origin,
    ad.Iata_code                                        AS destination,
    ao.City                                             AS origin_city,
    ad.City                                             AS dest_city,
    COUNT(f.Id)                                         AS total_flights,
    COUNT(CASE WHEN fs.Name = 'landed'    THEN 1 END)   AS completed,
    COUNT(CASE WHEN fs.Name = 'cancelled' THEN 1 END)   AS cancelled,
    COUNT(CASE WHEN fs.Name = 'diverted'  THEN 1 END)   AS diverted,
    ROUND(AVG(CASE WHEN f.Arrival_time IS NOT NULL
                   THEN (f.Arrival_time - f.Departure_time) * 60 END), 0)
                                                        AS avg_duration_min
FROM Flight       f
JOIN FlightStatus fs ON fs.Id = f.FlightStatus_id
JOIN Airport      ao ON ao.Id = f.Airport_origin_id
JOIN Airport      ad ON ad.Id = f.Airport_dest_id
GROUP BY ao.Iata_code, ad.Iata_code, ao.City, ad.City;

-- ------------------------------------------------------------
-- VIEW 11: Crew assignments (denormalised for scheduling)
-- Demonstrates: wide JOIN, ordered view
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_crew_assignments AS
SELECT
    fc.Flight_id,
    f.Departure_time,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    fs.Name                                             AS flight_status,
    fc.Role                                             AS crew_role,
    e.Id                                                AS employee_id,
    pe.First_name,
    pe.Last_name,
    pos.Title                                           AS official_position,
    et.Title                                            AS employment_type
FROM FlightCrew       fc
JOIN Flight           f   ON f.Id     = fc.Flight_id
JOIN FlightStatus     fs  ON fs.Id    = f.FlightStatus_id
JOIN Airport          ao  ON ao.Id    = f.Airport_origin_id
JOIN Airport          ad  ON ad.Id    = f.Airport_dest_id
JOIN Employee         e   ON e.Id     = fc.Employee_id
JOIN Person           pe  ON pe.Pesel = e.Person_pesel
JOIN Position         pos ON pos.Id   = e.Position_id
JOIN EmploymentType   et  ON et.Id    = e.EmploymentType_id;

-- ------------------------------------------------------------
-- VIEW 12: Reservation and payment status summary
-- Demonstrates: multi-join, conditional aggregation on payment status
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_reservation_status_summary AS
SELECT
    r.Id                                                AS reservation_id,
    pe.First_name || ' ' || pe.Last_name               AS passenger,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    f.Departure_time,
    r.Seat_class,
    r.Status                                            AS reservation_status,
    COUNT(py.Id)                                        AS payment_count,
    SUM(CASE WHEN py.Status = 'completed' THEN py.Amount ELSE 0 END) AS paid_amount,
    SUM(CASE WHEN py.Status = 'pending'   THEN py.Amount ELSE 0 END) AS pending_amount,
    MAX(py.Currency)                                    AS currency
FROM Reservation  r
JOIN Passenger    pa  ON pa.Id  = r.Passenger_id
JOIN Person       pe  ON pe.Pesel = pa.Person_pesel
JOIN Flight       f   ON f.Id   = r.Flight_id
JOIN Airport      ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport      ad  ON ad.Id  = f.Airport_dest_id
LEFT JOIN Payment py  ON py.Reservation_id = r.Id
GROUP BY r.Id, pe.First_name, pe.Last_name,
         ao.Iata_code, ad.Iata_code, f.Departure_time,
         r.Seat_class, r.Status;

-- ------------------------------------------------------------
-- VIEW 13: Luggage summary per flight
-- Demonstrates: view joining through 4 levels, weight aggregation
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_luggage_per_flight AS
SELECT
    r.Flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    COUNT(DISTINCT bp.Id)                               AS passengers_with_bags,
    COUNT(l.Id)                                         AS total_bags,
    ROUND(SUM(l.Weight_kg), 2)                          AS total_weight_kg,
    ROUND(AVG(l.Weight_kg), 2)                          AS avg_bag_weight_kg,
    MAX(l.Weight_kg)                                    AS heaviest_bag_kg
FROM Luggage        l
JOIN Boarding_Pass  bp ON bp.Id              = l.Boarding_Pass_id
JOIN Reservation    r  ON r.Id               = bp.Reservation_id
JOIN Flight         f  ON f.Id               = r.Flight_id
JOIN Airport        ao ON ao.Id              = f.Airport_origin_id
JOIN Airport        ad ON ad.Id              = f.Airport_dest_id
GROUP BY r.Flight_id, ao.Iata_code, ad.Iata_code;

-- ------------------------------------------------------------
-- VIEW 14: View ON View – flight load factor
-- Demonstrates: building a view on top of another view (v_flight_summary)
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_flight_load_factor AS
SELECT
    vs.flight_id,
    vs.route,
    vs.departure_time,
    vs.aircraft_model,
    at2.Max_passengers,
    vs.passenger_count,
    ROUND(vs.passenger_count * 100.0 / NULLIF(at2.Max_passengers, 0), 1) AS load_factor_pct,
    CASE
        WHEN vs.passenger_count > at2.Max_passengers THEN 'overbooked'
        WHEN vs.passenger_count * 100.0 / NULLIF(at2.Max_passengers,0) >= 90 THEN 'high'
        WHEN vs.passenger_count * 100.0 / NULLIF(at2.Max_passengers,0) >= 60 THEN 'moderate'
        ELSE 'low'
    END                                                 AS capacity_status
FROM v_flight_summary vs
JOIN Aircraft         a   ON a.Registration_no = vs.registration_no
JOIN AircraftType     at2 ON at2.Id = a.AircraftType_id;

-- ------------------------------------------------------------
-- VIEW 15: Analytical view – top passengers using window functions
-- Demonstrates: window functions (RANK, SUM OVER) inside a view
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_top_passengers AS
SELECT
    pa.Id                                               AS passenger_id,
    pe.First_name || ' ' || pe.Last_name               AS full_name,
    COUNT(DISTINCT r.Id)                                AS flights_booked,
    NVL(SUM(op.Quantity * op.Unit_price), 0)            AS total_onboard_spend,
    RANK() OVER (
        ORDER BY COUNT(DISTINCT r.Id) DESC
    )                                                   AS flights_rank,
    RANK() OVER (
        ORDER BY NVL(SUM(op.Quantity * op.Unit_price), 0) DESC
    )                                                   AS spend_rank,
    ROUND(
        NVL(SUM(op.Quantity * op.Unit_price), 0) * 100.0
        / NULLIF(SUM(SUM(op.Quantity * op.Unit_price)) OVER (), 0), 1
    )                                                   AS pct_of_total_spend
FROM Passenger         pa
JOIN Person            pe  ON pe.Pesel           = pa.Person_pesel
LEFT JOIN Reservation   r  ON r.Passenger_id     = pa.Id
LEFT JOIN Boarding_Pass bp ON bp.Reservation_id  = r.Id
LEFT JOIN Onboard_Purchase op ON op.Boarding_Pass_id = bp.Id
GROUP BY pa.Id, pe.First_name, pe.Last_name, pe.Pesel;
