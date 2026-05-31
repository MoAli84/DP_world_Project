
IF NOT EXISTS (SELECT 1 FROM mart.dim_customer WHERE CustomerKey = -1)
BEGIN
    SET IDENTITY_INSERT mart.dim_customer ON;
    INSERT INTO mart.dim_customer (CustomerKey, CustomerID, CustomerCode, CustomerName, Country, ActiveFlag, CustomerTier, CreditLimit, ValidFrom, ValidTo, IsCurrent)
    VALUES (-1, -1, 'UNK', 'Unknown Customer', 'Unknown', 0, 'Unknown', 0.00, '1900-01-01', NULL, 1);
    SET IDENTITY_INSERT mart.dim_customer OFF;
END;

IF NOT EXISTS (SELECT 1 FROM mart.dim_terminal WHERE TerminalKey = -1)
BEGIN
    SET IDENTITY_INSERT mart.dim_terminal ON;
    INSERT INTO mart.dim_terminal (TerminalKey, TerminalID, TerminalCode, TerminalName, Zone, TerminalType)
    VALUES (-1, -1, 'UNK', 'Unknown Terminal', 'Unknown', 'Unknown');
    SET IDENTITY_INSERT mart.dim_terminal OFF;
END;

IF NOT EXISTS (SELECT 1 FROM mart.dim_equipment WHERE EquipmentKey = -1)
BEGIN
    SET IDENTITY_INSERT mart.dim_equipment ON;
    INSERT INTO mart.dim_equipment (EquipmentKey, EquipmentID, EquipmentCode, EquipmentType, CapacityTons, Status)
    VALUES (-1, -1, 'UNK', 'Unknown Equipment', 0, 'Unknown');
    SET IDENTITY_INSERT mart.dim_equipment OFF;
END;

IF NOT EXISTS (SELECT 1 FROM mart.dim_shift WHERE ShiftKey = -1)
BEGIN
    SET IDENTITY_INSERT mart.dim_shift ON;
    INSERT INTO mart.dim_shift (ShiftKey, ShiftID, ShiftCode, ShiftName, StartTime, EndTime)
    VALUES (-1, -1, 'UNK', 'Unknown Shift', '00:00:00', '00:00:00');
    SET IDENTITY_INSERT mart.dim_shift OFF;
END;