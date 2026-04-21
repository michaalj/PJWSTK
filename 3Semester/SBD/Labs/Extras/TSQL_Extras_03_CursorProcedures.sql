-- ============================================================
-- Extras - T-SQL Procedures with Cursors
-- (Microsoft SQL Server / T-SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1
-- Procedure that iterates over all lecturers and adjusts
-- salaries:
--   - Below lower bound  → increase by 10%
--   - Above upper bound  → decrease by 10%
-- Bounds are provided as parameters.
-- Prints name and new salary for every changed record.
-- -------------------------------------------------------
CREATE OR ALTER PROCEDURE AdjustSalaries
    @LowerBound money,
    @UpperBound money
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PersonId  int;
    DECLARE @FirstName VARCHAR(32);
    DECLARE @LastName  VARCHAR(32);
    DECLARE @Salary    money;
    DECLARE @NewSalary money;

    DECLARE cur_lecturers CURSOR FOR
        SELECT d.IdOsoba, o.Imie, o.Nazwisko, d.Placa
        FROM DYDAKTYK d
        JOIN OSOBA    o ON d.IdOsoba = o.IdOsoba
        WHERE d.Placa < @LowerBound OR d.Placa > @UpperBound;

    OPEN cur_lecturers;
    FETCH NEXT FROM cur_lecturers INTO @PersonId, @FirstName, @LastName, @Salary;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @Salary < @LowerBound
            SET @NewSalary = ROUND(@Salary * 1.10, 2);
        ELSE
            SET @NewSalary = ROUND(@Salary * 0.90, 2);

        UPDATE DYDAKTYK SET Placa = @NewSalary WHERE IdOsoba = @PersonId;

        PRINT @FirstName + ' ' + @LastName
            + ': salary changed from ' + CAST(@Salary    AS VARCHAR(12))
            + ' to '                   + CAST(@NewSalary AS VARCHAR(12));

        FETCH NEXT FROM cur_lecturers INTO @PersonId, @FirstName, @LastName, @Salary;
    END;

    CLOSE cur_lecturers;
    DEALLOCATE cur_lecturers;
END;

EXEC AdjustSalaries 2500, 8000;


-- -------------------------------------------------------
-- TASK 2
-- Create SALARY_GRID table {IdDegree INT FK, Rate MONEY}.
-- Procedure fills it using a cursor:
--   - Minimum rate → engineer (highest IdStopien value)
--   - Each next lower IdStopien → rate +20%
-- After the procedure, assign rates to all lecturers
-- using a correlated UPDATE.
-- -------------------------------------------------------

IF OBJECT_ID('SALARY_GRID', 'U') IS NULL
BEGIN
    CREATE TABLE SALARY_GRID (
        IdStopien int  NOT NULL REFERENCES STOPIEN(IdStopien),
        Rate      money NOT NULL
    );
END;

CREATE OR ALTER PROCEDURE FillSalaryGrid
    @MinRate money
AS
BEGIN
    SET NOCOUNT ON;

    -- Clear existing data
    TRUNCATE TABLE SALARY_GRID;

    DECLARE @DegreeId    int;
    DECLARE @CurrentRate money;

    -- Start with the minimum rate for the engineer level
    -- (highest IdStopien value = lowest academic rank = engineer)
    SET @CurrentRate = @MinRate;

    DECLARE cur_degrees CURSOR FOR
        SELECT IdStopien FROM STOPIEN ORDER BY IdStopien DESC;

    OPEN cur_degrees;
    FETCH NEXT FROM cur_degrees INTO @DegreeId;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO SALARY_GRID (IdStopien, Rate) VALUES (@DegreeId, @CurrentRate);

        PRINT 'Degree id= ' + CAST(@DegreeId AS VARCHAR(5))
            + ' | Rate = ' + CAST(@CurrentRate AS VARCHAR(12));

        -- Each next (higher-ranked) degree gets +20%
        SET @CurrentRate = ROUND(@CurrentRate * 1.20, 2);

        FETCH NEXT FROM cur_degrees INTO @DegreeId;
    END;

    CLOSE cur_degrees;
    DEALLOCATE cur_degrees;

    PRINT 'Salary grid has been filled.';
END;

EXEC FillSalaryGrid 2000;

-- Correlated UPDATE: assign rates to all lecturers based on their degree
UPDATE DYDAKTYK
SET Placa = (
    SELECT Rate FROM SALARY_GRID sg WHERE sg.IdStopien = DYDAKTYK.IdStopien
)
WHERE IdStopien IS NOT NULL;

PRINT 'Lecturer salaries updated from the salary grid.';
