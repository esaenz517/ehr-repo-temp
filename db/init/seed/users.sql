-- PEOPLE SEED
-- Each demo person gets an account (dbo.Users), a person row (dbo.Staff) with their
-- role, discipline, and department, and a login (dbo.T_Login).
-- Included by init.sql with :r, after the Staff and T_Login tables exist.
-- Every block skips rows that already exist, so re-running is safe.
--
-- Logins (username / password):
--   instructor / instructor123   Nursing instructor
--   pharmacy   / pharmacy123     Pharmacy instructor
--   therapy    / therapy123      Physical therapy instructor
--   admin      / admin123        Administrator
--   student    / student123      Nursing student
--   emmanuel, daniel, jacob, kinley, zachary, ana, luis: password is the username
--   occupational / occupational123  Occupational therapy instructor
--   maya, marcus: password is the username (OT and nursing students)
--   frontdesk  / frontdesk       Front desk (checks patients in, assigns rooms)
--   james      / james           Patient portal (James Carter, MRN000001)
--   carmen     / carmen          Patient portal (Carmen Rodriguez, MRN000007)

IF OBJECT_ID('tempdb..#People') IS NOT NULL DROP TABLE #People;

CREATE TABLE #People (
    Username       NVARCHAR(254),
    PasswordHash   NVARCHAR(100),
    Email          NVARCHAR(320),
    FirstName      NVARCHAR(100),
    LastName       NVARCHAR(100),
    RoleName       NVARCHAR(100),
    DisciplineCode NVARCHAR(50),
    DepartmentCode NVARCHAR(10)
);

INSERT INTO #People VALUES
    -- Instructors
    (N'instructor', N'$2b$12$IEeerdd1YbKnoui2WeZLHOoZgh7shNXg/6wA2Z4Z7uTzwCK5BGaSG', N'instructor@example.local',          N'Daniel',   N'Mejia',    N'FACULTY_INSTRUCTOR', N'NURSE',            N'NURS'),
    (N'pharmacy',   N'$2b$12$PatfTvI0ezc6sY5O14S8BOE8QKn7OOyXoqsUEmiP7.5YkQGgCLcoG', N'pharmacy.instructor@example.local', N'Maria',    N'Alvarez',  N'FACULTY_INSTRUCTOR', N'PHARMACY',         N'PHAR'),
    (N'therapy',    N'$2b$12$AVrcPD8oAWz3jsXnzLTR8.7gF8/qipfrVdMoY4Arru6l0xnQsyAIi', N'therapy.instructor@example.local',  N'Robert',   N'Chen',     N'FACULTY_INSTRUCTOR', N'PHYSICAL_THERAPY', N'PT'),
    -- Administrator (no discipline or department: sees all departments)
    (N'admin',      N'$2b$12$A9vbFqkRvQ0LQ72dVNyure12xBdeAJEvobNYQEDUXmWImFX0MPMPu', N'admin@example.local',               N'Jordan',   N'Reyes',    N'ADMIN',              NULL,               NULL),
    -- Students
    (N'student',    N'$2b$12$i.woXWQz6qB2m17SC2fYneRExFaPefSJ1hEfL6spySNCFDlrovVky', N'student@example.local',             N'Sam',      N'Student',  N'STUDENT',            N'NURSE',            N'NURS'),
    (N'emmanuel',   N'$2b$12$5OCsrcn4pEVdHYP8xHkGRODzNM.XhR.2uI6XMPI8F3OPqtwuV4Vca', N'esaenz16@miners.utep.edu',          N'Emmanuel', N'Saenz',    N'STUDENT',            N'NURSE',            N'NURS'),
    (N'daniel',     N'$2b$12$b6FN9us0SmgbUhj./CY9W.kt9QPxc/GrPoGuao4rZfBFdYO901h1a', N'djmarin1@miners.utep.edu',          N'Daniel',   N'Marin',    N'STUDENT',            N'PHYSICIAN',        N'IHS'),
    (N'jacob',      N'$2b$12$9ViNyGrsjoMQUuJfs4Uzhul9WWdJIYA24dpwh8lOeOhbTTt/UTr7q', N'jasilva6@miners.utep.edu',          N'Jacob',    N'Silva',    N'STUDENT',            N'PHYSICAL_THERAPY', N'PT'),
    (N'kinley',     N'$2b$12$2IuPgPE7VvZF7tpa0vGgfuOSPxuOfnAtdgPEsy7HPgY84qeaEKc.a', N'ktwangyel@miners.utep.edu',         N'Kinley',   N'Wangyel',  N'STUDENT',            N'PSYCHIATRY',       N'IHS'),
    (N'zachary',    N'$2b$12$Ie/ipuMHu4WiPnO9T8Mnxud/AxGNKMwjdKS3B1IZGVpEkAa9uCGfq', N'zawittmann@miners.utep.edu',        N'Zachary',  N'Wittmann', N'STUDENT',            N'NURSE',            N'NURS'),
    (N'ana',        N'$2b$12$rZpJGhONrwWM67Dp5u5VC.eh.yBMpP2aZjjYYWr2bzwAL3/RuByXe', N'ana.torres@example.local',          N'Ana',      N'Torres',   N'STUDENT',            N'PHARMACY',         N'PHAR'),
    (N'luis',       N'$2b$12$kgokr/bw6xqHzVoxCOaGueUXnJD8jC8m87MkiZFumsovdAI5BKI.u', N'luis.herrera@example.local',        N'Luis',     N'Herrera',  N'STUDENT',            N'PHARMACY',         N'PHAR'),
    -- Front desk (no discipline or department)
    (N'frontdesk',  N'$2b$12$hwl1bgaflTCDiLzJ5XiSUu5rp7ls9bDQS4x8sRkQG80wtj1pvdXNG', N'frontdesk@example.local',           N'Rosa',     N'Martinez', N'FRONT_DESK',         NULL,               NULL);

-- ACCOUNTS
INSERT INTO dbo.Users (Email, PasswordHash, AccountStatus)
SELECT p.Email, NULL, 'active'
FROM #People p
WHERE NOT EXISTS (SELECT 1 FROM dbo.Users u WHERE u.Email = p.Email);

-- PEOPLE: one Staff row per account
INSERT INTO dbo.Staff (UserId, FirstName, MiddleName, LastName, RoleId, DisciplineId, DepartmentId)
SELECT u.UserId, p.FirstName, NULL, p.LastName, r.RoleId, d.DisciplineId, dep.DepartmentId
FROM #People p
JOIN dbo.Users u              ON u.Email = p.Email
JOIN dbo.Roles r              ON r.RoleName = p.RoleName
LEFT JOIN dbo.Disciplines d   ON d.Code = p.DisciplineCode
LEFT JOIN dbo.Departments dep ON dep.Code = p.DepartmentCode
WHERE NOT EXISTS (SELECT 1 FROM dbo.Staff s WHERE s.UserId = u.UserId);

-- LOGINS
INSERT INTO dbo.T_Login (username, password_hash, userid)
SELECT p.Username, p.PasswordHash, u.UserId
FROM #People p
JOIN dbo.Users u ON u.Email = p.Email
WHERE NOT EXISTS (SELECT 1 FROM dbo.T_Login l WHERE l.username = p.Username);

DROP TABLE #People;
GO

-- PATIENT PORTAL ACCOUNTS
-- A patient signs in with the same login page. Their account is linked from
-- dbo.Patients.UserId instead of dbo.Staff, so they get no staff role or permissions
-- and only see their own record through the /portal API.
IF OBJECT_ID('tempdb..#PortalPatients') IS NOT NULL DROP TABLE #PortalPatients;

CREATE TABLE #PortalPatients (
    Username     NVARCHAR(254),
    PasswordHash NVARCHAR(100),
    Email        NVARCHAR(320),
    Mrn          NVARCHAR(20)
);

INSERT INTO #PortalPatients VALUES
    (N'james',  N'$2b$12$ej9r2Jxg6UFAoHLTc.PCDueZ02d4elvPh3I0vqGekNkZYZg8AUstK', N'james.carter@example.local',    N'MRN000001'),
    (N'carmen', N'$2b$12$i/N5J85m4dtD252RqfvjbeLxshmJ5M8VcqT5BbdLMJjnSswrp7tBy', N'carmen.rodriguez@example.local', N'MRN000007');

INSERT INTO dbo.Users (Email, PasswordHash, AccountStatus)
SELECT pp.Email, NULL, 'active'
FROM #PortalPatients pp
WHERE NOT EXISTS (SELECT 1 FROM dbo.Users u WHERE u.Email = pp.Email)
ORDER BY pp.Mrn;

UPDATE p SET UserId = u.UserId
FROM dbo.Patients p
JOIN #PortalPatients pp ON pp.Mrn = p.Mrn
JOIN dbo.Users u        ON u.Email = pp.Email
WHERE p.UserId IS NULL;

INSERT INTO dbo.T_Login (username, password_hash, userid)
SELECT pp.Username, pp.PasswordHash, u.UserId
FROM #PortalPatients pp
JOIN dbo.Users u ON u.Email = pp.Email
WHERE NOT EXISTS (SELECT 1 FROM dbo.T_Login l WHERE l.username = pp.Username);

DROP TABLE #PortalPatients;
GO

-- MORE PEOPLE: an occupational therapy instructor and two more students.
-- A separate block, in a fixed order, so the people above keep their ids.
IF OBJECT_ID('tempdb..#MorePeople') IS NOT NULL DROP TABLE #MorePeople;

CREATE TABLE #MorePeople (
    Seq            INT,
    Username       NVARCHAR(254),
    PasswordHash   NVARCHAR(100),
    Email          NVARCHAR(320),
    FirstName      NVARCHAR(100),
    LastName       NVARCHAR(100),
    RoleName       NVARCHAR(100),
    DisciplineCode NVARCHAR(50),
    DepartmentCode NVARCHAR(10)
);

INSERT INTO #MorePeople VALUES
    (1, N'occupational', N'$2b$12$xfJv3OcG/3ZO4IEQhajxmuT94BCoKh2zGrV/58FpfOvWujehTnPHe', N'ot.instructor@example.local', N'Laura',  N'Benitez', N'FACULTY_INSTRUCTOR', N'OCCUPATIONAL_THERAPY', N'OT'),
    (2, N'maya',         N'$2b$12$I2OLWSg6.Ri0qOq85bmuBe.Z2Q1mMuzznugjrkRRzcz8mM1LGcKV.', N'maya.castillo@example.local', N'Maya',   N'Castillo', N'STUDENT',           N'OCCUPATIONAL_THERAPY', N'OT'),
    (3, N'marcus',       N'$2b$12$EyOZm24wZHL8hKKR.xh.sexhb8lIdB/RhzxwCDmJ2vL5NCh1/lMpO', N'marcus.delgado@example.local', N'Marcus', N'Delgado', N'STUDENT',           N'NURSE',                N'NURS');

INSERT INTO dbo.Users (Email, PasswordHash, AccountStatus)
SELECT p.Email, NULL, 'active'
FROM #MorePeople p
WHERE NOT EXISTS (SELECT 1 FROM dbo.Users u WHERE u.Email = p.Email)
ORDER BY p.Seq;

INSERT INTO dbo.Staff (UserId, FirstName, MiddleName, LastName, RoleId, DisciplineId, DepartmentId)
SELECT u.UserId, p.FirstName, NULL, p.LastName, r.RoleId, d.DisciplineId, dep.DepartmentId
FROM #MorePeople p
JOIN dbo.Users u              ON u.Email = p.Email
JOIN dbo.Roles r              ON r.RoleName = p.RoleName
LEFT JOIN dbo.Disciplines d   ON d.Code = p.DisciplineCode
LEFT JOIN dbo.Departments dep ON dep.Code = p.DepartmentCode
WHERE NOT EXISTS (SELECT 1 FROM dbo.Staff s WHERE s.UserId = u.UserId)
ORDER BY p.Seq;

INSERT INTO dbo.T_Login (username, password_hash, userid)
SELECT p.Username, p.PasswordHash, u.UserId
FROM #MorePeople p
JOIN dbo.Users u ON u.Email = p.Email
WHERE NOT EXISTS (SELECT 1 FROM dbo.T_Login l WHERE l.username = p.Username)
ORDER BY p.Seq;

DROP TABLE #MorePeople;
GO

-- PEOPLE WITHOUT A LOGIN: students on a course roster who have no account yet
INSERT INTO dbo.Staff (FirstName, MiddleName, LastName, RoleId, DisciplineId, DepartmentId)
SELECT s.FirstName, s.MiddleName, s.LastName, r.RoleId, d.DisciplineId, dep.DepartmentId
FROM (
    VALUES
        (1, N'Priscilla', NULL, N'Ochoa',    'STUDENT', N'NURSE',            N'NURS'),
        (2, N'Brian',     N'T', N'Kowalski', 'STUDENT', N'PHYSICAL_THERAPY', N'PT')
) AS s (Seq, FirstName, MiddleName, LastName, RoleName, DisciplineCode, DepartmentCode)
JOIN dbo.Roles r              ON r.RoleName = s.RoleName
LEFT JOIN dbo.Disciplines d   ON d.Code = s.DisciplineCode
LEFT JOIN dbo.Departments dep ON dep.Code = s.DepartmentCode
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Staff x
    WHERE x.FirstName = s.FirstName AND x.LastName = s.LastName AND x.UserId IS NULL
)
ORDER BY s.Seq;
GO
