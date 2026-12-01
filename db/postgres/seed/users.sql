-- PEOPLE SEED
-- Each demo person gets an account (dbo.Users), a person row (dbo.Staff) with their
-- role, discipline, and department, and a login (dbo.T_Login).
-- Included by init.sql with \ir, after the Staff and T_Login tables exist.
-- Every block skips rows that already exist, so re-running is safe.
-- Usernames are stored in lowercase: Postgres compares text case-sensitively.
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

DROP TABLE IF EXISTS pg_temp.people;

CREATE TEMP TABLE people (
    Seq            INT, -- order of the Users rows (UserId)
    StaffSeq       INT, -- order of the Staff rows (StaffId), as SQL Server assigns them
    Username       VARCHAR(254),
    PasswordHash   VARCHAR(100),
    Email          VARCHAR(320),
    FirstName      VARCHAR(100),
    LastName       VARCHAR(100),
    RoleName       VARCHAR(100),
    DisciplineCode VARCHAR(50),
    DepartmentCode VARCHAR(10)
);

INSERT INTO people VALUES
    -- Instructors
    (1,   8, 'instructor', '$2b$12$IEeerdd1YbKnoui2WeZLHOoZgh7shNXg/6wA2Z4Z7uTzwCK5BGaSG', 'instructor@example.local',          'Daniel',   'Mejia',    'FACULTY_INSTRUCTOR', 'NURSE',            'NURS'),
    (2,   9, 'pharmacy',   '$2b$12$PatfTvI0ezc6sY5O14S8BOE8QKn7OOyXoqsUEmiP7.5YkQGgCLcoG', 'pharmacy.instructor@example.local', 'Maria',    'Alvarez',  'FACULTY_INSTRUCTOR', 'PHARMACY',         'PHAR'),
    (3,  12, 'therapy',    '$2b$12$AVrcPD8oAWz3jsXnzLTR8.7gF8/qipfrVdMoY4Arru6l0xnQsyAIi', 'therapy.instructor@example.local',  'Robert',   'Chen',     'FACULTY_INSTRUCTOR', 'PHYSICAL_THERAPY', 'PT'),
    -- Administrator (no discipline or department: sees all departments)
    (4,   1, 'admin',      '$2b$12$A9vbFqkRvQ0LQ72dVNyure12xBdeAJEvobNYQEDUXmWImFX0MPMPu', 'admin@example.local',               'Jordan',   'Reyes',    'ADMIN',              NULL,               NULL),
    -- Students
    (5,   6, 'student',    '$2b$12$i.woXWQz6qB2m17SC2fYneRExFaPefSJ1hEfL6spySNCFDlrovVky', 'student@example.local',             'Sam',      'Student',  'STUDENT',            'NURSE',            'NURS'),
    (6,   7, 'emmanuel',   '$2b$12$5OCsrcn4pEVdHYP8xHkGRODzNM.XhR.2uI6XMPI8F3OPqtwuV4Vca', 'esaenz16@miners.utep.edu',          'Emmanuel', 'Saenz',    'STUDENT',            'NURSE',            'NURS'),
    (7,   3, 'daniel',     '$2b$12$b6FN9us0SmgbUhj./CY9W.kt9QPxc/GrPoGuao4rZfBFdYO901h1a', 'djmarin1@miners.utep.edu',          'Daniel',   'Marin',    'STUDENT',            'PHYSICIAN',        'IHS'),
    (8,  13, 'jacob',      '$2b$12$9ViNyGrsjoMQUuJfs4Uzhul9WWdJIYA24dpwh8lOeOhbTTt/UTr7q', 'jasilva6@miners.utep.edu',          'Jacob',    'Silva',    'STUDENT',            'PHYSICAL_THERAPY', 'PT'),
    (9,   4, 'kinley',     '$2b$12$2IuPgPE7VvZF7tpa0vGgfuOSPxuOfnAtdgPEsy7HPgY84qeaEKc.a', 'ktwangyel@miners.utep.edu',         'Kinley',   'Wangyel',  'STUDENT',            'PSYCHIATRY',       'IHS'),
    (10,  5, 'zachary',    '$2b$12$Ie/ipuMHu4WiPnO9T8Mnxud/AxGNKMwjdKS3B1IZGVpEkAa9uCGfq', 'zawittmann@miners.utep.edu',        'Zachary',  'Wittmann', 'STUDENT',            'NURSE',            'NURS'),
    (11, 10, 'ana',        '$2b$12$rZpJGhONrwWM67Dp5u5VC.eh.yBMpP2aZjjYYWr2bzwAL3/RuByXe', 'ana.torres@example.local',          'Ana',      'Torres',   'STUDENT',            'PHARMACY',         'PHAR'),
    (12, 11, 'luis',       '$2b$12$kgokr/bw6xqHzVoxCOaGueUXnJD8jC8m87MkiZFumsovdAI5BKI.u', 'luis.herrera@example.local',        'Luis',     'Herrera',  'STUDENT',            'PHARMACY',         'PHAR'),
    -- Front desk (no discipline or department)
    (13,  2, 'frontdesk',  '$2b$12$hwl1bgaflTCDiLzJ5XiSUu5rp7ls9bDQS4x8sRkQG80wtj1pvdXNG', 'frontdesk@example.local',           'Rosa',     'Martinez', 'FRONT_DESK',         NULL,               NULL);

-- ACCOUNTS
INSERT INTO dbo.Users (Email, PasswordHash, AccountStatus)
SELECT p.Email, NULL, 'active'
FROM people p
ORDER BY p.Seq
ON CONFLICT (Email) DO NOTHING;

-- PEOPLE: one Staff row per account
INSERT INTO dbo.Staff (UserId, FirstName, MiddleName, LastName, RoleId, DisciplineId, DepartmentId)
SELECT u.UserId, p.FirstName, NULL, p.LastName, r.RoleId, d.DisciplineId, dep.DepartmentId
FROM people p
JOIN dbo.Users u              ON u.Email = p.Email
JOIN dbo.Roles r              ON r.RoleName = p.RoleName
LEFT JOIN dbo.Disciplines d   ON d.Code = p.DisciplineCode
LEFT JOIN dbo.Departments dep ON dep.Code = p.DepartmentCode
WHERE NOT EXISTS (SELECT 1 FROM dbo.Staff s WHERE s.UserId = u.UserId)
ORDER BY p.StaffSeq;

-- LOGINS
INSERT INTO dbo.T_Login (username, password_hash, userid)
SELECT p.Username, p.PasswordHash, u.UserId
FROM people p
JOIN dbo.Users u ON u.Email = p.Email
ORDER BY p.Seq
ON CONFLICT (username) DO NOTHING;

DROP TABLE people;

-- PATIENT PORTAL ACCOUNTS
-- A patient signs in with the same login page. Their account is linked from
-- dbo.Patients.UserId instead of dbo.Staff, so they get no staff role or permissions
-- and only see their own record through the /portal API.
DROP TABLE IF EXISTS pg_temp.portal_patients;

CREATE TEMP TABLE portal_patients (
    Username     VARCHAR(254),
    PasswordHash VARCHAR(100),
    Email        VARCHAR(320),
    Mrn          VARCHAR(20)
);

INSERT INTO portal_patients VALUES
    ('james',  '$2b$12$ej9r2Jxg6UFAoHLTc.PCDueZ02d4elvPh3I0vqGekNkZYZg8AUstK', 'james.carter@example.local',     'MRN000001'),
    ('carmen', '$2b$12$i/N5J85m4dtD252RqfvjbeLxshmJ5M8VcqT5BbdLMJjnSswrp7tBy', 'carmen.rodriguez@example.local', 'MRN000007');

INSERT INTO dbo.Users (Email, PasswordHash, AccountStatus)
SELECT pp.Email, NULL, 'active'
FROM portal_patients pp
ORDER BY pp.Mrn
ON CONFLICT (Email) DO NOTHING;

UPDATE dbo.Patients p SET UserId = u.UserId
FROM portal_patients pp
JOIN dbo.Users u ON u.Email = pp.Email
WHERE pp.Mrn = p.Mrn AND p.UserId IS NULL;

INSERT INTO dbo.T_Login (username, password_hash, userid)
SELECT pp.Username, pp.PasswordHash, u.UserId
FROM portal_patients pp
JOIN dbo.Users u ON u.Email = pp.Email
ORDER BY pp.Mrn
ON CONFLICT (username) DO NOTHING;

DROP TABLE portal_patients;

-- MORE PEOPLE: an occupational therapy instructor and two more students.
-- A separate block, in a fixed order, so the people above keep their ids.
DROP TABLE IF EXISTS pg_temp.more_people;

CREATE TEMP TABLE more_people (
    Seq            INT,
    Username       VARCHAR(254),
    PasswordHash   VARCHAR(100),
    Email          VARCHAR(320),
    FirstName      VARCHAR(100),
    LastName       VARCHAR(100),
    RoleName       VARCHAR(100),
    DisciplineCode VARCHAR(50),
    DepartmentCode VARCHAR(10)
);

INSERT INTO more_people VALUES
    (1, 'occupational', '$2b$12$xfJv3OcG/3ZO4IEQhajxmuT94BCoKh2zGrV/58FpfOvWujehTnPHe', 'ot.instructor@example.local',  'Laura',  'Benitez',  'FACULTY_INSTRUCTOR', 'OCCUPATIONAL_THERAPY', 'OT'),
    (2, 'maya',         '$2b$12$I2OLWSg6.Ri0qOq85bmuBe.Z2Q1mMuzznugjrkRRzcz8mM1LGcKV.', 'maya.castillo@example.local',  'Maya',   'Castillo', 'STUDENT',            'OCCUPATIONAL_THERAPY', 'OT'),
    (3, 'marcus',       '$2b$12$EyOZm24wZHL8hKKR.xh.sexhb8lIdB/RhzxwCDmJ2vL5NCh1/lMpO', 'marcus.delgado@example.local', 'Marcus', 'Delgado',  'STUDENT',            'NURSE',                'NURS');

INSERT INTO dbo.Users (Email, PasswordHash, AccountStatus)
SELECT p.Email, NULL, 'active'
FROM more_people p
ORDER BY p.Seq
ON CONFLICT (Email) DO NOTHING;

INSERT INTO dbo.Staff (UserId, FirstName, MiddleName, LastName, RoleId, DisciplineId, DepartmentId)
SELECT u.UserId, p.FirstName, NULL, p.LastName, r.RoleId, d.DisciplineId, dep.DepartmentId
FROM more_people p
JOIN dbo.Users u              ON u.Email = p.Email
JOIN dbo.Roles r              ON r.RoleName = p.RoleName
LEFT JOIN dbo.Disciplines d   ON d.Code = p.DisciplineCode
LEFT JOIN dbo.Departments dep ON dep.Code = p.DepartmentCode
WHERE NOT EXISTS (SELECT 1 FROM dbo.Staff s WHERE s.UserId = u.UserId)
ORDER BY p.Seq;

INSERT INTO dbo.T_Login (username, password_hash, userid)
SELECT p.Username, p.PasswordHash, u.UserId
FROM more_people p
JOIN dbo.Users u ON u.Email = p.Email
ORDER BY p.Seq
ON CONFLICT (username) DO NOTHING;

DROP TABLE more_people;

-- PEOPLE WITHOUT A LOGIN: students on a course roster who have no account yet
INSERT INTO dbo.Staff (FirstName, MiddleName, LastName, RoleId, DisciplineId, DepartmentId)
SELECT s.FirstName, s.MiddleName, s.LastName, r.RoleId, d.DisciplineId, dep.DepartmentId
FROM (
    VALUES
        (1, 'Priscilla', NULL, 'Ochoa',    'STUDENT', 'NURSE',            'NURS'),
        (2, 'Brian',     'T',  'Kowalski', 'STUDENT', 'PHYSICAL_THERAPY', 'PT')
) AS s (Seq, FirstName, MiddleName, LastName, RoleName, DisciplineCode, DepartmentCode)
JOIN dbo.Roles r              ON r.RoleName = s.RoleName
LEFT JOIN dbo.Disciplines d   ON d.Code = s.DisciplineCode
LEFT JOIN dbo.Departments dep ON dep.Code = s.DepartmentCode
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Staff x
    WHERE x.FirstName = s.FirstName AND x.LastName = s.LastName AND x.UserId IS NULL
)
ORDER BY s.Seq;
