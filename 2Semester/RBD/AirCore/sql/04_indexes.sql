-- ============================================================
-- 04_indexes.sql 
-- Performance indexes on FK columns.
-- ============================================================

-- PASSPORT
CREATE INDEX idx_passport_person        ON Passport         (Person_pesel);

-- EMPLOYEE
CREATE INDEX idx_employee_person        ON Employee         (Person_pesel);
CREATE INDEX idx_employee_position      ON Employee         (Position_id);
CREATE INDEX idx_employee_emptype       ON Employee         (EmploymentType_id);

-- REQUIRED_TRAINING
CREATE INDEX idx_reqtraining_training   ON RequiredTraining (Training_id);
CREATE INDEX idx_reqtraining_position   ON RequiredTraining (Position_id);

-- COMPETENCE
CREATE INDEX idx_competence_employee    ON Competence       (Employee_id);
CREATE INDEX idx_competence_training    ON Competence       (Training_id);

-- PASSENGER
CREATE INDEX idx_passenger_person       ON Passenger        (Person_pesel);
CREATE INDEX idx_passenger_passport     ON Passenger        (Passport_id);

-- PARKING_SLOT
CREATE INDEX idx_parkingslot_airport    ON ParkingSlot      (Airport_id);

-- AIRCRAFT
CREATE INDEX idx_aircraft_type          ON Aircraft         (AircraftType_id);

-- FLIGHT
CREATE INDEX idx_flight_origin          ON Flight           (Airport_origin_id);
CREATE INDEX idx_flight_dest            ON Flight           (Airport_dest_id);
CREATE INDEX idx_flight_aircraft        ON Flight           (Aircraft_id);
CREATE INDEX idx_flight_status          ON Flight           (FlightStatus_id);
CREATE INDEX idx_flight_departure       ON Flight           (Departure_time);

-- FLIGHT_CREW
CREATE INDEX idx_flightcrew_employee    ON FlightCrew       (Employee_id);
CREATE INDEX idx_flightcrew_flight      ON FlightCrew       (Flight_id);

-- EMERGENCY_LANDING
CREATE INDEX idx_emergency_airport      ON EmergencyLanding (Airport_id);
CREATE INDEX idx_emergency_flight       ON EmergencyLanding (Flight_id);

-- AIRCRAFT_PARKING
CREATE INDEX idx_parking_aircraft       ON AircraftParking  (Aircraft_id);
CREATE INDEX idx_parking_flight         ON AircraftParking  (Flight_id);

-- AIRCRAFT_MAINTENANCE
CREATE INDEX idx_maintenance_company    ON AircraftMaintenance (Company_id);
CREATE INDEX idx_maintenance_aircraft   ON AircraftMaintenance (Aircraft_id);
CREATE INDEX idx_maintenance_status     ON AircraftMaintenance (Status);
CREATE INDEX idx_maintenance_date       ON AircraftMaintenance (Service_date);

-- RESERVATION
CREATE INDEX idx_reservation_passenger  ON Reservation      (Passenger_id);
CREATE INDEX idx_reservation_flight     ON Reservation      (Flight_id);
CREATE INDEX idx_reservation_status     ON Reservation      (Status);

-- PAYMENT
CREATE INDEX idx_payment_reservation    ON Payment          (Reservation_id);
CREATE INDEX idx_payment_status         ON Payment          (Status);

-- BOARDING_PASS
CREATE INDEX idx_boardingpass_res       ON Boarding_Pass    (Reservation_id);

-- LUGGAGE
CREATE INDEX idx_luggage_boardingpass   ON Luggage          (Boarding_Pass_id);

-- ONBOARD_PURCHASE
CREATE INDEX idx_purchase_boardingpass  ON Onboard_Purchase (Boarding_Pass_id);
CREATE INDEX idx_purchase_product       ON Onboard_Purchase (Product_id);
