-- PATIENT DRUGS TABLE (many-to-many: the drugs a patient may take)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'PatientDrugs')
BEGIN
    CREATE TABLE dbo.PatientDrugs (
        PatientId INT NOT NULL REFERENCES dbo.Patients(PatientId) ON DELETE CASCADE,
        DrugId    INT NOT NULL REFERENCES dbo.Drugs(DrugId) ON DELETE CASCADE,
        Dosage    NVARCHAR(100) NULL,
        Route     NVARCHAR(20) NULL,
        Frequency NVARCHAR(50) NULL,
        CONSTRAINT PK_PatientDrugs PRIMARY KEY (PatientId, DrugId)
    );
END
GO

IF COL_LENGTH('dbo.PatientDrugs', 'Dosage') IS NULL
BEGIN
    ALTER TABLE dbo.PatientDrugs
    ADD Dosage NVARCHAR(100) NULL
END
GO

IF COL_LENGTH('dbo.PatientDrugs', 'Route') IS NULL
BEGIN
    ALTER TABLE dbo.PatientDrugs
    ADD Route NVARCHAR(20) NULL
END
GO

IF COL_LENGTH('dbo.PatientDrugs', 'Frequency') IS NULL
BEGIN
    ALTER TABLE dbo.PatientDrugs
    ADD Frequency NVARCHAR(50) NULL
END
GO

-- Seed data below assumes a fresh database where the patients/drugs above got ids 1-6 / 1-5.
IF NOT EXISTS (SELECT * FROM dbo.PatientDrugs)
BEGIN
    INSERT INTO dbo.PatientDrugs (PatientId, DrugId, Dosage) VALUES
        (1, 1, N'10mg daily'),
        (1, 3, N'20mg nightly'),
        (2, 2, N'500mg twice daily'),
        (4, 4, N'2 puffs as needed'),
        (5, 1, N'10mg daily'),
        (5, 2, N'500mg twice daily'),
        (6, 3, N'20mg nightly');
END
GO

-- Fill in Route and Frequency on the rows above (the Medications table shows them as
-- their own columns). Only empty values are filled; Dosage is left as it is.
UPDATE pd
SET Route     = COALESCE(pd.Route, v.Route),
    Frequency = COALESCE(pd.Frequency, v.Frequency)
FROM dbo.PatientDrugs pd
JOIN dbo.Patients p ON p.PatientId = pd.PatientId
JOIN dbo.Drugs d    ON d.DrugId = pd.DrugId
JOIN (
    VALUES
        ('MRN000001', N'Lisinopril',   N'PO', N'Once daily'),
        ('MRN000001', N'Atorvastatin', N'PO', N'Nightly (QHS)'),
        ('MRN000002', N'Metformin',    N'PO', N'Twice daily (BID)'),
        ('MRN000004', N'Albuterol',    NULL,  N'As needed (PRN)'),
        ('MRN000005', N'Lisinopril',   N'PO', N'Once daily'),
        ('MRN000005', N'Metformin',    N'PO', N'Twice daily (BID)'),
        ('MRN000006', N'Atorvastatin', N'PO', N'Nightly (QHS)')
) AS v (Mrn, DrugName, Route, Frequency) ON v.Mrn = p.Mrn AND v.DrugName = d.Name
WHERE pd.Route IS NULL OR pd.Frequency IS NULL;
GO

-- MORE MEDICATIONS: looked up by Mrn and drug name. Route and Frequency use the
-- values the Medications form offers (PO, SC, IM, IV, Topical; Once daily, ...).
INSERT INTO dbo.PatientDrugs (PatientId, DrugId, Dosage, Route, Frequency)
SELECT p.PatientId, d.DrugId, v.Dosage, v.Route, v.Frequency
FROM (
    VALUES
        (1,  'MRN000004', N'Fluticasone',      N'110 mcg, 2 puffs', NULL,  N'Twice daily (BID)'),
        (2,  'MRN000005', N'Gabapentin',       N'300 mg',           N'PO', N'Three times daily (TID)'),
        (3,  'MRN000005', N'Insulin glargine', N'20 units',         N'SC', N'Nightly (QHS)'),
        (4,  'MRN000005', N'Cephalexin',       N'500 mg',           N'PO', N'Three times daily (TID)'),
        (5,  'MRN000007', N'Furosemide',       N'40 mg',            N'PO', N'Twice daily (BID)'),
        (6,  'MRN000007', N'Carvedilol',       N'12.5 mg',          N'PO', N'Twice daily (BID)'),
        (7,  'MRN000007', N'Lisinopril',       N'20 mg',            N'PO', N'Once daily'),
        (8,  'MRN000008', N'Ibuprofen',        N'400 mg',           N'PO', N'As needed (PRN)'),
        (9,  'MRN000010', N'Warfarin',         N'5 mg',             N'PO', N'Once daily'),
        (10, 'MRN000010', N'Ceftriaxone',      N'1 g',              N'IV', N'Once daily'),
        (11, 'MRN000010', N'Azithromycin',     N'500 mg',           N'PO', N'Once daily'),
        (12, 'MRN000010', N'Atorvastatin',     N'40 mg',            N'PO', N'Nightly (QHS)'),
        (13, 'MRN000011', N'Acetaminophen',    N'500 mg',           N'PO', N'As needed (PRN)')
) AS v (Seq, Mrn, DrugName, Dosage, Route, Frequency)
JOIN dbo.Patients p ON p.Mrn = v.Mrn
JOIN dbo.Drugs d    ON d.Name = v.DrugName
WHERE NOT EXISTS (SELECT 1 FROM dbo.PatientDrugs x WHERE x.PatientId = p.PatientId AND x.DrugId = d.DrugId)
ORDER BY v.Seq;
GO
