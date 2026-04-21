-- Lab 04 - T-SQL Basics (Microsoft SQL Server / T-SQL)

-- TASK 1
-- Declare a variable, assign the number of rows from T_Osoba
-- and print the result.
DECLARE @PersonCount int;
SELECT @PersonCount = COUNT(*) FROM T_Osoba;
PRINT 'The table contains ' + CAST(@PersonCount AS VARCHAR(5)) + ' people';


-- TASK 2
-- If the number of people is less than 7, insert a new person
-- 'Thomas Theramenes' and print a message. Otherwise print that
-- no data was inserted.
DECLARE @PersonCount int, @Id int;
SELECT @PersonCount = COUNT(*), @Id = MAX(Id) + 1 FROM T_Osoba;
IF @PersonCount < 7
BEGIN
    INSERT INTO T_Osoba (Id, Imie, Nazwisko) VALUES (@Id, 'Thomas', 'Theramenes');
    PRINT 'New person has been added';
END;
ELSE
    PRINT 'No data was inserted';


-- TASK 3
-- Procedure that returns all products cheaper than the given price.
CREATE PROCEDURE ProductsCheaperThan @Price money
AS
    SELECT nazwa, cena FROM T_Produkt WHERE cena < @Price;

EXEC ProductsCheaperThan 1.55;


-- TASK 4
-- Procedure that increases the price of all products by a given amount.
-- Default increase is 0.01. Prints the number of updated records.
CREATE PROCEDURE UpdatePrice @Increase money = 0.01
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE T_Produkt
    SET cena = cena + @Increase;
    PRINT 'Number of updated records: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
END;

EXEC UpdatePrice DEFAULT;


-- TASK 5
-- Procedure that registers a new purchase for a given customer
-- and returns the new purchase id via OUTPUT parameter.
CREATE PROCEDURE NewPurchase @Customer int, @PurchaseId int OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO T_Zakup ("data", klient) VALUES (GETDATE(), @Customer);
    SET @PurchaseId = @@IDENTITY;
    PRINT 'New purchase registered with id: ' + CAST(@PurchaseId AS VARCHAR(10));
END;

DECLARE @Purchase int;
EXEC NewPurchase 1, @Purchase OUTPUT;
PRINT 'Purchase id: ' + CAST(@Purchase AS VARCHAR(5));


-- TASK 6
-- Procedure that adds a product to an existing purchase.
-- Validates that the product, purchase exist and quantity > 0.
CREATE PROCEDURE AddProductToPurchase @Product int, @Quantity int, @Purchase int
AS
BEGIN
    SET NOCOUNT ON;
    IF @Product NOT IN (SELECT id FROM T_Produkt)
        PRINT 'Product with id ' + CAST(@Product AS VARCHAR(10)) + ' does not exist';
    ELSE IF @Purchase NOT IN (SELECT id FROM T_Zakup)
        PRINT 'Purchase with id ' + CAST(@Purchase AS VARCHAR(10)) + ' does not exist';
    ELSE IF @Quantity <= 0
        PRINT 'Quantity must be greater than 0';
    ELSE
    BEGIN
        INSERT INTO T_ListaProduktow VALUES (@Purchase, @Product, @Quantity);
        PRINT 'Product ' + CAST(@Product AS VARCHAR(10))
            + ' added to purchase ' + CAST(@Purchase AS VARCHAR(10))
            + ' with quantity: ' + CAST(@Quantity AS VARCHAR(10));
    END;
END;

DECLARE @Purchase int;
EXEC NewPurchase 3, @Purchase OUTPUT;
EXEC AddProductToPurchase 3, 13, @Purchase;
EXEC AddProductToPurchase 1, 6, @Purchase;


-- TASK 7
-- Procedure that returns an employee's name and last name via OUTPUT parameter.
CREATE PROCEDURE GetEmployeeData @EmployeeId int, @Output VARCHAR(50) OUTPUT
AS
BEGIN
    DECLARE @FirstName VARCHAR(50), @LastName VARCHAR(50);
    SELECT @FirstName = imie, @LastName = nazwisko
    FROM T_Pracownik p
    JOIN T_Osoba o ON p.id = o.id
    WHERE p.id = @EmployeeId;

    IF @FirstName IS NOT NULL
        SET @Output = 'Employee: ' + CAST(@FirstName AS VARCHAR(50)) + ' ' + CAST(@LastName AS VARCHAR(50));
    ELSE
        SET @Output = 'Employee with given id does not exist';
END;

DECLARE @Info VARCHAR(50);
EXEC GetEmployeeData 1, @Info OUTPUT;
PRINT @Info;


-- TASK 8
-- Procedure that inserts a new product. Validates that the category
-- exists and that the product name is unique.
CREATE PROCEDURE AddProduct @Name VARCHAR(40), @Price money, @Category VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Category NOT IN (SELECT nazwa FROM T_Kategoria)
        PRINT 'Given category does not exist, product was not added';
    ELSE IF @Name IN (SELECT nazwa FROM T_Produkt)
        PRINT 'Product with this name already exists';
    ELSE
    BEGIN
        DECLARE @Id int;
        SELECT @Id = MAX(id) + 1 FROM T_Produkt;
        INSERT INTO T_Produkt(Id, nazwa, cena, kategoria)
        VALUES (@Id, @Name, @Price, (SELECT id FROM T_Kategoria WHERE nazwa = @Category));
        PRINT 'Product ' + @Name + ' has been added';
    END;
END;

EXEC AddProduct 'dory', 8.09, 'fish';


-- TASK 9
-- Procedure that updates an employee's position.
-- Validates employee and position existence, prevents double assignment,
-- and enforces once-per-day update rule.
CREATE PROCEDURE UpdatePosition @EmployeeId int, @NewPosition int
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Date date = GETDATE();

    IF @EmployeeId NOT IN (SELECT id FROM T_Pracownik)
        PRINT 'Employee with given id does not exist';
    ELSE IF @NewPosition NOT IN (SELECT id FROM T_Stanowisko)
        PRINT 'Position with given id does not exist';
    ELSE IF @NewPosition = (
        SELECT stanowisko FROM T_Zatrudnienie
        WHERE pracownik = @EmployeeId AND do IS NULL
    )
        PRINT 'Employee is already assigned to this position';
    ELSE IF @Date IN (SELECT Do FROM T_Zatrudnienie WHERE pracownik = @EmployeeId)
        PRINT 'Changes were not saved, position can only be updated once per day';
    ELSE
    BEGIN
        UPDATE T_Zatrudnienie
        SET Do = @Date
        WHERE pracownik = @EmployeeId AND Do IS NULL;

        INSERT INTO T_Zatrudnienie (pracownik, stanowisko, od, do)
        VALUES (@EmployeeId, @NewPosition, @Date, NULL);

        PRINT 'Employee has been assigned to the new position';
    END;
END;

EXEC UpdatePosition 1, 3;