-- PATIENT DRUGS TABLE (many-to-many: the drugs a patient may take)
CREATE TABLE IF NOT EXISTS dbo.PatientDrugs (
    PatientId INT NOT NULL REFERENCES dbo.Patients(PatientId) ON DELETE CASCADE,
    DrugId    INT NOT NULL REFERENCES dbo.Drugs(DrugId) ON DELETE CASCADE,
    Dosage    VARCHAR(100) NULL,
    Route     VARCHAR(20) NULL,
    Frequency VARCHAR(50) NULL,
    CONSTRAINT PK_PatientDrugs PRIMARY KEY (PatientId, DrugId)
);

-- Seed data below assumes a fresh database where the patients/drugs above got ids 1-6 / 1-5.
DO $seed$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.PatientDrugs) THEN
        INSERT INTO dbo.PatientDrugs (PatientId, DrugId, Dosage) VALUES
            (1, 1, '10mg daily'),
            (1, 3, '20mg nightly'),
            (2, 2, '500mg twice daily'),
            (4, 4, '2 puffs as needed'),
            (5, 1, '10mg daily'),
            (5, 2, '500mg twice daily'),
            (6, 3, '20mg nightly');
    END IF;
END
$seed$;

-- Fill in Route and Frequency on the rows above (the Medications table shows them as
-- their own columns). Only empty values are filled; Dosage is left as it is.
UPDATE dbo.PatientDrugs pd
SET Route     = COALESCE(pd.Route, v.Route),
    Frequency = COALESCE(pd.Frequency, v.Frequency)
FROM dbo.Patients p, dbo.Drugs d, (
    VALUES
        ('MRN000001', 'Lisinopril',   'PO',          'Once daily'),
        ('MRN000001', 'Atorvastatin', 'PO',          'Nightly (QHS)'),
        ('MRN000002', 'Metformin',    'PO',          'Twice daily (BID)'),
        ('MRN000004', 'Albuterol',    NULL::VARCHAR, 'As needed (PRN)'),
        ('MRN000005', 'Lisinopril',   'PO',          'Once daily'),
        ('MRN000005', 'Metformin',    'PO',          'Twice daily (BID)'),
        ('MRN000006', 'Atorvastatin', 'PO',          'Nightly (QHS)')
) AS v (Mrn, DrugName, Route, Frequency)
WHERE p.PatientId = pd.PatientId AND d.DrugId = pd.DrugId
  AND v.Mrn = p.Mrn AND v.DrugName = d.Name
  AND (pd.Route IS NULL OR pd.Frequency IS NULL);

-- MORE MEDICATIONS: looked up by Mrn and drug name. Route and Frequency use the
-- values the Medications form offers (PO, SC, IM, IV, Topical; Once daily, ...).
INSERT INTO dbo.PatientDrugs (PatientId, DrugId, Dosage, Route, Frequency)
SELECT p.PatientId, d.DrugId, v.Dosage, v.Route, v.Frequency
FROM (
    VALUES
        (1,  'MRN000004', 'Fluticasone',      '110 mcg, 2 puffs', NULL, 'Twice daily (BID)'),
        (2,  'MRN000005', 'Gabapentin',       '300 mg',           'PO', 'Three times daily (TID)'),
        (3,  'MRN000005', 'Insulin glargine', '20 units',         'SC', 'Nightly (QHS)'),
        (4,  'MRN000005', 'Cephalexin',       '500 mg',           'PO', 'Three times daily (TID)'),
        (5,  'MRN000007', 'Furosemide',       '40 mg',            'PO', 'Twice daily (BID)'),
        (6,  'MRN000007', 'Carvedilol',       '12.5 mg',          'PO', 'Twice daily (BID)'),
        (7,  'MRN000007', 'Lisinopril',       '20 mg',            'PO', 'Once daily'),
        (8,  'MRN000008', 'Ibuprofen',        '400 mg',           'PO', 'As needed (PRN)'),
        (9,  'MRN000010', 'Warfarin',         '5 mg',             'PO', 'Once daily'),
        (10, 'MRN000010', 'Ceftriaxone',      '1 g',              'IV', 'Once daily'),
        (11, 'MRN000010', 'Azithromycin',     '500 mg',           'PO', 'Once daily'),
        (12, 'MRN000010', 'Atorvastatin',     '40 mg',            'PO', 'Nightly (QHS)'),
        (13, 'MRN000011', 'Acetaminophen',    '500 mg',           'PO', 'As needed (PRN)')
) AS v (Seq, Mrn, DrugName, Dosage, Route, Frequency)
JOIN dbo.Patients p ON p.Mrn = v.Mrn
JOIN dbo.Drugs d    ON d.Name = v.DrugName
ORDER BY v.Seq
ON CONFLICT DO NOTHING;
