-- ============================================================
-- Extras - T-SQL Stored Procedures
-- (Microsoft SQL Server / T-SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1
-- Procedure returning student data (first name, last name,
-- city, index number) for a given recruitment year.
-- -------------------------------------------------------
CREATE OR ALTER PROCEDURE GetStudentsByYear
    @Year int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        o.Imie          AS FirstName,
        o.Nazwisko      AS LastName,
        m.Nazwa         AS City,
        s.NrIndeksu     AS IndexNumber
    FROM STUDENT s
    JOIN OSOBA   o ON s.IdOsoba  = o.IdOsoba
    JOIN MIASTO  m ON o.IdMiasto = m.IdMiasto
    WHERE YEAR(s.DataRekrutacji) = @Year
    ORDER BY o.Nazwisko, o.Imie;
END;

EXEC GetStudentsByYear 2023;


-- -------------------------------------------------------
-- TASK 2
-- Procedure returning the number of students for a given
-- recruitment year — demonstrated in 3 ways:
--   a) OUTPUT parameter
--   b) RETURN value
--   c) ResultSet
-- -------------------------------------------------------

-- a) OUTPUT parameter
CREATE OR ALTER PROCEDURE GetStudentCountOutput
    @Year    int,
    @Count   int OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @Count = COUNT(*)
    FROM STUDENT
    WHERE YEAR(DataRekrutacji) = @Year;
END;

DECLARE @n int;
EXEC GetStudentCountOutput 2023, @n OUTPUT;
PRINT 'Number of students (OUTPUT): ' + CAST(@n AS VARCHAR(10));


-- b) RETURN value
CREATE OR ALTER PROCEDURE GetStudentCountReturn
    @Year int
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Count int;
    SELECT @Count = COUNT(*) FROM STUDENT WHERE YEAR(DataRekrutacji) = @Year;
    RETURN @Count;
END;

DECLARE @ret int;
EXEC @ret = GetStudentCountReturn 2023;
PRINT 'Number of students (RETURN): ' + CAST(@ret AS VARCHAR(10));


-- c) ResultSet
CREATE OR ALTER PROCEDURE GetStudentCountResultSet
    @Year int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS StudentCount
    FROM STUDENT
    WHERE YEAR(DataRekrutacji) = @Year;
END;

EXEC GetStudentCountResultSet 2023;


-- -------------------------------------------------------
-- TASK 3
-- Procedure that moves people (OSOBA) from one city to
-- another. Both city names are provided as parameters.
-- Prints how many people were moved and between which cities.
-- -------------------------------------------------------
CREATE OR ALTER PROCEDURE MoveResidents
    @FromCity VARCHAR(64),
    @ToCity   VARCHAR(64)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FromId   int;
    DECLARE @ToId     int;
    DECLARE @Moved    int;

    SELECT @FromId = IdMiasto FROM MIASTO WHERE Nazwa = @FromCity;
    SELECT @ToId   = IdMiasto FROM MIASTO WHERE Nazwa = @ToCity;

    IF @FromId IS NULL
    BEGIN
        PRINT 'Source city "' + @FromCity + '" not found.';
        RETURN;
    END;
    IF @ToId IS NULL
    BEGIN
        PRINT 'Destination city "' + @ToCity + '" not found.';
        RETURN;
    END;

    UPDATE OSOBA SET IdMiasto = @ToId WHERE IdMiasto = @FromId;
    SET @Moved = @@ROWCOUNT;

    PRINT CAST(@Moved AS VARCHAR(10)) + ' person(s) moved from "'
        + @FromCity + '" to "' + @ToCity + '".';
END;

EXEC MoveResidents 'Warsaw', 'Krakow';


-- -------------------------------------------------------
-- TASK 4
-- Procedure that adds a new subject (PRZEDMIOT) to the
-- database. Checks for duplicate name or symbol first.
-- -------------------------------------------------------
CREATE OR ALTER PROCEDURE AddSubject
    @Name   VARCHAR(64),
    @Symbol VARCHAR(16)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM PRZEDMIOT WHERE Nazwa = @Name OR Symbol = @Symbol)
    BEGIN
        PRINT 'Subject with this name or symbol already exists — nothing was added.';
        RETURN;
    END;

    INSERT INTO PRZEDMIOT (Nazwa, Symbol) VALUES (@Name, @Symbol);
    PRINT 'Subject "' + @Name + '" (' + @Symbol + ') has been added.';
END;

EXEC AddSubject 'Artificial Intelligence', 'AI';


-- -------------------------------------------------------
-- TASK 5
-- Procedure that adds a new lecturer (DYDAKTYK) to the
-- database. Parameters: first name, last name, gender,
-- academic degree name.
-- Rules:
--   - If the lecturer already exists (same name + degree), skip.
--   - If the degree is not found, insert NULL for IdStopien.
--   - Make the new lecturer a subordinate of Prof. Cezary Czosnek.
-- -------------------------------------------------------
CREATE OR ALTER PROCEDURE AddLecturer
    @FirstName  VARCHAR(32),
    @LastName   VARCHAR(32),
    @Gender     CHAR(1),
    @DegreeName VARCHAR(32)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @DegreeId    int;
    DECLARE @PersonId    int;
    DECLARE @BossId      int;

    -- Look up degree
    SELECT @DegreeId = IdStopien FROM STOPIEN WHERE Nazwa = @DegreeName;
    IF @DegreeId IS NULL
        PRINT 'Degree "' + @DegreeName + '" not found — NULL will be stored.';

    -- Look up the boss (Prof. Cezary Czosnek)
    SELECT @BossId = d.IdOsoba
    FROM DYDAKTYK d
    JOIN OSOBA    o ON d.IdOsoba = o.IdOsoba
    WHERE o.Imie = 'Cezary' AND o.Nazwisko = 'Czosnek';

    -- Check if this lecturer already exists
    IF EXISTS (
        SELECT 1
        FROM DYDAKTYK d
        JOIN OSOBA    o ON d.IdOsoba = o.IdOsoba
        WHERE o.Imie = @FirstName AND o.Nazwisko = @LastName
          AND d.IdStopien = @DegreeId
    )
    BEGIN
        PRINT 'Lecturer ' + @FirstName + ' ' + @LastName + ' is already in the database.';
        RETURN;
    END;

    -- Insert into OSOBA
    INSERT INTO OSOBA (Imie, Nazwisko, Plec)
    VALUES (@FirstName, @LastName, @Gender);
    SET @PersonId = SCOPE_IDENTITY();

    -- Insert into DYDAKTYK
    INSERT INTO DYDAKTYK (IdOsoba, IdStopien, IdPrzelozony)
    VALUES (@PersonId, @DegreeId, @BossId);

    PRINT 'Lecturer ' + @FirstName + ' ' + @LastName + ' has been added'
        + ' as a subordinate of Prof. Cezary Czosnek.';
END;

EXEC AddLecturer 'Anna', 'Kowalska', 'F', 'doktor';
