-- ============================================================
-- Extras - T-SQL Basic Programming Tasks
-- (Microsoft SQL Server / T-SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1
-- Declare a variable, assign the number of rows from OSOBA
-- and print the result.
-- -------------------------------------------------------
DECLARE @RowCount int;
SELECT @RowCount = COUNT(*) FROM OSOBA;
PRINT 'The table contains ' + CAST(@RowCount AS VARCHAR(10)) + ' records';


-- -------------------------------------------------------
-- TASK 2
-- Count lecturers in DYDAKTYK.
-- If fewer than 16: insert Dr Celestyna Cykoria, hire her in the
-- Artificial Intelligence department and generate her PESEL.
-- Otherwise print that no vacancy is available.
-- -------------------------------------------------------
DECLARE @LecturerCount int;
DECLARE @NewPersonId    int;
DECLARE @DeptId         int;
DECLARE @DegreeId       int;
DECLARE @PESEL          VARCHAR(11);

SELECT @LecturerCount = COUNT(*) FROM DYDAKTYK;

IF @LecturerCount < 16
BEGIN
    -- Insert into OSOBA first
    INSERT INTO OSOBA (Imie, Nazwisko, Plec)
    VALUES ('Celestyna', 'Cykoria', 'K');

    SET @NewPersonId = SCOPE_IDENTITY();

    -- Look up the degree id for 'doktor'
    SELECT @DegreeId = IdStopien FROM STOPIEN WHERE Nazwa = 'doktor';

    -- Insert into DYDAKTYK
    INSERT INTO DYDAKTYK (IdOsoba, IdStopien, Placa)
    VALUES (@NewPersonId, @DegreeId, 3000);

    -- Hire in the Artificial Intelligence department
    SELECT @DeptId = IdKatedra FROM KATEDRA WHERE Nazwa LIKE '%Sztuczna%Inteligencja%' OR Nazwa LIKE '%Artificial%Intelligence%';

    INSERT INTO DYDAKTYK_KATEDRA (IdOsoba, IdKatedra)
    VALUES (@NewPersonId, @DeptId);

    -- Generate PESEL (11 digits: YYMMDDXXXXK where K is a check digit placeholder)
    -- Format: birth date 1980-01-01 assumed; last digit 0=female (even)
    SET @PESEL = '80010100002';  -- example generated value; replace with real generator if available
    UPDATE OSOBA SET PESEL = @PESEL WHERE IdOsoba = @NewPersonId;

    PRINT 'Dr Celestyna Cykoria has been added to the database with PESEL: ' + @PESEL;
    PRINT 'She has been assigned to the Artificial Intelligence department.';
END
ELSE
    PRINT 'No vacancy available — no data was inserted.';


-- -------------------------------------------------------
-- TASK 3
-- Add a Gender column (Char(1)) to OSOBA if it does not exist.
-- Using a cursor, read first names and fill in Gender:
-- last letter 'a' → female ('F'), except 'Barnaba' → male ('M').
-- -------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'OSOBA' AND COLUMN_NAME = 'Plec'
)
BEGIN
    ALTER TABLE OSOBA ADD Plec CHAR(1) NULL;
    PRINT 'Column Plec added to OSOBA.';
END;

DECLARE @PersonId int, @FirstName VARCHAR(50), @Gender CHAR(1);

DECLARE cur_gender CURSOR FOR
    SELECT IdOsoba, Imie FROM OSOBA;

OPEN cur_gender;
FETCH NEXT FROM cur_gender INTO @PersonId, @FirstName;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF RIGHT(RTRIM(@FirstName), 1) = 'a' AND RTRIM(@FirstName) <> 'Barnaba'
        SET @Gender = 'F';
    ELSE
        SET @Gender = 'M';

    UPDATE OSOBA SET Plec = @Gender WHERE IdOsoba = @PersonId;

    FETCH NEXT FROM cur_gender INTO @PersonId, @FirstName;
END;

CLOSE cur_gender;
DEALLOCATE cur_gender;

PRINT 'Gender column has been filled based on first names.';


-- -------------------------------------------------------
-- TASK 4
-- Using a cursor over REKRUTACJA, insert new records into
-- OSOBA and STUDENT tables.
-- Assumptions:
--   - Gender determined by last letter of first name ('a' = female, except Barnaba)
--   - Citizenship mapped from REKRUTACJA.Obywatelstwo to OSOBA.IdPanstwo
--   - Recruitment date = today (GETDATE())
--   - Student index numbers: sequential, prefixed with 's'
-- -------------------------------------------------------

-- Create REKRUTACJA table (if not already present)
IF OBJECT_ID('REKRUTACJA', 'U') IS NULL
BEGIN
    CREATE TABLE REKRUTACJA (
        Imie            VARCHAR(32),
        Nazwisko        VARCHAR(32),
        DataUrodzenia   DATE,
        Obywatelstwo    VARCHAR(16)
    );
END;

-- Insert recruitment data
INSERT INTO REKRUTACJA (Imie, Nazwisko, DataUrodzenia, Obywatelstwo) VALUES
    ('Adela',     'Ananas',      '1997-02-15', 'Moldova'),
    ('Alojzy',    'Arbuz',       '1998-09-13', 'Ukraine'),
    ('Barnaba',   'Burak',       '1999-01-21', 'Poland'),
    ('Benita',    'Brukiew',     '1998-12-22', 'Germany'),
    ('Cyprian',   'Czaber',      '1996-08-30', 'Poland'),
    ('Celestyna', 'Ciecierzyca', '1995-06-03', 'Slovakia'),
    ('Delfina',   'Durian',      '1996-10-30', 'France'),
    ('Dionizy',   'Daktyl',      '1997-09-21', 'Greece');

-- Find the current max index number
DECLARE @MaxIndex    int;
DECLARE @NewPersonId int;
DECLARE @CountryId   int;
DECLARE @IndexNo     VARCHAR(12);
DECLARE @FirstName   VARCHAR(32);
DECLARE @LastName    VARCHAR(32);
DECLARE @BirthDate   DATE;
DECLARE @Country     VARCHAR(16);
DECLARE @Gender      CHAR(1);

SELECT @MaxIndex = MAX(CAST(RIGHT(RTRIM(NrIndeksu), LEN(NrIndeksu) - 1) AS int))
FROM STUDENT;

SET @MaxIndex = ISNULL(@MaxIndex, 0);

DECLARE cur_recruit CURSOR FOR
    SELECT Imie, Nazwisko, DataUrodzenia, Obywatelstwo
    FROM REKRUTACJA;

OPEN cur_recruit;
FETCH NEXT FROM cur_recruit INTO @FirstName, @LastName, @BirthDate, @Country;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- Determine gender
    IF RIGHT(RTRIM(@FirstName), 1) = 'a' AND RTRIM(@FirstName) <> 'Barnaba'
        SET @Gender = 'F';
    ELSE
        SET @Gender = 'M';

    -- Look up country id
    SELECT @CountryId = IdPanstwo FROM PANSTWO WHERE Nazwa = @Country;

    -- Insert into OSOBA
    INSERT INTO OSOBA (Imie, Nazwisko, DataUrodzenia, Plec)
    VALUES (@FirstName, @LastName, @BirthDate, @Gender);

    SET @NewPersonId = SCOPE_IDENTITY();

    -- Update citizenship
    UPDATE OSOBA SET IdPanstwo = @CountryId WHERE IdOsoba = @NewPersonId;

    -- Generate index number
    SET @MaxIndex = @MaxIndex + 1;
    SET @IndexNo  = 's' + CAST(@MaxIndex AS VARCHAR(11));

    -- Insert into STUDENT
    INSERT INTO STUDENT (IdOsoba, NrIndeksu, DataRekrutacji)
    VALUES (@NewPersonId, @IndexNo, GETDATE());

    PRINT 'Added student: ' + @FirstName + ' ' + @LastName + ' | Index: ' + @IndexNo;

    FETCH NEXT FROM cur_recruit INTO @FirstName, @LastName, @BirthDate, @Country;
END;

CLOSE cur_recruit;
DEALLOCATE cur_recruit;
