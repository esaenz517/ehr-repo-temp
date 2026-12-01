-- PROVIDERS TABLE (a patient's medical provider)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Providers')
BEGIN
    CREATE TABLE dbo.Providers (
        ProviderId INT IDENTITY(1,1) PRIMARY KEY,
        FirstName  NVARCHAR(100) NOT NULL,
        LastName   NVARCHAR(100) NOT NULL,
        Specialty  NVARCHAR(100) NULL,
        Phone      NVARCHAR(20) NULL,
        Email      NVARCHAR(200) NULL
    );
END
GO

IF NOT EXISTS (SELECT * FROM dbo.Providers)
BEGIN
    INSERT INTO dbo.Providers (FirstName, LastName, Specialty, Phone, Email) VALUES
        ('Susan', 'Lee',     'Cardiology',        '555-0101', 'susan.lee@clinic.example'),
        ('Mark',  'Feldman', 'Internal Medicine', '555-0102', 'mark.feldman@clinic.example'),
        ('Priya', 'Rao',     'Pediatrics',        '555-0103', 'priya.rao@clinic.example');
END
GO

-- MORE PROVIDERS: added by email, so a database that already has the first three gets them too
INSERT INTO dbo.Providers (FirstName, LastName, Specialty, Phone, Email)
SELECT v.FirstName, v.LastName, v.Specialty, v.Phone, v.Email
FROM (
    VALUES
        (1, N'Carlos', N'Ramirez', N'Family Medicine', N'555-0104', N'carlos.ramirez@clinic.example'),
        (2, N'Olivia', N'Grant',   N'Psychiatry',      N'555-0105', N'olivia.grant@clinic.example'),
        (3, N'Ahmed',  N'Hassan',  N'Orthopedics',     N'555-0106', N'ahmed.hassan@clinic.example'),
        (4, N'Grace',  N'Kim',     N'Pulmonology',     N'555-0107', N'grace.kim@clinic.example')
) AS v (Seq, FirstName, LastName, Specialty, Phone, Email)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Providers p WHERE p.Email = v.Email)
ORDER BY v.Seq;
GO
