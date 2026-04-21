-- ============================================================
-- Extras - PL/SQL Stored Procedures
-- (Oracle PL/SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1
-- Procedure returning student data for a given recruitment year.
-- -------------------------------------------------------
CREATE OR REPLACE PROCEDURE GetStudentsByYear
    (p_year IN int)
IS
    CURSOR cur IS
        SELECT o.Imie, o.Nazwisko, m.Nazwa AS City, s.NrIndeksu
        FROM STUDENT s
        JOIN OSOBA  o ON s.IdOsoba  = o.IdOsoba
        JOIN MIASTO m ON o.IdMiasto = m.IdMiasto
        WHERE EXTRACT(YEAR FROM s.DataRekrutacji) = p_year
        ORDER BY o.Nazwisko, o.Imie;
BEGIN
    FOR rec IN cur LOOP
        DBMS_OUTPUT.PUT_LINE(
            rec.Imie || ' ' || rec.Nazwisko ||
            ' | City: ' || rec.City ||
            ' | Index: ' || rec.NrIndeksu
        );
    END LOOP;
END;
/

EXEC GetStudentsByYear(2023);


-- -------------------------------------------------------
-- TASK 2
-- Procedure returning the count of students for a given year.
-- In PL/SQL the natural approach is an OUT parameter.
-- -------------------------------------------------------
CREATE OR REPLACE PROCEDURE GetStudentCount
    (p_year  IN  int,
     p_count OUT int)
IS
BEGIN
    SELECT COUNT(*) INTO p_count
    FROM STUDENT
    WHERE EXTRACT(YEAR FROM DataRekrutacji) = p_year;
END;
/

DECLARE
    v_count int;
BEGIN
    GetStudentCount(2023, v_count);
    DBMS_OUTPUT.PUT_LINE('Number of students: ' || v_count);
END;
/


-- -------------------------------------------------------
-- TASK 3
-- Procedure that moves residents from one city to another.
-- Prints how many people were moved.
-- -------------------------------------------------------
CREATE OR REPLACE PROCEDURE MoveResidents
    (p_from_city IN VARCHAR2,
     p_to_city   IN VARCHAR2)
IS
    v_from_id int;
    v_to_id   int;
    v_moved   int;
BEGIN
    SELECT IdMiasto INTO v_from_id FROM MIASTO WHERE Nazwa = p_from_city;
    SELECT IdMiasto INTO v_to_id   FROM MIASTO WHERE Nazwa = p_to_city;

    UPDATE OSOBA SET IdMiasto = v_to_id WHERE IdMiasto = v_from_id;
    v_moved := SQL%ROWCOUNT;

    DBMS_OUTPUT.PUT_LINE(v_moved || ' person(s) moved from "'
        || p_from_city || '" to "' || p_to_city || '".');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('One of the cities was not found.');
END;
/

EXEC MoveResidents('Warsaw', 'Krakow');


-- -------------------------------------------------------
-- TASK 4
-- Procedure that adds a new subject. Checks for duplicates.
-- -------------------------------------------------------
CREATE OR REPLACE PROCEDURE AddSubject
    (p_name   IN VARCHAR2,
     p_symbol IN VARCHAR2)
IS
    v_count int;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM PRZEDMIOT
    WHERE Nazwa = p_name OR Symbol = p_symbol;

    IF v_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Subject with this name or symbol already exists — nothing added.');
    ELSE
        INSERT INTO PRZEDMIOT (Nazwa, Symbol) VALUES (p_name, p_symbol);
        DBMS_OUTPUT.PUT_LINE('Subject "' || p_name || '" (' || p_symbol || ') has been added.');
    END IF;
END;
/

EXEC AddSubject('Artificial Intelligence', 'AI');


-- -------------------------------------------------------
-- TASK 5
-- Procedure that adds a new lecturer.
-- Uses SEQ_OSOBA and SEQ_DYDAKTYK sequences for PKs.
-- -------------------------------------------------------

-- Create sequences (run once):
-- CREATE SEQUENCE SEQ_OSOBA    START WITH 1 INCREMENT BY 1 NOCACHE;
-- CREATE SEQUENCE SEQ_DYDAKTYK START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE PROCEDURE AddLecturer
    (p_first_name  IN VARCHAR2,
     p_last_name   IN VARCHAR2,
     p_gender      IN CHAR,
     p_degree_name IN VARCHAR2)
IS
    v_degree_id  int;
    v_person_id  int;
    v_boss_id    int;
    v_count      int;
BEGIN
    -- Look up degree (NULL if not found)
    BEGIN
        SELECT IdStopien INTO v_degree_id FROM STOPIEN WHERE Nazwa = p_degree_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_degree_id := NULL;
            DBMS_OUTPUT.PUT_LINE('Degree "' || p_degree_name || '" not found — NULL stored.');
    END;

    -- Check for duplicate
    SELECT COUNT(*) INTO v_count
    FROM DYDAKTYK d
    JOIN OSOBA    o ON d.IdOsoba = o.IdOsoba
    WHERE o.Imie = p_first_name AND o.Nazwisko = p_last_name
      AND (d.IdStopien = v_degree_id OR (d.IdStopien IS NULL AND v_degree_id IS NULL));

    IF v_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Lecturer ' || p_first_name || ' ' || p_last_name
            || ' is already in the database.');
        RETURN;
    END IF;

    -- Look up boss
    SELECT d.IdOsoba INTO v_boss_id
    FROM DYDAKTYK d JOIN OSOBA o ON d.IdOsoba = o.IdOsoba
    WHERE o.Imie = 'Cezary' AND o.Nazwisko = 'Czosnek';

    -- Insert person
    SELECT SEQ_OSOBA.NEXTVAL INTO v_person_id FROM DUAL;
    INSERT INTO OSOBA (IdOsoba, Imie, Nazwisko, Plec)
    VALUES (v_person_id, p_first_name, p_last_name, p_gender);

    -- Insert lecturer
    INSERT INTO DYDAKTYK (IdOsoba, IdStopien, IdPrzelozony)
    VALUES (v_person_id, v_degree_id, v_boss_id);

    DBMS_OUTPUT.PUT_LINE('Lecturer ' || p_first_name || ' ' || p_last_name
        || ' added as a subordinate of Prof. Cezary Czosnek.');
END;
/

EXEC AddLecturer('Anna', 'Kowalska', 'F', 'doktor');
