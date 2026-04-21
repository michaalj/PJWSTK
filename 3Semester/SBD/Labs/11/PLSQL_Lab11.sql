-- Lab 11 - PL/SQL Cursors (Oracle PL/SQL)

-- TASK 1
-- Using a cursor and LOOP, update product prices:
-- products more expensive than $2 decrease by 10%,
-- products cheaper than $1 increase by 5%.
-- Round to 2 decimal places.
DECLARE
    CURSOR cur IS
        SELECT nazwa, cena
        FROM T_Produkt
        WHERE cena NOT BETWEEN 1 AND 2;

    v_ProductName T_Produkt.nazwa%TYPE;
    v_Price       T_Produkt.cena%TYPE;
BEGIN
    OPEN cur;
    LOOP
        FETCH cur INTO v_ProductName, v_Price;
        EXIT WHEN cur%NOTFOUND;

        IF v_Price > 2 THEN
            v_Price := ROUND(v_Price * 0.9, 2);
        ELSE
            v_Price := ROUND(v_Price * 1.05, 2);
        END IF;

        UPDATE T_Produkt
        SET cena = v_Price
        WHERE nazwa = v_ProductName;

        DBMS_OUTPUT.PUT_LINE('Price of ' || v_ProductName
            || ' has been changed to: ' || v_Price || '$');
    END LOOP;
    CLOSE cur;
END;
/


-- TASK 2
-- Refactor task 1 into a procedure with price bounds as parameters.
-- Use CASE instead of IF.
CREATE OR REPLACE PROCEDURE ChangePrice
    (v_LowerBound T_Produkt.cena%TYPE,
     v_UpperBound T_Produkt.cena%TYPE)
IS
    CURSOR cur IS
        SELECT nazwa,
            CASE
                WHEN cena < v_LowerBound THEN ROUND(cena * 1.05, 2)
                WHEN cena > v_UpperBound THEN ROUND(cena * 0.9,  2)
                ELSE cena
            END
        FROM T_Produkt
        WHERE cena NOT BETWEEN v_LowerBound AND v_UpperBound;

    v_ProductName T_Produkt.nazwa%TYPE;
    v_Price       T_Produkt.cena%TYPE;
BEGIN
    OPEN cur;
    LOOP
        FETCH cur INTO v_ProductName, v_Price;
        EXIT WHEN cur%NOTFOUND;

        UPDATE T_Produkt
        SET cena = v_Price
        WHERE nazwa = v_ProductName;

        DBMS_OUTPUT.PUT_LINE('Price of ' || v_ProductName
            || ' has been changed to: ' || v_Price || '$');
    END LOOP;
    CLOSE cur;
END;
/

CALL ChangePrice(1, 2);


-- TASK 3
-- Create a new supply order for today and assign all products
-- that sold more than 10 units in December 2022.
-- Ordered quantity = 2x the sold quantity.
DECLARE
    CURSOR cur_products IS
        SELECT produkt, SUM(ilosc) * 2
        FROM T_ListaProduktow lp
        JOIN T_Zakup z ON z.id = lp.zakup
        WHERE EXTRACT(YEAR  FROM data) = 2022
          AND EXTRACT(MONTH FROM data) = 12
        GROUP BY lp.produkt
        HAVING SUM(ilosc) > 10;

    v_SupplyId  integer;
    v_ProductId T_Produkt.id%TYPE;
    v_Quantity  T_ListaProduktow.ilosc%TYPE;
BEGIN
    INSERT INTO T_Zaopatrzenie (data)
    VALUES (TO_DATE(current_date, 'DD-MM-YYYY'))
    RETURNING id INTO v_SupplyId;

    OPEN cur_products;
    LOOP
        FETCH cur_products INTO v_ProductId, v_Quantity;
        EXIT WHEN cur_products%NOTFOUND;

        INSERT INTO T_ZaopatrzenieProdukt
        VALUES (v_SupplyId, v_ProductId, v_Quantity);

        DBMS_OUTPUT.PUT_LINE('Ordered product ID= ' || v_ProductId
            || ' with quantity= ' || v_Quantity);
    END LOOP;
    CLOSE cur_products;
END;
/


-- TASK 4
-- Add a Bonus column to T_Pracownik.
-- Assign bonus to currently employed workers based on seniority in months:
-- bonus = salary * months / 100, min 6 months, max 30% of salary.
-- Uses a view for seniority calculation.
ALTER TABLE T_Pracownik
ADD Bonus NUMBER(8,2) NULL;

CREATE VIEW EmployeeSeniority(Employee, Seniority)
AS
    SELECT pracownik, ABS(TRUNC(MONTHS_BETWEEN(MIN(Od), current_date)))
    FROM T_Zatrudnienie
    WHERE pracownik IN (
        SELECT pracownik FROM T_Zatrudnienie WHERE Do IS NULL
    )
    GROUP BY pracownik;

DECLARE
    CURSOR cur_bonus IS
        SELECT pracownik,
            CASE
                WHEN Seniority < 5  THEN NULL
                WHEN Seniority > 30 THEN 30
                ELSE Seniority
            END AS bonus
        FROM EmployeeSeniority;

    v_EmployeeId integer;
    v_Bonus      T_Pracownik.pensja%TYPE;
BEGIN
    OPEN cur_bonus;
    LOOP
        FETCH cur_bonus INTO v_EmployeeId, v_Bonus;
        EXIT WHEN cur_bonus%NOTFOUND;

        UPDATE T_Pracownik
        SET Bonus = ROUND(pensja * v_Bonus / 100, 2)
        WHERE id = v_EmployeeId AND v_Bonus IS NOT NULL;

        DBMS_OUTPUT.PUT_LINE('Employee id= ' || v_EmployeeId
            || ' has a bonus of= ' || v_Bonus || '% of salary');
    END LOOP;
    CLOSE cur_bonus;
END;
/


-- TASK 5
-- Add a FavoriteProduct column to T_Osoba.
-- Using a cursor, assign each person's most purchased product (by total quantity).
ALTER TABLE T_Osoba
ADD Ulubiony_produkt integer null;

ALTER TABLE T_Osoba
ADD CONSTRAINT FK_Osoba_Produkt FOREIGN KEY (Ulubiony_produkt)
REFERENCES T_Produkt (Id);

DECLARE
    CURSOR cur_favorite IS
        SELECT o.id, p.id
        FROM T_Osoba o
        JOIN T_Zakup z ON o.id = z.klient
        JOIN T_ListaProduktow lp ON lp.zakup = z.id
        JOIN T_Produkt p ON lp.produkt = p.id
        WHERE p.id = (
            SELECT lp2.produkt
            FROM T_Zakup z2
            JOIN T_ListaProduktow lp2 ON z2.id = lp2.zakup
            WHERE o.id = z2.klient
            GROUP BY lp2.produkt
            ORDER BY SUM(lp2.ilosc) DESC
            FETCH FIRST 1 ROW ONLY
        )
        GROUP BY o.id, p.id;

    v_PersonId  integer;
    v_ProductId integer;
BEGIN
    OPEN cur_favorite;
    LOOP
        FETCH cur_favorite INTO v_PersonId, v_ProductId;
        EXIT WHEN cur_favorite%NOTFOUND;

        UPDATE T_Osoba
        SET Ulubiony_produkt = v_ProductId
        WHERE id = v_PersonId;

        DBMS_OUTPUT.PUT_LINE('Favorite product id= ' || v_ProductId
            || ' added for person id= ' || v_PersonId);
    END LOOP;
    CLOSE cur_favorite;
END;
/

-- Verification query:
SELECT o.nazwisko, p.nazwa AS "favorite product"
FROM T_Osoba o
LEFT JOIN T_Produkt p ON o.Ulubiony_produkt = p.id;