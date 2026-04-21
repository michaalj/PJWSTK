-- ============================================================
-- 10_tests.sql 
-- Integrity verification tests.
-- Each query returns 0 rows on a consistent database.
-- Non-zero result = violation.
-- ============================================================

-- TEST 01: No flight from and to the same airport
SELECT 'TEST 01 FAIL – same origin and destination' AS result, Id, FlightStatus_id
FROM Flight
WHERE Airport_origin_id = Airport_dest_id;

-- TEST 02: No arrival before or equal to departure
SELECT 'TEST 02 FAIL – arrival not after departure' AS result,
    Id, Departure_time, Arrival_time
FROM Flight
WHERE Arrival_time IS NOT NULL
  AND Arrival_time <= Departure_time;

-- TEST 03: No passenger on a flight with expired passport
SELECT 'TEST 03 FAIL – expired passport on flight' AS result,
    pa.Id AS passenger_id, r.Flight_id, pp.Expiry_date,
    TRUNC(f.Departure_time) AS departure_date
FROM Boarding_Pass  bp
JOIN Reservation    r  ON r.Id              = bp.Reservation_id
JOIN Passenger      pa ON pa.Id             = r.Passenger_id
JOIN Passport       pp ON pp.Id             = pa.Passport_id
JOIN Flight         f  ON f.Id              = r.Flight_id
WHERE pp.Expiry_date < TRUNC(f.Departure_time);

-- TEST 04: No duplicate seat on the same flight
SELECT 'TEST 04 FAIL – duplicate seat on flight' AS result,
    r.Flight_id, bp.Seat_no, COUNT(*) AS count
FROM Boarding_Pass  bp
JOIN Reservation    r ON r.Id = bp.Reservation_id
GROUP BY r.Flight_id, bp.Seat_no
HAVING COUNT(*) > 1;

-- TEST 05: Every boarding pass references a valid reservation
SELECT 'TEST 05 FAIL – boarding pass without valid reservation' AS result, bp.Id
FROM Boarding_Pass bp
WHERE NOT EXISTS (
    SELECT 1 FROM Reservation r WHERE r.Id = bp.Reservation_id
);

-- TEST 06: No purchase for a boarding pass that does not exist
SELECT 'TEST 06 FAIL – purchase without boarding pass' AS result, op.Id
FROM Onboard_Purchase op
WHERE NOT EXISTS (
    SELECT 1 FROM Boarding_Pass bp WHERE bp.Id = op.Boarding_Pass_id
);

-- TEST 07: No captain without at least one completed training
SELECT 'TEST 07 FAIL – captain with no completed training' AS result,
    fc.Employee_id, fc.Flight_id
FROM FlightCrew fc
JOIN Employee   e ON e.Id = fc.Employee_id
WHERE fc.Role = 'Captain'
  AND NOT EXISTS (
      SELECT 1
      FROM Competence c
      WHERE c.Employee_id     = fc.Employee_id
        AND c.Completion_date IS NOT NULL
  );

-- TEST 08: No maintenance record with next date before service date
SELECT 'TEST 08 FAIL – next service before service date' AS result,
    Aircraft_id, Company_id, Service_date, Next_service_date
FROM AircraftMaintenance
WHERE Next_service_date IS NOT NULL
  AND Next_service_date <= Service_date;

-- TEST 09: No employee without a person record
SELECT 'TEST 09 FAIL – employee without person record' AS result,
    e.Id, e.Person_pesel
FROM Employee e
WHERE NOT EXISTS (
    SELECT 1 FROM Person p WHERE p.Pesel = e.Person_pesel
);

-- TEST 10: No training with end date before start date
SELECT 'TEST 10 FAIL – training ends before it starts' AS result,
    Id, Description, Start_date, End_date
FROM Training
WHERE End_date IS NOT NULL
  AND End_date < Start_date;

-- TEST 11: No flight with more bookings than aircraft capacity
SELECT 'TEST 11 FAIL – flight overbooked' AS result,
    f.Id AS flight_id, at2.Model, at2.Max_passengers,
    COUNT(r.Id) AS booked
FROM Flight       f
JOIN Aircraft     a   ON a.Id   = f.Aircraft_id
JOIN AircraftType at2 ON at2.Id = a.AircraftType_id
JOIN Reservation  r   ON r.Flight_id = f.Id
    AND r.Status NOT IN ('cancelled')
GROUP BY f.Id, at2.Model, at2.Max_passengers
HAVING COUNT(r.Id) > at2.Max_passengers;

-- TEST 12: All IATA codes are exactly 3 uppercase letters
SELECT 'TEST 12 FAIL – invalid IATA code' AS result, Id, Iata_code
FROM Airport
WHERE NOT REGEXP_LIKE(Iata_code, '^[A-Z]{3}$');

-- TEST 13: No two aircraft parked on the same slot at the same time
SELECT 'TEST 13 FAIL – slot double booking' AS result,
    ParkingSlot_id, Parked_from, COUNT(*) AS aircraft_count
FROM AircraftParking
GROUP BY ParkingSlot_id, Parked_from
HAVING COUNT(*) > 1;

-- TEST 14: Employee termination date never before hire date
SELECT 'TEST 14 FAIL – termination before hire' AS result,
    Id, Hire_date, Termination_date
FROM Employee
WHERE Termination_date IS NOT NULL
  AND Termination_date < Hire_date;

-- TEST 15: All flight statuses are from the allowed set
SELECT 'TEST 15 FAIL – invalid flight status name' AS result, Id, Name
FROM FlightStatus
WHERE Name NOT IN (
    'scheduled', 'boarding', 'airborne',
    'landed', 'cancelled', 'diverted'
);

-- SUMMARY SCORECARD – all values should be 0
SELECT
    (SELECT COUNT(*) FROM Flight
     WHERE Airport_origin_id = Airport_dest_id)                     AS t01_same_airports,
    (SELECT COUNT(*) FROM Flight
     WHERE Arrival_time IS NOT NULL
       AND Arrival_time <= Departure_time)                           AS t02_bad_times,
    (SELECT COUNT(*) FROM AircraftMaintenance
     WHERE Next_service_date IS NOT NULL
       AND Next_service_date <= Service_date)                        AS t08_bad_maint_dates,
    (SELECT COUNT(*) FROM Training
     WHERE End_date IS NOT NULL AND End_date < Start_date)           AS t10_bad_training_dates,
    (SELECT COUNT(*) FROM Airport
     WHERE NOT REGEXP_LIKE(Iata_code, '^[A-Z]{3}$'))                AS t12_bad_iata,
    (SELECT COUNT(*) FROM Employee
     WHERE Termination_date IS NOT NULL
       AND Termination_date < Hire_date)                             AS t14_bad_termination,
    (SELECT COUNT(*) FROM FlightStatus
     WHERE Name NOT IN (
         'scheduled','boarding','airborne',
         'landed','cancelled','diverted'))                           AS t15_bad_status
FROM dual;
