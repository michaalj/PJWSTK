-- ============================================================
-- 01_drop.sql  |  T-SQL  |  SQL Server
-- Drop all objects in reverse dependency order.
-- Uses IF OBJECT_ID IS NOT NULL pattern (all SQL Server versions).
-- DROP TABLE IF EXISTS available from SQL Server 2016+.
-- ============================================================

-- DROP TRIGGERS
IF OBJECT_ID('trg_validate_boarding_pass',  'TR') IS NOT NULL DROP TRIGGER trg_validate_boarding_pass;
IF OBJECT_ID('trg_salary_cap',              'TR') IS NOT NULL DROP TRIGGER trg_salary_cap;
IF OBJECT_ID('trg_validate_person',         'TR') IS NOT NULL DROP TRIGGER trg_validate_person;
IF OBJECT_ID('trg_prevent_overbooking',     'TR') IS NOT NULL DROP TRIGGER trg_prevent_overbooking;
IF OBJECT_ID('trg_audit_flight_status',     'TR') IS NOT NULL DROP TRIGGER trg_audit_flight_status;
IF OBJECT_ID('trg_auto_emergency_status',   'TR') IS NOT NULL DROP TRIGGER trg_auto_emergency_status;
IF OBJECT_ID('trg_validate_passport_expiry','TR') IS NOT NULL DROP TRIGGER trg_validate_passport_expiry;
IF OBJECT_ID('trg_prevent_double_crew',     'TR') IS NOT NULL DROP TRIGGER trg_prevent_double_crew;
IF OBJECT_ID('trg_log_payment',             'TR') IS NOT NULL DROP TRIGGER trg_log_payment;
IF OBJECT_ID('trg_validate_maintenance',    'TR') IS NOT NULL DROP TRIGGER trg_validate_maintenance;
IF OBJECT_ID('trg_restrict_aircraft_delete','TR') IS NOT NULL DROP TRIGGER trg_restrict_aircraft_delete;
IF OBJECT_ID('trg_cascade_reservation',     'TR') IS NOT NULL DROP TRIGGER trg_cascade_reservation;
IF OBJECT_ID('trg_purchase_batch_report',   'TR') IS NOT NULL DROP TRIGGER trg_purchase_batch_report;
IF OBJECT_ID('trg_salary_history',          'TR') IS NOT NULL DROP TRIGGER trg_salary_history;
IF OBJECT_ID('trg_instead_reservation',     'TR') IS NOT NULL DROP TRIGGER trg_instead_reservation;
GO

-- DROP VIEWS
IF OBJECT_ID('v_airports',                  'V') IS NOT NULL DROP VIEW v_airports;
IF OBJECT_ID('v_active_aircraft',           'V') IS NOT NULL DROP VIEW v_active_aircraft;
IF OBJECT_ID('v_employee_details',          'V') IS NOT NULL DROP VIEW v_employee_details;
IF OBJECT_ID('v_passenger_details',         'V') IS NOT NULL DROP VIEW v_passenger_details;
IF OBJECT_ID('v_flight_summary',            'V') IS NOT NULL DROP VIEW v_flight_summary;
IF OBJECT_ID('v_aircraft_maintenance_status','V') IS NOT NULL DROP VIEW v_aircraft_maintenance_status;
IF OBJECT_ID('v_available_parking',         'V') IS NOT NULL DROP VIEW v_available_parking;
IF OBJECT_ID('v_onboard_revenue_per_flight','V') IS NOT NULL DROP VIEW v_onboard_revenue_per_flight;
IF OBJECT_ID('v_pending_trainings',         'V') IS NOT NULL DROP VIEW v_pending_trainings;
IF OBJECT_ID('v_route_statistics',          'V') IS NOT NULL DROP VIEW v_route_statistics;
IF OBJECT_ID('v_crew_assignments',          'V') IS NOT NULL DROP VIEW v_crew_assignments;
IF OBJECT_ID('v_reservation_status_summary','V') IS NOT NULL DROP VIEW v_reservation_status_summary;
IF OBJECT_ID('v_luggage_per_flight',        'V') IS NOT NULL DROP VIEW v_luggage_per_flight;
IF OBJECT_ID('v_flight_load_factor',        'V') IS NOT NULL DROP VIEW v_flight_load_factor;
IF OBJECT_ID('v_top_passengers',            'V') IS NOT NULL DROP VIEW v_top_passengers;
GO

-- DROP PROCEDURES
IF OBJECT_ID('GetFlightInfo',               'P') IS NOT NULL DROP PROCEDURE GetFlightInfo;
IF OBJECT_ID('GetPassengerCount',           'P') IS NOT NULL DROP PROCEDURE GetPassengerCount;
IF OBJECT_ID('NormaliseStatus',             'P') IS NOT NULL DROP PROCEDURE NormaliseStatus;
IF OBJECT_ID('ListPassengersByReservation', 'P') IS NOT NULL DROP PROCEDURE ListPassengersByReservation;
IF OBJECT_ID('AddAircraft',                 'P') IS NOT NULL DROP PROCEDURE AddAircraft;
IF OBJECT_ID('MakeReservation',             'P') IS NOT NULL DROP PROCEDURE MakeReservation;
IF OBJECT_ID('PrintFlightReport',           'P') IS NOT NULL DROP PROCEDURE PrintFlightReport;
IF OBJECT_ID('ApplySalaryRaise',            'P') IS NOT NULL DROP PROCEDURE ApplySalaryRaise;
IF OBJECT_ID('SearchEmployees',             'P') IS NOT NULL DROP PROCEDURE SearchEmployees;
IF OBJECT_ID('UpdateFlightStatus',          'P') IS NOT NULL DROP PROCEDURE UpdateFlightStatus;
IF OBJECT_ID('CheckInPassenger',            'P') IS NOT NULL DROP PROCEDURE CheckInPassenger;
IF OBJECT_ID('GetFlightRevenueSummary',     'P') IS NOT NULL DROP PROCEDURE GetFlightRevenueSummary;
IF OBJECT_ID('ScheduleMaintenance',         'P') IS NOT NULL DROP PROCEDURE ScheduleMaintenance;
IF OBJECT_ID('PrintMonthlyRevenueReport',   'P') IS NOT NULL DROP PROCEDURE PrintMonthlyRevenueReport;
IF OBJECT_ID('OnboardPassenger',            'P') IS NOT NULL DROP PROCEDURE OnboardPassenger;
GO

-- DROP AUDIT / LOG TABLES
IF OBJECT_ID('FlightStatusAudit',           'U') IS NOT NULL DROP TABLE FlightStatusAudit;
IF OBJECT_ID('PaymentLog',                  'U') IS NOT NULL DROP TABLE PaymentLog;
IF OBJECT_ID('SalaryHistory',               'U') IS NOT NULL DROP TABLE SalaryHistory;
GO

-- DROP TABLES (reverse FK dependency order)
IF OBJECT_ID('Onboard_Purchase',    'U') IS NOT NULL DROP TABLE Onboard_Purchase;
IF OBJECT_ID('Luggage',             'U') IS NOT NULL DROP TABLE Luggage;
IF OBJECT_ID('Boarding_Pass',       'U') IS NOT NULL DROP TABLE Boarding_Pass;
IF OBJECT_ID('Payment',             'U') IS NOT NULL DROP TABLE Payment;
IF OBJECT_ID('Reservation',         'U') IS NOT NULL DROP TABLE Reservation;
IF OBJECT_ID('Competence',          'U') IS NOT NULL DROP TABLE Competence;
IF OBJECT_ID('RequiredTraining',    'U') IS NOT NULL DROP TABLE RequiredTraining;
IF OBJECT_ID('FlightCrew',          'U') IS NOT NULL DROP TABLE FlightCrew;
IF OBJECT_ID('EmergencyLanding',    'U') IS NOT NULL DROP TABLE EmergencyLanding;
IF OBJECT_ID('AircraftParking',     'U') IS NOT NULL DROP TABLE AircraftParking;
IF OBJECT_ID('AircraftMaintenance', 'U') IS NOT NULL DROP TABLE AircraftMaintenance;
IF OBJECT_ID('Flight',              'U') IS NOT NULL DROP TABLE Flight;
IF OBJECT_ID('Employee',            'U') IS NOT NULL DROP TABLE Employee;
IF OBJECT_ID('Passenger',           'U') IS NOT NULL DROP TABLE Passenger;
IF OBJECT_ID('Passport',            'U') IS NOT NULL DROP TABLE Passport;
IF OBJECT_ID('Person',              'U') IS NOT NULL DROP TABLE Person;
IF OBJECT_ID('Aircraft',            'U') IS NOT NULL DROP TABLE Aircraft;
IF OBJECT_ID('AircraftType',        'U') IS NOT NULL DROP TABLE AircraftType;
IF OBJECT_ID('ParkingSlot',         'U') IS NOT NULL DROP TABLE ParkingSlot;
IF OBJECT_ID('Airport',             'U') IS NOT NULL DROP TABLE Airport;
IF OBJECT_ID('FlightStatus',        'U') IS NOT NULL DROP TABLE FlightStatus;
IF OBJECT_ID('MaintenanceCompany',  'U') IS NOT NULL DROP TABLE MaintenanceCompany;
IF OBJECT_ID('Product',             'U') IS NOT NULL DROP TABLE Product;
IF OBJECT_ID('Position',            'U') IS NOT NULL DROP TABLE Position;
IF OBJECT_ID('EmploymentType',      'U') IS NOT NULL DROP TABLE EmploymentType;
IF OBJECT_ID('Training',            'U') IS NOT NULL DROP TABLE Training;
GO
