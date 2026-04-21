-- ============================================================
-- Extras - PL/SQL Basic Programming Tasks
-- (Oracle PL/SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1
-- Declare a variable, assign the number of rows from OSOBA
-- and print the result.
-- -------------------------------------------------------
DECLARE
    v_count int;
BEGIN
    SELECT COUNT(*) INTO v_count FROM OSOBA;
    DBMS_OUTPUT.PUT_LINE('The table contains ' || v_count || ' records');
END;
/


-- -------------------------------------------------------
-- TASK 2
-- Count lecturers in DYDAKTYK.
-- If fewer than 16: insert Dr Celestyna Cykoria, hire her in
-- the Artificial Intelligence department, generate her PESEL.
-- Otherwise print that no vacancy is available.
--
-- Uses sequences SEQ_OSOBA and SEQ_DYDAKTYK for PKs.
-- -------------------------------------------------------

-- Create sequences if they do not exist (run once):
-- CREATE SEQUENCE SEQ_OSOBA    START WITH 1 INCREMENT BY 1 NOCACHE;
-- CREATE SEQUENCE SEQ_DYDAKTYK START WITH 1 INCREMENT BY 1 NOCACHE;

DECLARE
    v_count     int;
    v_person_id int;
    v_dept_id   int;
    v_degree_id int;
    v_pesel     VARCHAR2(11);
BEGIN
    SELECT COUNT(*) INTO v_count FROM DYDAKTYK;

    IF v_count < 16 THEN
        -- Generate new person id
        SELECT SEQ_OSOBA.NEXTVAL INTO v_person_id FROM DUAL;

        INSERT INTO OSOBA (IdOsoba, Imie, Nazwisko, Plec)
        VALUES (v_person_id, 'Celestyna', 'Cykoria', 'F');

        -- Look up degree
        SELECT IdStopien INTO v_degree_id FROM STOPIEN WHERE Nazwa = 'doktor';

        -- Insert lecturer record
        INSERT INTO DYDAKTYK (IdOsoba, IdStopien, Placa)
        VALUES (v_person_id, v_degree_id, 3000);

        -- Hire in Artificial Intelligence department
        SELECT IdKatedra INTO v_dept_id
        FROM KATEDRA
        WHERE Nazwa LIKE '%Sztuczna%Inteligencja%' OR Nazwa LIKE '%Artificial%Intelligence%';

        INSERT INTO DYDAKTYK_KATEDRA (IdOsoba, IdKatedra)
        VALUES (v_person_id, v_dept_id);

        -- Generate a PESEL (example static value; replace with real algorithm if needed)
        v_pesel := '80010100002';
        UPDATE OSOBA SET PESEL = v_pesel WHERE IdOsoba = v_person_id;

        DBMS_OUTPUT.PUT_LINE('Dr Celestyna Cykoria added with PESEL: ' || v_pesel);
        DBMS_OUTPUT.PUT_LINE('Assigned to the Artificial Intelligence department.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('No vacancy available — no data was inserted.');
    END IF;
END;
/


-- -------------------------------------------------------
-- TASK 3
-- Add a Gender column (CHAR(1)) to OSOBA if not present.
-- Using a cursor, fill the column based on the last letter
-- of the first name: 'a' = female, except 'Barnaba' = male.
-- -------------------------------------------------------

-- Add column (Oracle: no IF NOT EXISTS — use exception block)
BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE OSOBA ADD Plec CHAR(1)';
    DBMS_OUTPUT.PUT_LINE('Column Plec added to OSOBA.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1430 THEN  -- ORA-01430: column already exists
            DBMS_OUTPUT.PUT_LINE('Column Plec already exists — skipping ALTER.');
        ELSE
            RAISE;
        END IF;
END;
/

DECLARE
    CURSOR cur IS SELECT IdOsoba, Imie FROM OSOBA;
    v_gender CHAR(1);
BEGIN
    FOR rec IN cur LOOP
        IF SUBSTR(RTRIM(rec.Imie), -1) = 'a'
           AND RTRIM(rec.Imie) <> 'Barnaba'
        THEN
            v_gender := 'F';
        ELSE
            v_gender := 'M';
        END IF;

        UPDATE OSOBA SET Plec = v_gender WHERE IdOsoba = rec.IdOsoba;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Gender column filled based on first names.');
END;
/


-- -------------------------------------------------------
-- TASK 4
-- Using a cursor over REKRUTACJA, insert new records into
-- OSOBA and STUDENT.
-- Uses SEQ_OSOBA sequence for IdOsoba.
-- -------------------------------------------------------

-- Create REKRUTACJA if not present
BEGIN
    EXECUTE IMMEDIATE '
        CREATE TABLE REKRUTACJA (
            Imie            VARCHAR2(32),
            Nazwisko        VARCHAR2(32),
            DataUrodzenia   DATE,
            Obywatelstwo    VARCHAR2(16)
        )';
    DBMS_OUTPUT.PUT_LINE('REKRUTACJA table created.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN  -- ORA-00955: name already used
            DBMS_OUTPUT.PUT_LINE('REKRUTACJA already exists — skipping CREATE.');
        ELSE RAISE;
        END IF;
END;
/

INSERT INTO REKRUTACJA VALUES ('Adela',     'Ananas',      DATE '1997-02-15', 'Moldova');
INSERT INTO REKRUTACJA VALUES ('Alojzy',    'Arbuz',       DATE '1998-09-13', 'Ukraine');
INSERT INTO REKRUTACJA VALUES ('Barnaba',   'Burak',       DATE '1999-01-21', 'Poland');
INSERT INTO REKRUTACJA VALUES ('Benita',    'Brukiew',     DATE '1998-12-22', 'Germany');
INSERT INTO REKRUTACJA VALUES ('Cyprian',   'Czaber',      DATE '1996-08-30', 'Poland');
INSERT INTO REKRUTACJA VALUES ('Celestyna', 'Ciecierzyca', DATE '1995-06-03', 'Slovakia');
INSERT INTO REKRUTACJA VALUES ('Delfina',   'Durian',      DATE '1996-10-30', 'France');
INSERT INTO REKRUTACJA VALUES ('Dionizy',   'Daktyl',      DATE '1997-09-21', 'Greece');
COMMIT;

DECLARE
    CURSOR cur_recruit IS
        SELECT Imie, Nazwisko, DataUrodzenia, Obywatelstwo
        FROM REKRUTACJA;

    v_person_id  int;
    v_country_id int;
    v_gender     CHAR(1);
    v_max_index  int;
    v_index_no   VARCHAR2(12);
BEGIN
    -- Find current max index
    SELECT MAX(TO_NUMBER(SUBSTR(NrIndeksu, 2))) INTO v_max_index FROM STUDENT;
    v_max_index := NVL(v_max_index, 0);

    FOR rec IN cur_recruit LOOP
        -- Determine gender
        IF SUBSTR(RTRIM(rec.Imie), -1) = 'a'
           AND RTRIM(rec.Imie) <> 'Barnaba'
        THEN v_gender := 'F';
        ELSE v_gender := 'M';
        END IF;

        -- Look up country
        SELECT IdPanstwo INTO v_country_id
        FROM PANSTWO WHERE Nazwa = rec.Obywatelstwo;

        -- Insert person
        SELECT SEQ_OSOBA.NEXTVAL INTO v_person_id FROM DUAL;

        INSERT INTO OSOBA (IdOsoba, Imie, Nazwisko, DataUrodzenia, Plec, IdPanstwo)
        VALUES (v_person_id, rec.Imie, rec.Nazwisko,
                rec.DataUrodzenia, v_gender, v_country_id);

        -- Generate index number
        v_max_index := v_max_index + 1;
        v_index_no  := 's' || TO_CHAR(v_max_index);

        -- Insert student
        INSERT INTO STUDENT (IdOsoba, NrIndeksu, DataRekrutacji)
        VALUES (v_person_id, v_index_no, SYSDATE);

        DBMS_OUTPUT.PUT_LINE('Added: ' || rec.Imie || ' ' || rec.Nazwisko
            || ' | Index: ' || v_index_no);
    END LOOP;

    COMMIT;
END;
/
