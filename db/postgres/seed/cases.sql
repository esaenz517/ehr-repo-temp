-- CASES SEED
-- Demo cases and who they are assigned to.
-- Included by init.sql with \ir, after every table and seed/users.sql (assignments need the logins).
-- IDs differ between databases, so rows are looked up by stable values instead:
--   patients by Mrn, people by T_Login.username (through their account), cases by
--   Mrn + ChiefComplaint, courses by subject code + number for the Fall 2026 term.
-- Each row is inserted only if it is missing, so new lines can be added and db-init re-run.

-- CASES: each written by an instructor
INSERT INTO dbo.Cases (PatientId, ChiefComplaint, Narrative, CreatedByStaffId)
SELECT p.PatientId, c.ChiefComplaint, c.Narrative, author.StaffId
FROM (
    VALUES
        (1, 'instructor', 'MRN000001', 'Chest tightness on exertion',
         '42-year-old man with hypertension and high cholesterol. Two weeks of chest tightness when climbing stairs that eases with rest. Takes lisinopril and atorvastatin.'),
        (2, 'instructor', 'MRN000002', 'High blood sugar with fatigue',
         '34-year-old woman with type 2 diabetes admitted for blood glucose above 400 mg/dL, increased thirst, and three days of fatigue. Reports missing metformin doses.'),
        (3, 'therapy',    'MRN000003', 'Low back pain after lifting',
         '47-year-old man with sudden low back pain after lifting boxes at work four days ago. Pain is worse when bending; no numbness or weakness in the legs.'),
        (4, 'instructor', 'MRN000004', 'Worsening shortness of breath',
         '25-year-old with asthma reporting a week of wheezing and shortness of breath at night, using their albuterol inhaler four to five times a day.'),
        (5, 'instructor', 'MRN000005', 'Foot wound that is not healing',
         '61-year-old man with type 2 diabetes and hypertension admitted for a wound on the right foot that has not healed in three weeks, with redness spreading around it.'),
        (6, 'instructor', 'MRN000006', 'Trouble sleeping and racing thoughts',
         '37-year-old woman with two months of difficulty falling asleep, racing thoughts at night, and trouble concentrating at work.'),
        (7, 'pharmacy',   'MRN000002', 'Missed metformin doses',
         '34-year-old woman with type 2 diabetes who skips evening metformin because of stomach upset. Review the regimen, side effects, and adherence options.'),
        (8, 'pharmacy',   'MRN000001', 'Statin and blood pressure medication review',
         '42-year-old man on lisinopril and atorvastatin with LDL still above goal. Check doses, interactions, and what to change.')
) AS c (Seq, Author, Mrn, ChiefComplaint, Narrative)
JOIN dbo.Patients p   ON p.Mrn = c.Mrn
JOIN dbo.T_Login l    ON l.username = c.Author
JOIN dbo.Staff author ON author.UserId = l.userid
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Cases x
    WHERE x.PatientId = p.PatientId AND x.ChiefComplaint = c.ChiefComplaint
)
ORDER BY c.Seq;

-- ASSIGNMENTS: who gets which case, by login username. Every student login gets at least one.
-- Course is "SUBJ NUMBER" of the Fall 2026 offering.
INSERT INTO dbo.Assignment (CaseId, EncounterStatus, CourseId, DueDate, AssignmentType, AssignedTo, AssignedBy)
SELECT c.CaseId, a.Status, co.CourseId, a.DueDate::timestamp, a.AssignmentType, stu.StaffId, ins.StaffId
FROM (
    VALUES
        -- Nursing
        (1,  'MRN000002', 'High blood sugar with fatigue',               'emmanuel', 'instructor', 'not_started', 'NURS', '3310', '2026-11-20', 'graded'),
        (2,  'MRN000005', 'Foot wound that is not healing',              'emmanuel', 'instructor', 'in_progress', 'NURS', '3310', '2026-11-13', 'graded'),
        (3,  'MRN000005', 'Foot wound that is not healing',              'zachary',  'instructor', 'not_started', 'NURS', '3310', '2026-10-23', 'graded'),
        (4,  'MRN000004', 'Worsening shortness of breath',               'zachary',  'instructor', 'submitted',   'NURS', '3310', '2026-11-09', 'practice'),
        (5,  'MRN000002', 'High blood sugar with fatigue',               'student',  'instructor', 'signed',      'NURS', '3310', '2026-10-02', 'practice'),
        -- Interprofessional
        (6,  'MRN000001', 'Chest tightness on exertion',                 'daniel',   'instructor', 'in_progress', 'IHS',  '5100', '2026-11-16', 'graded'),
        (7,  'MRN000003', 'Low back pain after lifting',                 'jacob',    'therapy',    'not_started', 'IHS',  '5100', '2026-11-16', 'graded'),
        (8,  'MRN000006', 'Trouble sleeping and racing thoughts',        'kinley',   'instructor', 'not_started', 'IHS',  '5100', '2026-11-16', 'graded'),
        -- Pharmacy
        (9,  'MRN000002', 'Missed metformin doses',                      'ana',      'pharmacy',   'submitted',   'PHAR', '5310', '2026-11-06', 'graded'),
        (10, 'MRN000001', 'Statin and blood pressure medication review', 'ana',      'pharmacy',   'signed',      'PHAR', '5310', '2026-10-30', 'graded'),
        (11, 'MRN000001', 'Statin and blood pressure medication review', 'luis',     'pharmacy',   'not_started', 'PHAR', '5310', '2026-11-18', 'graded')
) AS a (Seq, Mrn, ChiefComplaint, Student, Instructor, Status, SubjectCode, CourseNumber, DueDate, AssignmentType)
JOIN dbo.Patients p ON p.Mrn = a.Mrn
JOIN dbo.Cases c    ON c.PatientId = p.PatientId AND c.ChiefComplaint = a.ChiefComplaint
JOIN dbo.T_Login sl ON sl.username = a.Student
JOIN dbo.Staff stu  ON stu.UserId = sl.userid
JOIN dbo.T_Login il ON il.username = a.Instructor
JOIN dbo.Staff ins  ON ins.UserId = il.userid
LEFT JOIN dbo.Courses co
    ON co.SubjectCode = a.SubjectCode AND co.CourseNumber = a.CourseNumber
   AND co.Term = 'Fall' AND co.TermYear = 2026
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Assignment x
    WHERE x.CaseId = c.CaseId AND x.AssignedTo = stu.StaffId
)
ORDER BY a.Seq;

-- ---------------------------------------------------------------------------
-- MORE CASES: one for each new patient, plus an occupational therapy case. Some use
-- a discipline's own note template (NoteType) instead of SOAP.
-- Separate statements in a fixed order, so the rows above keep their ids.
-- ---------------------------------------------------------------------------
INSERT INTO dbo.Cases (PatientId, ChiefComplaint, Narrative, NoteType, CreatedByStaffId, CreatedAt)
SELECT p.PatientId, c.ChiefComplaint, c.Narrative, c.NoteType, author.StaffId, c.CreatedAt
FROM (
    VALUES
        (1, 'instructor',   'MRN000007', 'Leg swelling and shortness of breath', 'NURSING_SHIFT', TIMESTAMP '2026-11-17 09:00:00',
         '68-year-old woman with heart failure and hypertension admitted with three days of ankle swelling, a 2 kg weight gain, and shortness of breath when lying flat. Document a shift assessment and an SBAR handoff.'),
        (2, 'therapy',      'MRN000008', 'Knee pain after a soccer injury',      'PT_ASSESSMENT', TIMESTAMP '2026-11-01 10:00:00',
         '23-year-old man referred three weeks after twisting his right knee playing soccer. MRI showed a grade 2 MCL sprain. He has trouble with stairs and cannot run yet.'),
        (3, 'instructor',   'MRN000009', 'Low mood and loss of interest',        'SOAP',          TIMESTAMP '2026-11-15 14:00:00',
         '28-year-old woman with six weeks of low mood, poor appetite, and no interest in things she used to enjoy since losing her job. She sleeps about 10 hours a day.'),
        (4, 'pharmacy',     'MRN000010', 'High INR on warfarin with pneumonia',  'SOAP',          TIMESTAMP '2026-11-20 08:00:00',
         '76-year-old man with atrial fibrillation on warfarin, admitted with pneumonia and started on ceftriaxone and azithromycin. His INR rose from 2.6 to 3.8 in three days. Recommend a warfarin plan.'),
        (5, 'instructor',   'MRN000011', 'Ear pain and fever',                   'SOAP',          TIMESTAMP '2026-11-08 11:00:00',
         '11-year-old girl with two days of right ear pain and a fever of 38.6 C. The right eardrum is red and bulging. She is allergic to amoxicillin.'),
        (6, 'occupational', 'MRN000007', 'Trouble with self-care after hospital stay', 'SOAP',    TIMESTAMP '2026-11-19 13:00:00',
         '68-year-old woman with heart failure who gets short of breath while bathing and dressing. She plans to go home to her husband. Evaluate her daily activities and teach energy conservation.')
) AS c (Seq, Author, Mrn, ChiefComplaint, NoteType, CreatedAt, Narrative)
JOIN dbo.Patients p    ON p.Mrn = c.Mrn
JOIN dbo.T_Login l     ON l.username = c.Author
JOIN dbo.Staff author  ON author.UserId = l.userid
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Cases x WHERE x.PatientId = p.PatientId AND x.ChiefComplaint = c.ChiefComplaint
)
ORDER BY c.Seq;

-- MORE ASSIGNMENTS, with the date each was handed out (AssignedAt)
INSERT INTO dbo.Assignment (CaseId, EncounterStatus, CourseId, DueDate, AssignmentType, AssignedTo, AssignedBy, AssignedAt)
SELECT c.CaseId, a.Status, co.CourseId, a.DueDate::timestamp, a.AssignmentType, stu.StaffId, ins.StaffId, a.AssignedAt::timestamp
FROM (
    VALUES
        -- Nursing
        (1,  'MRN000011', 'Ear pain and fever',                         'emmanuel', 'instructor',   'signed',      'NURS', '3310', '2026-11-16', 'graded',   '2026-11-09T08:00:00'),
        (2,  'MRN000007', 'Leg swelling and shortness of breath',       'student',  'instructor',   'signed',      'NURS', '3310', '2026-11-25', 'graded',   '2026-11-18T08:00:00'),
        (3,  'MRN000007', 'Leg swelling and shortness of breath',       'marcus',   'instructor',   'submitted',   'NURS', '3310', '2026-11-27', 'graded',   '2026-11-18T08:00:00'),
        (4,  'MRN000011', 'Ear pain and fever',                         'marcus',   'instructor',   'in_progress', 'NURS', '3310', '2026-12-03', 'practice', '2026-11-24T08:00:00'),
        -- Physical and occupational therapy
        (5,  'MRN000008', 'Knee pain after a soccer injury',            'jacob',    'therapy',      'signed',      'PT',   '6210', '2026-11-13', 'graded',   '2026-11-02T08:00:00'),
        (6,  'MRN000007', 'Trouble with self-care after hospital stay', 'maya',     'occupational', 'in_progress', 'OT',   '5150', '2026-12-05', 'graded',   '2026-11-20T08:00:00'),
        -- Interprofessional
        (7,  'MRN000009', 'Low mood and loss of interest',              'daniel',   'instructor',   'submitted',   'IHS',  '5100', '2026-11-25', 'graded',   '2026-11-16T08:00:00'),
        (8,  'MRN000009', 'Low mood and loss of interest',              'kinley',   'instructor',   'in_progress', 'IHS',  '5100', '2026-12-04', 'graded',   '2026-11-16T08:00:00'),
        -- Pharmacy (all in PHAR 5310)
        (9,  'MRN000010', 'High INR on warfarin with pneumonia',        'luis',     'pharmacy',     'submitted',   'PHAR', '5310', '2026-11-26', 'graded',   '2026-11-21T08:00:00'),
        (10, 'MRN000010', 'High INR on warfarin with pneumonia',        'ana',      'pharmacy',     'not_started', 'PHAR', '5310', '2026-12-09', 'practice', '2026-11-23T08:00:00')
) AS a (Seq, Mrn, ChiefComplaint, Student, Instructor, Status, SubjectCode, CourseNumber, DueDate, AssignmentType, AssignedAt)
JOIN dbo.Patients p ON p.Mrn = a.Mrn
JOIN dbo.Cases c    ON c.PatientId = p.PatientId AND c.ChiefComplaint = a.ChiefComplaint
JOIN dbo.T_Login sl ON sl.username = a.Student
JOIN dbo.Staff stu  ON stu.UserId = sl.userid
JOIN dbo.T_Login il ON il.username = a.Instructor
JOIN dbo.Staff ins  ON ins.UserId = il.userid
LEFT JOIN dbo.Courses co
    ON co.SubjectCode = a.SubjectCode AND co.CourseNumber = a.CourseNumber
   AND co.Term = 'Fall' AND co.TermYear = 2026
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Assignment x WHERE x.CaseId = c.CaseId AND x.AssignedTo = stu.StaffId
)
ORDER BY a.Seq;
