

-- 1. مسح الجدول القديم لو كان موجوداً لتجنب أي تعارض
IF OBJECT_ID('mart.dim_customer', 'U') IS NOT NULL
    DROP TABLE mart.dim_customer;
GO

-- 2. إنشاء جدول dim_customer بالتصميم الصحيح للـ SCD Type 2
CREATE TABLE mart.dim_customer (
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY, -- Surrogate Key (المفتاح البديل)
    CustomerID INT NOT NULL,                   -- Natural Key (كود العميل الأصلي)
    CustomerCode NVARCHAR(50),
    CustomerName NVARCHAR(255),
    Country NVARCHAR(50),
    ActiveFlag BIT,
    CustomerTier NVARCHAR(50),                 -- سيطبق عليه SCD Type 2
    CreditLimit DECIMAL(18, 2),                -- سيطبق عليه SCD Type 2
    
    -- أعمدة إدارة الـ SCD Type 2
    ValidFrom DATETIME NOT NULL,
    ValidTo DATETIME NULL,
    IsCurrent BIT NOT NULL DEFAULT 1
);
GO

-- 3. إدخال السجل المجهول (Unknown Member) لضمان عدم فشل الـ Facts لاحقاً
SET IDENTITY_INSERT mart.dim_customer ON;

INSERT INTO mart.dim_customer (CustomerKey, CustomerID, CustomerCode, CustomerName, Country, ActiveFlag, CustomerTier, CreditLimit, ValidFrom, ValidTo, IsCurrent)
VALUES (-1, -1, 'UNK', 'Unknown Customer', 'Unknown', 0, 'Unknown', 0.00, '1900-01-01', NULL, 1);

SET IDENTITY_INSERT mart.dim_customer OFF;
GO