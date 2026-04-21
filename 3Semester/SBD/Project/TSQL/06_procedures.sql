-- ============================================================
-- 06_procedures.sql  |  T-SQL  |  SQL Server
-- 15 procedures: simple → OUTPUT params → cursor →
-- TRY/CATCH → transactions → dynamic SQL → advanced.
-- T-SQL key differences vs PL/SQL:
--   PRINT instead of DBMS_OUTPUT.PUT_LINE
--   @variable instead of v_variable
--   RAISERROR / THROW instead of RAISE_APPLICATION_ERROR
--   TRY/CATCH instead of EXCEPTION block
--   @@ROWCOUNT instead of SQL%ROWCOUNT
-- ============================================================

-- ============================================================
-- PROCEDURE 1: Simple – print flight info by id
-- ============================================================
CREATE OR ALTER PROCEDURE GetFlightInfo
    @FlightId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Flight WHERE Id = @FlightId)
    BEGIN
        PRINT 'Flight ' + CAST(@FlightId AS NVARCHAR) + ' does not exist.';
        RETURN;
    END;

    SELECT
        f.Id                                            AS flight_id,
        ao.Iata_code + ' -> ' + ad.Iata_code            AS route,
        f.Departure_time,
        f.Arrival_time,
        fs.Name                                         AS status,
        a.Registration_no
    FROM Flight       f
    JOIN Airport      ao ON ao.Id = f.Airport_origin_id
    JOIN Airport      ad ON ad.Id = f.Airport_dest_id
    JOIN FlightStatus fs ON fs.Id = f.FlightStatus_id
    JOIN Aircraft     a  ON a.Id  = f.Aircraft_id
    WHERE f.Id = @FlightId;
END;
GO

-- Test
EXEC GetFlightInfo 1;
EXEC GetFlightInfo 99;

-- ============================================================
-- PROCEDURE 2: OUTPUT parameter – passenger count for flight
-- ============================================================
CREATE OR ALTER PROCEDURE GetPassengerCount
    @FlightId       INT,
    @Count          INT         OUTPUT,
    @LoadStatus     NVARCHAR(20) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT @Count = COUNT(Id)
    FROM   Reservation
    WHERE  Flight_id = @FlightId
      AND  Status != 'cancelled';

    SET @LoadStatus = CASE
        WHEN @Count = 0          THEN 'no passengers'
        WHEN @Count < 50         THEN 'low load'
        WHEN @Count < 150        THEN 'moderate load'
        ELSE                          'high load'
    END;
END;
GO

-- Test
DECLARE @cnt INT, @status NVARCHAR(20);
EXEC GetPassengerCount 1, @cnt OUTPUT, @status OUTPUT;
PRINT 'Flight 1 | Count: ' + CAST(@cnt AS NVARCHAR) + ' | Status: ' + @status;

-- ============================================================
-- PROCEDURE 3: IN/OUT-style – normalise and validate status
-- T-SQL has no IN OUT; use OUTPUT parameter for read-write.
-- ============================================================
CREATE OR ALTER PROCEDURE NormaliseStatus
    @Status NVARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Status = LOWER(LTRIM(RTRIM(@Status)));

    IF @Status NOT IN ('scheduled','boarding','airborne','landed','cancelled','diverted')
    BEGIN
        THROW 50001, 'Invalid flight status value.', 1;
    END;

    SET @Status = UPPER(LEFT(@Status,1)) + SUBSTRING(@Status,2,LEN(@Status));
END;
GO

-- Test
DECLARE @s NVARCHAR(30) = '  LANDED  ';
EXEC NormaliseStatus @s OUTPUT;
PRINT 'Normalised: ' + @s;

-- ============================================================
-- PROCEDURE 4: Cursor – list passengers between two reservation IDs
-- ============================================================
CREATE OR ALTER PROCEDURE ListPassengersByReservation
    @FromId INT,
    @ToId   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @FromId > @ToId
    BEGIN
        THROW 50002, '@FromId must be less than or equal to @ToId.', 1;
    END;

    DECLARE @FirstName  NVARCHAR(40),
            @LastName   NVARCHAR(40),
            @PassId     INT,
            @ResId      INT,
            @Class      NVARCHAR(20),
            @Status     NVARCHAR(20),
            @Count      INT = 0;

    DECLARE cur_pax CURSOR FOR
        SELECT pe.First_name, pe.Last_name,
               pa.Id, r.Id, r.Seat_class, r.Status
        FROM   Reservation r
        JOIN   Passenger   pa ON pa.Id     = r.Passenger_id
        JOIN   Person      pe ON pe.Pesel  = pa.Person_pesel
        WHERE  r.Id BETWEEN @FromId AND @ToId
        ORDER  BY r.Id;

    OPEN cur_pax;
    FETCH NEXT FROM cur_pax INTO @FirstName, @LastName,
                                  @PassId, @ResId, @Class, @Status;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @Count = @Count + 1;
        PRINT '  Res#' + CAST(@ResId AS NVARCHAR) +
              ' | Pax#' + CAST(@PassId AS NVARCHAR) +
              ' | ' + @FirstName + ' ' + @LastName +
              ' | ' + @Class + ' | ' + @Status;
        FETCH NEXT FROM cur_pax INTO @FirstName, @LastName,
                                      @PassId, @ResId, @Class, @Status;
    END;
    CLOSE cur_pax;
    DEALLOCATE cur_pax;

    PRINT 'Total: ' + CAST(@Count AS NVARCHAR) + ' passengers found.';
END;
GO

-- Test
EXEC ListPassengersByReservation 1, 4;

-- ============================================================
-- PROCEDURE 5: TRY/CATCH – add aircraft with full validation
-- Demonstrates: TRY/CATCH, THROW, custom error numbers
-- ============================================================
CREATE OR ALTER PROCEDURE AddAircraft
    @Registration   NVARCHAR(20),
    @Manufacture    DATE,
    @Status         NVARCHAR(20),
    @TypeId         INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Status NOT IN ('active','maintenance','retired','stored')
            THROW 50010, 'Invalid aircraft status.', 1;

        IF @Manufacture > CAST(GETDATE() AS DATE)
            THROW 50011, 'Manufacture date cannot be in the future.', 1;

        IF NOT EXISTS (SELECT 1 FROM AircraftType WHERE Id = @TypeId)
            THROW 50012, 'Aircraft type not found.', 1;

        INSERT INTO Aircraft (Registration_no, Manufacture_date, Status, AircraftType_id)
        VALUES (@Registration, @Manufacture, @Status, @TypeId);

        PRINT 'Aircraft ' + @Registration + ' added successfully.';
    END TRY
    BEGIN CATCH
        PRINT 'ERROR [' + CAST(ERROR_NUMBER() AS NVARCHAR) + ']: ' + ERROR_MESSAGE();
    END CATCH;
END;
GO

-- Test
EXEC AddAircraft 'SP-NEW', '2023-01-01', 'active',   1;   -- success
EXEC AddAircraft 'SP-LRA', '2020-01-01', 'active',   1;   -- duplicate (UNIQUE violation)
EXEC AddAircraft 'SP-XX1', '2023-01-01', 'flying',   1;   -- invalid status
EXEC AddAircraft 'SP-XX2', '2099-01-01', 'active',   1;   -- future date
EXEC AddAircraft 'SP-XX3', '2023-01-01', 'active', 999;   -- invalid type
ROLLBACK;

-- ============================================================
-- PROCEDURE 6: Transaction – make reservation with payment
-- Demonstrates: BEGIN TRAN, SAVE TRAN, ROLLBACK, COMMIT
-- ============================================================
CREATE OR ALTER PROCEDURE MakeReservation
    @PassengerId    INT,
    @FlightId       INT,
    @SeatClass      NVARCHAR(20),
    @Amount         DECIMAL(9,2),
    @Currency       CHAR(3),
    @Method         NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM Flight WHERE Id = @FlightId)
            THROW 50020, 'Flight not found.', 1;

        IF NOT EXISTS (SELECT 1 FROM Passenger WHERE Id = @PassengerId)
            THROW 50021, 'Passenger not found.', 1;

        DECLARE @MaxPax INT, @Booked INT;

        SELECT @MaxPax = at2.Max_passengers
        FROM   Flight f
        JOIN   Aircraft a ON a.Id = f.Aircraft_id
        JOIN   AircraftType at2 ON at2.Id = a.AircraftType_id
        WHERE  f.Id = @FlightId;

        SELECT @Booked = COUNT(*)
        FROM   Reservation
        WHERE  Flight_id = @FlightId AND Status != 'cancelled';

        IF @Booked >= @MaxPax
            THROW 50022, 'Flight is fully booked.', 1;

        INSERT INTO Reservation (Passenger_id, Flight_id, Seat_class, Status)
        VALUES (@PassengerId, @FlightId, @SeatClass, 'confirmed');

        DECLARE @ResId INT = SCOPE_IDENTITY();

        INSERT INTO Payment (Reservation_id, Method, Amount, Currency, Status)
        VALUES (@ResId, @Method, @Amount, @Currency, 'completed');

        COMMIT TRANSACTION;
        PRINT 'Reservation #' + CAST(@ResId AS NVARCHAR) +
              ' created for passenger ' + CAST(@PassengerId AS NVARCHAR);
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        PRINT 'Reservation failed: ' + ERROR_MESSAGE();
    END CATCH;
END;
GO

-- Test
EXEC MakeReservation 3, 2, 'economy', 299.00, 'PLN', 'blik';
EXEC MakeReservation 99, 1, 'economy', 299.00, 'PLN', 'blik';   -- bad passenger
ROLLBACK;

-- ============================================================
-- PROCEDURE 7: Procedure calling another procedure
-- ============================================================
CREATE OR ALTER PROCEDURE PrintFlightReport
    @FlightId INT
AS
BEGIN
    SET NOCOUNT ON;

    EXEC GetFlightInfo @FlightId;

    DECLARE @cnt INT, @status NVARCHAR(20);
    EXEC GetPassengerCount @FlightId, @cnt OUTPUT, @status OUTPUT;
    PRINT 'Passengers: ' + CAST(@cnt AS NVARCHAR) + ' | Load: ' + @status;

    -- Print crew
    SELECT fc.Role, pe.First_name + ' ' + pe.Last_name AS crew_member
    FROM   FlightCrew fc
    JOIN   Employee   e  ON e.Id     = fc.Employee_id
    JOIN   Person     pe ON pe.Pesel = e.Person_pesel
    WHERE  fc.Flight_id = @FlightId;
END;
GO

-- Test
EXEC PrintFlightReport 1;

-- ============================================================
-- PROCEDURE 8: Apply salary raise – batch UPDATE
-- T-SQL: no FORALL; use set-based UPDATE instead (preferred in T-SQL)
-- ============================================================
CREATE OR ALTER PROCEDURE ApplySalaryRaise
    @PositionId INT,
    @RaisePct   DECIMAL(5,2)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @RaisePct <= 0 OR @RaisePct > 50
            THROW 50030, 'Raise percentage must be between 1 and 50.', 1;

        BEGIN TRANSACTION;

        UPDATE Employee
        SET    Salary = ROUND(Salary * (1 + @RaisePct / 100), 2)
        WHERE  Position_id = @PositionId
          AND  (Termination_date IS NULL OR Termination_date > GETDATE());

        PRINT 'Salary raised by ' + CAST(@RaisePct AS NVARCHAR) +
              '% for ' + CAST(@@ROWCOUNT AS NVARCHAR) + ' employees.';

        ROLLBACK TRANSACTION;
        PRINT 'Rolled back (demo only).';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        PRINT 'ERROR: ' + ERROR_MESSAGE();
    END CATCH;
END;
GO

-- Test
EXEC ApplySalaryRaise 4, 10;
EXEC ApplySalaryRaise 1, 60;   -- invalid pct

-- ============================================================
-- PROCEDURE 9: Dynamic SQL – flexible employee search
-- T-SQL: sp_executesql for parameterised dynamic SQL (safer than EXEC)
-- ============================================================
CREATE OR ALTER PROCEDURE SearchEmployees
    @PositionTitle   NVARCHAR(80)  = NULL,
    @MinSalary       DECIMAL(10,2) = NULL,
    @MaxSalary       DECIMAL(10,2) = NULL,
    @EmploymentType  NVARCHAR(80)  = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sql    NVARCHAR(2000),
            @params NVARCHAR(500);

    SET @sql =
        N'SELECT e.Id, pe.First_name + '' '' + pe.Last_name AS full_name,
                 pos.Title, e.Salary
          FROM Employee e
          JOIN Person   pe  ON pe.Pesel = e.Person_pesel
          JOIN Position pos ON pos.Id   = e.Position_id
          JOIN EmploymentType et ON et.Id = e.EmploymentType_id
          WHERE 1=1 ';

    IF @PositionTitle  IS NOT NULL SET @sql += N'AND pos.Title = @pt ';
    IF @MinSalary      IS NOT NULL SET @sql += N'AND e.Salary >= @mins ';
    IF @MaxSalary      IS NOT NULL SET @sql += N'AND e.Salary <= @maxs ';
    IF @EmploymentType IS NOT NULL SET @sql += N'AND et.Title = @et ';
    SET @sql += N'ORDER BY e.Salary DESC';

    SET @params = N'@pt NVARCHAR(80), @mins DECIMAL(10,2),
                    @maxs DECIMAL(10,2), @et NVARCHAR(80)';

    EXEC sp_executesql @sql, @params,
         @pt   = @PositionTitle,
         @mins = @MinSalary,
         @maxs = @MaxSalary,
         @et   = @EmploymentType;
END;
GO

-- Test
EXEC SearchEmployees @PositionTitle = 'Captain';
EXEC SearchEmployees @MinSalary = 8000, @EmploymentType = 'full-time';

-- ============================================================
-- PROCEDURE 10: Audit – update flight status with logging
-- ============================================================

CREATE TABLE FlightStatusAudit (
    Id              INT             NOT NULL IDENTITY(1,1),
    Flight_id       INT             NOT NULL,
    Old_status      NVARCHAR(20),
    New_status      NVARCHAR(20)    NOT NULL,
    Changed_by      NVARCHAR(50)    NOT NULL DEFAULT SUSER_NAME(),
    Changed_at      DATETIME        NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_flightstatusaudit PRIMARY KEY (Id)
);
GO

CREATE OR ALTER PROCEDURE UpdateFlightStatus
    @FlightId   INT,
    @NewStatus  NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Flight WHERE Id = @FlightId)
            THROW 50040, 'Flight not found.', 1;

        DECLARE @OldStatusName NVARCHAR(20),
                @NewStatusId   INT;

        SELECT @OldStatusName = fs.Name
        FROM   Flight f
        JOIN   FlightStatus fs ON fs.Id = f.FlightStatus_id
        WHERE  f.Id = @FlightId;

        SELECT @NewStatusId = Id FROM FlightStatus WHERE Name = @NewStatus;

        IF @NewStatusId IS NULL
            THROW 50041, 'Status value not recognised.', 1;

        BEGIN TRANSACTION;

        UPDATE Flight SET FlightStatus_id = @NewStatusId WHERE Id = @FlightId;

        INSERT INTO FlightStatusAudit (Flight_id, Old_status, New_status)
        VALUES (@FlightId, @OldStatusName, @NewStatus);

        COMMIT TRANSACTION;
        PRINT 'Flight ' + CAST(@FlightId AS NVARCHAR) +
              ': ' + @OldStatusName + ' -> ' + @NewStatus;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        PRINT 'ERROR: ' + ERROR_MESSAGE();
    END CATCH;
END;
GO

-- Test
EXEC UpdateFlightStatus 3, 'boarding';
EXEC UpdateFlightStatus 3, 'bad_status';
SELECT * FROM FlightStatusAudit;
ROLLBACK;

-- ============================================================
-- PROCEDURE 11: Check-in – issue boarding pass
-- ============================================================
CREATE OR ALTER PROCEDURE CheckInPassenger
    @ReservationId  INT,
    @SeatNo         NVARCHAR(3),
    @Gate           NVARCHAR(3),
    @BoardingTime   DATETIME,
    @BpId           INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @ResStatus   NVARCHAR(20),
                @FlightId    INT,
                @DepTime     DATETIME,
                @BpExists    INT,
                @SeatTaken   INT;

        SELECT @ResStatus = r.Status,
               @FlightId  = r.Flight_id,
               @DepTime   = f.Departure_time
        FROM   Reservation r
        JOIN   Flight      f ON f.Id = r.Flight_id
        WHERE  r.Id = @ReservationId;

        IF @ResStatus IS NULL       THROW 50050, 'Reservation not found.', 1;
        IF @ResStatus = 'cancelled' THROW 50051, 'Cannot check in a cancelled reservation.', 1;
        IF @ResStatus = 'checked_in'THROW 50052, 'Already checked in.', 1;
        IF @BoardingTime >= @DepTime THROW 50053, 'Boarding time must be before departure.', 1;

        SELECT @BpExists = COUNT(*) FROM Boarding_Pass WHERE Reservation_id = @ReservationId;
        IF @BpExists > 0 THROW 50054, 'Boarding pass already issued.', 1;

        SELECT @SeatTaken = COUNT(*)
        FROM   Boarding_Pass bp
        JOIN   Reservation   r ON r.Id = bp.Reservation_id
        WHERE  r.Flight_id = @FlightId AND bp.Seat_no = @SeatNo;
        IF @SeatTaken > 0 THROW 50055, 'Seat already taken.', 1;

        BEGIN TRANSACTION;

        INSERT INTO Boarding_Pass (Seat_no, Gate, Boarding_time, Reservation_id)
        VALUES (@SeatNo, @Gate, @BoardingTime, @ReservationId);

        SET @BpId = SCOPE_IDENTITY();

        UPDATE Reservation SET Status = 'checked_in' WHERE Id = @ReservationId;

        COMMIT TRANSACTION;
        PRINT 'Boarding pass #' + CAST(@BpId AS NVARCHAR) +
              ' issued for seat ' + @SeatNo;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        PRINT 'Check-in failed: ' + ERROR_MESSAGE();
    END CATCH;
END;
GO

-- Test
DECLARE @bp INT;
EXEC CheckInPassenger 5, '22F', 'C05', '2025-06-16 13:30', @bp OUTPUT;
PRINT 'Boarding pass id: ' + CAST(ISNULL(@bp,0) AS NVARCHAR);
ROLLBACK;

-- ============================================================
-- PROCEDURE 12: Flight revenue summary with multiple OUTPUT params
-- ============================================================
CREATE OR ALTER PROCEDURE GetFlightRevenueSummary
    @FlightId           INT,
    @TicketRevenue      DECIMAL(10,2) OUTPUT,
    @OnboardRevenue     DECIMAL(10,2) OUTPUT,
    @TotalRevenue       DECIMAL(10,2) OUTPUT,
    @PassengerCount     INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        @TicketRevenue  = ISNULL(SUM(py.Amount), 0),
        @PassengerCount = COUNT(DISTINCT r.Id)
    FROM Reservation r
    LEFT JOIN Payment py ON py.Reservation_id = r.Id AND py.Status = 'completed'
    WHERE r.Flight_id = @FlightId AND r.Status != 'cancelled';

    SELECT @OnboardRevenue = ISNULL(SUM(op.Quantity * op.Unit_price), 0)
    FROM   Onboard_Purchase op
    JOIN   Boarding_Pass    bp ON bp.Id = op.Boarding_Pass_id
    JOIN   Reservation       r ON r.Id  = bp.Reservation_id
    WHERE  r.Flight_id = @FlightId;

    SET @TotalRevenue = @TicketRevenue + @OnboardRevenue;
END;
GO

-- Test
DECLARE @t DECIMAL(10,2), @o DECIMAL(10,2), @tot DECIMAL(10,2), @p INT;
EXEC GetFlightRevenueSummary 1, @t OUTPUT, @o OUTPUT, @tot OUTPUT, @p OUTPUT;
PRINT 'Ticket: ' + CAST(@t AS NVARCHAR) +
      ' | Onboard: ' + CAST(@o AS NVARCHAR) +
      ' | Total: ' + CAST(@tot AS NVARCHAR) +
      ' | Pax: ' + CAST(@p AS NVARCHAR);

-- ============================================================
-- PROCEDURE 13: Maintenance scheduling with MERGE
-- T-SQL: MERGE (UPSERT) – insert or update in one statement
-- ============================================================
CREATE OR ALTER PROCEDURE ScheduleMaintenance
    @AircraftId     INT,
    @CompanyId      INT,
    @ServiceDate    DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Aircraft WHERE Id = @AircraftId)
            THROW 50060, 'Aircraft not found.', 1;
        IF NOT EXISTS (SELECT 1 FROM MaintenanceCompany WHERE Id = @CompanyId)
            THROW 50061, 'Maintenance company not found.', 1;
        IF @ServiceDate < CAST(GETDATE() AS DATE)
            THROW 50062, 'Service date cannot be in the past.', 1;

        BEGIN TRANSACTION;

        MERGE AircraftMaintenance AS target
        USING (SELECT @AircraftId AS aircraft_id, @CompanyId AS company_id) AS src
            ON target.Aircraft_id = src.aircraft_id
           AND target.Company_id  = src.company_id
        WHEN MATCHED THEN
            UPDATE SET Service_date = @ServiceDate, Status = 'scheduled'
        WHEN NOT MATCHED THEN
            INSERT (Company_id, Aircraft_id, Service_date, Status)
            VALUES (@CompanyId, @AircraftId, @ServiceDate, 'scheduled');

        UPDATE Aircraft SET Status = 'maintenance' WHERE Id = @AircraftId;

        COMMIT TRANSACTION;
        PRINT 'Maintenance scheduled for aircraft ' + CAST(@AircraftId AS NVARCHAR);
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        PRINT 'ERROR: ' + ERROR_MESSAGE();
    END CATCH;
END;
GO

-- Test
EXEC ScheduleMaintenance 3, 4, '2025-09-01';
EXEC ScheduleMaintenance 99, 1, '2025-09-01';   -- bad aircraft
ROLLBACK;

-- ============================================================
-- PROCEDURE 14: Monthly revenue report using temp table
-- Demonstrates: temp table inside procedure, aggregation, formatting
-- ============================================================
CREATE OR ALTER PROCEDURE PrintMonthlyRevenueReport
AS
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE #MonthlyRevenue (
        Route       NVARCHAR(20),
        Flights     INT,
        Revenue     DECIMAL(10,2)
    );

    INSERT INTO #MonthlyRevenue (Route, Flights, Revenue)
    SELECT
        ao.Iata_code + '->' + ad.Iata_code,
        COUNT(DISTINCT f.Id),
        ISNULL(SUM(op.Quantity * op.Unit_price), 0)
    FROM Flight            f
    JOIN Airport           ao ON ao.Id = f.Airport_origin_id
    JOIN Airport           ad ON ad.Id = f.Airport_dest_id
    LEFT JOIN Reservation   r  ON r.Flight_id = f.Id
    LEFT JOIN Boarding_Pass bp ON bp.Reservation_id = r.Id
    LEFT JOIN Onboard_Purchase op ON op.Boarding_Pass_id = bp.Id
    WHERE f.Departure_time >= DATEADD(MONTH, -1,
                              DATEFROMPARTS(YEAR(GETDATE()),MONTH(GETDATE()),1))
    GROUP BY ao.Iata_code, ad.Iata_code;

    SELECT
        Route,
        Flights,
        Revenue,
        SUM(Revenue) OVER ()    AS grand_total
    FROM #MonthlyRevenue
    ORDER BY Revenue DESC;

    DROP TABLE #MonthlyRevenue;
END;
GO

EXEC PrintMonthlyRevenueReport;

-- ============================================================
-- PROCEDURE 15: Advanced – full passenger onboarding workflow
-- Demonstrates: nested procedure calls, compound TRY/CATCH,
--               multiple OUTPUT params, SCOPE_IDENTITY chain
-- ============================================================
CREATE OR ALTER PROCEDURE OnboardPassenger
    @PersonPesel    CHAR(11),
    @FlightId       INT,
    @SeatClass      NVARCHAR(20),
    @Amount         DECIMAL(9,2),
    @Currency       CHAR(3),
    @SeatNo         NVARCHAR(3),
    @Gate           NVARCHAR(3),
    @BoardingTime   DATETIME,
    @BpId           INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @PassengerId INT;
        SELECT @PassengerId = Id FROM Passenger WHERE Person_pesel = @PersonPesel;
        IF @PassengerId IS NULL
            THROW 50070, 'Person is not a registered passenger.', 1;

        EXEC MakeReservation @PassengerId, @FlightId, @SeatClass,
                             @Amount, @Currency, 'credit_card';

        DECLARE @ResId INT;
        SELECT @ResId = MAX(Id)
        FROM   Reservation
        WHERE  Passenger_id = @PassengerId AND Flight_id = @FlightId;

        EXEC CheckInPassenger @ResId, @SeatNo, @Gate, @BoardingTime, @BpId OUTPUT;

        COMMIT TRANSACTION;
        PRINT 'Passenger ' + @PersonPesel + ' fully onboarded. BP: #' +
              CAST(ISNULL(@BpId,0) AS NVARCHAR);
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        PRINT 'Onboarding failed: ' + ERROR_MESSAGE();
    END CATCH;
END;
GO

-- Test
DECLARE @bp INT;
EXEC OnboardPassenger
    '93042801234', 2, 'economy', 259.00, 'PLN',
    '18A', 'A05', '2025-06-15 09:45', @bp OUTPUT;
PRINT 'BP id: ' + CAST(ISNULL(@bp,0) AS NVARCHAR);
ROLLBACK;
