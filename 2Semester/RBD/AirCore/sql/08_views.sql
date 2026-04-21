-- ============================================================
-- 08_views.sql 
-- ============================================================

-- VIEW 1: v_employee_details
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
    TRUNC(MONTHS_BETWEEN(SYSDATE, e.Hire_date) / 12)           AS years_of_service,
    e.Termination_date,
    COUNT(CASE WHEN c.Completion_date IS NOT NULL THEN 1 END)   AS completed_trainings,
    COUNT(CASE WHEN c.Completion_date IS NULL     THEN 1 END)   AS pending_trainings
FROM Employee        e
JOIN Person          p   ON p.Pesel            = e.Person_pesel
JOIN Position        pos ON pos.Id             = e.Position_id
JOIN EmploymentType  et  ON et.Id              = e.EmploymentType_id
LEFT JOIN Competence c   ON c.Employee_id      = e.Id
GROUP BY
    e.Id, p.Pesel, p.First_name, p.Last_name, p.Gender,
    p.Date_of_birth, pos.Title, et.Title,
    e.Salary, e.Hire_date, e.Termination_date;

-- VIEW 2: v_flight_summary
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
FROM Flight          f
JOIN FlightStatus    fs  ON fs.Id  = f.FlightStatus_id
JOIN Airport         ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport         ad  ON ad.Id  = f.Airport_dest_id
JOIN Aircraft        a   ON a.Id   = f.Aircraft_id
JOIN AircraftType    at2 ON at2.Id = a.AircraftType_id
LEFT JOIN Reservation    r  ON r.Flight_id   = f.Id
LEFT JOIN FlightCrew     fc ON fc.Flight_id  = f.Id
GROUP BY
    f.Id, fs.Name, f.Departure_time, f.Arrival_time,
    ao.Iata_code, ao.City, ad.Iata_code, ad.City,
    at2.Model, a.Registration_no;

-- VIEW 3: v_passenger_details
CREATE OR REPLACE VIEW v_passenger_details AS
SELECT
    pa.Id                                               AS passenger_id,
    pe.Pesel,
    pe.First_name,
    pe.Last_name,
    pe.Date_of_birth,
    pe.Gender,
    pp.Id                                               AS passport_id,
    pp.Expiry_date                                      AS passport_expiry,
    CASE
        WHEN pp.Expiry_date IS NULL           THEN 'no passport'
        WHEN pp.Expiry_date >= TRUNC(SYSDATE) THEN 'valid'
        ELSE 'expired'
    END                                                 AS passport_status,
    COUNT(DISTINCT r.Id)                                AS total_reservations,
    COUNT(DISTINCT bp.Id)                               AS total_flights_taken
FROM Passenger   pa
JOIN Person      pe ON pe.Pesel = pa.Person_pesel
LEFT JOIN Passport    pp ON pp.Id         = pa.Passport_id
LEFT JOIN Reservation  r ON r.Passenger_id = pa.Id
LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
GROUP BY
    pa.Id, pe.Pesel, pe.First_name, pe.Last_name,
    pe.Date_of_birth, pe.Gender, pp.Id, pp.Expiry_date;

-- VIEW 4: v_aircraft_maintenance_status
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
        WHEN am.Next_service_date IS NULL
            THEN 'no date set'
        WHEN am.Next_service_date < TRUNC(SYSDATE)
            THEN 'overdue'
        WHEN am.Next_service_date <= TRUNC(SYSDATE) + 30
            THEN 'due soon'
        ELSE 'ok'
    END                                                 AS service_health
FROM AircraftMaintenance am
JOIN Aircraft            a   ON a.Id   = am.Aircraft_id
JOIN AircraftType        at2 ON at2.Id = a.AircraftType_id
JOIN MaintenanceCompany  mc  ON mc.Id  = am.Company_id;

-- VIEW 5: v_onboard_revenue_per_flight
CREATE OR REPLACE VIEW v_onboard_revenue_per_flight AS
SELECT
    f.Id                                                AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    f.Departure_time,
    SUM(op.Quantity * op.Unit_price)                    AS total_revenue,
    COUNT(DISTINCT bp.Id)                               AS paying_passengers,
    COUNT(op.Id)                                        AS transaction_count
FROM Onboard_Purchase op
JOIN Boarding_Pass   bp ON bp.Id              = op.Boarding_Pass_id
JOIN Reservation     r  ON r.Id               = bp.Reservation_id
JOIN Flight          f  ON f.Id               = r.Flight_id
JOIN Airport         ao ON ao.Id              = f.Airport_origin_id
JOIN Airport         ad ON ad.Id              = f.Airport_dest_id
GROUP BY f.Id, ao.Iata_code, ad.Iata_code, f.Departure_time;

-- VIEW 6: v_available_parking
CREATE OR REPLACE VIEW v_available_parking AS
SELECT
    ap2.Id                                              AS airport_id,
    ap2.Iata_code,
    ap2.City,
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
FROM Airport     ap2
JOIN ParkingSlot ps ON ps.Airport_id = ap2.Id;

-- VIEW 7: v_flight_load_factor
CREATE OR REPLACE VIEW v_flight_load_factor AS
SELECT
    f.Id                                                AS flight_id,
    ao.Iata_code || ' -> ' || ad.Iata_code             AS route,
    f.Departure_time,
    at2.Model,
    at2.Max_passengers,
    COUNT(r.Id)                                         AS booked,
    ROUND(COUNT(r.Id) * 100
          / NULLIF(at2.Max_passengers, 0), 1)           AS load_factor_pct,
    CASE
        WHEN COUNT(r.Id) > at2.Max_passengers           THEN 'overbooked'
        WHEN COUNT(r.Id) * 100
             / NULLIF(at2.Max_passengers, 0) >= 90      THEN 'high'
        WHEN COUNT(r.Id) * 100
             / NULLIF(at2.Max_passengers, 0) >= 60      THEN 'moderate'
        ELSE 'low'
    END                                                 AS capacity_status
FROM Flight       f
JOIN Aircraft     a   ON a.Id   = f.Aircraft_id
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id
JOIN Airport      ao  ON ao.Id  = f.Airport_origin_id
JOIN Airport      ad  ON ad.Id  = f.Airport_dest_id
LEFT JOIN Reservation r ON r.Flight_id = f.Id
    AND r.Status NOT IN ('cancelled')
GROUP BY
    f.Id, ao.Iata_code, ad.Iata_code,
    f.Departure_time, at2.Model, at2.Max_passengers;

-- VIEW 8: v_pending_trainings
CREATE OR REPLACE VIEW v_pending_trainings AS
SELECT
    e.Id                                                AS employee_id,
    pe.First_name || ' ' || pe.Last_name               AS full_name,
    pos.Title                                           AS position,
    t.Id                                                AS training_id,
    t.Description                                       AS training,
    c.Id                                                AS competence_id,
    TRUNC(SYSDATE) - t.Start_date                       AS days_in_progress
FROM Competence  c
JOIN Employee    e   ON e.Id     = c.Employee_id
JOIN Person      pe  ON pe.Pesel = e.Person_pesel
JOIN Position    pos ON pos.Id   = e.Position_id
JOIN Training    t   ON t.Id     = c.Training_id
WHERE c.Completion_date IS NULL
ORDER BY days_in_progress DESC;

-- VIEW 9: v_route_statistics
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
    ROUND(AVG(
        CASE WHEN f.Arrival_time IS NOT NULL
             THEN (f.Arrival_time - f.Departure_time) * 60
        END
    ), 0)                                               AS avg_duration_min
FROM Flight       f
JOIN FlightStatus fs ON fs.Id  = f.FlightStatus_id
JOIN Airport      ao ON ao.Id  = f.Airport_origin_id
JOIN Airport      ad ON ad.Id  = f.Airport_dest_id
GROUP BY ao.Iata_code, ad.Iata_code, ao.City, ad.City;

-- VIEW 10: v_crew_assignments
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
FROM FlightCrew      fc
JOIN Flight          f   ON f.Id     = fc.Flight_id
JOIN FlightStatus    fs  ON fs.Id    = f.FlightStatus_id
JOIN Airport         ao  ON ao.Id    = f.Airport_origin_id
JOIN Airport         ad  ON ad.Id    = f.Airport_dest_id
JOIN Employee        e   ON e.Id     = fc.Employee_id
JOIN Person          pe  ON pe.Pesel = e.Person_pesel
JOIN Position        pos ON pos.Id   = e.Position_id
JOIN EmploymentType  et  ON et.Id    = e.EmploymentType_id
ORDER BY fc.Flight_id, fc.Role;
