-- ============================================================
-- Extras - PL/SQL Triggers
-- (Oracle PL/SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1
-- Trigger that prevents deletion from OCENA.
-- -------------------------------------------------------
CREATE OR REPLACE TRIGGER TR_Ocena_PreventDelete
BEFORE DELETE ON OCENA
BEGIN
    raise_application_error(-20001, 'Deleting records from OCENA is not allowed.');
END;
/


-- -------------------------------------------------------
-- TASK 2
-- Trigger that prevents deletion of a lecturer who has
-- subordinates. Assumes single-row deletes.
-- -------------------------------------------------------
CREATE OR REPLACE TRIGGER TR_Dydaktyk_PreventDeleteIfHasSubordinates
BEFORE DELETE ON DYDAKTYK
FOR EACH ROW
DECLARE
    v_count int;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM DYDAKTYK WHERE IdPrzelozony = :OLD.IdOsoba;

    IF v_count > 0 THEN
        raise_application_error(-20002,
            'Cannot delete a lecturer who has subordinates.');
    END IF;
END;
/


-- -------------------------------------------------------
-- TASK 3
-- BEFORE INSERT trigger on STUDENT.
-- Auto-generates NrIndeksu if not provided.
-- -------------------------------------------------------
CREATE OR REPLACE TRIGGER TR_Student_GenerateIndex
BEFORE INSERT ON STUDENT
FOR EACH ROW
DECLARE
    v_index VARCHAR2(12);
BEGIN
    IF :NEW.NrIndeksu IS NULL THEN
        SELECT 's' || CAST(MAX(SUBSTR(NrIndeksu, 2)) + 1 AS VARCHAR2(11))
        INTO v_index
        FROM STUDENT;

        :NEW.NrIndeksu := v_index;
        DBMS_OUTPUT.PUT_LINE('Auto-generated index number: ' || v_index);
    END IF;
END;
/


-- -------------------------------------------------------
-- TASK 3 (Extended)
-- Extended trigger: also generates KontoWplat (bank account).
-- First 16 chars = fixed bank prefix; last 6 = virtual account.
-- Handles multi-row inserts (row-level trigger iterates each row).
-- -------------------------------------------------------

-- Add column if not present (run once):
-- ALTER TABLE STUDENT ADD KontoWplat CHAR(22);

CREATE OR REPLACE TRIGGER TR_Student_GenerateIndexAndAccount
BEFORE INSERT ON STUDENT
FOR EACH ROW
DECLARE
    v_index      VARCHAR2(12);
    v_max        int;
    v_virtual    VARCHAR2(6);
    v_bank_prefix CHAR(16) := '1234567890123456';
BEGIN
    -- Generate index if not provided
    IF :NEW.NrIndeksu IS NULL THEN
        SELECT NVL(MAX(TO_NUMBER(SUBSTR(NrIndeksu, 2))), 0) + 1
        INTO v_max FROM STUDENT;

        v_index        := 's' || TO_CHAR(v_max);
        :NEW.NrIndeksu := v_index;
    ELSE
        v_max := TO_NUMBER(SUBSTR(:NEW.NrIndeksu, 2));
    END IF;

    -- Generate bank account virtual suffix (zero-padded 6 digits)
    v_virtual      := LPAD(TO_CHAR(v_max), 6, '0');
    :NEW.KontoWplat := v_bank_prefix || v_virtual;

    DBMS_OUTPUT.PUT_LINE('Index: ' || :NEW.NrIndeksu
        || ' | Account: ' || :NEW.KontoWplat);
END;
/


-- -------------------------------------------------------
-- TASK 4
-- BEFORE INSERT OR UPDATE trigger on DYDAKTYK.
-- If new salary < 2000, automatically correct it to 2000.
-- -------------------------------------------------------
CREATE OR REPLACE TRIGGER TR_Dydaktyk_MinimumSalary
BEFORE INSERT OR UPDATE OF Placa ON DYDAKTYK
FOR EACH ROW
BEGIN
    IF :NEW.Placa < 2000 THEN
        DBMS_OUTPUT.PUT_LINE('Salary below 2000 — corrected to 2000.');
        :NEW.Placa := 2000;
    END IF;
END;
/


-- -------------------------------------------------------
-- TASK 5
-- Create BUDZET table; keep it always current.
-- Trigger on DYDAKTYK updates BUDZET after every DML.
-- -------------------------------------------------------

BEGIN
    EXECUTE IMMEDIATE '
        CREATE TABLE BUDZET (
            Wartosc          NUMBER(12,2) NOT NULL,
            DataAktualizacji DATE         NOT NULL
        )';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN NULL;
        ELSE RAISE;
        END IF;
END;
/

-- Initial value (single statement using INSERT ... SELECT):
INSERT INTO BUDZET (Wartosc, DataAktualizacji)
SELECT SUM(Placa), SYSDATE FROM DYDAKTYK;

COMMIT;

-- Trigger to keep BUDZET in sync
CREATE OR REPLACE TRIGGER TR_Dydaktyk_UpdateBudzet
AFTER INSERT OR UPDATE OR DELETE ON DYDAKTYK
DECLARE
    v_total NUMBER(12,2);
BEGIN
    SELECT NVL(SUM(Placa), 0) INTO v_total FROM DYDAKTYK;

    UPDATE BUDZET SET Wartosc = v_total, DataAktualizacji = SYSDATE
    WHERE NULL IS NULL;  -- WHERE clause to suppress "no rows updated" warning

    DBMS_OUTPUT.PUT_LINE('BUDZET updated to: ' || v_total);
END;
/


-- -------------------------------------------------------
-- TASK 6
-- Create ROCZNIK {Rok INT UNIQUE, Liczba INT, DataAktualizacji DATE}.
-- Trigger on STUDENT keeps ROCZNIK current after every DML.
-- -------------------------------------------------------

BEGIN
    EXECUTE IMMEDIATE '
        CREATE TABLE ROCZNIK (
            Rok              int  UNIQUE NOT NULL,
            Liczba           int         NOT NULL,
            DataAktualizacji DATE        NOT NULL
        )';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN NULL;
        ELSE RAISE;
        END IF;
END;
/

CREATE OR REPLACE TRIGGER TR_Student_UpdateRocznik
AFTER INSERT OR UPDATE OR DELETE ON STUDENT
DECLARE
    CURSOR cur IS
        SELECT EXTRACT(YEAR FROM DataRekrutacji) AS Rok, COUNT(*) AS Liczba
        FROM STUDENT
        GROUP BY EXTRACT(YEAR FROM DataRekrutacji);
    v_count int;
BEGIN
    -- Full recalculation (correct for multi-row operations)
    FOR rec IN cur LOOP
        SELECT COUNT(*) INTO v_count FROM ROCZNIK WHERE Rok = rec.Rok;

        IF v_count > 0 THEN
            UPDATE ROCZNIK
            SET Liczba = rec.Liczba, DataAktualizacji = SYSDATE
            WHERE Rok = rec.Rok;
        ELSE
            INSERT INTO ROCZNIK (Rok, Liczba, DataAktualizacji)
            VALUES (rec.Rok, rec.Liczba, SYSDATE);
        END IF;
    END LOOP;

    -- Remove years that no longer have any students
    DELETE FROM ROCZNIK
    WHERE Rok NOT IN (
        SELECT DISTINCT EXTRACT(YEAR FROM DataRekrutacji) FROM STUDENT
    );

    DBMS_OUTPUT.PUT_LINE('ROCZNIK updated.');
END;
/
