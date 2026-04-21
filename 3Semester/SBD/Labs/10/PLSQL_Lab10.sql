-- Lab 10 - PL/SQL (Oracle PL/SQL)

-- TASK 1
-- Declare a variable, assign the number of rows from T_Osoba
-- and print the result using DBMS_OUTPUT.
DECLARE
    V_PersonCount int;
BEGIN
    SELECT COUNT(*) INTO V_PersonCount FROM T_Osoba;
    DBMS_OUTPUT.PUT_LINE('The table contains ' || V_PersonCount || ' people');
END;
/


-- TASK 2
-- If the number of people is less than 11, insert a new person
-- 'Henry Hippias' and print a message. Otherwise print that no data was inserted.
-- The new id = MAX(id) + 1.
DECLARE
    V_PersonCount int;
    V_NewId       T_Osoba.id%TYPE;
    V_Info        VARCHAR2(100);
BEGIN
    SELECT COUNT(*) INTO V_PersonCount FROM T_Osoba;

    IF V_PersonCount < 11 THEN
        SELECT MAX(id) + 1 INTO V_NewId FROM T_Osoba;
        INSERT INTO T_Osoba(Id, Imie, Nazwisko) VALUES (V_NewId, 'Henry', 'Hippias');
        V_Info := 'A new person was added with id = ' || V_NewId;
    ELSE
        V_Info := 'No person was added';
    END IF;

    DBMS_OUTPUT.PUT_LINE(V_Info);
END;
/


-- TASK 3
-- Anonymous block with exception handling.
-- Handle: no_data_found, too_many_rows, dup_val_on_index, and OTHERS.
-- Uncomment one operation at a time to test each exception.
DECLARE
    v_name T_Produkt.nazwa%TYPE;
BEGIN
    -- Test no_data_found:
    -- SELECT nazwa INTO v_name FROM T_Produkt WHERE id = 15;

    -- Test too_many_rows:
    -- SELECT nazwa INTO v_name FROM T_Produkt WHERE id IN (1, 2, 3);

    -- Test dup_val_on_index:
    -- INSERT INTO T_Produkt VALUES (1, 'newproduct', 2.07, 1);

    -- Test OTHERS (division by zero):
    SELECT 10/0 INTO v_name FROM DUAL;

EXCEPTION
    WHEN no_data_found THEN
        DBMS_OUTPUT.PUT_LINE('Record not found');
    WHEN too_many_rows THEN
        DBMS_OUTPUT.PUT_LINE('More than one record found');
    WHEN dup_val_on_index THEN
        DBMS_OUTPUT.PUT_LINE('Unique constraint violation');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Other error');
END;
/


-- TASK 4
-- Procedure that increases the price of all products by a given amount.
-- Default increase is 0.01. Prints the number of updated records.
CREATE OR REPLACE PROCEDURE UpdatePrice
    (v_increase T_Produkt.cena%TYPE DEFAULT 0.01)
IS
BEGIN
    UPDATE T_Produkt
    SET cena = cena + v_increase;
    DBMS_OUTPUT.PUT_LINE('Number of updated records: ' || SQL%ROWCOUNT);
END;
/

CALL UpdatePrice();
CALL UpdatePrice(0.05);


-- TASK 5
-- Procedure that returns an employee's first and last name via OUT parameters.
-- If the employee does not exist, prints a message.
CREATE OR REPLACE PROCEDURE GetEmployeeData
    (v_Id        T_Pracownik.id%TYPE,
     v_FirstName OUT T_Osoba.imie%TYPE,
     v_LastName  OUT T_Osoba.nazwisko%TYPE)
IS
BEGIN
    -- id in T_Pracownik is both PK and FK, so it matches id in T_Osoba
    SELECT imie, nazwisko INTO v_FirstName, v_LastName
    FROM T_Osoba WHERE id = v_Id;
EXCEPTION
    WHEN no_data_found THEN
        DBMS_OUTPUT.PUT_LINE('Employee with given id does not exist');
END;
/

DECLARE
    v_FirstNameOut T_Osoba.imie%TYPE;
    v_LastNameOut  T_Osoba.nazwisko%TYPE;
BEGIN
    GetEmployeeData(10, v_FirstNameOut, v_LastNameOut);
    IF v_FirstNameOut IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('First name: ' || v_FirstNameOut
            || ', Last name: ' || v_LastNameOut);
    END IF;
END;
/


-- TASK 6
-- Procedure that registers a new purchase for a given customer (today's date)
-- and returns the new purchase id via an OUT parameter.
CREATE OR REPLACE PROCEDURE NewPurchase
    (v_CustomerId  T_Osoba.id%TYPE,
     v_PurchaseId  OUT T_Zakup.id%TYPE)
IS
BEGIN
    INSERT INTO T_Zakup (data, klient)
    VALUES (TO_DATE(current_date, 'DD-MM-YYYY'), v_CustomerId)
    RETURNING id INTO v_PurchaseId;

    DBMS_OUTPUT.PUT_LINE('New purchase registered with id: ' || v_PurchaseId);
END;
/

DECLARE
    v_id int;
BEGIN
    NewPurchase(1, v_id);
    DBMS_OUTPUT.PUT_LINE('Purchase id returned by OUT parameter: ' || v_id);
END;
/


-- TASK 7
-- Procedure that adds a product to an existing purchase.
-- Validates product/purchase existence and quantity > 0.
-- If the product already exists in the purchase, increases the quantity.
CREATE OR REPLACE PROCEDURE AddProductToPurchase
    (v_ProductId  T_Produkt.id%TYPE,
     v_Quantity   int,
     v_PurchaseId T_Zakup.id%TYPE)
IS
    v_cntProduct         int;
    v_cntPurchase        int;
    v_cntProductInPurchase int;
BEGIN
    SELECT COUNT(*) INTO v_cntPurchase  FROM T_Zakup        WHERE id = v_PurchaseId;
    SELECT COUNT(*) INTO v_cntProduct   FROM T_Produkt      WHERE id = v_ProductId;
    SELECT COUNT(*) INTO v_cntProductInPurchase
        FROM T_ListaProduktow WHERE zakup = v_PurchaseId AND produkt = v_ProductId;

    IF v_Quantity <= 0 THEN
        DBMS_OUTPUT.PUT_LINE('Quantity must be greater than 0');
    ELSIF v_cntProduct <= 0 THEN
        DBMS_OUTPUT.PUT_LINE('Given product does not exist');
    ELSIF v_cntPurchase <= 0 THEN
        DBMS_OUTPUT.PUT_LINE('Given purchase does not exist');
    ELSIF v_cntProductInPurchase > 0 THEN
        UPDATE T_ListaProduktow
        SET ilosc = ilosc + v_Quantity
        WHERE zakup = v_PurchaseId AND produkt = v_ProductId;
        DBMS_OUTPUT.PUT_LINE('Increased quantity of product: ' || v_ProductId
            || ' in purchase: ' || v_PurchaseId || ' by ' || v_Quantity);
    ELSE
        INSERT INTO T_ListaProduktow(zakup, produkt, ilosc)
        VALUES (v_PurchaseId, v_ProductId, v_Quantity);
        DBMS_OUTPUT.PUT_LINE('Added product ' || v_ProductId
            || ' to purchase ' || v_PurchaseId
            || ' with quantity: ' || v_Quantity);
    END IF;
END;
/

-- Usage example: customer id=1 buys product id=1 twice (quantity 1 each time)
DECLARE
    v_id int;
BEGIN
    NewPurchase(1, v_id);
    AddProductToPurchase(1, 1, v_id);
    AddProductToPurchase(1, 1, v_id);
END;
/


-- TASK 8
-- Procedure that updates an employee's position.
-- Closes the old position (sets "Do" to today), opens the new one.
-- Validates: employee exists, position exists, not already assigned,
-- and enforces once-per-day update rule.
CREATE OR REPLACE PROCEDURE UpdatePosition
    (v_EmployeeId  T_Pracownik.id%TYPE,
     v_PositionId  T_Stanowisko.id%TYPE)
IS
    v_cntEmployee         int;
    v_cntPosition         int;
    v_cntCurrentPosition  int;
    v_cntTodayUpdate      int;
BEGIN
    SELECT COUNT(*) INTO v_cntEmployee FROM T_Pracownik WHERE id = v_EmployeeId;
    IF v_cntEmployee < 1 THEN
        DBMS_OUTPUT.PUT_LINE('Employee with given id does not exist');
        RETURN;
    END IF;

    SELECT COUNT(*) INTO v_cntPosition FROM T_Stanowisko WHERE id = v_PositionId;
    IF v_cntPosition < 1 THEN
        DBMS_OUTPUT.PUT_LINE('Position with given id does not exist');
        RETURN;
    END IF;

    SELECT COUNT(*) INTO v_cntCurrentPosition
    FROM T_Zatrudnienie
    WHERE stanowisko = v_PositionId AND pracownik = v_EmployeeId AND do IS NULL;
    IF v_cntCurrentPosition > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Employee is already assigned to this position');
        RETURN;
    END IF;

    SELECT COUNT(*) INTO v_cntTodayUpdate
    FROM T_Zatrudnienie
    WHERE pracownik = v_EmployeeId
      AND Do = TO_CHAR(SYSDATE, 'YYYY-MM-DD');
    IF v_cntTodayUpdate >= 1 THEN
        DBMS_OUTPUT.PUT_LINE('Changes were not saved, position can only be updated once per day for a given employee');
        RETURN;
    END IF;

    UPDATE T_Zatrudnienie
    SET Do = TO_CHAR(SYSDATE, 'YYYY-MM-DD')
    WHERE pracownik = v_EmployeeId AND Do IS NULL;

    INSERT INTO T_Zatrudnienie
    VALUES (v_EmployeeId, v_PositionId, TO_CHAR(SYSDATE, 'YYYY-MM-DD'), NULL);

    DBMS_OUTPUT.PUT_LINE('Employee id= ' || v_EmployeeId
        || ' has been assigned to position id= ' || v_PositionId);
END;
/