-- PATIENTS TABLE
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Patients')
BEGIN
    CREATE TABLE dbo.Patients (
        PatientId           INT IDENTITY(1,1) PRIMARY KEY,
        Mrn                 NVARCHAR(20)  NULL, -- medical record number (unique when present; see index below)
        FirstName           NVARCHAR(100) NOT NULL,
        MiddleName          NVARCHAR(100) NULL,
        LastName            NVARCHAR(100) NOT NULL,
        PreferredName       NVARCHAR(50)  NULL,
        DateOfBirth         DATE          NOT NULL,
        GenderAtBirth       NVARCHAR(20)  NOT NULL,
        GenderIdentity      NVARCHAR(20)  NOT NULL,
        Pronouns            NVARCHAR(20)  NOT NULL,
        Status              NVARCHAR(20)  NOT NULL DEFAULT 'outpatient'
                            CHECK (Status IN ('outpatient', 'inpatient')),
        ProviderId          INT           NULL REFERENCES dbo.Providers(ProviderId), -- patient's medical provider
        UserId              INT           NULL
            CONSTRAINT FK_Patients_Users REFERENCES dbo.Users(UserId) -- patient portal account (NULL = no portal access)
    );
END
GO

-- MRN must be unique when present, but many patients may have none.
-- (A plain UNIQUE constraint would allow only one NULL.)
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'UX_Patients_Mrn')
BEGIN
    CREATE UNIQUE INDEX UX_Patients_Mrn ON dbo.Patients (Mrn) WHERE Mrn IS NOT NULL;
END
GO

-- Upgrade older Patients tables to the current patient demographic schema.

IF COL_LENGTH('dbo.Patients', 'PreferredName') IS NULL
BEGIN
    ALTER TABLE dbo.Patients
    ADD PreferredName NVARCHAR(50) NULL;
END
GO

IF COL_LENGTH('dbo.Patients', 'GenderAtBirth') IS NULL
BEGIN
    ALTER TABLE dbo.Patients
    ADD GenderAtBirth NVARCHAR(20) NULL;
END
GO

IF COL_LENGTH('dbo.Patients', 'GenderIdentity') IS NULL
BEGIN
    ALTER TABLE dbo.Patients
    ADD GenderIdentity NVARCHAR(20) NULL;
END
GO

IF COL_LENGTH('dbo.Patients', 'Pronouns') IS NULL
BEGIN
    ALTER TABLE dbo.Patients
    ADD Pronouns NVARCHAR(20) NULL;
END
GO

-- Backfill demographic fields for patients created under the older schema.
-- These fields are required by the current Patient API response.

UPDATE dbo.Patients
SET GenderAtBirth = N'Unknown'
WHERE GenderAtBirth IS NULL;
GO

UPDATE dbo.Patients
SET GenderIdentity = N'Unknown'
WHERE GenderIdentity IS NULL;
GO

UPDATE dbo.Patients
SET Pronouns = N'Unspecified'
WHERE Pronouns IS NULL;
GO

-- Bring upgraded databases in line with the current fresh-install schema.
ALTER TABLE dbo.Patients
ALTER COLUMN GenderAtBirth NVARCHAR(20) NOT NULL;
GO

ALTER TABLE dbo.Patients
ALTER COLUMN GenderIdentity NVARCHAR(20) NOT NULL;
GO

ALTER TABLE dbo.Patients
ALTER COLUMN Pronouns NVARCHAR(20) NOT NULL;
GO

-- Add ProviderId (and its FK) to a Patients table created before this relationship existed.
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Patients') AND name = 'ProviderId')
BEGIN
    ALTER TABLE dbo.Patients ADD ProviderId INT NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Patients_Providers')
BEGIN
    ALTER TABLE dbo.Patients
        ADD CONSTRAINT FK_Patients_Providers FOREIGN KEY (ProviderId) REFERENCES dbo.Providers(ProviderId);
END
GO

-- Add UserId (the patient portal account) to a Patients table created before the portal existed.
IF COL_LENGTH('dbo.Patients', 'UserId') IS NULL
BEGIN
    ALTER TABLE dbo.Patients
        ADD UserId INT NULL CONSTRAINT FK_Patients_Users REFERENCES dbo.Users(UserId);
END
GO

-- One patient per portal account. Filtered, because a plain UNIQUE in SQL Server
-- allows only a single NULL and most patients have no account.
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'UX_Patients_UserId' AND object_id = OBJECT_ID('dbo.Patients'))
BEGIN
    CREATE UNIQUE INDEX UX_Patients_UserId ON dbo.Patients (UserId) WHERE UserId IS NOT NULL;
END
GO

-- PATIENTS DATA
IF NOT EXISTS (SELECT * FROM dbo.Patients)
BEGIN
    INSERT INTO dbo.Patients (Mrn, FirstName, MiddleName, LastName, PreferredName, DateOfBirth, GenderAtBirth, GenderIdentity, Pronouns, Status, ProviderId) VALUES
        ('MRN000001', 'James',    'Robert',   'Carter',     'Jim',  '1984-03-12', 'Male',   'Man',       'he/him',    'outpatient', 1),
        ('MRN000002', 'Maria',    'Elena',    'Gonzalez',   NULL,   '1992-07-25', 'Female', 'Woman',     'she/her',   'inpatient',  2),
        ('MRN000003', 'David',    NULL,       'Nguyen',     NULL,   '1978-11-02', 'Male',   'Man',       'he/him',    'outpatient', 1),
        ('MRN000004', 'Sarah',    'Jane',     'Thompson',   'Sam',  '2001-01-19', 'Female', 'Nonbinary', 'they/them', 'outpatient', 3),
        ('MRN000005', 'Michael',  'A',        'Johnson',    'Mike', '1965-09-30', 'Male',   'Man',       'he/him',    'inpatient',  2),
        ('MRN000006', 'Aisha',    NULL,       'Patel',      NULL,   '1989-05-14', 'Female', 'Woman',     'she/her',   'outpatient', 3);
END
GO

-- MORE PATIENTS: added by Mrn, with their provider looked up by email
--   MRN000007 heart failure (nursing and occupational therapy cases)
--   MRN000008 knee injury (physical therapy case)
--   MRN000009 low mood (interprofessional case)
--   MRN000010 pneumonia while on warfarin (pharmacy case)
--   MRN000011 child with ear pain (nursing case)
--   MRN000012 walk-in registered at the front desk today, with almost no chart yet
INSERT INTO dbo.Patients (Mrn, FirstName, MiddleName, LastName, PreferredName, DateOfBirth, GenderAtBirth, GenderIdentity, Pronouns, Status, ProviderId)
SELECT v.Mrn, v.FirstName, v.MiddleName, v.LastName, v.PreferredName, CAST(v.DateOfBirth AS DATE),
       v.GenderAtBirth, v.GenderIdentity, v.Pronouns, v.Status, pr.ProviderId
FROM (
    VALUES
        (1, 'MRN000007', N'Carmen',   N'Lucia',     N'Rodriguez', NULL,    '1958-02-11', N'Female', N'Woman', N'she/her', 'inpatient',  'carlos.ramirez@clinic.example'),
        (2, 'MRN000008', N'Ethan',    N'Cole',      N'Walker',    NULL,    '2003-08-30', N'Male',   N'Man',   N'he/him',  'outpatient', 'ahmed.hassan@clinic.example'),
        (3, 'MRN000009', N'Linh',     N'Thi',       N'Tran',      NULL,    '1997-12-05', N'Female', N'Woman', N'she/her', 'outpatient', 'olivia.grant@clinic.example'),
        (4, 'MRN000010', N'Roberto',  N'Luis',      N'Hernandez', N'Beto', '1950-06-17', N'Male',   N'Man',   N'he/him',  'inpatient',  'grace.kim@clinic.example'),
        (5, 'MRN000011', N'Isabella', N'Marie',     N'Flores',    N'Bella', '2015-04-22', N'Female', N'Woman', N'she/her', 'outpatient', 'priya.rao@clinic.example'),
        (6, 'MRN000012', N'Kevin',    N'Chukwuma',  N'Okafor',    NULL,    '1987-10-09', N'Male',   N'Man',   N'he/him',  'outpatient', 'carlos.ramirez@clinic.example')
) AS v (Seq, Mrn, FirstName, MiddleName, LastName, PreferredName, DateOfBirth, GenderAtBirth, GenderIdentity, Pronouns, Status, ProviderEmail)
LEFT JOIN dbo.Providers pr ON pr.Email = v.ProviderEmail
WHERE NOT EXISTS (SELECT 1 FROM dbo.Patients p WHERE p.Mrn = v.Mrn)
ORDER BY v.Seq;
GO
