-- CHART SEED
-- Each demo patient's chart: medical and family history, allergies, vitals, and labs.
-- Kept in one file so a patient's story stays consistent with their case (seed/cases.sql)
-- and medications (tables/PatientDrugs.sql). Patients are looked up by Mrn.
-- Each row is inserted only if it is missing, so new lines can be added and db-init re-run.
--
-- MRN000003 has no allergies and no labs on purpose: the chart must show missing data
-- as "not recorded", never as "no known allergies" or a normal result.

-- MEDICAL HISTORY
INSERT INTO dbo.MedicalHistory (PatientId, Condition, DiagnosisDate, Notes)
SELECT p.PatientId, h.Condition, h.DiagnosisDate, h.Notes
FROM (
    VALUES
        ('MRN000001', N'Hypertension',          '2019-04-10', N'Managed with lisinopril'),
        ('MRN000001', N'High cholesterol',      '2020-08-22', N'Managed with atorvastatin'),
        ('MRN000002', N'Type 2 diabetes',       '2021-03-15', N'Takes metformin; reports missed doses'),
        ('MRN000003', N'Low back strain',       '2022-05-10', N'Previous episode, resolved with physical therapy'),
        ('MRN000004', N'Asthma',                '2008-06-01', N'Uses albuterol inhaler as needed'),
        ('MRN000005', N'Type 2 diabetes',       '2012-02-20', N'Takes metformin'),
        ('MRN000005', N'Hypertension',          '2015-09-05', N'Takes lisinopril'),
        ('MRN000005', N'Peripheral neuropathy', '2023-01-12', N'Reduced feeling in both feet'),
        ('MRN000006', N'High cholesterol',      '2024-03-18', N'Takes atorvastatin')
) AS h (Mrn, Condition, DiagnosisDate, Notes)
JOIN dbo.Patients p ON p.Mrn = h.Mrn
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.MedicalHistory x
    WHERE x.PatientId = p.PatientId AND x.Condition = h.Condition
);
GO

-- FAMILY HISTORY
INSERT INTO dbo.FamilyHistory (PatientId, Relationship, Condition, Notes)
SELECT p.PatientId, f.Relationship, f.Condition, f.Notes
FROM (
    VALUES
        ('MRN000001', N'Father',  N'Heart attack',        N'At age 55'),
        ('MRN000001', N'Mother',  N'Type 2 diabetes',     NULL),
        ('MRN000002', N'Mother',  N'Type 2 diabetes',     NULL),
        ('MRN000002', N'Father',  N'High blood pressure', NULL),
        ('MRN000003', N'Father',  N'Osteoarthritis',      NULL),
        ('MRN000004', N'Mother',  N'Asthma',              NULL),
        ('MRN000005', N'Brother', N'Type 2 diabetes',     NULL),
        ('MRN000005', N'Mother',  N'Stroke',              N'At age 70'),
        ('MRN000006', N'Mother',  N'Depression',          NULL),
        ('MRN000006', N'Sister',  N'Anxiety',             NULL)
) AS f (Mrn, Relationship, Condition, Notes)
JOIN dbo.Patients p ON p.Mrn = f.Mrn
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.FamilyHistory x
    WHERE x.PatientId = p.PatientId AND x.Relationship = f.Relationship AND x.Condition = f.Condition
);
GO

-- ALLERGIES (none for MRN000003, see above)
INSERT INTO dbo.PatientAllergies (PatientId, Substance, Reaction)
SELECT p.PatientId, a.Substance, a.Reaction
FROM (
    VALUES
        ('MRN000001', N'Penicillin',  N'Hives'),
        ('MRN000002', N'Sulfa drugs', N'Rash'),
        ('MRN000004', N'Aspirin',     N'Wheezing'),
        ('MRN000004', N'Dust mites',  N'Sneezing and wheezing'),
        ('MRN000005', N'Latex',       N'Skin rash'),
        ('MRN000006', N'Codeine',     N'Nausea and vomiting')
) AS a (Mrn, Substance, Reaction)
JOIN dbo.Patients p ON p.Mrn = a.Mrn
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.PatientAllergies x
    WHERE x.PatientId = p.PatientId AND x.Substance = a.Substance
);
GO

-- VITALS: one reading per patient, around the time of their case
INSERT INTO dbo.PatientVitals
    (PatientId, RecordedAt, BloodPressure, HeartRate, RespiratoryRate, TemperatureC, OxygenSaturation, HeightCm, WeightKg)
SELECT p.PatientId, v.RecordedAt, v.BloodPressure, v.HeartRate, v.RespiratoryRate, v.TemperatureC, v.OxygenSaturation, v.HeightCm, v.WeightKg
FROM (
    VALUES
        ('MRN000001', '2026-10-01T09:15:00', N'148/92',  88, 18, 36.8, 98, 178, 92),
        ('MRN000002', '2026-10-02T06:00:00', N'118/76', 104, 20, 37.0, 97, 163, 84),
        ('MRN000003', '2026-10-03T10:00:00', N'128/82',  76, 16, 36.7, 99, 175, 81),
        ('MRN000004', '2026-10-04T08:00:00', N'122/78',  96, 22, 36.9, 94, 168, 61),
        ('MRN000005', '2026-10-03T07:00:00', N'152/88',  98, 18, 38.3, 96, 180, 101),
        ('MRN000006', '2026-10-02T14:00:00', N'124/80',  82, 16, 36.6, 99, 160, 58)
) AS v (Mrn, RecordedAt, BloodPressure, HeartRate, RespiratoryRate, TemperatureC, OxygenSaturation, HeightCm, WeightKg)
JOIN dbo.Patients p ON p.Mrn = v.Mrn
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.PatientVitals x
    WHERE x.PatientId = p.PatientId AND x.RecordedAt = v.RecordedAt
);
GO

-- LABS: Flag is Normal, High, or Low (the values the Create Case form offers). None for MRN000003.
INSERT INTO dbo.PatientLabResults (PatientId, TestName, Result, Unit, Flag, CollectedAt)
SELECT p.PatientId, l.TestName, l.Result, l.Unit, l.Flag, l.CollectedAt
FROM (
    VALUES
        ('MRN000001', N'Total cholesterol',       N'232',   N'mg/dL',     N'High',   '2026-09-30T07:45:00'),
        ('MRN000001', N'LDL cholesterol',         N'155',   N'mg/dL',     N'High',   '2026-09-30T07:45:00'),
        ('MRN000001', N'Troponin I',              N'<0.01', N'ng/mL',     N'Normal', '2026-10-01T09:30:00'),
        ('MRN000002', N'Glucose',                 N'412',   N'mg/dL',     N'High',   '2026-10-02T05:30:00'),
        ('MRN000002', N'Hemoglobin A1c',          N'10.2',  N'%',         N'High',   '2026-10-02T05:30:00'),
        ('MRN000002', N'Sodium',                  N'133',   N'mmol/L',    N'Low',    '2026-10-02T05:30:00'),
        ('MRN000002', N'Potassium',               N'4.1',   N'mmol/L',    N'Normal', '2026-10-02T05:30:00'),
        ('MRN000004', N'White blood cell count',  N'7.2',   N'x10^3/uL',  N'Normal', '2026-10-04T08:20:00'),
        ('MRN000004', N'Eosinophils',             N'6',     N'%',         N'High',   '2026-10-04T08:20:00'),
        ('MRN000005', N'White blood cell count',  N'14.8',  N'x10^3/uL',  N'High',   '2026-10-03T06:30:00'),
        ('MRN000005', N'Glucose',                 N'238',   N'mg/dL',     N'High',   '2026-10-03T06:30:00'),
        ('MRN000005', N'Hemoglobin A1c',          N'9.1',   N'%',         N'High',   '2026-10-03T06:30:00'),
        ('MRN000005', N'Creatinine',              N'1.1',   N'mg/dL',     N'Normal', '2026-10-03T06:30:00'),
        ('MRN000006', N'TSH',                     N'2.1',   N'mIU/L',     N'Normal', '2026-10-01T08:00:00')
) AS l (Mrn, TestName, Result, Unit, Flag, CollectedAt)
JOIN dbo.Patients p ON p.Mrn = l.Mrn
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.PatientLabResults x
    WHERE x.PatientId = p.PatientId AND x.TestName = l.TestName AND x.CollectedAt = l.CollectedAt
);
GO

-- ---------------------------------------------------------------------------
-- MORE CHART DATA: the new patients (MRN000007-MRN000012) and follow-up readings
-- for the first six. Separate statements in a fixed order, so the rows above keep their ids.
-- MRN000012 registered at the front desk today: no history, allergies, vitals, or labs yet.
-- ---------------------------------------------------------------------------

INSERT INTO dbo.MedicalHistory (PatientId, Condition, DiagnosisDate, Notes)
SELECT p.PatientId, h.Condition, h.DiagnosisDate, h.Notes
FROM (
    VALUES
        (1,  'MRN000005', N'Diabetic foot ulcer',             '2026-09-12', N'Right plantar foot; admitted 2026-10-03 with spreading redness'),
        (2,  'MRN000007', N'Heart failure (reduced EF)',      '2021-06-14', N'Ejection fraction 35% on last echo'),
        (3,  'MRN000007', N'Hypertension',                    '2009-03-02', N'Takes lisinopril'),
        (4,  'MRN000007', N'Type 2 diabetes',                 '2014-11-20', N'Diet controlled'),
        (5,  'MRN000008', N'Right ankle sprain',              '2021-04-10', N'High school soccer; healed without problems'),
        (6,  'MRN000009', N'Iron deficiency anemia',          '2022-01-18', N'Took iron supplements for three months'),
        (7,  'MRN000010', N'Atrial fibrillation',             '2018-07-09', N'On warfarin, INR goal 2 to 3'),
        (8,  'MRN000010', N'High cholesterol',                '2012-05-30', N'Takes atorvastatin'),
        (9,  'MRN000010', N'Benign prostatic hyperplasia',    '2016-02-11', NULL),
        (10, 'MRN000011', N'Recurrent ear infections',        '2018-01-05', N'Three ear infections before age 5')
) AS h (Seq, Mrn, Condition, DiagnosisDate, Notes)
JOIN dbo.Patients p ON p.Mrn = h.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.MedicalHistory x WHERE x.PatientId = p.PatientId AND x.Condition = h.Condition
)
ORDER BY h.Seq;
GO

INSERT INTO dbo.FamilyHistory (PatientId, Relationship, Condition, Notes)
SELECT p.PatientId, f.Relationship, f.Condition, f.Notes
FROM (
    VALUES
        (1,  'MRN000007', N'Mother',  N'Heart failure',       N'Died at age 74'),
        (2,  'MRN000007', N'Father',  N'Type 2 diabetes',     NULL),
        (3,  'MRN000008', N'Father',  N'Osteoarthritis',      N'Knee replacement at 60'),
        (4,  'MRN000008', N'Mother',  N'Hypothyroidism',      NULL),
        (5,  'MRN000009', N'Mother',  N'Depression',          N'Treated with medication'),
        (6,  'MRN000009', N'Brother', N'Anxiety',             NULL),
        (7,  'MRN000010', N'Father',  N'Stroke',              N'At age 72'),
        (8,  'MRN000010', N'Sister',  N'Atrial fibrillation', NULL),
        (9,  'MRN000011', N'Mother',  N'Asthma',              NULL),
        (10, 'MRN000011', N'Father',  N'Seasonal allergies',  NULL)
) AS f (Seq, Mrn, Relationship, Condition, Notes)
JOIN dbo.Patients p ON p.Mrn = f.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.FamilyHistory x
    WHERE x.PatientId = p.PatientId AND x.Relationship = f.Relationship AND x.Condition = f.Condition
)
ORDER BY f.Seq;
GO

INSERT INTO dbo.PatientAllergies (PatientId, Substance, Reaction)
SELECT p.PatientId, a.Substance, a.Reaction
FROM (
    VALUES
        (1, 'MRN000007', N'Morphine',       N'Itching'),
        (2, 'MRN000008', N'Peanuts',        N'Hives and lip swelling'),
        (3, 'MRN000009', N'Erythromycin',   N'Stomach cramps'),
        (4, 'MRN000010', N'ACE inhibitors', N'Angioedema'),
        (5, 'MRN000011', N'Amoxicillin',    N'Hives')
) AS a (Seq, Mrn, Substance, Reaction)
JOIN dbo.Patients p ON p.Mrn = a.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.PatientAllergies x WHERE x.PatientId = p.PatientId AND x.Substance = a.Substance
)
ORDER BY a.Seq;
GO

-- Follow-up readings show a trend on the chart (e.g. MRN000007 after diuresis,
-- MRN000010 after antibiotics)
INSERT INTO dbo.PatientVitals
    (PatientId, RecordedAt, BloodPressure, HeartRate, RespiratoryRate, TemperatureC, OxygenSaturation, HeightCm, WeightKg)
SELECT p.PatientId, v.RecordedAt, v.BloodPressure, v.HeartRate, v.RespiratoryRate, v.TemperatureC, v.OxygenSaturation, v.HeightCm, v.WeightKg
FROM (
    VALUES
        (1,  'MRN000002', '2026-10-03T06:00:00', N'116/74',  88, 18, 36.8, 98, 163, 84),
        (2,  'MRN000005', '2026-10-05T07:00:00', N'138/84',  86, 16, 37.2, 97, 180, 100.5),
        (3,  'MRN000001', '2026-11-04T11:05:00', N'142/90',  84, 16, 36.7, 98, 178, 91.5),
        (4,  'MRN000008', '2026-11-09T09:00:00', N'118/72',  64, 14, 36.6, 99, 183, 79),
        (5,  'MRN000011', '2026-11-12T16:00:00', N'108/66', 118, 22, 38.6, 99, 145, 36),
        (6,  'MRN000009', '2026-11-18T14:00:00', N'112/70',  72, 14, 36.5, 99, 158, 51),
        (7,  'MRN000010', '2026-11-21T19:30:00', N'104/62', 112, 26, 38.9, 89, 170, 74),
        (8,  'MRN000007', '2026-11-24T08:00:00', N'156/94', 102, 24, 36.9, 91, 157, 82.4),
        (9,  'MRN000010', '2026-11-24T08:00:00', N'122/74',  92, 20, 37.6, 94, 170, 73),
        (10, 'MRN000007', '2026-11-26T08:00:00', N'134/82',  84, 18, 36.8, 95, 157, 79.6)
) AS v (Seq, Mrn, RecordedAt, BloodPressure, HeartRate, RespiratoryRate, TemperatureC, OxygenSaturation, HeightCm, WeightKg)
JOIN dbo.Patients p ON p.Mrn = v.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.PatientVitals x WHERE x.PatientId = p.PatientId AND x.RecordedAt = v.RecordedAt
)
ORDER BY v.Seq;
GO

INSERT INTO dbo.PatientLabResults (PatientId, TestName, Result, Unit, Flag, CollectedAt)
SELECT p.PatientId, l.TestName, l.Result, l.Unit, l.Flag, l.CollectedAt
FROM (
    VALUES
        (1,  'MRN000002', N'Glucose',                N'186',      N'mg/dL',    N'High',   '2026-10-03T05:30:00'),
        (2,  'MRN000002', N'Sodium',                 N'137',      N'mmol/L',   N'Normal', '2026-10-03T05:30:00'),
        (3,  'MRN000005', N'ESR',                    N'68',       N'mm/hr',    N'High',   '2026-10-03T06:30:00'),
        (4,  'MRN000011', N'Rapid strep test',       N'Negative', NULL,        N'Normal', '2026-11-12T16:20:00'),
        (5,  'MRN000009', N'TSH',                    N'1.8',      N'mIU/L',    N'Normal', '2026-11-18T14:20:00'),
        (6,  'MRN000009', N'Hemoglobin',             N'12.6',     N'g/dL',     N'Normal', '2026-11-18T14:20:00'),
        (7,  'MRN000010', N'INR',                    N'2.6',      NULL,        N'Normal', '2026-11-21T20:00:00'),
        (8,  'MRN000010', N'White blood cell count', N'15.6',     N'x10^3/uL', N'High',   '2026-11-21T20:00:00'),
        (9,  'MRN000007', N'BNP',                    N'1240',     N'pg/mL',    N'High',   '2026-11-24T06:00:00'),
        (10, 'MRN000007', N'Sodium',                 N'134',      N'mmol/L',   N'Low',    '2026-11-24T06:00:00'),
        (11, 'MRN000007', N'Potassium',              N'3.4',      N'mmol/L',   N'Low',    '2026-11-24T06:00:00'),
        (12, 'MRN000007', N'Creatinine',             N'1.3',      N'mg/dL',    N'High',   '2026-11-24T06:00:00'),
        (13, 'MRN000010', N'INR',                    N'3.8',      NULL,        N'High',   '2026-11-24T06:00:00'),
        (14, 'MRN000010', N'Creatinine',             N'1.0',      N'mg/dL',    N'Normal', '2026-11-24T06:00:00')
) AS l (Seq, Mrn, TestName, Result, Unit, Flag, CollectedAt)
JOIN dbo.Patients p ON p.Mrn = l.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.PatientLabResults x
    WHERE x.PatientId = p.PatientId AND x.TestName = l.TestName AND x.CollectedAt = l.CollectedAt
)
ORDER BY l.Seq;
GO
