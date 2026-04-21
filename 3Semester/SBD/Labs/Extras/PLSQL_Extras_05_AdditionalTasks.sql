-- ============================================================
-- Extras - PL/SQL Additional Tasks
-- (Oracle PL/SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1a
-- Add WYDZIAL table with auto-increment PK (sequence + trigger).
-- -------------------------------------------------------
BEGIN
    EXECUTE IMMEDIATE '
        CREATE TABLE WYDZIAL (
            IdWydzial int         NOT NULL PRIMARY KEY,
            Wydzial   VARCHAR2(64) NOT NULL
        )';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN
            DBMS_OUTPUT.PUT_LINE('WYDZIAL already exists.');
        ELSE RAISE;
        END IF;
END;
/

-- Sequence for auto-increment
CREATE SEQUENCE SEQ_WYDZIAL START WITH 1 INCREMENT BY 1 NOCACHE;

-- Auto-increment trigger
CREATE OR REPLACE TRIGGER TR_Wydzial_AutoId
BEFORE INSERT ON WYDZIAL
FOR EACH ROW
BEGIN
    IF :NEW.IdWydzial IS NULL THEN
        SELECT SEQ_WYDZIAL.NEXTVAL INTO :NEW.IdWydzial FROM DUAL;
    END IF;
END;
/


-- -------------------------------------------------------
-- TASK 1b
-- Insert 3 sample faculties.
-- -------------------------------------------------------
INSERT INTO WYDZIAL (Wydzial) VALUES ('Database Systems');
INSERT INTO WYDZIAL (Wydzial) VALUES ('Software Engineering');
INSERT INTO WYDZIAL (Wydzial) VALUES ('Artificial Intelligence');
COMMIT;


-- -------------------------------------------------------
-- TASK 1c
-- Add a Dean column (FK to DYDAKTYK) to WYDZIAL.
-- -------------------------------------------------------
BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE WYDZIAL ADD IdDziekan int REFERENCES DYDAKTYK(IdOsoba)';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1430 THEN
            DBMS_OUTPUT.PUT_LINE('Column IdDziekan already exists.');
        ELSE RAISE;
        END IF;
END;
/


-- -------------------------------------------------------
-- TASK 1d
-- Procedure that assigns a dean to a faculty.
-- The person must be a lecturer with a doctoral degree.
-- -------------------------------------------------------
CREATE OR REPLACE PROCEDURE AssignDean
    (p_first_name   IN VARCHAR2,
     p_last_name    IN VARCHAR2,
     p_faculty_name IN VARCHAR2)
IS
    v_person_id  int;
    v_faculty_id int;
BEGIN
    BEGIN
        SELECT d.IdOsoba INTO v_person_id
        FROM DYDAKTYK d
        JOIN OSOBA   o ON d.IdOsoba   = o.IdOsoba
        JOIN STOPIEN s ON d.IdStopien = s.IdStopien
        WHERE o.Imie     = p_first_name
          AND o.Nazwisko = p_last_name
          AND s.Nazwa LIKE '%doktor%';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE(p_first_name || ' ' || p_last_name
                || ' is not a lecturer with a doctoral degree — dean not assigned.');
            RETURN;
    END;

    BEGIN
        SELECT IdWydzial INTO v_faculty_id
        FROM WYDZIAL WHERE Wydzial = p_faculty_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Faculty "' || p_faculty_name || '" not found.');
            RETURN;
    END;

    UPDATE WYDZIAL SET IdDziekan = v_person_id WHERE IdWydzial = v_faculty_id;
    DBMS_OUTPUT.PUT_LINE(p_first_name || ' ' || p_last_name
        || ' assigned as dean of "' || p_faculty_name || '".');
END;
/

EXEC AssignDean('Anna', 'Kowalska', 'Artificial Intelligence');


-- -------------------------------------------------------
-- TASK 2
-- Procedure that checks missing grades for students from a
-- given recruitment year. Prints and saves results to a
-- global temporary table.
-- -------------------------------------------------------

-- Global temporary table (created once, data per session)
BEGIN
    EXECUTE IMMEDIATE '
        CREATE GLOBAL TEMPORARY TABLE MISSING_GRADES_REPORT (
            StudentName VARCHAR2(64),
            SubjectName VARCHAR2(64)
        ) ON COMMIT PRESERVE ROWS';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN NULL;
        ELSE RAISE;
        END IF;
END;
/

CREATE OR REPLACE PROCEDURE CheckMissingGrades
    (p_year IN int)
IS
    CURSOR cur_students IS
        SELECT s.IdOsoba,
               o.Imie || ' ' || o.Nazwisko AS FullName
        FROM STUDENT s
        JOIN OSOBA   o ON s.IdOsoba = o.IdOsoba
        WHERE EXTRACT(YEAR FROM s.DataRekrutacji) = p_year;

    CURSOR cur_missing (p_student_id int) IS
        SELECT p.Nazwa
        FROM PRZEDMIOT p
        WHERE NOT EXISTS (
            SELECT 1 FROM OCENA oc
            WHERE oc.IdOsoba     = p_student_id
              AND oc.IdPrzedmiot = p.IdPrzedmiot
              AND oc.Ocena        >= 3
        );

    v_has_missing BOOLEAN;
BEGIN
    DELETE FROM MISSING_GRADES_REPORT;

    FOR student IN cur_students LOOP
        v_has_missing := FALSE;

        FOR missing IN cur_missing(student.IdOsoba) LOOP
            IF NOT v_has_missing THEN
                DBMS_OUTPUT.PUT_LINE('--- ' || student.FullName || ' ---');
                v_has_missing := TRUE;
            END IF;

            DBMS_OUTPUT.PUT_LINE('  Missing: ' || missing.Nazwa);
            INSERT INTO MISSING_GRADES_REPORT VALUES (student.FullName, missing.Nazwa);
        END LOOP;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Report saved to MISSING_GRADES_REPORT.');
END;
/

EXEC CheckMissingGrades(2022);

-- View the report:
SELECT * FROM MISSING_GRADES_REPORT ORDER BY StudentName, SubjectName;


-- -------------------------------------------------------
-- TASK 3
-- BEFORE INSERT trigger on STUDENTGRUPA.
-- Prevents more than 5 students in a single group.
-- -------------------------------------------------------
CREATE OR REPLACE TRIGGER TR_StudentGrupa_MaxSize
BEFORE INSERT ON STUDENTGRUPA
FOR EACH ROW
DECLARE
    v_count int;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM STUDENTGRUPA WHERE IdGrupa = :NEW.IdGrupa;

    IF v_count >= 5 THEN
        raise_application_error(-20010,
            'Group is full — maximum 5 students per group.');
    END IF;
END;
/


-- -------------------------------------------------------
-- TASK 4
-- Add AverageGrade to GRUPA.
-- Compute per-group averages and apply with correlated UPDATE.
-- Uses a subquery (Oracle does not support CTE in UPDATE directly,
-- so a subquery in the SET clause is used instead).
-- -------------------------------------------------------

BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE GRUPA ADD AverageGrade NUMBER(4,2)';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1430 THEN NULL;
        ELSE RAISE;
        END IF;
END;
/

-- Verification SELECT
SELECT g.IdGrupa, g.Nazwa, AVG(oc.Ocena) AS AverageGrade
FROM GRUPA g
JOIN STUDENTGRUPA sg ON g.IdGrupa  = sg.IdGrupa
JOIN OCENA        oc ON sg.IdOsoba = oc.IdOsoba
GROUP BY g.IdGrupa, g.Nazwa;

-- Correlated UPDATE (subquery in SET)
UPDATE GRUPA g
SET g.AverageGrade = (
    SELECT AVG(oc.Ocena)
    FROM STUDENTGRUPA sg
    JOIN OCENA        oc ON sg.IdOsoba = oc.IdOsoba
    WHERE sg.IdGrupa = g.IdGrupa
);

DBMS_OUTPUT.PUT_LINE('AverageGrade column updated for all groups.');
