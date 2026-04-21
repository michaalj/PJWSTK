-- ============================================================
-- 07_relationship_data.sql 
-- Transactional / relationship data: flights, reservations,
-- boarding passes, crew, maintenance, purchases.
-- airport_id: 1=WAW 2=KRK 3=GDN 4=FRA 5=LHR 6=CDG
-- aircraft_id: 1=SP-LRA(787-9) 2=SP-LVB(737MAX)
--              3=SP-LNC(E195)   4=SP-LRD(787-8)
-- flightstatus_id: 1=scheduled 2=boarding 3=airborne
--                  4=landed 5=cancelled 6=diverted
-- ============================================================

-- FLIGHT  (id auto: 1..5)
INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-15 06:00','YYYY-MM-DD HH24:MI'),
            TO_DATE('2025-06-15 08:15','YYYY-MM-DD HH24:MI'), 1, 4, 1, 4);

INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-15 10:30','YYYY-MM-DD HH24:MI'),
            TO_DATE('2025-06-15 12:00','YYYY-MM-DD HH24:MI'), 1, 2, 2, 4);

INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-16 14:00','YYYY-MM-DD HH24:MI'),
            TO_DATE('2025-06-16 16:45','YYYY-MM-DD HH24:MI'), 1, 5, 1, 1);

INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-17 08:00','YYYY-MM-DD HH24:MI'),
            NULL, 1, 6, 4, 5);

INSERT INTO Flight (Departure_time, Arrival_time, Airport_origin_id, Airport_dest_id, Aircraft_id, FlightStatus_id)
    VALUES (TO_DATE('2025-06-18 09:15','YYYY-MM-DD HH24:MI'),
            TO_DATE('2025-06-18 11:30','YYYY-MM-DD HH24:MI'), 4, 1, 2, 4);

-- FLIGHT_CREW
-- employee_id: 1=Captain 2=FO 3=Purser 4=CabinCrew
INSERT INTO FlightCrew VALUES (1, 1, 'Captain');
INSERT INTO FlightCrew VALUES (2, 1, 'First Officer');
INSERT INTO FlightCrew VALUES (3, 1, 'Purser');
INSERT INTO FlightCrew VALUES (4, 1, 'Cabin Crew');
INSERT INTO FlightCrew VALUES (1, 3, 'Captain');
INSERT INTO FlightCrew VALUES (2, 3, 'First Officer');
INSERT INTO FlightCrew VALUES (3, 3, 'Purser');
INSERT INTO FlightCrew VALUES (4, 3, 'Cabin Crew');
INSERT INTO FlightCrew VALUES (2, 5, 'Captain');
INSERT INTO FlightCrew VALUES (4, 5, 'Cabin Crew');

-- EMERGENCY_LANDING
-- Flight 2 (WAW->KRK) diverted to GDN (airport_id=3)
INSERT INTO EmergencyLanding (Landed_at, Reason, Airport_id, Flight_id)
    VALUES (TO_DATE('2025-06-15 11:20','YYYY-MM-DD HH24:MI'),
            'Bird strike – engine warning, diverted to GDN', 3, 2);

-- AIRCRAFT_PARKING
-- parkingslot_id: 1=WAW-A01 2=WAW-A02  |  aircraft_id: 1,2
INSERT INTO AircraftParking (ParkingSlot_id, Aircraft_id, Parked_from, Parked_until, Flight_id)
    VALUES (1, 1, TO_DATE('2025-06-14 22:00','YYYY-MM-DD HH24:MI'),
                  TO_DATE('2025-06-15 05:30','YYYY-MM-DD HH24:MI'), 1);
INSERT INTO AircraftParking (ParkingSlot_id, Aircraft_id, Parked_from, Parked_until, Flight_id)
    VALUES (2, 2, TO_DATE('2025-06-14 23:00','YYYY-MM-DD HH24:MI'),
                  TO_DATE('2025-06-15 10:00','YYYY-MM-DD HH24:MI'), 2);

-- AIRCRAFT_MAINTENANCE
-- company_id: 1=Lufthansa 2=ST 3=Haeco 4=LOT
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status, Description)
    VALUES (1, 1, DATE '2025-05-01', DATE '2025-11-01', 'completed',
            'Full A-check completed. No anomalies detected.');
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status, Description)
    VALUES (4, 2, DATE '2025-06-14', DATE '2025-12-14', 'completed',
            'Routine 6-month B-check.');
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status, Description)
    VALUES (2, 3, DATE '2025-04-20', DATE '2026-04-20', 'completed',
            'Annual C-check at ST Engineering.');
INSERT INTO AircraftMaintenance (Company_id, Aircraft_id, Service_date, Next_service_date, Status, Description)
    VALUES (1, 4, DATE '2025-06-20', NULL, 'in_progress', NULL);

-- RESERVATION  (id auto: 1..6)
-- passenger_id: 1..5  |  flight_id: 1..5
-- status defaults to 'pending'; updated here to 'confirmed'/'checked_in'
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (1, 1, 'business',  'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (2, 1, 'economy',   'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (3, 1, 'economy',   'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (4, 2, 'economy',   'checked_in');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (5, 3, 'first',     'confirmed');
INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
    VALUES (1, 3, 'economy',   'confirmed');

-- PAYMENT  (id auto: 1..6)
-- reservation_id: 1..6 from above
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (1, 'credit_card',  1200.00, 'EUR', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (2, 'credit_card',   320.00, 'PLN', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (3, 'blik',          320.00, 'PLN', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (4, 'credit_card',   180.00, 'PLN', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (5, 'wire_transfer',2800.00, 'GBP', 'completed');
INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
    VALUES (6, 'credit_card',   450.00, 'PLN', 'pending');

-- BOARDING_PASS  (id auto: 1..4; only checked_in reservations get one)
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (1, '2A',  'B12', TO_DATE('2025-06-15 05:20','YYYY-MM-DD HH24:MI'));
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (2, '12B', 'B12', TO_DATE('2025-06-15 05:20','YYYY-MM-DD HH24:MI'));
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (3, '14C', 'B12', TO_DATE('2025-06-15 05:20','YYYY-MM-DD HH24:MI'));
INSERT INTO Boarding_Pass (Reservation_id, Seat_no, Gate, Boarding_time)
    VALUES (4, '5A',  'A04', TO_DATE('2025-06-15 09:50','YYYY-MM-DD HH24:MI'));

-- LUGGAGE  (id auto)
-- boarding_pass_id: 1..4
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Black trolley',   23.50, 1);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Blue backpack',    8.20, 1);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Red suitcase',    18.00, 2);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Grey duffel bag', 14.30, 3);
INSERT INTO Luggage (Description, Weight_kg, Boarding_Pass_id) VALUES ('Laptop bag',       5.10, 4);

-- ONBOARD_PURCHASE  (id auto)
-- product_id: 1=Water 3=Coffee 4=Beer 5=SandwichChicken 8=Perfume
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price)
    VALUES (1, 3, 1,  3.50);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price)
    VALUES (1, 8, 1, 85.00);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price)
    VALUES (2, 5, 1,  7.00);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price)
    VALUES (3, 4, 2,  5.00);
INSERT INTO Onboard_Purchase (Boarding_Pass_id, Product_id, Quantity, Unit_price)
    VALUES (4, 1, 1,  2.50);

COMMIT;
