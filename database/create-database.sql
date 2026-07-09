IF DB_ID('EcommerceDb') IS NULL
BEGIN
    CREATE DATABASE EcommerceDb;
END
GO

USE EcommerceDb;
GO

IF OBJECT_ID('Users', 'U') IS NULL
BEGIN
    CREATE TABLE Users
    (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        FullName NVARCHAR(150) NOT NULL,
        Email NVARCHAR(150) NOT NULL UNIQUE,
        PasswordHash NVARCHAR(MAX) NOT NULL,
        Role NVARCHAR(50) NOT NULL,
        CreatedDate DATETIME2 NOT NULL
    );
END
GO
