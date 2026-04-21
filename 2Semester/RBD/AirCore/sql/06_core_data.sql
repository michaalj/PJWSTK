-- ============================================================
-- 06_core_data.sql 
-- Core entity data: persons, employees, passengers, aircraft.
-- All PESEL numbers are fictional (test data only).
-- ============================================================

-- PERSON
INSERT INTO Person VALUES ('78040512345', 'Adam',      'Kowalski',    DATE '1978-04-05', 'M');
INSERT INTO Person VALUES ('85091023456', 'Maria',     'Nowak',       DATE '1985-09-10', 'F');
INSERT INTO Person VALUES ('72031534567', 'Piotr',     'Wisniewski',  DATE '1972-03-15', 'M');
INSERT INTO Person VALUES ('90062045678', 'Anna',      'Wojcik',      DATE '1990-06-20', 'F');
INSERT INTO Person VALUES ('68112556789', 'Tomasz',    'Kowalczyk',   DATE '1968-11-25', 'M');
INSERT INTO Person VALUES ('95030167890', 'Jakub',     'Zielinski',   DATE '1995-03-01', 'M');
INSERT INTO Person VALUES ('88121278901', 'Katarzyna', 'Szymanska',   DATE '1988-12-12', 'F');
INSERT INTO Person VALUES ('01050189012', 'Michal',    'Dabrowski',   DATE '2001-05-01', 'M');
INSERT INTO Person VALUES ('76091490123', 'Ewa',       'Lewandowska', DATE '1976-09-14', 'F');
INSERT INTO Person VALUES ('93042801234', 'Marcin',    'Wrobel',      DATE '1993-04-28', 'M');

-- PASSPORT  (id auto: 1..5)
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2029-03-01', '95030167890');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2027-12-12', '88121278901');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2031-05-01', '01050189012');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2026-09-14', '76091490123');
INSERT INTO Passport (Expiry_date, Person_pesel) VALUES (DATE '2028-04-28', '93042801234');

-- EMPLOYEE  (id auto: 1..5)
-- position_id: 1=Captain 2=FO 3=Purser 4=CabinCrew 5=GroundOps
-- employmenttype_id: 1=full-time 3=contract
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('78040512345', 1, 1, 18000.00, DATE '2005-06-01');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('85091023456', 2, 1, 12000.00, DATE '2010-03-15');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('72031534567', 3, 1,  9500.00, DATE '1998-09-01');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('90062045678', 4, 3,  6200.00, DATE '2018-01-10');
INSERT INTO Employee (Person_pesel, Position_id, EmploymentType_id, Salary, Hire_date)
    VALUES ('68112556789', 5, 1,  8800.00, DATE '1995-04-20');

-- COMPETENCE  (id auto: 1..10)
-- employee_id 1..5  |  training_id 1..5  (from reference data)
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (1, 1, 'pass', DATE '2020-02-28', DATE '2021-02-28');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (1, 2, 'pass', DATE '2023-06-05', DATE '2025-06-05');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (1, 3, 'pass', DATE '2022-09-14', DATE '2025-09-14');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (2, 1, 'pass', DATE '2020-02-28', DATE '2021-02-28');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (2, 2, 'pass', DATE '2023-06-05', DATE '2025-06-05');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (3, 3, 'pass', DATE '2022-09-14', DATE '2025-09-14');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (3, 5, 'pass', DATE '2023-11-16', NULL);
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (4, 2, 'pass', DATE '2023-06-05', DATE '2025-06-05');
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (4, 5, 'pass', DATE '2023-11-16', NULL);
-- Training in progress (no completion yet)
INSERT INTO Competence (Employee_id, Training_id, Result, Completion_date, Valid_until)
    VALUES (2, 4, NULL, NULL, NULL);

-- PASSENGER  (id auto: 1..5)
-- Passport_id: references passport.id (1..5 from above)
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('95030167890', 1);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('88121278901', 2);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('01050189012', 3);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('76091490123', 4);
INSERT INTO Passenger (Person_pesel, Passport_id) VALUES ('93042801234', 5);

-- AIRCRAFT  (id auto: 1..4)
-- aircrafttype_id: 1=787-9 2=737MAX 3=E195 4=787-8
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id)
    VALUES ('SP-LRA', DATE '2015-03-12', 'active',       1);
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id)
    VALUES ('SP-LVB', DATE '2019-07-22', 'active',       2);
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id)
    VALUES ('SP-LNC', DATE '2021-11-05', 'active',       3);
INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id)
    VALUES ('SP-LRD', DATE '2013-06-18', 'maintenance',  4);

COMMIT;
