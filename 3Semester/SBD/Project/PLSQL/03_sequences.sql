-- ============================================================
-- 03_sequences.sql  |  PL/SQL  |  Oracle SQL
-- CREATE SEQUENCE + BEFORE INSERT triggers for all surrogate PKs.
-- Classic Oracle auto-increment pattern (9i+).
-- Trigger fires only when PK IS NULL → allows explicit values
-- in test data without bypassing the sequence.
-- ============================================================

-- ------------------------------------------------------------
-- SEQUENCES
-- ------------------------------------------------------------
CREATE SEQUENCE seq_passport_id            START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_position_id            START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_employmenttype_id      START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_employee_id            START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_training_id            START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_competence_id          START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_passenger_id           START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_airport_id             START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_parkingslot_id         START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_aircrafttype_id        START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_aircraft_id            START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_flightstatus_id        START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_flight_id              START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_emergencylanding_id    START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_maintenancecompany_id  START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_product_id             START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_reservation_id         START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_payment_id             START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_boardingpass_id        START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_luggage_id             START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_onboardpurchase_id     START WITH 1  INCREMENT BY 1 NOCACHE NOCYCLE;

-- ------------------------------------------------------------
-- BEFORE INSERT TRIGGERS
-- ------------------------------------------------------------

CREATE OR REPLACE TRIGGER trg_passport_id
    BEFORE INSERT ON Passport FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_passport_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_position_id
    BEFORE INSERT ON Position FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_position_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_employmenttype_id
    BEFORE INSERT ON EmploymentType FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_employmenttype_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_employee_id
    BEFORE INSERT ON Employee FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_employee_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_training_id
    BEFORE INSERT ON Training FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_training_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_competence_id
    BEFORE INSERT ON Competence FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_competence_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_passenger_id
    BEFORE INSERT ON Passenger FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_passenger_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_airport_id
    BEFORE INSERT ON Airport FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_airport_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_parkingslot_id
    BEFORE INSERT ON ParkingSlot FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_parkingslot_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_aircrafttype_id
    BEFORE INSERT ON AircraftType FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_aircrafttype_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_aircraft_id
    BEFORE INSERT ON Aircraft FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_aircraft_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_flightstatus_id
    BEFORE INSERT ON FlightStatus FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_flightstatus_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_flight_id
    BEFORE INSERT ON Flight FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_flight_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_emergencylanding_id
    BEFORE INSERT ON EmergencyLanding FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_emergencylanding_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_maintenancecompany_id
    BEFORE INSERT ON MaintenanceCompany FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_maintenancecompany_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_product_id
    BEFORE INSERT ON Product FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_product_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_reservation_id
    BEFORE INSERT ON Reservation FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_reservation_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_payment_id
    BEFORE INSERT ON Payment FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_payment_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_boardingpass_id
    BEFORE INSERT ON Boarding_Pass FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_boardingpass_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_luggage_id
    BEFORE INSERT ON Luggage FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_luggage_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_onboardpurchase_id
    BEFORE INSERT ON Onboard_Purchase FOR EACH ROW
BEGIN
    IF :NEW.Id IS NULL THEN
        SELECT seq_onboardpurchase_id.NEXTVAL INTO :NEW.Id FROM dual;
    END IF;
END;
/
