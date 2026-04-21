-- Lab 06 - T-SQL Triggers (Microsoft SQL Server / T-SQL)

-- TASK 1
-- INSTEAD OF DELETE trigger that prevents deletion from T_ListaProduktow.
CREATE TRIGGER TR_ListaProduktow_Delete
ON T_ListaProduktow
INSTEAD OF DELETE
AS
    RAISERROR('Cannot delete records from T_ListaProduktow', 16, 1);


-- TASK 2
-- Extend trigger from task 1 to also display which record failed to be deleted.
-- Uses the Deleted virtual table.
ALTER TRIGGER TR_ListaProduktow_Delete
ON T_ListaProduktow
INSTEAD OF DELETE
AS
BEGIN
    DECLARE @PurchaseId int, @ProductId int, @Info VARCHAR(130);
    SELECT @PurchaseId = zakup, @ProductId = produkt FROM Deleted;

    SET @Info = 'Cannot delete records from T_ListaProduktow. '
        + 'Deletion of record for purchase= ' + CAST(@PurchaseId AS VARCHAR(5))
        + ' and product= ' + CAST(@ProductId AS VARCHAR(5)) + ' failed.';

    RAISERROR(@Info, 16, 1);
END;


-- TASK 3
-- INSTEAD OF INSERT trigger on T_Produkt.
-- Raises error if primary key already exists, otherwise inserts and prints confirmation.
-- Uses TRY CATCH instead of IF.
CREATE TRIGGER TR_Produkt_Insert
ON T_Produkt
INSTEAD OF INSERT
AS
BEGIN
    DECLARE @Id int, @Name VARCHAR(30), @Price money, @Category int;
    SELECT @Id = id, @Name = nazwa, @Price = cena, @Category = kategoria FROM Inserted;

    BEGIN TRY
        INSERT INTO T_Produkt(Id, nazwa, cena, kategoria)
        VALUES (@Id, @Name, @Price, @Category);
        PRINT(@Name + ' has been added');
    END TRY
    BEGIN CATCH
        RAISERROR('Primary key constraint violated, record was not added', 16, 1);
    END CATCH;
END;


-- TASK 4
-- AFTER INSERT trigger on T_Osoba.
-- Prevents inserting a person if someone with the same last name already exists.
CREATE TRIGGER TR_Osoba_Insert
ON T_Osoba
AFTER INSERT
AS
BEGIN
    DECLARE @Id int, @LastName VARCHAR(50);
    SELECT @Id = id, @LastName = nazwisko FROM Inserted;

    IF @LastName IN (SELECT nazwisko FROM T_Osoba WHERE id <> @Id)
    BEGIN
        RAISERROR('A person with this last name already exists, record was not added', 16, 1);
        ROLLBACK;
    END;
    ELSE
        PRINT(@LastName + ' has been successfully added');
END;


-- TASK 5
-- Refactor trigger from task 4 to INSTEAD OF INSERT.
ALTER TRIGGER TR_Osoba_Insert
ON T_Osoba
INSTEAD OF INSERT
AS
BEGIN
    DECLARE @Id int, @FirstName VARCHAR(50), @LastName VARCHAR(50);
    SELECT @Id = id, @FirstName = imie, @LastName = nazwisko FROM Inserted;

    IF @LastName IN (SELECT nazwisko FROM T_Osoba WHERE id <> @Id)
        RAISERROR('A person with this last name already exists, record was not added', 16, 1)
    ELSE
    BEGIN
        INSERT INTO T_Osoba(Id, Imie, Nazwisko) VALUES (@Id, @FirstName, @LastName);
        PRINT(@LastName + ' has been successfully added');
    END;
END;


-- TASK 6
-- AFTER INSERT trigger on T_Pracownik.
-- Automatically assigns boss (id=2) if none is provided.
CREATE TRIGGER TR_Employee_Insert
ON T_Pracownik
AFTER INSERT
AS
BEGIN
    DECLARE @Boss int;
    SELECT @Boss = szef FROM Inserted;

    IF @Boss IS NULL
        UPDATE T_Pracownik
        SET szef = 2
        FROM T_Pracownik p
        JOIN Inserted i ON p.id = i.id;
END;


-- TASK 7
-- FOR INSERT, UPDATE trigger on T_Pracownik.
-- Prevents salary >= 10000 from being inserted or updated.
CREATE TRIGGER TR_Employee_Salary
ON T_Pracownik
FOR INSERT, UPDATE
AS
BEGIN
    DECLARE @Salary money;
    SELECT @Salary = pensja FROM Inserted;

    IF @Salary >= 10000
    BEGIN
        RAISERROR('Salary too high, DML operation failed', 16, 1);
        ROLLBACK;
    END;
END;


-- TASK 8
-- FOR UPDATE trigger on T_Zatrudnienie.
-- Only allows modifying the "Do" column, only when it is NULL,
-- and only with a date not earlier than "Od".
CREATE TRIGGER TR_Employment_Update
ON T_Zatrudnienie
FOR UPDATE
AS
BEGIN
    IF UPDATE(pracownik) OR UPDATE(stanowisko) OR UPDATE(od)
    BEGIN
        RAISERROR('Only the "Do" column can be modified', 16, 1);
        ROLLBACK;
    END;
    ELSE IF (SELECT Do FROM Deleted) IS NOT NULL
    BEGIN
        RAISERROR('The "Do" column can only be modified when it is NULL', 16, 1);
        ROLLBACK;
    END;
    ELSE IF EXISTS (SELECT 1 FROM Inserted WHERE Do < Od)
    BEGIN
        RAISERROR('"Do" date cannot be earlier than "Od" date', 16, 1);
        ROLLBACK;
    END;
END;


-- TASK 9
-- FOR INSERT trigger on T_Zatrudnienie.
-- Rules: no manual "Do" value, no duplicate active position,
-- no "Od" earlier than any existing date, auto-close previous position.
CREATE TRIGGER TR_Employment_Insert
ON T_Zatrudnienie
FOR INSERT
AS
BEGIN
    DECLARE @Position int, @Employee int, @DateFrom date, @DateTo date;
    SELECT @Employee = pracownik, @Position = stanowisko,
           @DateFrom = Od, @DateTo = Do
    FROM Inserted;

    IF @DateTo IS NOT NULL
    BEGIN
        RAISERROR('Cannot manually set a value for "Do", record was not added', 16, 1);
        ROLLBACK;
    END;
    ELSE IF @Position IN (
        SELECT stanowisko FROM T_Zatrudnienie
        WHERE pracownik = @Employee AND Od <> @DateFrom AND Do IS NULL
    )
    BEGIN
        RAISERROR('Employee is already assigned to this position, record was not added', 16, 1);
        ROLLBACK;
    END;
    ELSE IF @DateFrom < ANY (
        SELECT IIF(Do IS NULL, Od, Do)
        FROM T_Zatrudnienie
        WHERE pracownik = @Employee
    )
    BEGIN
        RAISERROR('"Od" date cannot be earlier than other "Od"/"Do" dates for this employee, record was not added', 16, 1);
        ROLLBACK;
    END;
    ELSE
        UPDATE T_Zatrudnienie
        SET Do = @DateFrom
        WHERE pracownik = @Employee AND stanowisko <> @Position AND Do IS NULL;
END;


-- TASK 10
-- Trigger that keeps T_SprzedaneProdukty always up to date
-- after any INSERT, UPDATE or DELETE on T_ListaProduktow.

-- Guard trigger to ensure T_SprzedaneProdukty has only one record:
CREATE TRIGGER TR_SprzedaneProdukty
ON T_SprzedaneProdukty
AFTER INSERT, DELETE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Deleted)
    BEGIN
        RAISERROR('Cannot delete record from this table', 16, 1);
        ROLLBACK;
    END;
    ELSE IF (SELECT COUNT(*) FROM T_SprzedaneProdukty) > 0
    BEGIN
        RAISERROR('Table cannot have more than 1 record', 16, 1);
        ROLLBACK;
    END;
END;

-- Helper procedure that recalculates the total value:
CREATE PROCEDURE UpdateSoldProductsValue
AS
BEGIN
    DECLARE @Value money;
    SELECT @Value = SUM(lp.ilosc * p.cena)
    FROM T_ListaProduktow lp
    JOIN T_Produkt p ON lp.produkt = p.id;

    UPDATE T_SprzedaneProdukty
    SET wartosc = ISNULL(@Value, 0);

    PRINT('Value in T_SprzedaneProdukty has been updated');
END;

-- Main trigger that fires on changes to T_ListaProduktow:
CREATE TRIGGER TR_ListaProduktow_SyncValue
ON T_ListaProduktow
AFTER INSERT, UPDATE, DELETE
AS
    EXEC UpdateSoldProductsValue;