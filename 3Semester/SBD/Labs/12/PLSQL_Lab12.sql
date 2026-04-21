-- Lab 12 - PL/SQL Triggers (Oracle PL/SQL)

-- TASK 1
-- BEFORE DELETE trigger that prevents deletion from T_ListaProduktow.
CREATE OR REPLACE TRIGGER TR_ListaProduktow_Delete
BEFORE DELETE
ON T_ListaProduktow
BEGIN
    raise_application_error(-20001, 'Cannot delete records from T_ListaProduktow');
END;
/


-- TASK 2
-- Extend trigger from task 1 (row-level) to also display which record failed.
-- Uses :OLD pseudo-record.
CREATE OR REPLACE TRIGGER TR_ListaProduktow_Delete
BEFORE DELETE
ON T_ListaProduktow
FOR EACH ROW
BEGIN
    raise_application_error(-20001,
        'Cannot delete records from T_ListaProduktow. '
        || 'Deletion of record for purchase= ' || :OLD.zakup
        || ' and product= ' || :OLD.produkt || ' failed');
END;
/


-- TASK 3
-- Drop trigger from tasks 1 & 2, then create an AFTER DELETE trigger on T_Zakup
-- that removes all related rows from T_ListaProduktow.
DROP TRIGGER TR_ListaProduktow_Delete;

CREATE OR REPLACE TRIGGER TR_Purchase_AfterDelete
AFTER DELETE
ON T_Zakup
FOR EACH ROW
BEGIN
    DELETE FROM T_ListaProduktow WHERE zakup = :OLD.id;
    DBMS_OUTPUT.PUT_LINE('Purchase id= ' || :OLD.id || ' has been deleted');
END;
/


-- TASK 4
-- BEFORE INSERT OR UPDATE trigger on T_Pracownik.
-- Prevents salary > 10000 from being inserted or updated.
CREATE OR REPLACE TRIGGER TR_Employee_SalaryCheck
BEFORE INSERT OR UPDATE
ON T_Pracownik
FOR EACH ROW
    WHEN (NEW.pensja > 10000)
BEGIN
    raise_application_error(-20001, 'Salary too high, DML operation failed');
END;
/


-- TASK 5
-- BEFORE UPDATE OF cena trigger on T_Produkt.
-- Prevents price from being decreased.
CREATE OR REPLACE TRIGGER TR_Product_PriceCheck
BEFORE UPDATE OF cena
ON T_Produkt
REFERENCING OLD AS o NEW AS n
FOR EACH ROW
    WHEN (n.cena < o.cena)
BEGIN
    raise_application_error(-20001, 'Cannot decrease the price');
END;
/


-- TASK 6
-- Drop trigger from task 5, then create a single combined trigger on T_Produkt:
-- INSERT: price cannot exceed 100
-- UPDATE: price cannot be increased
-- DELETE: remove all related rows from T_ListaProduktow
DROP TRIGGER TR_Product_PriceCheck;

CREATE OR REPLACE TRIGGER TR_Product_Combined
BEFORE INSERT OR UPDATE OR DELETE
ON T_Produkt
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        IF :NEW.cena > 100 THEN
            raise_application_error(-20001, 'Price cannot exceed 100');
        END IF;

    ELSIF UPDATING THEN
        IF :NEW.cena > :OLD.cena THEN
            raise_application_error(-20001, 'Cannot increase the price of products');
        END IF;

    ELSE  -- DELETING
        DELETE FROM T_ListaProduktow WHERE produkt = :OLD.id;
        DBMS_OUTPUT.PUT_LINE('All records for product id= '
            || :OLD.id || ' removed from T_ListaProduktow');
    END IF;
END;
/


-- TASK 7
-- BEFORE INSERT trigger on T_Osoba.
-- Prevents inserting a person if someone with the same last name already exists.
CREATE OR REPLACE TRIGGER TR_Person_UniqueLastName
BEFORE INSERT
ON T_Osoba
FOR EACH ROW
DECLARE
    v_count integer;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM T_Osoba WHERE nazwisko = :NEW.nazwisko;

    IF v_count > 0 THEN
        raise_application_error(-20001, 'A person with this last name already exists');
    ELSE
        DBMS_OUTPUT.PUT_LINE(:NEW.nazwisko || ' has been successfully added');
    END IF;
END;
/


-- TASK 8
-- BEFORE UPDATE trigger on T_Zatrudnienie.
-- Only "Do" column can be modified, only when currently NULL,
-- and "Do" cannot be earlier than "Od".
ALTER SESSION SET nls_date_format = 'DD-MM-YYYY';

CREATE OR REPLACE TRIGGER TR_Employment_UpdateCheck
BEFORE UPDATE
ON T_Zatrudnienie
FOR EACH ROW
BEGIN
    IF UPDATING('pracownik') OR UPDATING('stanowisko') OR UPDATING('od') THEN
        raise_application_error(-20001, 'Only the "Do" column can be modified');
    ELSE
        IF :OLD.Do IS NOT NULL THEN
            raise_application_error(-20001, '"Do" can only be modified when it is NULL');
        ELSIF :NEW.Do < :OLD.Od THEN
            raise_application_error(-20001, '"Do" date cannot be earlier than "Od" date');
        ELSE
            DBMS_OUTPUT.PUT_LINE('T_Zatrudnienie has been updated');
        END IF;
    END IF;
END;
/


-- TASK 9
-- Trigger that keeps T_SprzedaneProdukty always up to date
-- after any INSERT, UPDATE or DELETE on T_ListaProduktow.

CREATE OR REPLACE TRIGGER TR_ListaProduktow_SyncValue
AFTER INSERT OR UPDATE OR DELETE
ON T_ListaProduktow
DECLARE
    v_value NUMBER(8,2);
BEGIN
    SELECT SUM(cena * ilosc) INTO v_value
    FROM T_ListaProduktow lp
    JOIN T_Produkt p ON lp.produkt = p.id;

    UPDATE T_SprzedaneProdukty
    SET wartosc = v_value
    WHERE NULL IS NULL;  -- WHERE clause to suppress the "no rows updated" warning
END;
/


-- TASK 10
-- Create a view with employee data, then create an INSTEAD OF INSERT trigger
-- that handles inserts into the view by managing T_Osoba, T_Pracownik,
-- T_Stanowisko and T_Zatrudnienie appropriately.

CREATE OR REPLACE VIEW V_Employee AS
    SELECT o.imie, o.nazwisko, p.pensja, s.nazwa AS stanowisko
    FROM T_Pracownik p
    JOIN T_Osoba o ON p.id = o.id
    JOIN T_Zatrudnienie z ON z.pracownik = p.id AND z.do IS NULL
    JOIN T_Stanowisko s ON z.stanowisko = s.id;

CREATE OR REPLACE TRIGGER TR_VEmployee_InsteadOfInsert
INSTEAD OF INSERT
ON V_Employee
FOR EACH ROW
DECLARE
    v_PersonId       integer;
    v_PositionId     integer;
    v_cntEmployees   integer;
    v_cntEmployment  integer;
    v_today          date := TO_DATE(TO_CHAR(current_date, 'YYYY-MM-DD'), 'YYYY-MM-DD');
BEGIN
    -- Check if person already exists
    BEGIN
        SELECT id INTO v_PersonId
        FROM T_Osoba
        WHERE imie = :NEW.imie AND nazwisko = :NEW.nazwisko;
    EXCEPTION
        WHEN no_data_found THEN
            v_PersonId := NULL;
    END;

    -- Insert person if not exists
    IF v_PersonId IS NULL THEN
        SELECT MAX(id) + 1 INTO v_PersonId FROM T_Osoba;
        INSERT INTO T_Osoba(Id, Imie, Nazwisko)
        VALUES (v_PersonId, :NEW.imie, :NEW.nazwisko);
        DBMS_OUTPUT.PUT_LINE('New person added with id= ' || v_PersonId);
    END IF;

    -- Check if employee record exists
    SELECT COUNT(*) INTO v_cntEmployees FROM T_Pracownik WHERE id = v_PersonId;

    IF v_cntEmployees < 1 THEN
        INSERT INTO T_Pracownik(Id, pensja, szef) VALUES (v_PersonId, :NEW.pensja, NULL);
        DBMS_OUTPUT.PUT_LINE('New employee added with id= ' || v_PersonId);
    ELSE
        UPDATE T_Pracownik SET pensja = :NEW.pensja WHERE id = v_PersonId;
        DBMS_OUTPUT.PUT_LINE('Updated salary for employee id= ' || v_PersonId);
    END IF;

    -- Check if position exists
    BEGIN
        SELECT id INTO v_PositionId FROM T_Stanowisko WHERE nazwa = :NEW.stanowisko;
    EXCEPTION
        WHEN no_data_found THEN
            v_PositionId := NULL;
    END;

    IF v_PositionId IS NULL THEN
        SELECT COUNT(*) + 1 INTO v_PositionId FROM T_Stanowisko;
        INSERT INTO T_Stanowisko(Id, nazwa) VALUES (v_PositionId, :NEW.stanowisko);
        DBMS_OUTPUT.PUT_LINE('New position created with name= ' || :NEW.stanowisko);
    END IF;

    -- Check if employee is already assigned to this position
    SELECT COUNT(*) INTO v_cntEmployment
    FROM T_Zatrudnienie
    WHERE pracownik = v_PersonId AND stanowisko = v_PositionId AND Do IS NULL;

    IF v_cntEmployment < 1 THEN
        -- Close old position if any
        UPDATE T_Zatrudnienie
        SET do = v_today
        WHERE pracownik = v_PersonId AND do IS NULL;

        -- Assign new position
        INSERT INTO T_Zatrudnienie(pracownik, stanowisko, od, do)
        VALUES (v_PersonId, v_PositionId, v_today, NULL);

        DBMS_OUTPUT.PUT_LINE('Employment history updated for employee id= ' || v_PersonId);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Employee is already assigned to this position');
    END IF;
END;
/

-- Test inserts:
-- INSERT INTO V_Employee VALUES ('Mark', 'Clearchus', 9999, 'cashier');
-- INSERT INTO V_Employee VALUES ('Mark', 'Clearchus', 9999, 'boss');
-- INSERT INTO V_Employee VALUES ('Matthew', 'Mindarus', 8675, 'janitor');
-- INSERT INTO V_Employee VALUES ('Matthew', 'Mindarus', 8675, 'security');
-- INSERT INTO V_Employee VALUES ('Matthew', 'Mindarus', 9999, 'security');