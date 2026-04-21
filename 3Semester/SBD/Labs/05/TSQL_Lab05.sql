-- Lab 05 - T-SQL Cursors (Microsoft SQL Server / T-SQL)

-- TASK 1
-- Using a cursor, update product prices:
-- products more expensive than $2 decrease by 10%,
-- products cheaper than $1 increase by 5%.
-- Use WHILE loop and @@FETCH_STATUS.
SET NOCOUNT ON;
DECLARE moj_kursor CURSOR FOR
    SELECT nazwa, cena FROM T_Produkt WHERE cena NOT BETWEEN 1 AND 2;

DECLARE @Name VARCHAR(30), @Price money;
OPEN moj_kursor;
FETCH NEXT FROM moj_kursor INTO @Name, @Price;

WHILE @@Fetch_status = 0
BEGIN
    IF @Price < 1
        SET @Price += ROUND(@Price * 0.05, 2)
    ELSE
        SET @Price -= ROUND(@Price * 0.1, 2)

    UPDATE T_Produkt
    SET cena = @Price
    WHERE nazwa = @Name;

    PRINT('Price of ' + @Name + ' has been changed to: ' + CAST(@Price AS VARCHAR(5)) + '$.');

    FETCH NEXT FROM moj_kursor INTO @Name, @Price;
END;

CLOSE moj_kursor;
DEALLOCATE moj_kursor;


-- TASK 2
-- Refactor task 1 into a procedure with price bounds as parameters.
-- Use CASE instead of IF.
CREATE PROCEDURE ChangePrice @LowerBound money, @UpperBound money
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE moj_kursor CURSOR FOR
        SELECT nazwa,
            CASE
                WHEN cena < @LowerBound THEN ROUND(cena + (cena * 0.05), 2)
                WHEN cena > @UpperBound THEN ROUND(cena - (cena * 0.1), 2)
                ELSE cena
            END
        FROM T_Produkt
        WHERE cena NOT BETWEEN @LowerBound AND @UpperBound;

    DECLARE @Name VARCHAR(30), @Price money;
    OPEN moj_kursor;
    FETCH NEXT FROM moj_kursor INTO @Name, @Price;

    WHILE @@Fetch_status = 0
    BEGIN
        UPDATE T_Produkt
        SET cena = @Price
        WHERE nazwa = @Name;

        PRINT('Price of ' + @Name + ' has been changed to: ' + CAST(@Price AS VARCHAR(5)) + '$.');

        FETCH NEXT FROM moj_kursor INTO @Name, @Price;
    END;

    CLOSE moj_kursor;
    DEALLOCATE moj_kursor;
END;

EXEC ChangePrice 1, 2;


-- TASK 3
-- Create a new supply order for today and assign all products
-- that sold more than 10 units in December 2022.
-- Ordered quantity = 2x the sold quantity.
SET NOCOUNT ON;
DECLARE supply CURSOR FOR
    SELECT produkt, SUM(ilosc)
    FROM T_ListaProduktow lp
    JOIN T_Zakup z ON lp.zakup = z.id
    WHERE MONTH(z."Data") = 12 AND YEAR(z."Data") = 2022
    GROUP BY produkt
    HAVING SUM(ilosc) > 10;

INSERT INTO T_Zaopatrzenie("Data") VALUES (GETDATE());
DECLARE @ProductId int, @Quantity int, @SupplyId int = @@IDENTITY;

OPEN supply;
FETCH NEXT FROM supply INTO @ProductId, @Quantity;

WHILE @@Fetch_status = 0
BEGIN
    INSERT INTO T_ZaopatrzenieProdukt VALUES (@SupplyId, @ProductId, @Quantity * 2);
    PRINT('Ordered product ID= ' + CAST(@ProductId AS VARCHAR(5))
        + ' with quantity= ' + CAST(@Quantity * 2 AS VARCHAR(5)));
    FETCH NEXT FROM supply INTO @ProductId, @Quantity;
END;

CLOSE supply;
DEALLOCATE supply;


-- TASK 4
-- Add a Bonus column to T_Pracownik.
-- Assign bonus to currently employed workers based on seniority in months:
-- bonus = salary * months / 100, min 6 months, max 30% of salary.
-- Uses a view for seniority calculation.
ALTER TABLE T_Pracownik
ADD Bonus money NULL;

CREATE VIEW EmployeeSeniority(Employee, Seniority)
AS
    SELECT pracownik, DATEDIFF(MONTH, MIN(Od), GETDATE())
    FROM T_Zatrudnienie
    WHERE pracownik IN (
        SELECT pracownik FROM T_Zatrudnienie WHERE Do IS NULL
    )
    GROUP BY pracownik;

SET NOCOUNT ON;
DECLARE employee_bonus CURSOR FOR
    SELECT pracownik,
        CASE
            WHEN Seniority < 5  THEN NULL
            WHEN Seniority > 30 THEN 30
            ELSE Seniority
        END AS bonus
    FROM EmployeeSeniority;

DECLARE @EmployeeId int, @Bonus int;
OPEN employee_bonus;
FETCH NEXT FROM employee_bonus INTO @EmployeeId, @Bonus;

WHILE @@Fetch_status = 0
BEGIN
    UPDATE T_Pracownik
    SET Bonus = ROUND(pensja * @Bonus / 100, 2)
    WHERE id = @EmployeeId AND @Bonus IS NOT NULL;

    PRINT('Employee id= ' + CAST(@EmployeeId AS VARCHAR(5))
        + ' has a bonus of= ' + CAST(@Bonus AS VARCHAR(5)) + '% of salary');

    FETCH NEXT FROM employee_bonus INTO @EmployeeId, @Bonus;
END;

CLOSE employee_bonus;
DEALLOCATE employee_bonus;


-- TASK 5
-- Add a FavoriteProduct column to T_Osoba.
-- Using a cursor, assign each person's most purchased product.
ALTER TABLE T_Osoba
ADD Ulubiony_produkt int null,
CONSTRAINT FK_Osoba_Produkt FOREIGN KEY (Ulubiony_produkt)
REFERENCES T_Produkt (Id);

DECLARE favorite_product CURSOR FOR
    SELECT o.id, p.id
    FROM T_Osoba o
    JOIN T_Zakup z ON o.id = z.klient
    JOIN T_ListaProduktow lp ON lp.zakup = z.id
    JOIN T_Produkt p ON lp.produkt = p.id
    WHERE p.id = (
        SELECT TOP(1) lp2.produkt
        FROM T_Zakup z2
        JOIN T_ListaProduktow lp2 ON z2.id = lp2.zakup
        WHERE o.id = z2.klient
        GROUP BY lp2.produkt
        ORDER BY SUM(lp2.ilosc) DESC
    )
    GROUP BY o.id, p.id;

SET NOCOUNT ON;
DECLARE @PersonId int, @ProductId int;
OPEN favorite_product;
FETCH NEXT FROM favorite_product INTO @PersonId, @ProductId;

WHILE @@Fetch_status = 0
BEGIN
    UPDATE T_Osoba
    SET Ulubiony_produkt = @ProductId
    WHERE id = @PersonId;

    PRINT('Favorite product id= ' + CAST(@ProductId AS VARCHAR(5))
        + ' added for person id= ' + CAST(@PersonId AS VARCHAR(5)));

    FETCH NEXT FROM favorite_product INTO @PersonId, @ProductId;
END;

CLOSE favorite_product;
DEALLOCATE favorite_product;

-- Verification query:
SELECT o.nazwisko, p.nazwa AS "favorite product"
FROM T_Osoba o
LEFT JOIN T_Produkt p ON o.Ulubiony_produkt = p.id;