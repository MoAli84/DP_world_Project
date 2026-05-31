USE DP_World;
GO

IF OBJECT_ID('dbo.AuditLog', 'U') IS NOT NULL DROP TABLE dbo.AuditLog;
CREATE TABLE dbo.AuditLog (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    PackageName NVARCHAR(100),
    TableName NVARCHAR(100),
    StartTime DATETIME DEFAULT GETDATE(),
    EndTime DATETIME NULL,
    RowsInserted INT DEFAULT 0,
    Status NVARCHAR(50) DEFAULT 'SUCCESS'
);

IF OBJECT_ID('dbo.ErrorLog', 'U') IS NOT NULL DROP TABLE dbo.ErrorLog;
CREATE TABLE dbo.ErrorLog (
    ErrorID INT IDENTITY(1,1) PRIMARY KEY,
    PackageName NVARCHAR(100),
    TableName NVARCHAR(100),
    ErrorDate DATETIME DEFAULT GETDATE(),
    ErrorCode INT,
    ErrorColumn INT,
    ErrorDescription NVARCHAR(MAX)
);
GO