-- DRUGS TABLE (catalog of drugs that can be prescribed to patients)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Drugs')
BEGIN
    CREATE TABLE dbo.Drugs (
        DrugId      INT IDENTITY(1,1) PRIMARY KEY,
        Name        NVARCHAR(200) NOT NULL,
        Description NVARCHAR(1000) NULL
    );
END
GO

IF NOT EXISTS (SELECT * FROM dbo.Drugs)
BEGIN
    INSERT INTO dbo.Drugs (Name, Description) VALUES
        (N'Lisinopril',   N'ACE inhibitor used to treat high blood pressure'),
        (N'Metformin',    N'Used to control blood sugar in type 2 diabetes'),
        (N'Atorvastatin', N'Statin used to lower cholesterol'),
        (N'Albuterol',    N'Bronchodilator used to treat asthma'),
        (N'Amoxicillin',  N'Penicillin-type antibiotic');
END
GO

-- MORE DRUGS: the medicines the demo patients take or that their cases call for.
-- Added by name, so a database that already has the first five gets them too.
INSERT INTO dbo.Drugs (Name, Description)
SELECT v.Name, v.Description
FROM (
    VALUES
        (1,  N'Fluticasone',      N'Inhaled corticosteroid used as a daily asthma controller'),
        (2,  N'Insulin glargine', N'Long-acting insulin used to control blood sugar'),
        (3,  N'Cephalexin',       N'Cephalosporin antibiotic used for skin and soft tissue infections'),
        (4,  N'Gabapentin',       N'Used to treat nerve pain such as diabetic neuropathy'),
        (5,  N'Sertraline',       N'SSRI antidepressant used for depression and anxiety'),
        (6,  N'Cyclobenzaprine',  N'Muscle relaxant for short-term muscle spasm'),
        (7,  N'Furosemide',       N'Loop diuretic that removes extra fluid in heart failure'),
        (8,  N'Carvedilol',       N'Beta blocker used for heart failure and high blood pressure'),
        (9,  N'Warfarin',         N'Anticoagulant that prevents blood clots; needs INR monitoring'),
        (10, N'Azithromycin',     N'Macrolide antibiotic; can raise the INR in patients on warfarin'),
        (11, N'Ceftriaxone',      N'Cephalosporin antibiotic given IV or IM for pneumonia'),
        (12, N'Acetaminophen',    N'Pain and fever reliever'),
        (13, N'Ibuprofen',        N'NSAID for pain and inflammation; can worsen aspirin-sensitive asthma')
) AS v (Seq, Name, Description)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Drugs d WHERE d.Name = v.Name)
ORDER BY v.Seq;
GO
