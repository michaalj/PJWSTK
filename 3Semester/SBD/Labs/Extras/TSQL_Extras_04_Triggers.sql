-- ============================================================
-- Extras - T-SQL Triggers
-- (Microsoft SQL Server / T-SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1
-- Trigger that prevents deletion of any record from OCENA.
-- -------------------------------------------------------
CREATE OR ALTER TRIGGER TR_Ocena_PreventDelete
ON OCENA
INSTEAD OF DELETE
AS
BEGIN
    RAISERROR('Deleting records from OCENA is not allowed.', 16, 1);
END;


-- -------------------------------------------------------
-- TASK 2
-- Trigger that prevents deletion of a lecturer (DYDAKTYK)
-- who has subordinates. Assumes single-row deletes and that
-- the hierarchy is not enforced by a FK constraint.
-- -------------------------------------------------------
CREATE OR ALTER TRIGGER TR_Dydaktyk_PreventDeleteIfHasSubordinates
ON DYDAKTYK
INSTEAD OF DELETE
AS
BEGIN
    DECLARE @DeletedId int;
    SELECT @DeletedId = IdOsoba FROM Deleted;

    IF EXISTS (SELECT 1 FROM DYDAKTYK WHERE IdPrzelozony = @DeletedId)
    BEGIN
        RAISERROR('Cannot delete a lecturer who has subordinates.', 16, 1);
    END
    ELSE
    BEGIN
        DELETE FROM DYDAKTYK WHERE IdOsoba = @DeletedId;
        PRINT 'Lecturer deleted successfully.';
    END;
END;


-- -------------------------------------------------------
-- TASK 3
-- Trigger that auto-generates a student index number on INSERT
-- into STUDENT if none was provided.
-- NOTE: The NOT NULL constraint on NrIndeksu must be removed
-- (or be nullable) for this trigger to fire before the
-- constraint check.
-- -------------------------------------------------------
CREATE OR ALTER TRIGGER TR_Student_GenerateIndex
ON STUDENT
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PersonId    int;
    DECLARE @IndexNo     VARCHAR(12);
    DECLARE @RecruitDate DATE;
    DECLARE @MaxIndex    int;
    DECLARE @ProvidedIdx VARCHAR(12);

    SELECT @PersonId    = IdOsoba,
           @ProvidedIdx = NrIndeksu,
           @RecruitDate = DataRekrutacji
    FROM Inserted;

    IF @ProvidedIdx IS NULL OR RTRIM(@ProvidedIdx) = ''
    BEGIN
        SELECT @MaxIndex = MAX(CAST(RIGHT(RTRIM(NrIndeksu), LEN(NrIndeksu) - 1) AS int))
        FROM STUDENT
        WHERE NrIndeksu LIKE 's%';

        SET @MaxIndex = ISNULL(@MaxIndex, 0) + 1;
        SET @IndexNo  = 's' + CAST(@MaxIndex AS VARCHAR(11));
        PRINT 'Auto-generated index number: ' + @IndexNo;
    END
    ELSE
        SET @IndexNo = @ProvidedIdx;

    INSERT INTO STUDENT (IdOsoba, NrIndeksu, DataRekrutacji)
    VALUES (@PersonId, @IndexNo, @RecruitDate);
END;


-- -------------------------------------------------------
-- TASK 3 (Extended)
-- Extended version of task 3: also generates a KontoWplat
-- (bank account number) for each new student.
-- First 16 chars = fixed bank prefix; last 6 chars = virtual
-- account based on index number. Handles multi-row inserts.
-- -------------------------------------------------------

-- First add the column if it does not exist:
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'STUDENT' AND COLUMN_NAME = 'KontoWplat'
)
    ALTER TABLE STUDENT ADD KontoWplat CHAR(22) NULL;

CREATE OR ALTER TRIGGER TR_Student_GenerateIndexAndAccount
ON STUDENT
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PersonId    int;
    DECLARE @ProvidedIdx VARCHAR(12);
    DECLARE @RecruitDate DATE;
    DECLARE @IndexNo     VARCHAR(12);
    DECLARE @Account     CHAR(22);
    DECLARE @MaxIndex    int;
    DECLARE @VirtualPart VARCHAR(6);

    DECLARE @BankPrefix CHAR(16) = '1234567890123456'; -- fixed bank code

    -- Cursor over all inserted rows (handles multi-row INSERT)
    DECLARE cur_ins CURSOR FOR
        SELECT IdOsoba, NrIndeksu, DataRekrutacji FROM Inserted;

    OPEN cur_ins;
    FETCH NEXT FROM cur_ins INTO @PersonId, @ProvidedIdx, @RecruitDate;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Generate index number if not provided
        IF @ProvidedIdx IS NULL OR RTRIM(@ProvidedIdx) = ''
        BEGIN
            SELECT @MaxIndex = MAX(CAST(RIGHT(RTRIM(NrIndeksu), LEN(NrIndeksu) - 1) AS int))
            FROM STUDENT WHERE NrIndeksu LIKE 's%';

            SET @MaxIndex = ISNULL(@MaxIndex, 0) + 1;
            SET @IndexNo  = 's' + CAST(@MaxIndex AS VARCHAR(11));
        END
        ELSE
        BEGIN
            SET @IndexNo  = @ProvidedIdx;
            SET @MaxIndex = CAST(RIGHT(RTRIM(@IndexNo), LEN(@IndexNo) - 1) AS int);
        END;

        -- Generate virtual account suffix (zero-padded 6 digits)
        SET @VirtualPart = RIGHT('000000' + CAST(@MaxIndex AS VARCHAR(6)), 6);
        SET @Account     = @BankPrefix + @VirtualPart;

        INSERT INTO STUDENT (IdOsoba, NrIndeksu, DataRekrutacji, KontoWplat)
        VALUES (@PersonId, @IndexNo, @RecruitDate, @Account);

        PRINT 'Index: ' + @IndexNo + ' | Account: ' + @Account;

        FETCH NEXT FROM cur_ins INTO @PersonId, @ProvidedIdx, @RecruitDate;
    END;

    CLOSE cur_ins;
    DEALLOCATE cur_ins;
END;


-- -------------------------------------------------------
-- TASK 4
-- INSTEAD OF INSERT OR UPDATE trigger on DYDAKTYK.
-- If new salary < 2000, automatically set it to 2000.
-- -------------------------------------------------------
CREATE OR ALTER TRIGGER TR_Dydaktyk_MinimumSalary
ON DYDAKTYK
INSTEAD OF INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Inserted WHERE Placa < 2000)
        PRINT 'Salary below 2000 detected — value will be corrected to 2000.';

    IF EXISTS (SELECT 1 FROM Deleted)
    BEGIN
        -- UPDATE path
        UPDATE d
        SET d.Placa       = CASE WHEN i.Placa < 2000 THEN 2000 ELSE i.Placa END,
            d.IdStopien   = i.IdStopien,
            d.IdPrzelozony = i.IdPrzelozony
        FROM DYDAKTYK d
        JOIN Inserted i ON d.IdOsoba = i.IdOsoba;
    END
    ELSE
    BEGIN
        -- INSERT path
        INSERT INTO DYDAKTYK (IdOsoba, IdStopien, IdPrzelozony, Placa)
        SELECT IdOsoba, IdStopien, IdPrzelozony,
               CASE WHEN Placa < 2000 THEN 2000 ELSE Placa END
        FROM Inserted;
    END;
END;


-- -------------------------------------------------------
-- TASK 5
-- Create BUDZET table and keep it always up to date.
-- BUDZET always has exactly one row with the total salary.
-- Trigger fires on INSERT, UPDATE, DELETE on DYDAKTYK.
-- -------------------------------------------------------

IF OBJECT_ID('BUDZET', 'U') IS NULL
BEGIN
    CREATE TABLE BUDZET (
        Wartosc         money    NOT NULL,
        DataAktualizacji datetime NOT NULL DEFAULT GETDATE()
    );
END;

-- Calculate and store the initial value (single statement)
MERGE BUDZET AS target
USING (SELECT SUM(Placa) AS Total FROM DYDAKTYK) AS src
ON 1 = 1
WHEN MATCHED THEN
    UPDATE SET Wartosc = src.Total, DataAktualizacji = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (Wartosc, DataAktualizacji) VALUES (src.Total, GETDATE());

-- Trigger to keep BUDZET in sync
CREATE OR ALTER TRIGGER TR_Dydaktyk_UpdateBudzet
ON DYDAKTYK
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE BUDZET
    SET Wartosc          = (SELECT ISNULL(SUM(Placa), 0) FROM DYDAKTYK),
        DataAktualizacji = GETDATE();

    PRINT 'BUDZET updated.';
END;


-- -------------------------------------------------------
-- TASK 6
-- Create ROCZNIK {Rok INT UNIQUE, Liczba INT, DataAktualizacji DATE}.
-- Trigger on STUDENT keeps ROCZNIK always current
-- (student count per recruitment year) after every INSERT,
-- UPDATE or DELETE.
-- -------------------------------------------------------

IF OBJECT_ID('ROCZNIK', 'U') IS NULL
BEGIN
    CREATE TABLE ROCZNIK (
        Rok              int  UNIQUE NOT NULL,
        Liczba           int         NOT NULL,
        DataAktualizacji date        NOT NULL
    );
END;

CREATE OR ALTER TRIGGER TR_Student_UpdateRocznik
ON STUDENT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Full recalculation (simpler and correct for multi-row operations)
    MERGE ROCZNIK AS target
    USING (
        SELECT YEAR(DataRekrutacji) AS Rok, COUNT(*) AS Liczba
        FROM STUDENT
        GROUP BY YEAR(DataRekrutacji)
    ) AS src ON target.Rok = src.Rok
    WHEN MATCHED THEN
        UPDATE SET Liczba = src.Liczba, DataAktualizacji = GETDATE()
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (Rok, Liczba, DataAktualizacji) VALUES (src.Rok, src.Liczba, GETDATE())
    WHEN NOT MATCHED BY SOURCE THEN
        DELETE;

    PRINT 'ROCZNIK updated.';
END;
