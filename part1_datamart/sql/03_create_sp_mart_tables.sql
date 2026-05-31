
-- ===================================================================
-- 3. إنشاء الـ Stored Procedure الجديد
-- ===================================================================
CREATE PROCEDURE dbo.sp_CreateMartTables
AS
BEGIN
    SET NOCOUNT ON;

    PRINT 'Dropping existing tables...';
    IF OBJECT_ID('mart.fact_container_movement', 'U') IS NOT NULL DROP TABLE mart.fact_container_movement;
    IF OBJECT_ID('mart.fact_gate_transaction', 'U') IS NOT NULL DROP TABLE mart.fact_gate_transaction;
    IF OBJECT_ID('mart.fact_vessel_call', 'U') IS NOT NULL DROP TABLE mart.fact_vessel_call;
    IF OBJECT_ID('mart.dim_customer', 'U') IS NOT NULL DROP TABLE mart.dim_customer;
    IF OBJECT_ID('mart.dim_terminal', 'U') IS NOT NULL DROP TABLE mart.dim_terminal;
    IF OBJECT_ID('mart.dim_equipment', 'U') IS NOT NULL DROP TABLE mart.dim_equipment;
    IF OBJECT_ID('mart.dim_shift', 'U') IS NOT NULL DROP TABLE mart.dim_shift;

    PRINT 'Creating Dimension tables...';

    CREATE TABLE mart.dim_customer (
        CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
        CustomerID INT NOT NULL,
        CustomerCode NVARCHAR(50),
        CustomerName NVARCHAR(255),
        Country NVARCHAR(50),
        ActiveFlag BIT,
        CustomerTier NVARCHAR(50),
        CreditLimit DECIMAL(18, 2),
        ValidFrom DATETIME NOT NULL,
        ValidTo DATETIME NULL,
        IsCurrent BIT NOT NULL DEFAULT 1
    );

    CREATE TABLE mart.dim_terminal (
        TerminalKey INT IDENTITY(1,1) PRIMARY KEY,
        TerminalID INT NOT NULL,
        TerminalCode NVARCHAR(50),
        TerminalName NVARCHAR(255),
        Zone NVARCHAR(50),
        TerminalType NVARCHAR(50)
    );

    CREATE TABLE mart.dim_equipment (
        EquipmentKey INT IDENTITY(1,1) PRIMARY KEY,
        EquipmentID INT NOT NULL,
        EquipmentCode NVARCHAR(50),
        EquipmentType NVARCHAR(100),
        CapacityTons INT,
        Status NVARCHAR(50)
    );

    CREATE TABLE mart.dim_shift (
        ShiftKey INT IDENTITY(1,1) PRIMARY KEY,
        ShiftID INT NOT NULL,
        ShiftCode NVARCHAR(50),
        ShiftName NVARCHAR(100),
        StartTime TIME,
        EndTime TIME
    );

    PRINT 'Inserting default Unknown Members (-1)...';

    SET IDENTITY_INSERT mart.dim_customer ON;
    INSERT INTO mart.dim_customer (CustomerKey, CustomerID, CustomerCode, CustomerName, Country, ActiveFlag, CustomerTier, CreditLimit, ValidFrom, ValidTo, IsCurrent)
    VALUES (-1, -1, 'UNK', 'Unknown Customer', 'Unknown', 0, 'Unknown', 0.00, '1900-01-01', NULL, 1);
    SET IDENTITY_INSERT mart.dim_customer OFF;

    SET IDENTITY_INSERT mart.dim_terminal ON;
    INSERT INTO mart.dim_terminal (TerminalKey, TerminalID, TerminalCode, TerminalName, Zone, TerminalType)
    VALUES (-1, -1, 'UNK', 'Unknown Terminal', 'Unknown', 'Unknown');
    SET IDENTITY_INSERT mart.dim_terminal OFF;

    SET IDENTITY_INSERT mart.dim_equipment ON;
    INSERT INTO mart.dim_equipment (EquipmentKey, EquipmentID, EquipmentCode, EquipmentType, CapacityTons, Status)
    VALUES (-1, -1, 'UNK', 'Unknown Equipment', 0, 'Unknown');
    SET IDENTITY_INSERT mart.dim_equipment OFF;

    SET IDENTITY_INSERT mart.dim_shift ON;
    INSERT INTO mart.dim_shift (ShiftKey, ShiftID, ShiftCode, ShiftName, StartTime, EndTime)
    VALUES (-1, -1, 'UNK', 'Unknown Shift', '00:00:00', '00:00:00');
    SET IDENTITY_INSERT mart.dim_shift OFF;

    PRINT 'Creating Fact tables...';

    CREATE TABLE mart.fact_vessel_call (
        VesselCallKey INT IDENTITY(1,1) PRIMARY KEY,
        CustomerKey INT NOT NULL,
        TerminalKey INT NOT NULL,
        ArrivalDateKey INT NOT NULL,
        DepartureDateKey INT NOT NULL,
        VesselCallID INT NOT NULL,
        VesselName NVARCHAR(255),
        VoyageNo NVARCHAR(50),
        ETA DATETIME,
        ATA DATETIME,
        ATD DATETIME,
        Status NVARCHAR(50),
        TotalMovesPlanned INT,
        TotalMovesActual INT,
        BerthDelayHours DECIMAL(10, 2),
        StayHours DECIMAL(10, 2),
        MovesVariance INT
    );

    CREATE TABLE mart.fact_container_movement (
        MovementKey INT IDENTITY(1,1) PRIMARY KEY,
        VesselCallKey INT NOT NULL,
        CustomerKey INT NOT NULL,
        TerminalKey INT NOT NULL,
        EquipmentKey INT NOT NULL,
        ShiftKey INT NOT NULL,
        MoveStartDateKey INT NOT NULL,
        MovementID INT NOT NULL,
        ContainerNo NVARCHAR(50),
        ContainerSize NVARCHAR(50),
        MoveType NVARCHAR(50),
        IsReefer BIT,
        WeightTons DECIMAL(10, 2),
        MoveStartTime DATETIME,
        MoveEndTime DATETIME,
        CraneCycleTimeSeconds INT
    );

    CREATE TABLE mart.fact_gate_transaction (
        GateTxnKey INT IDENTITY(1,1) PRIMARY KEY,
        CustomerKey INT NOT NULL,
        TerminalKey INT NOT NULL,
        ShiftKey INT NOT NULL,
        GateInDateKey INT NOT NULL,
        GateOutDateKey INT NULL,
        GateTxnID INT NOT NULL,
        TruckPlate NVARCHAR(50),
        ContainerNo NVARCHAR(50),
        Direction NVARCHAR(50),
        GateInTime DATETIME,
        GateOutTime DATETIME NULL
    );

    PRINT 'All Mart tables created successfully without constraints!';
END;
GO

