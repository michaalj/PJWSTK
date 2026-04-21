-- ============================================================
-- Extras - T-SQL Additional Tasks
-- (Microsoft SQL Server / T-SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1a
-- Add WYDZIAL table with auto-increment PK.
-- -------------------------------------------------------
IF OBJECT_ID('WYDZIAL', 'U') IS NULL
BEGIN
    CREATE TABLE WYDZIAL (
        IdWydzial int         NOT NULL IDENTITY(1,1) PRIMARY KEY,
        Wydzial   VARCHAR(64) NOT NULL
    );
    PRINT 'Table WYDZIAL created.';
END;


-- -------------------------------------------------------
-- TASK 1b
-- Insert 3 sample faculties.
-- -------------------------------------------------------
INSERT INTO WYDZIAL (Wydzial) VALUES
    ('Database Systems'),
    ('Software Engineering'),
    ('Artificial Intelligence');


-- -------------------------------------------------------
-- TASK 1c
-- Add a Dean column to WYDZIAL referencing DYDAKTYK.
-- -------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'WYDZIAL' AND COLUMN_NAME = 'IdDziekan'
)
BEGIN
    ALTER TABLE WYDZIAL
        ADD IdDziekan int NULL
        REFERENCES DYDAKTYK(IdOsoba);
    PRINT 'Column IdDziekan added to WYDZIAL.';
END;


-- -------------------------------------------------------
-- TASK 1d
-- Procedure that assigns a dean to a faculty.
-- The person must be a lecturer with a doctoral degree.
-- -------------------------------------------------------
CREATE OR ALTER PROCEDURE AssignDean
    @FirstName   VARCHAR(32),
    @LastName    VARCHAR(32),
    @FacultyName VARCHAR(64)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PersonId  int;
    DECLARE @FacultyId int;
    DECLARE @DegreeId  int;

    -- Find the lecturer
    SELECT @PersonId = d.IdOsoba
    FROM DYDAKTYK d
    JOIN OSOBA    o ON d.IdOsoba   = o.IdOsoba
    JOIN STOPIEN  s ON d.IdStopien = s.IdStopien
    WHERE o.Imie     = @FirstName
      AND o.Nazwisko = @LastName
      AND s.Nazwa    LIKE '%doktor%';   -- matches 'doktor' and 'doktor habilitowany'

    IF @PersonId IS NULL
    BEGIN
        PRINT @FirstName + ' ' + @LastName
            + ' is not a lecturer with a doctoral degree — dean not assigned.';
        RETURN;
    END;

    SELECT @FacultyId = IdWydzial FROM WYDZIAL WHERE Wydzial = @FacultyName;

    IF @FacultyId IS NULL
    BEGIN
        PRINT 'Faculty "' + @FacultyName + '" not found.';
        RETURN;
    END;

    UPDATE WYDZIAL SET IdDziekan = @PersonId WHERE IdWydzial = @FacultyId;
    PRINT @FirstName + ' ' + @LastName + ' assigned as dean of "' + @FacultyName + '".';
END;

EXEC AssignDean 'Anna', 'Kowalska', 'Artificial Intelligence';


-- -------------------------------------------------------
-- TASK 2
-- Procedure that checks missing grades for students from a
-- given recruitment year. A "missing" is a subject with no
-- grade or a failing grade (below 3 / 'F').
-- Results are printed and saved to a temporary table.
-- -------------------------------------------------------
CREATE OR ALTER PROCEDURE CheckMissingGrades
    @Year int
AS
BEGIN
    SET NOCOUNT ON;

    -- Temp table for the report
    IF OBJECT_ID('tempdb..#MissingGrades') IS NOT NULL
        DROP TABLE #MissingGrades;

    CREATE TABLE #MissingGrades (
        StudentName VARCHAR(64),
        SubjectName VARCHAR(64)
    );

    DECLARE @StudentId   int;
    DECLARE @StudentName VARCHAR(64);

    DECLARE cur_students CURSOR FOR
        SELECT s.IdOsoba,
               o.Imie + ' ' + o.Nazwisko
        FROM STUDENT s
        JOIN OSOBA   o ON s.IdOsoba = o.IdOsoba
        WHERE YEAR(s.DataRekrutacji) = @Year;

    OPEN cur_students;
    FETCH NEXT FROM cur_students INTO @StudentId, @StudentName;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Find subjects with missing or failing grades
        IF EXISTS (
            SELECT 1 FROM PRZEDMIOT p
            WHERE NOT EXISTS (
                SELECT 1 FROM OCENA oc
                WHERE oc.IdOsoba    = @StudentId
                  AND oc.IdPrzedmiot = p.IdPrzedmiot
                  AND oc.Ocena       >= 3
            )
        )
        BEGIN
            PRINT '--- ' + @StudentName + ' ---';

            DECLARE @Subject VARCHAR(64);
            DECLARE cur_missing CURSOR FOR
                SELECT p.Nazwa FROM PRZEDMIOT p
                WHERE NOT EXISTS (
                    SELECT 1 FROM OCENA oc
                    WHERE oc.IdOsoba     = @StudentId
                      AND oc.IdPrzedmiot = p.IdPrzedmiot
                      AND oc.Ocena        >= 3
                );

            OPEN cur_missing;
            FETCH NEXT FROM cur_missing INTO @Subject;

            WHILE @@FETCH_STATUS = 0
            BEGIN
                PRINT '  Missing: ' + @Subject;
                INSERT INTO #MissingGrades VALUES (@StudentName, @Subject);
                FETCH NEXT FROM cur_missing INTO @Subject;
            END;

            CLOSE cur_missing;
            DEALLOCATE cur_missing;
        END;

        FETCH NEXT FROM cur_students INTO @StudentId, @StudentName;
    END;

    CLOSE cur_students;
    DEALLOCATE cur_students;

    -- Display the temporary report table
    SELECT * FROM #MissingGrades ORDER BY StudentName, SubjectName;
END;

EXEC CheckMissingGrades 2022;


-- -------------------------------------------------------
-- TASK 3
-- Trigger on STUDENTGRUPA that prevents more than 5 students
-- from being added to a single student group.
-- -------------------------------------------------------
CREATE OR ALTER TRIGGER TR_StudentGrupa_MaxSize
ON STUDENTGRUPA
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @GroupId int;
    DECLARE @Current int;

    SELECT @GroupId = IdGrupa FROM Inserted;
    SELECT @Current = COUNT(*) FROM STUDENTGRUPA WHERE IdGrupa = @GroupId;

    IF @Current >= 5
    BEGIN
        RAISERROR('Group is full — maximum 5 students per group.', 16, 1);
    END
    ELSE
    BEGIN
        INSERT INTO STUDENTGRUPA (IdOsoba, IdGrupa)
        SELECT IdOsoba, IdGrupa FROM Inserted;
        PRINT 'Student added to group ' + CAST(@GroupId AS VARCHAR(5)) + '.';
    END;
END;


-- -------------------------------------------------------
-- TASK 4
-- Add AverageGrade column to GRUPA.
-- Compute the average grade per group using a SELECT,
-- then apply it via a correlated UPDATE using a CTE.
-- -------------------------------------------------------

-- Add column if not present
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'GRUPA' AND COLUMN_NAME = 'AverageGrade'
)
    ALTER TABLE GRUPA ADD AverageGrade decimal(4,2) NULL;

-- Verification SELECT (shows averages per group)
SELECT g.IdGrupa, g.Nazwa, AVG(CAST(oc.Ocena AS decimal(4,2))) AS AverageGrade
FROM GRUPA g
JOIN STUDENTGRUPA sg ON g.IdGrupa   = sg.IdGrupa
JOIN OCENA        oc ON sg.IdOsoba  = oc.IdOsoba
GROUP BY g.IdGrupa, g.Nazwa;

-- Correlated UPDATE using CTE
WITH GroupAverages AS (
    SELECT g.IdGrupa,
           AVG(CAST(oc.Ocena AS decimal(4,2))) AS AvgGrade
    FROM GRUPA g
    JOIN STUDENTGRUPA sg ON g.IdGrupa  = sg.IdGrupa
    JOIN OCENA        oc ON sg.IdOsoba = oc.IdOsoba
    GROUP BY g.IdGrupa
)
UPDATE GRUPA
SET AverageGrade = ga.AvgGrade
FROM GRUPA g
JOIN GroupAverages ga ON g.IdGrupa = ga.IdGrupa;

PRINT 'AverageGrade column updated for all groups.';
