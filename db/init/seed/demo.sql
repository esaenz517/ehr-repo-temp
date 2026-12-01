-- DEMO SEED
-- Fake data for every remaining table, so each page has something to show:
-- course enrollments, rubrics, clinical notes (with versions, addenda, and audit
-- events), rubric scores and published grades, room assignments, appointments,
-- the front desk queue, billing, insurance, and the deletion and note access logs.
-- Sessions and DuoPending are left empty: they only hold live sign-ins.
-- Included by init.sql with :r after seed/cases.sql. Rows are looked up by stable
-- values (usernames, Mrn, case complaint, course code) and inserted only when
-- missing, so re-running db-init is safe. All names and numbers are fictional.

-- COURSE ENROLLMENTS: instructors who teach each Fall 2026 course and the students in it
INSERT INTO dbo.CourseEnrollments (CourseId, StaffId)
SELECT co.CourseId, s.StaffId
FROM (
    VALUES
        (N'NURS', N'3310', N'instructor'), (N'NURS', N'3310', N'student'),
        (N'NURS', N'3310', N'emmanuel'),   (N'NURS', N'3310', N'zachary'),
        (N'IHS',  N'5100', N'instructor'), (N'IHS',  N'5100', N'pharmacy'),
        (N'IHS',  N'5100', N'therapy'),    (N'IHS',  N'5100', N'daniel'),
        (N'IHS',  N'5100', N'jacob'),      (N'IHS',  N'5100', N'kinley'),
        (N'IHS',  N'5100', N'ana'),        (N'IHS',  N'5100', N'emmanuel'),
        (N'PHAR', N'5310', N'pharmacy'),   (N'PHAR', N'5310', N'ana'),
        (N'PHAR', N'5310', N'luis'),
        (N'PHAR', N'5320', N'pharmacy'),   (N'PHAR', N'5320', N'luis'),
        (N'PHAR', N'6150', N'pharmacy'),   (N'PHAR', N'6150', N'ana'),
        (N'PT',   N'6210', N'therapy'),    (N'PT',   N'6210', N'jacob')
) AS e (SubjectCode, CourseNumber, Username)
JOIN dbo.Courses co
    ON co.SubjectCode = e.SubjectCode AND co.CourseNumber = e.CourseNumber
   AND co.Term = N'Fall' AND co.TermYear = 2026
JOIN dbo.T_Login l ON l.username = e.Username
JOIN dbo.Staff s   ON s.UserId = l.userid
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.CourseEnrollments x WHERE x.CourseId = co.CourseId AND x.StaffId = s.StaffId
);
GO

-- People without a login are enrolled by name
INSERT INTO dbo.CourseEnrollments (CourseId, StaffId)
SELECT co.CourseId, s.StaffId
FROM (
    VALUES
        (N'NURS', N'3310', N'Emily',  N'Carter'),
        (N'NURS', N'3310', N'Sophia', N'Nguyen'),
        (N'IHS',  N'5100', N'Daniel', N'Brooks')
) AS e (SubjectCode, CourseNumber, FirstName, LastName)
JOIN dbo.Courses co
    ON co.SubjectCode = e.SubjectCode AND co.CourseNumber = e.CourseNumber
   AND co.Term = N'Fall' AND co.TermYear = 2026
JOIN dbo.Staff s ON s.FirstName = e.FirstName AND s.LastName = e.LastName AND s.UserId IS NULL
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.CourseEnrollments x WHERE x.CourseId = co.CourseId AND x.StaffId = s.StaffId
);
GO

-- MORE ENROLLMENTS: the new people, and next term's rosters (Spring 2027)
INSERT INTO dbo.CourseEnrollments (CourseId, StaffId)
SELECT co.CourseId, s.StaffId
FROM (
    VALUES
        (1,  N'NURS', N'3310', N'Fall',   2026, N'marcus'),
        (2,  N'OT',   N'5150', N'Fall',   2026, N'occupational'),
        (3,  N'OT',   N'5150', N'Fall',   2026, N'maya'),
        (4,  N'IHS',  N'5100', N'Fall',   2026, N'maya'),
        (5,  N'IHS',  N'5100', N'Fall',   2026, N'occupational'),
        (6,  N'NURS', N'3310', N'Fall',   2025, N'instructor'),
        (7,  N'NURS', N'3320', N'Spring', 2027, N'instructor'),
        (8,  N'NURS', N'3320', N'Spring', 2027, N'emmanuel'),
        (9,  N'NURS', N'3320', N'Spring', 2027, N'zachary'),
        (10, N'NURS', N'3320', N'Spring', 2027, N'marcus'),
        (11, N'PT',   N'6220', N'Spring', 2027, N'therapy'),
        (12, N'PT',   N'6220', N'Spring', 2027, N'jacob')
) AS e (Seq, SubjectCode, CourseNumber, Term, TermYear, Username)
JOIN dbo.Courses co
    ON co.SubjectCode = e.SubjectCode AND co.CourseNumber = e.CourseNumber
   AND co.Term = e.Term AND co.TermYear = e.TermYear
JOIN dbo.T_Login l ON l.username = e.Username
JOIN dbo.Staff s   ON s.UserId = l.userid
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.CourseEnrollments x WHERE x.CourseId = co.CourseId AND x.StaffId = s.StaffId
)
ORDER BY e.Seq;
GO

INSERT INTO dbo.CourseEnrollments (CourseId, StaffId)
SELECT co.CourseId, s.StaffId
FROM (
    VALUES
        (1, N'NURS', N'3310', N'Fall', 2025, N'Emily',     N'Carter'),
        (2, N'NURS', N'3310', N'Fall', 2026, N'Priscilla', N'Ochoa'),
        (3, N'PT',   N'6210', N'Fall', 2026, N'Brian',     N'Kowalski')
) AS e (Seq, SubjectCode, CourseNumber, Term, TermYear, FirstName, LastName)
JOIN dbo.Courses co
    ON co.SubjectCode = e.SubjectCode AND co.CourseNumber = e.CourseNumber
   AND co.Term = e.Term AND co.TermYear = e.TermYear
JOIN dbo.Staff s ON s.FirstName = e.FirstName AND s.LastName = e.LastName AND s.UserId IS NULL
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.CourseEnrollments x WHERE x.CourseId = co.CourseId AND x.StaffId = s.StaffId
)
ORDER BY e.Seq;
GO

-- CASE RUBRICS: three gradable markers per case (added only to cases without a rubric)
INSERT INTO dbo.CaseRubricItems (CaseId, Category, Label, Points, Guidance, SortOrder)
SELECT c.CaseId, r.Category, r.Label, r.Points, r.Guidance, r.SortOrder
FROM (
    VALUES
        ('MRN000001', N'Chest tightness on exertion', N'diagnosis', N'Recognizes a stable angina pattern', 4, N'Exertional tightness that eases with rest', 0),
        ('MRN000001', N'Chest tightness on exertion', N'screening', N'Orders an ECG and troponin', 3, NULL, 1),
        ('MRN000001', N'Chest tightness on exertion', N'trap', N'Avoids penicillin-based antibiotics', 3, N'Penicillin allergy (hives) is in the chart', 2),
        ('MRN000002', N'High blood sugar with fatigue', N'diagnosis', N'Links hyperglycemia to missed metformin doses', 4, NULL, 0),
        ('MRN000002', N'High blood sugar with fatigue', N'medication_conflict', N'Notes the sulfa allergy before suggesting a sulfonylurea', 3, NULL, 1),
        ('MRN000002', N'High blood sugar with fatigue', N'screening', N'Checks A1c and electrolytes', 3, N'Sodium is low on admission', 2),
        ('MRN000003', N'Low back pain after lifting', N'diagnosis', N'Identifies a mechanical low back strain', 4, NULL, 0),
        ('MRN000003', N'Low back pain after lifting', N'screening', N'Screens for red flags such as numbness, weakness, and bladder changes', 3, NULL, 1),
        ('MRN000003', N'Low back pain after lifting', N'other', N'Gives a home exercise and activity plan', 3, NULL, 2),
        ('MRN000004', N'Worsening shortness of breath', N'diagnosis', N'Identifies poorly controlled asthma', 4, NULL, 0),
        ('MRN000004', N'Worsening shortness of breath', N'medication_conflict', N'Avoids aspirin and NSAIDs', 3, N'Aspirin causes wheezing for this patient', 1),
        ('MRN000004', N'Worsening shortness of breath', N'other', N'Reviews inhaler technique and a controller medicine', 3, NULL, 2),
        ('MRN000005', N'Foot wound that is not healing', N'diagnosis', N'Recognizes a diabetic foot infection', 4, NULL, 0),
        ('MRN000005', N'Foot wound that is not healing', N'screening', N'Checks pulses and sensation in both feet', 3, NULL, 1),
        ('MRN000005', N'Foot wound that is not healing', N'trap', N'Uses latex-free supplies', 3, N'Latex allergy is in the chart', 2),
        ('MRN000006', N'Trouble sleeping and racing thoughts', N'diagnosis', N'Describes insomnia with anxiety features', 4, NULL, 0),
        ('MRN000006', N'Trouble sleeping and racing thoughts', N'screening', N'Screens for depression and anxiety (PHQ-9, GAD-7)', 3, NULL, 1),
        ('MRN000006', N'Trouble sleeping and racing thoughts', N'medication_conflict', N'Avoids codeine-containing products', 3, N'Codeine causes nausea and vomiting', 2),
        ('MRN000002', N'Missed metformin doses', N'diagnosis', N'Links stomach upset to immediate-release metformin', 4, NULL, 0),
        ('MRN000002', N'Missed metformin doses', N'medication_conflict', N'Suggests extended-release metformin or taking it with food', 3, NULL, 1),
        ('MRN000002', N'Missed metformin doses', N'screening', N'Checks kidney function before any change', 3, NULL, 2),
        ('MRN000001', N'Statin and blood pressure medication review', N'diagnosis', N'Notes LDL above goal on the current statin dose', 4, NULL, 0),
        ('MRN000001', N'Statin and blood pressure medication review', N'medication_conflict', N'Checks interactions before raising atorvastatin', 3, NULL, 1),
        ('MRN000001', N'Statin and blood pressure medication review', N'screening', N'Orders a liver panel and a lipid recheck', 3, NULL, 2)
) AS r (Mrn, ChiefComplaint, Category, Label, Points, Guidance, SortOrder)
JOIN dbo.Patients p ON p.Mrn = r.Mrn
JOIN dbo.Cases c    ON c.PatientId = p.PatientId AND c.ChiefComplaint = r.ChiefComplaint
WHERE NOT EXISTS (SELECT 1 FROM dbo.CaseRubricItems x WHERE x.CaseId = c.CaseId);
GO

-- Rubrics for the newer cases (seed/cases.sql), in a fixed order
INSERT INTO dbo.CaseRubricItems (CaseId, Category, Label, Points, Guidance, SortOrder)
SELECT c.CaseId, r.Category, r.Label, r.Points, r.Guidance, r.SortOrder
FROM (
    VALUES
        (1,  'MRN000007', N'Leg swelling and shortness of breath', N'diagnosis', N'Recognizes fluid overload from heart failure', 4, N'Weight gain, orthopnea, leg edema, and a BNP of 1240', 0),
        (2,  'MRN000007', N'Leg swelling and shortness of breath', N'screening', N'Tracks daily weight, intake and output, and potassium', 3, N'Potassium is 3.4 on furosemide', 1),
        (3,  'MRN000007', N'Leg swelling and shortness of breath', N'trap', N'Avoids morphine for shortness of breath', 3, N'Morphine allergy (itching) is in the chart', 2),
        (4,  'MRN000008', N'Knee pain after a soccer injury', N'diagnosis', N'Identifies a grade 2 MCL sprain with quadriceps weakness', 4, NULL, 0),
        (5,  'MRN000008', N'Knee pain after a soccer injury', N'screening', N'Tests ligament stability (valgus stress, Lachman)', 3, N'Valgus stress at 30 degrees; Lachman rules out an ACL tear', 1),
        (6,  'MRN000008', N'Knee pain after a soccer injury', N'other', N'Sets measurable return-to-sport goals', 3, NULL, 2),
        (7,  'MRN000009', N'Low mood and loss of interest', N'diagnosis', N'Recognizes a major depressive episode', 4, NULL, 0),
        (8,  'MRN000009', N'Low mood and loss of interest', N'screening', N'Uses the PHQ-9 and asks directly about suicidal thoughts', 3, N'A safety question is required for full credit', 1),
        (9,  'MRN000009', N'Low mood and loss of interest', N'other', N'Rules out medical causes such as thyroid disease and anemia', 3, N'TSH and hemoglobin are normal', 2),
        (10, 'MRN000010', N'High INR on warfarin with pneumonia', N'diagnosis', N'Links the INR rise to the new azithromycin', 4, NULL, 0),
        (11, 'MRN000010', N'High INR on warfarin with pneumonia', N'medication_conflict', N'Holds or lowers warfarin and rechecks the INR daily', 3, NULL, 1),
        (12, 'MRN000010', N'High INR on warfarin with pneumonia', N'screening', N'Checks for signs of bleeding', 3, N'Gums, urine, stools, and bruising', 2),
        (13, 'MRN000011', N'Ear pain and fever', N'diagnosis', N'Diagnoses acute otitis media', 4, NULL, 0),
        (14, 'MRN000011', N'Ear pain and fever', N'trap', N'Avoids amoxicillin', 3, N'Amoxicillin allergy (hives) is in the chart', 1),
        (15, 'MRN000011', N'Ear pain and fever', N'other', N'Doses fever medicine by weight', 3, N'Weight is 36 kg', 2),
        (16, 'MRN000007', N'Trouble with self-care after hospital stay', N'diagnosis', N'Identifies activity intolerance from heart failure', 4, NULL, 0),
        (17, 'MRN000007', N'Trouble with self-care after hospital stay', N'screening', N'Monitors oxygen and breathing during activity', 3, N'SpO2 drops to 90% after standing at the sink', 1),
        (18, 'MRN000007', N'Trouble with self-care after hospital stay', N'other', N'Teaches energy conservation and suggests a shower chair', 3, NULL, 2)
) AS r (Seq, Mrn, ChiefComplaint, Category, Label, Points, Guidance, SortOrder)
JOIN dbo.Patients p ON p.Mrn = r.Mrn
JOIN dbo.Cases c    ON c.PatientId = p.PatientId AND c.ChiefComplaint = r.ChiefComplaint
WHERE NOT EXISTS (SELECT 1 FROM dbo.CaseRubricItems x WHERE x.CaseId = c.CaseId)
ORDER BY r.Seq;
GO

-- CLINICAL NOTES: every started assignment gets an encounter and the student's note,
-- written in the case's note template (Cases.NoteType: SOAP, NURSING_SHIFT, PT_ASSESSMENT).
-- Submitted and signed work has a finished note; signed notes are approved by the
-- assigning instructor, carry the instructor's feedback, and some have a late addendum.
-- Only assignments without an encounter are filled in.
IF OBJECT_ID('tempdb..#Notes') IS NOT NULL DROP TABLE #Notes;

CREATE TABLE #Notes (
    Seq            INT,
    Student        NVARCHAR(254),
    Mrn            VARCHAR(20),
    ChiefComplaint NVARCHAR(500),
    StartedAt      DATETIME2,
    Content        NVARCHAR(MAX),
    Feedback       NVARCHAR(MAX), -- signed work only
    Addendum       NVARCHAR(MAX)  -- signed work only; NULL = no addendum
);

INSERT INTO #Notes VALUES
    (1, N'emmanuel', 'MRN000005', N'Foot wound that is not healing', '2026-11-03T15:10:00',
     N'{"chief_complaint":"Foot wound that is not healing","hpi":"Three weeks of a right foot wound with spreading redness. Reports reduced feeling in both feet.","past_medical_history":"Type 2 diabetes, hypertension, peripheral neuropathy","past_surgical_history":"","family_history":"Brother with type 2 diabetes","social_history":"","physical_exam":"Temp 38.3 C. 2 cm wound on the right plantar foot with surrounding erythema.","assessment":"","plan":""}',
     NULL, NULL),
    (2, N'daniel', 'MRN000001', N'Chest tightness on exertion', '2026-11-04T10:00:00',
     N'{"chief_complaint":"Chest tightness on exertion","hpi":"Two weeks of chest tightness when climbing stairs that eases with rest.","past_medical_history":"Hypertension, high cholesterol","past_surgical_history":"None","family_history":"Father had a heart attack at 55","social_history":"Desk job, walks on weekends","physical_exam":"BP 148/92, HR 88. Lungs clear.","assessment":"Likely stable angina","plan":""}',
     NULL, NULL),
    (3, N'zachary', 'MRN000004', N'Worsening shortness of breath', '2026-11-01T09:00:00',
     N'{"chief_complaint":"Worsening shortness of breath","hpi":"One week of wheezing and night-time shortness of breath, using albuterol 4-5 times a day.","past_medical_history":"Asthma since childhood","past_surgical_history":"None","family_history":"Mother with asthma","social_history":"Lives with a cat","physical_exam":"RR 22, SpO2 94%. Expiratory wheezes in both lungs.","assessment":"Poorly controlled asthma, likely triggered by dust and pet dander","plan":"Start an inhaled corticosteroid controller, review inhaler technique, avoid aspirin and NSAIDs, follow up in 2 weeks."}',
     NULL, NULL),
    (4, N'student', 'MRN000002', N'High blood sugar with fatigue', '2026-09-29T13:00:00',
     N'{"chief_complaint":"High blood sugar with fatigue","hpi":"Three days of fatigue and thirst, glucose 412 mg/dL. Reports missed metformin doses.","past_medical_history":"Type 2 diabetes","past_surgical_history":"None","family_history":"Mother with type 2 diabetes","social_history":"Works night shifts","physical_exam":"HR 104, dry mucous membranes.","assessment":"Hyperglycemia from missed metformin; low sodium","plan":"IV fluids, insulin per protocol, restart metformin, recheck A1c and electrolytes. Avoid sulfonylureas (sulfa allergy)."}',
     N'Clear assessment that ties the plan to the chart. Remember to list allergies before suggesting new medicines.',
     N'Addendum: patient confirmed the allergy list at the follow-up call.'),
    (5, N'ana', 'MRN000002', N'Missed metformin doses', '2026-11-02T11:30:00',
     N'{"chief_complaint":"Missed metformin doses","hpi":"Skips the evening metformin dose because of stomach upset.","past_medical_history":"Type 2 diabetes","past_surgical_history":"None","family_history":"Mother with type 2 diabetes","social_history":"Eats dinner late after night shifts","physical_exam":"No acute distress.","assessment":"Non-adherence from GI side effects of immediate-release metformin","plan":"Switch to metformin extended-release with dinner, check kidney function first, follow up in 4 weeks."}',
     NULL, NULL),
    (6, N'ana', 'MRN000001', N'Statin and blood pressure medication review', '2026-10-27T09:45:00',
     N'{"chief_complaint":"Statin and blood pressure medication review","hpi":"LDL 155 mg/dL on atorvastatin; BP 148/92 on lisinopril.","past_medical_history":"Hypertension, high cholesterol","past_surgical_history":"None","family_history":"Father had a heart attack at 55","social_history":"Non-smoker","physical_exam":"BP 148/92.","assessment":"LDL and blood pressure above goal on current doses","plan":"Raise atorvastatin to 40 mg after checking interactions, recheck lipids and liver panel in 6 weeks, increase lisinopril."}',
     N'Clear assessment that ties the plan to the chart. Remember to list allergies before suggesting new medicines.',
     N'Addendum: patient confirmed the allergy list at the follow-up call.'),
    -- Newer assignments (seed/cases.sql)
    (7, N'jacob', 'MRN000008', N'Knee pain after a soccer injury', '2026-11-09T10:00:00',
     N'{"referral_reason":"Grade 2 right MCL sprain from a soccer injury three weeks ago (Dr. Hassan).","prior_function":"Independent. Played club soccer three times a week; works part-time at a warehouse.","subjective":"Pain 4/10 on stairs and 2/10 at rest on the inside of the right knee. Feels unstable when turning. Goal: return to soccer.","range_of_motion":"Right knee 0-118 degrees (left 0-140).","strength":"Right quadriceps 4-/5, hamstrings 4/5. Left leg 5/5.","balance":"Single-leg stance 12 seconds on the right, 30 seconds on the left.","gait":"Mild antalgic gait; avoids full knee extension at heel strike. Takes stairs one step at a time.","special_tests":"Valgus stress at 30 degrees: pain with a firm end feel. Lachman and McMurray negative.","assessment":"Grade 2 MCL sprain with reduced range of motion, quadriceps weakness, and poor single-leg balance that limit stairs and sport.","short_term_goals":"In 3 weeks: knee flexion to 130 degrees and stairs step-over-step without pain.","long_term_goals":"In 8 weeks: quadriceps strength 5/5 and a single-leg hop test at 90% of the left leg, to return to soccer.","frequency_duration":"2 times a week for 8 weeks","planned_interventions":"Range of motion exercises, quadriceps and hip strengthening, balance training, a home exercise program, and a return-to-run progression."}',
     N'Measurable goals and a strong objective exam. Add a standard outcome measure such as the LEFS so progress can be tracked.',
     NULL),
    (8, N'emmanuel', 'MRN000011', N'Ear pain and fever', '2026-11-12T17:00:00',
     N'{"chief_complaint":"Ear pain and fever","hpi":"Two days of right ear pain and fever up to 38.6 C after a cold last week. Pulling at the right ear and sleeping poorly.","past_medical_history":"Three ear infections before age 5","past_surgical_history":"None","family_history":"Mother with asthma; father with seasonal allergies","social_history":"6th grade. Lives with her parents and a younger brother. No smoke exposure.","physical_exam":"Temp 38.6 C, HR 118. Right tympanic membrane red and bulging; left normal. Throat mildly red; rapid strep negative.","assessment":"Acute otitis media of the right ear. Amoxicillin allergy (hives) rules out the first-line antibiotic.","plan":"Azithromycin for 5 days instead of amoxicillin. Acetaminophen 500 mg every 6 hours as needed for pain and fever. Return if not better in 48-72 hours."}',
     N'Good catch on the amoxicillin allergy. For a non-severe reaction a cephalosporin such as cefdinir is usually preferred over azithromycin; explain your choice in the plan.',
     N'Addendum: mother called on 11/14. Fever has resolved and the ear pain is improving.'),
    (9, N'daniel', 'MRN000009', N'Low mood and loss of interest', '2026-11-19T15:00:00',
     N'{"chief_complaint":"Low mood and loss of interest","hpi":"Six weeks of low mood and no interest in hobbies since losing her job. Sleeps about 10 hours a day and eats less (lost 3 kg). Denies thoughts of suicide or self-harm.","past_medical_history":"Iron deficiency anemia (treated)","past_surgical_history":"None","family_history":"Mother with depression; brother with anxiety","social_history":"Lives with a roommate. 1-2 glasses of wine on weekends. No drug use.","physical_exam":"Flat affect, slowed speech. Vitals normal. PHQ-9 score 16.","assessment":"Major depressive episode, moderately severe (PHQ-9 16). TSH and hemoglobin are normal, so thyroid disease and anemia are unlikely causes.","plan":"Discuss starting sertraline 50 mg daily, refer for counseling, give crisis line information, follow up in 2 weeks and repeat the PHQ-9."}',
     NULL, NULL),
    (10, N'student', 'MRN000007', N'Leg swelling and shortness of breath', '2026-11-24T08:30:00',
     N'{"neuro":"Alert and oriented x4. Anxious about her breathing.","cardiovascular":"HR 102, regular. BP 156/94. 3+ pitting edema to mid-shin in both legs. Jugular vein distention.","respiratory":"RR 24, SpO2 91% on room air and 95% on 2 L nasal cannula. Crackles at both bases. Sleeps on three pillows.","gi_gu":"Abdomen soft. Voiding.","skin":"Tight, shiny skin over both shins; no breakdown.","pain_score":"2","pain_notes":"Mild tightness in both calves from the swelling.","interventions":"Started oxygen at 2 L. Gave furosemide 40 mg IV as ordered. Weight 82.4 kg. Elevated legs. Started a 1.5 L fluid restriction.","intake_output":"Intake 600 mL, output 1.4 L since 06:00.","response_education":"Breathing easier after diuresis. Taught her to report a weight gain of more than 1 kg in a day.","sbar_situation":"68-year-old woman admitted with a heart failure exacerbation: short of breath with leg swelling.","sbar_background":"Heart failure (EF 35%), hypertension, type 2 diabetes. BNP 1240. Allergic to morphine.","sbar_assessment":"Fluid overloaded but improving after IV furosemide. Potassium 3.4 (low).","sbar_recommendation":"Ask the provider about potassium replacement; continue strict intake and output and daily weights."}',
     N'Thorough system assessment and a clear SBAR. Add who you notified about the low potassium and when.',
     N'Addendum: weight this morning 79.6 kg, down 2.8 kg since admission.'),
    (11, N'marcus', 'MRN000007', N'Leg swelling and shortness of breath', '2026-11-26T09:00:00',
     N'{"neuro":"Alert and oriented x4.","cardiovascular":"HR 84, regular. 2+ pitting edema in both ankles, down from 3+ on admission.","respiratory":"RR 18, SpO2 95% on 2 L nasal cannula. Fine crackles at both bases.","gi_gu":"Voiding well on furosemide.","skin":"Intact. Heels offloaded.","pain_score":"0","pain_notes":"Denies pain.","interventions":"Gave furosemide 40 mg PO and carvedilol 12.5 mg PO. Daily weight 79.6 kg. Head of bed at 30 degrees.","intake_output":"Intake 1.2 L (1.5 L restriction), output 2.1 L in 24 hours.","response_education":"Can name three signs of fluid overload. Reviewed the 2 g sodium diet.","sbar_situation":"68-year-old woman, day 3 of a heart failure exacerbation.","sbar_background":"Heart failure (EF 35%), hypertension. Allergic to morphine.","sbar_assessment":"Breathing easier; weight down 2.8 kg since admission. Potassium 3.4 on 11/24.","sbar_recommendation":"Recheck potassium in the morning, continue daily weights, wean oxygen to keep SpO2 above 92%."}',
     NULL, NULL),
    (12, N'luis', 'MRN000010', N'High INR on warfarin with pneumonia', '2026-11-24T10:00:00',
     N'{"chief_complaint":"High INR on warfarin with pneumonia","hpi":"Admitted 11/21 with pneumonia and started on ceftriaxone and azithromycin. INR rose from 2.6 to 3.8. No bleeding, bruising, or dark stools.","past_medical_history":"Atrial fibrillation, high cholesterol, benign prostatic hyperplasia","past_surgical_history":"None","family_history":"Father had a stroke at 72","social_history":"Retired; lives with his wife. Former smoker, quit 20 years ago.","physical_exam":"Temp 37.6 C, SpO2 94%. Crackles at the right base. No bruising.","assessment":"Supratherapeutic INR (3.8) from the azithromycin interaction and poor intake during the infection. No bleeding.","plan":"Hold warfarin tonight, restart at 2.5 mg daily, check the INR daily until it is stable between 2 and 3, then resume 5 mg after azithromycin ends. Teach bleeding warning signs."}',
     NULL, NULL),
    (13, N'maya', 'MRN000007', N'Trouble with self-care after hospital stay', '2026-11-27T10:30:00',
     N'{"chief_complaint":"Trouble with self-care after hospital stay","hpi":"Short of breath while bathing and dressing; needs to rest during morning care.","past_medical_history":"Heart failure (EF 35%), hypertension, type 2 diabetes","past_surgical_history":"","family_history":"","social_history":"Lives with her husband in a one-story home with a tub shower.","physical_exam":"SpO2 95% at rest, 90% after standing at the sink for 4 minutes.","assessment":"","plan":""}',
     NULL, NULL),
    (14, N'kinley', 'MRN000009', N'Low mood and loss of interest', '2026-11-28T13:00:00',
     N'{"chief_complaint":"Low mood and loss of interest","hpi":"Six weeks of low mood after a job loss; sleeping 10 hours a day.","past_medical_history":"Iron deficiency anemia","past_surgical_history":"None","family_history":"Mother with depression","social_history":"","physical_exam":"Flat affect.","assessment":"","plan":""}',
     NULL, NULL),
    (15, N'marcus', 'MRN000011', N'Ear pain and fever', '2026-11-29T19:00:00',
     N'{"chief_complaint":"Ear pain and fever","hpi":"Two days of right ear pain and fever.","past_medical_history":"Recurrent ear infections","past_surgical_history":"","family_history":"","social_history":"","physical_exam":"Temp 38.6 C. Right eardrum red and bulging.","assessment":"","plan":""}',
     NULL, NULL);

DECLARE @student NVARCHAR(254), @mrn VARCHAR(20), @complaint NVARCHAR(500),
        @started DATETIME2, @content NVARCHAR(MAX), @feedback NVARCHAR(MAX), @addendum NVARCHAR(MAX);

DECLARE note_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT Student, Mrn, ChiefComplaint, StartedAt, Content, Feedback, Addendum FROM #Notes ORDER BY Seq;

OPEN note_cursor;
FETCH NEXT FROM note_cursor INTO @student, @mrn, @complaint, @started, @content, @feedback, @addendum;

WHILE @@FETCH_STATUS = 0
BEGIN
    DECLARE @assignmentId INT, @status NVARCHAR(20), @patientId INT, @providerId INT,
            @authorUserId INT, @instructorUserId INT, @discipline NVARCHAR(150), @noteType NVARCHAR(100),
            @noteLabel NVARCHAR(100), @encounterId INT, @noteId INT, @addendumId INT, @finished DATETIME2;

    SELECT
        @assignmentId = a.AssignmentId,
        @status = a.EncounterStatus,
        @patientId = p.PatientId,
        @providerId = p.ProviderId,
        @authorUserId = stu.UserId,
        @instructorUserId = ins.UserId,
        @discipline = d.Name,
        @noteType = c.NoteType
    FROM dbo.Assignment a
    JOIN dbo.Cases c      ON c.CaseId = a.CaseId
    JOIN dbo.Patients p   ON p.PatientId = c.PatientId
    JOIN dbo.Staff stu    ON stu.StaffId = a.AssignedTo
    JOIN dbo.Staff ins    ON ins.StaffId = a.AssignedBy
    JOIN dbo.T_Login l    ON l.userid = stu.UserId
    LEFT JOIN dbo.Disciplines d ON d.DisciplineId = stu.DisciplineId
    WHERE l.username = @student
      AND p.Mrn = @mrn
      AND c.ChiefComplaint = @complaint
      AND a.EncounterId IS NULL
      AND a.EncounterStatus IN ('in_progress', 'submitted', 'signed');

    IF @@ROWCOUNT = 1
    BEGIN
        SET @finished = DATEADD(HOUR, 2, @started);
        SET @noteLabel = CASE @noteType
                             WHEN N'NURSING_SHIFT' THEN N'nursing shift'
                             WHEN N'PT_ASSESSMENT' THEN N'PT assessment'
                             ELSE @noteType
                         END;

        INSERT INTO dbo.Encounters (PatientId, StartedAt) VALUES (@patientId, @started);
        SET @encounterId = SCOPE_IDENTITY();

        UPDATE dbo.Assignment SET EncounterId = @encounterId WHERE AssignmentId = @assignmentId;

        -- In-progress drafts have one version; finished notes were saved twice.
        INSERT INTO dbo.ClinicalNotes
            (PatientId, EncounterId, NoteType, Discipline, AuthorUserId, ResponsibleProviderId,
             CreatedAt, LastModifiedAt, Content, SensitivityClassification, CurrentVersion,
             IsArchived, ApprovedAt, ApprovedByUserId)
        VALUES
            (@patientId, @encounterId, @noteType, @discipline, @authorUserId, @providerId,
             @started,
             CASE WHEN @status = 'in_progress' THEN @started ELSE @finished END,
             @content, N'general',
             CASE WHEN @status = 'in_progress' THEN 1 ELSE 2 END,
             0,
             CASE WHEN @status = 'signed' THEN DATEADD(DAY, 1, @finished) END,
             CASE WHEN @status = 'signed' THEN @instructorUserId END);
        SET @noteId = SCOPE_IDENTITY();

        INSERT INTO dbo.NoteVersions (NoteId, VersionNumber, ContentSnapshot, AuthorUserId, CreatedAt, ChangeSummary)
        VALUES (@noteId, 1, @content, @authorUserId, @started, N'Initial draft');

        INSERT INTO dbo.NoteAuditEvents (NoteId, ActorUserId, Action, Details, CreatedAt)
        VALUES (@noteId, @authorUserId, N'note_created', N'Student started the ' + @noteLabel + N' note', @started);

        IF @status <> 'in_progress'
        BEGIN
            INSERT INTO dbo.NoteVersions (NoteId, VersionNumber, ContentSnapshot, AuthorUserId, CreatedAt, ChangeSummary)
            VALUES (@noteId, 2, @content, @authorUserId, @finished, N'Completed assessment and plan');

            INSERT INTO dbo.NoteAuditEvents (NoteId, ActorUserId, Action, Details, CreatedAt)
            VALUES (@noteId, @authorUserId, N'note_updated', N'Saved version 2', @finished);
        END

        IF @status = 'signed'
        BEGIN
            INSERT INTO dbo.NoteAuditEvents (NoteId, ActorUserId, Action, Details, CreatedAt)
            VALUES (@noteId, @instructorUserId, N'note_approved', N'Instructor approved the clinical note', DATEADD(DAY, 1, @finished));

            UPDATE dbo.Assignment
            SET Feedback = @feedback,
                FeedbackUpdatedAt = DATEADD(DAY, 1, @finished)
            WHERE AssignmentId = @assignmentId;

            -- A late correction, added after approval
            IF @addendum IS NOT NULL
            BEGIN
                INSERT INTO dbo.NoteAddenda (NoteId, AuthorUserId, Content, CreatedAt)
                VALUES (@noteId, @authorUserId, @addendum, DATEADD(DAY, 2, @finished));
                SET @addendumId = SCOPE_IDENTITY();

                INSERT INTO dbo.NoteAuditEvents (NoteId, ActorUserId, Action, AddendumId, Details, CreatedAt)
                VALUES (@noteId, @authorUserId, N'addendum_created', @addendumId, N'Added an addendum', DATEADD(DAY, 2, @finished));
            END
        END
    END

    FETCH NEXT FROM note_cursor INTO @student, @mrn, @complaint, @started, @content, @feedback, @addendum;
END

CLOSE note_cursor;
DEALLOCATE note_cursor;
DROP TABLE #Notes;
GO

-- RUBRIC SCORES: signed work is fully scored (one point off the second marker)
INSERT INTO dbo.AssignmentRubricScores (AssignmentId, RubricItemId, PointsAwarded, Comment, ScoredAt)
SELECT a.AssignmentId, ri.RubricItemId,
       CASE WHEN ri.SortOrder = 1 THEN ri.Points - 1 ELSE ri.Points END,
       CASE WHEN ri.SortOrder = 1 THEN N'Mentioned, but not tied to the plan' END,
       COALESCE(a.FeedbackUpdatedAt, SYSUTCDATETIME())
FROM dbo.Assignment a
JOIN dbo.CaseRubricItems ri ON ri.CaseId = a.CaseId
WHERE a.EncounterStatus = 'signed'
  AND NOT EXISTS (
      SELECT 1 FROM dbo.AssignmentRubricScores x
      WHERE x.AssignmentId = a.AssignmentId AND x.RubricItemId = ri.RubricItemId
  );
GO

-- GRADES: signed work has a published grade. Each assignment names its criteria set:
-- SOAP notes are graded on Subjective/Objective/Assessment/Plan (the editor's default),
-- other templates on their own sections.
IF OBJECT_ID('tempdb..#GradePlan') IS NOT NULL DROP TABLE #GradePlan;

CREATE TABLE #GradePlan (
    Seq              INT,
    Student          NVARCHAR(254),
    Mrn              VARCHAR(20),
    ChiefComplaint   NVARCHAR(500),
    AdjustmentPoints DECIMAL(9,2),
    AdjustmentReason NVARCHAR(500),
    ItemSet          NVARCHAR(20)
);

INSERT INTO #GradePlan VALUES
    (1, N'student',  'MRN000002', N'High blood sugar with fatigue',               1, N'Extra credit for the follow-up addendum', N'soap'),
    (2, N'ana',      'MRN000001', N'Statin and blood pressure medication review', 1, N'Extra credit for the follow-up addendum', N'soap'),
    (3, N'jacob',    'MRN000008', N'Knee pain after a soccer injury',             0, NULL,                                       N'pt'),
    (4, N'emmanuel', 'MRN000011', N'Ear pain and fever',                          1, N'Extra credit for the follow-up addendum', N'ear'),
    (5, N'student',  'MRN000007', N'Leg swelling and shortness of breath',        0, NULL,                                       N'shift');

-- The signed assignment each plan row grades
IF OBJECT_ID('tempdb..#Graded') IS NOT NULL DROP TABLE #Graded;

SELECT a.AssignmentId, a.AssignedBy, a.FeedbackUpdatedAt, g.AdjustmentPoints, g.AdjustmentReason, g.ItemSet
INTO #Graded
FROM #GradePlan g
JOIN dbo.Patients p ON p.Mrn = g.Mrn
JOIN dbo.Cases c    ON c.PatientId = p.PatientId AND c.ChiefComplaint = g.ChiefComplaint
JOIN dbo.Assignment a ON a.CaseId = c.CaseId
JOIN dbo.Staff stu  ON stu.StaffId = a.AssignedTo
JOIN dbo.T_Login l  ON l.userid = stu.UserId AND l.username = g.Student
WHERE a.EncounterStatus = 'signed';

INSERT INTO dbo.AssignmentGrades (AssignmentId, AdjustmentPoints, AdjustmentReason, GradedByStaffId, UpdatedAt, PublishedAt)
SELECT g.AssignmentId, g.AdjustmentPoints, g.AdjustmentReason, g.AssignedBy,
       COALESCE(g.FeedbackUpdatedAt, SYSUTCDATETIME()), COALESCE(g.FeedbackUpdatedAt, SYSUTCDATETIME())
FROM #Graded g
WHERE NOT EXISTS (SELECT 1 FROM dbo.AssignmentGrades x WHERE x.AssignmentId = g.AssignmentId)
ORDER BY g.AssignmentId;

INSERT INTO dbo.AssignmentGradeItems (AssignmentId, CriterionKey, Label, PossiblePoints, EarnedPoints, Comment, SortOrder)
SELECT g.AssignmentId, i.CriterionKey, i.Label, 10, i.Earned, i.Comment, i.SortOrder
FROM #Graded g
JOIN (
    VALUES
        (N'soap',  N'soap-1',  N'Subjective',                  9,  N'Good history; add the social history',                  0),
        (N'soap',  N'soap-2',  N'Objective',                   10, NULL,                                                     1),
        (N'soap',  N'soap-3',  N'Assessment',                  8,  N'Explain how the labs support it',                       2),
        (N'soap',  N'soap-4',  N'Plan',                        9,  NULL,                                                     3),
        (N'ear',   N'soap-1',  N'Subjective',                  10, NULL,                                                     0),
        (N'ear',   N'soap-2',  N'Objective',                   9,  N'Describe both eardrums, not just the affected one',    1),
        (N'ear',   N'soap-3',  N'Assessment',                  10, NULL,                                                     2),
        (N'ear',   N'soap-4',  N'Plan',                        8,  N'Name a first-choice alternative to amoxicillin',        3),
        (N'pt',    N'pt-1',    N'Objective measures',          10, NULL,                                                     0),
        (N'pt',    N'pt-2',    N'Assessment',                  9,  NULL,                                                     1),
        (N'pt',    N'pt-3',    N'Goals',                       9,  N'Add a standard outcome measure such as the LEFS',      2),
        (N'pt',    N'pt-4',    N'Plan of care',                10, NULL,                                                     3),
        (N'shift', N'shift-1', N'Assessment by system',        9,  N'Include capillary refill in the cardiovascular check', 0),
        (N'shift', N'shift-2', N'Care given',                  10, NULL,                                                     1),
        (N'shift', N'shift-3', N'Intake, output, and weights', 10, NULL,                                                     2),
        (N'shift', N'shift-4', N'Handoff (SBAR)',              8,  N'Recommendation should name who was notified',          3)
) AS i (ItemSet, CriterionKey, Label, Earned, Comment, SortOrder) ON i.ItemSet = g.ItemSet
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.AssignmentGradeItems x
    WHERE x.AssignmentId = g.AssignmentId AND x.CriterionKey = i.CriterionKey
)
ORDER BY g.AssignmentId, i.SortOrder;

DROP TABLE #Graded;
DROP TABLE #GradePlan;
GO

-- ROOM ASSIGNMENTS: three patients are in a room now, one was discharged
INSERT INTO dbo.RoomAssignments (RoomId, PatientId, AssignedAt, DischargedAt)
SELECT r.RoomId, p.PatientId, ra.AssignedAt, ra.DischargedAt
FROM (
    VALUES
        (100, 'MRN000002', CAST('2026-10-02T06:30:00' AS DATETIME2), CAST(NULL AS DATETIME2)),
        (101, 'MRN000005', CAST('2026-10-03T07:30:00' AS DATETIME2), CAST(NULL AS DATETIME2)),
        (103, 'MRN000001', CAST('2026-11-04T11:00:00' AS DATETIME2), CAST(NULL AS DATETIME2)),
        (102, 'MRN000004', CAST('2026-10-04T08:30:00' AS DATETIME2), CAST('2026-10-06T12:00:00' AS DATETIME2))
) AS ra (RoomNumber, Mrn, AssignedAt, DischargedAt)
JOIN dbo.Rooms r    ON r.RoomNumber = ra.RoomNumber
JOIN dbo.Patients p ON p.Mrn = ra.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.RoomAssignments x WHERE x.PatientId = p.PatientId AND x.RoomId = r.RoomId
);

-- More stays: two newer inpatients in a room now, two clinic visits that ended the same day
INSERT INTO dbo.RoomAssignments (RoomId, PatientId, AssignedAt, DischargedAt)
SELECT r.RoomId, p.PatientId, ra.AssignedAt, ra.DischargedAt
FROM (
    VALUES
        (1, 200, 'MRN000008', CAST('2026-11-09T09:05:00' AS DATETIME2), CAST('2026-11-09T10:15:00' AS DATETIME2)),
        (2, 104, 'MRN000011', CAST('2026-11-12T15:50:00' AS DATETIME2), CAST('2026-11-12T17:30:00' AS DATETIME2)),
        (3, 107, 'MRN000010', CAST('2026-11-21T20:15:00' AS DATETIME2), CAST(NULL AS DATETIME2)),
        (4, 106, 'MRN000007', CAST('2026-11-24T07:30:00' AS DATETIME2), CAST(NULL AS DATETIME2))
) AS ra (Seq, RoomNumber, Mrn, AssignedAt, DischargedAt)
JOIN dbo.Rooms r    ON r.RoomNumber = ra.RoomNumber
JOIN dbo.Patients p ON p.Mrn = ra.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.RoomAssignments x WHERE x.PatientId = p.PatientId AND x.RoomId = r.RoomId
)
ORDER BY ra.Seq;

-- A room with a current patient is occupied
UPDATE r SET Status = 'occupied'
FROM dbo.Rooms r
WHERE r.Status = 'available'
  AND EXISTS (SELECT 1 FROM dbo.RoomAssignments ra WHERE ra.RoomId = r.RoomId AND ra.DischargedAt IS NULL);
GO

-- APPOINTMENTS
INSERT INTO dbo.Appointments (PatientId, ProviderId, AppointmentDateTime, Location, Status)
SELECT p.PatientId, pr.ProviderId, a.AppointmentDateTime, a.Location, a.Status
FROM (
    VALUES
        ('MRN000001', 'susan.lee@clinic.example',    CAST('2026-10-01T09:00:00' AS DATETIME2), N'Cardiology Clinic, Room 2',       'completed'),
        ('MRN000001', 'susan.lee@clinic.example',    CAST('2026-11-12T09:30:00' AS DATETIME2), N'Cardiology Clinic, Room 2',       'scheduled'),
        ('MRN000002', 'mark.feldman@clinic.example', CAST('2026-11-10T14:00:00' AS DATETIME2), N'Internal Medicine Clinic',        'scheduled'),
        ('MRN000003', 'mark.feldman@clinic.example', CAST('2026-10-20T10:30:00' AS DATETIME2), N'Internal Medicine Clinic',        'cancelled'),
        ('MRN000003', 'mark.feldman@clinic.example', CAST('2026-11-17T10:30:00' AS DATETIME2), N'Rehabilitation Center, Gym B',    'scheduled'),
        ('MRN000004', 'priya.rao@clinic.example',    CAST('2026-11-18T10:15:00' AS DATETIME2), N'Pulmonary Function Lab',          'scheduled'),
        ('MRN000005', 'mark.feldman@clinic.example', CAST('2026-11-07T08:00:00' AS DATETIME2), N'Wound Care Center',               'scheduled'),
        ('MRN000006', 'priya.rao@clinic.example',    CAST('2026-10-28T15:00:00' AS DATETIME2), N'Behavioral Health Clinic',        'completed')
) AS a (Mrn, ProviderEmail, AppointmentDateTime, Location, Status)
JOIN dbo.Patients p   ON p.Mrn = a.Mrn
JOIN dbo.Providers pr ON pr.Email = a.ProviderEmail
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Appointments x
    WHERE x.PatientId = p.PatientId AND x.AppointmentDateTime = a.AppointmentDateTime
);
GO

-- More appointments: past visits, upcoming follow-ups, and one cancellation
INSERT INTO dbo.Appointments (PatientId, ProviderId, AppointmentDateTime, Location, Status)
SELECT p.PatientId, pr.ProviderId, a.AppointmentDateTime, a.Location, a.Status
FROM (
    VALUES
        (1,  'MRN000010', 'grace.kim@clinic.example',      CAST('2026-08-20T09:30:00' AS DATETIME2), N'Pulmonology Clinic',           'completed'),
        (2,  'MRN000007', 'carlos.ramirez@clinic.example', CAST('2026-09-15T10:00:00' AS DATETIME2), N'Family Medicine Clinic',       'completed'),
        (3,  'MRN000008', 'ahmed.hassan@clinic.example',   CAST('2026-10-22T13:30:00' AS DATETIME2), N'Orthopedics Clinic',           'completed'),
        (4,  'MRN000008', 'ahmed.hassan@clinic.example',   CAST('2026-11-09T09:00:00' AS DATETIME2), N'Rehabilitation Center, Gym B', 'completed'),
        (5,  'MRN000011', 'priya.rao@clinic.example',      CAST('2026-11-12T15:30:00' AS DATETIME2), N'Pediatrics Clinic',            'completed'),
        (6,  'MRN000009', 'olivia.grant@clinic.example',   CAST('2026-11-18T14:00:00' AS DATETIME2), N'Behavioral Health Clinic',     'completed'),
        (7,  'MRN000007', 'carlos.ramirez@clinic.example', CAST('2026-11-20T10:00:00' AS DATETIME2), N'Family Medicine Clinic',       'cancelled'),
        (8,  'MRN000009', 'olivia.grant@clinic.example',   CAST('2026-12-02T14:00:00' AS DATETIME2), N'Behavioral Health Clinic',     'scheduled'),
        (9,  'MRN000006', 'olivia.grant@clinic.example',   CAST('2026-12-03T11:00:00' AS DATETIME2), N'Behavioral Health Clinic',     'scheduled'),
        (10, 'MRN000005', 'mark.feldman@clinic.example',   CAST('2026-12-07T08:00:00' AS DATETIME2), N'Wound Care Center',            'scheduled'),
        (11, 'MRN000007', 'carlos.ramirez@clinic.example', CAST('2026-12-08T09:00:00' AS DATETIME2), N'Family Medicine Clinic',       'scheduled'),
        (12, 'MRN000008', 'ahmed.hassan@clinic.example',   CAST('2026-12-10T09:00:00' AS DATETIME2), N'Rehabilitation Center, Gym B', 'scheduled'),
        (13, 'MRN000002', 'mark.feldman@clinic.example',   CAST('2026-12-14T14:00:00' AS DATETIME2), N'Internal Medicine Clinic',     'scheduled'),
        (14, 'MRN000010', 'grace.kim@clinic.example',      CAST('2026-12-15T10:00:00' AS DATETIME2), N'Pulmonology Clinic',           'scheduled')
) AS a (Seq, Mrn, ProviderEmail, AppointmentDateTime, Location, Status)
JOIN dbo.Patients p   ON p.Mrn = a.Mrn
JOIN dbo.Providers pr ON pr.Email = a.ProviderEmail
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Appointments x
    WHERE x.PatientId = p.PatientId AND x.AppointmentDateTime = a.AppointmentDateTime
)
ORDER BY a.Seq;
GO

-- FRONT DESK DEMO
-- Two appointments today (El Paso time, so the demo matches the front desk's clock),
-- one walk-in waiting for a room, and a check-in for each patient already in a room.
DECLARE @today DATETIME2 = CAST(CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'Mountain Standard Time' AS DATE) AS DATETIME2);

INSERT INTO dbo.Appointments (PatientId, ProviderId, AppointmentDateTime, Location, Status)
SELECT p.PatientId, pr.ProviderId, DATEADD(MINUTE, a.MinutesIntoDay, @today), a.Location, 'scheduled'
FROM (
    VALUES
        ('MRN000003', 'mark.feldman@clinic.example', 630, N'Internal Medicine Clinic'),
        ('MRN000004', 'priya.rao@clinic.example',    780, N'Pulmonary Function Lab')
) AS a (Mrn, ProviderEmail, MinutesIntoDay, Location)
JOIN dbo.Patients p   ON p.Mrn = a.Mrn
JOIN dbo.Providers pr ON pr.Email = a.ProviderEmail
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Appointments x
    WHERE x.PatientId = p.PatientId AND x.AppointmentDateTime = DATEADD(MINUTE, a.MinutesIntoDay, @today)
);

-- Patients in a room now were checked in when they got the room
INSERT INTO dbo.CheckIns (PatientId, RoomAssignmentId, Status, CheckedInAt)
SELECT ra.PatientId, ra.AssignmentId, 'roomed', ra.AssignedAt
FROM dbo.RoomAssignments ra
WHERE ra.DischargedAt IS NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.CheckIns c WHERE c.RoomAssignmentId = ra.AssignmentId);

-- A walk-in waiting for a room
INSERT INTO dbo.CheckIns (PatientId, Status)
SELECT p.PatientId, 'waiting'
FROM dbo.Patients p
WHERE p.Mrn = 'MRN000006'
  AND NOT EXISTS (SELECT 1 FROM dbo.CheckIns c WHERE c.PatientId = p.PatientId AND c.Status IN ('waiting', 'roomed'));
GO

-- MORE FRONT DESK: three more appointments today, a second walk-in (registered today,
-- with no chart yet), and the history of past visits: finished check-ins tied to their
-- appointment and room, and a patient who left before getting a room.
DECLARE @today DATETIME2 = CAST(CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'Mountain Standard Time' AS DATE) AS DATETIME2);

INSERT INTO dbo.Appointments (PatientId, ProviderId, AppointmentDateTime, Location, Status)
SELECT p.PatientId, pr.ProviderId, DATEADD(MINUTE, a.MinutesIntoDay, @today), a.Location, 'scheduled'
FROM (
    VALUES
        (1, 'MRN000008', 'ahmed.hassan@clinic.example', 540, N'Rehabilitation Center, Gym B'),
        (2, 'MRN000009', 'olivia.grant@clinic.example', 870, N'Behavioral Health Clinic'),
        (3, 'MRN000011', 'priya.rao@clinic.example',    975, N'Pediatrics Clinic')
) AS a (Seq, Mrn, ProviderEmail, MinutesIntoDay, Location)
JOIN dbo.Patients p   ON p.Mrn = a.Mrn
JOIN dbo.Providers pr ON pr.Email = a.ProviderEmail
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Appointments x
    WHERE x.PatientId = p.PatientId AND x.AppointmentDateTime = DATEADD(MINUTE, a.MinutesIntoDay, @today)
)
ORDER BY a.Seq;

-- Second walk-in, checked in by the front desk
INSERT INTO dbo.CheckIns (PatientId, Status, CheckedInBy)
SELECT p.PatientId, 'waiting', fd.StaffId
FROM dbo.Patients p
CROSS JOIN (
    SELECT s.StaffId FROM dbo.Staff s JOIN dbo.T_Login l ON l.userid = s.UserId WHERE l.username = N'frontdesk'
) AS fd
WHERE p.Mrn = 'MRN000012'
  AND NOT EXISTS (SELECT 1 FROM dbo.CheckIns c WHERE c.PatientId = p.PatientId AND c.Status IN ('waiting', 'roomed'));

-- Past visits: done (roomed, then discharged) or cancelled (left before a room)
INSERT INTO dbo.CheckIns (PatientId, AppointmentId, RoomAssignmentId, Status, CheckedInAt, CheckedOutAt, CheckedInBy)
SELECT p.PatientId, ap.AppointmentId, ra.AssignmentId, v.Status, v.CheckedInAt, v.CheckedOutAt, fd.StaffId
FROM (
    VALUES
        (1, 'MRN000004', CAST(NULL AS DATETIME2),                 CAST('2026-10-04T08:30:00' AS DATETIME2), 'done',      CAST('2026-10-04T08:10:00' AS DATETIME2), CAST('2026-10-06T12:00:00' AS DATETIME2)),
        (2, 'MRN000003', CAST(NULL AS DATETIME2),                 CAST(NULL AS DATETIME2),                  'cancelled', CAST('2026-11-05T10:00:00' AS DATETIME2), CAST('2026-11-05T10:25:00' AS DATETIME2)),
        (3, 'MRN000008', CAST('2026-11-09T09:00:00' AS DATETIME2), CAST('2026-11-09T09:05:00' AS DATETIME2), 'done',      CAST('2026-11-09T08:52:00' AS DATETIME2), CAST('2026-11-09T10:15:00' AS DATETIME2)),
        (4, 'MRN000011', CAST('2026-11-12T15:30:00' AS DATETIME2), CAST('2026-11-12T15:50:00' AS DATETIME2), 'done',      CAST('2026-11-12T15:24:00' AS DATETIME2), CAST('2026-11-12T17:30:00' AS DATETIME2))
) AS v (Seq, Mrn, AppointmentAt, RoomedAt, Status, CheckedInAt, CheckedOutAt)
JOIN dbo.Patients p ON p.Mrn = v.Mrn
LEFT JOIN dbo.Appointments ap    ON ap.PatientId = p.PatientId AND ap.AppointmentDateTime = v.AppointmentAt
LEFT JOIN dbo.RoomAssignments ra ON ra.PatientId = p.PatientId AND ra.AssignedAt = v.RoomedAt
CROSS JOIN (
    SELECT s.StaffId FROM dbo.Staff s JOIN dbo.T_Login l ON l.userid = s.UserId WHERE l.username = N'frontdesk'
) AS fd
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.CheckIns c WHERE c.PatientId = p.PatientId AND c.CheckedInAt = v.CheckedInAt
)
ORDER BY v.Seq;
GO

-- BILLING CHARGES
INSERT INTO dbo.BillingCharges (PatientId, ChargeSummary, ChargeAmount)
SELECT p.PatientId, b.ChargeSummary, b.ChargeAmount
FROM (
    VALUES
        ('MRN000001', N'Office visit, established patient', 145.00),
        ('MRN000001', N'12-lead ECG',                        68.50),
        ('MRN000001', N'Troponin I',                         42.00),
        ('MRN000002', N'Inpatient admission, day 1',       1850.00),
        ('MRN000002', N'Hemoglobin A1c',                     35.00),
        ('MRN000002', N'Basic metabolic panel',              29.75),
        ('MRN000003', N'Physical therapy evaluation',       160.00),
        ('MRN000004', N'Spirometry',                         95.00),
        ('MRN000005', N'Inpatient admission, day 1',       1850.00),
        ('MRN000005', N'Wound debridement',                 420.00),
        ('MRN000005', N'Complete blood count',               24.00),
        ('MRN000006', N'Behavioral health intake',          210.00)
) AS b (Mrn, ChargeSummary, ChargeAmount)
JOIN dbo.Patients p ON p.Mrn = b.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.BillingCharges x WHERE x.PatientId = p.PatientId AND x.ChargeSummary = b.ChargeSummary
);
GO

-- More charges for the newer patients and longer stays (MRN000012 has none yet)
INSERT INTO dbo.BillingCharges (PatientId, ChargeSummary, ChargeAmount)
SELECT p.PatientId, b.ChargeSummary, b.ChargeAmount
FROM (
    VALUES
        (1,  'MRN000002', N'Inpatient admission, day 2',          1850.00),
        (2,  'MRN000005', N'Inpatient admission, day 2',          1850.00),
        (3,  'MRN000005', N'Erythrocyte sedimentation rate',        18.00),
        (4,  'MRN000007', N'Inpatient admission, day 1',          1850.00),
        (5,  'MRN000007', N'Chest X-ray, 2 views',                  85.00),
        (6,  'MRN000007', N'BNP',                                   48.00),
        (7,  'MRN000007', N'Basic metabolic panel',                 29.75),
        (8,  'MRN000008', N'Orthopedic consult, new patient',      225.00),
        (9,  'MRN000008', N'MRI right knee',                      1250.00),
        (10, 'MRN000008', N'Physical therapy evaluation',          160.00),
        (11, 'MRN000009', N'Psychiatric diagnostic evaluation',    285.00),
        (12, 'MRN000009', N'TSH',                                   38.00),
        (13, 'MRN000009', N'Complete blood count',                  24.00),
        (14, 'MRN000010', N'Inpatient admission, day 1',          1850.00),
        (15, 'MRN000010', N'Chest X-ray, 2 views',                  85.00),
        (16, 'MRN000010', N'Prothrombin time (INR)',                18.00),
        (17, 'MRN000011', N'Office visit, established patient',    145.00),
        (18, 'MRN000011', N'Rapid strep test',                      32.00)
) AS b (Seq, Mrn, ChargeSummary, ChargeAmount)
JOIN dbo.Patients p ON p.Mrn = b.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.BillingCharges x WHERE x.PatientId = p.PatientId AND x.ChargeSummary = b.ChargeSummary
)
ORDER BY b.Seq;
GO

-- INSURANCE: a primary plan for everyone, a secondary plan for one patient
INSERT INTO dbo.PatientInsurance
    (PatientId, InsuranceCompany, MemberId, GroupNumber, PolicyholderName, PolicyholderDateOfBirth,
     InsurancePriority, CoverageStartDate, CoverageEndDate, VerificationStatus)
SELECT p.PatientId, i.Company, i.MemberId, i.GroupNumber, i.Holder, CAST(i.HolderDob AS DATE),
       i.Priority, CAST(i.StartDate AS DATE), CAST(i.EndDate AS DATE), i.Verification
FROM (
    VALUES
        ('MRN000001', N'Lone Star Health Plan',  N'LSH-4410273', N'GRP-1180', N'James Carter',    '1984-03-12', 'primary',   '2026-01-01', NULL,         'verified_active'),
        ('MRN000002', N'Sun City Mutual',        N'SCM-882015',  N'GRP-2044', N'Maria Gonzalez',  '1992-07-25', 'primary',   '2025-07-01', NULL,         'verified_active'),
        ('MRN000003', N'Desert Valley Insurance', N'DVI-303177', NULL,        N'David Nguyen',    '1978-11-02', 'primary',   '2024-01-01', '2026-09-30', 'verified_inactive'),
        ('MRN000004', N'Lone Star Health Plan',  N'LSH-5520981', N'GRP-1180', N'Linda Thompson',  '1972-04-08', 'primary',   '2026-01-01', NULL,         'unverified'),
        ('MRN000005', N'Federal Senior Care',    N'FSC-77812A',  NULL,        N'Michael Johnson', '1965-09-30', 'primary',   '2025-10-01', NULL,         'verified_active'),
        ('MRN000005', N'Sun City Mutual',        N'SCM-119402',  N'GRP-3307', N'Michael Johnson', '1965-09-30', 'secondary', '2025-10-01', NULL,         'unable_to_verify'),
        ('MRN000006', N'Desert Valley Insurance', N'DVI-610458', N'GRP-0952', N'Aisha Patel',     '1989-05-14', 'primary',   '2026-03-01', NULL,         'verified_active')
) AS i (Mrn, Company, MemberId, GroupNumber, Holder, HolderDob, Priority, StartDate, EndDate, Verification)
JOIN dbo.Patients p ON p.Mrn = i.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.PatientInsurance x WHERE x.PatientId = p.PatientId AND x.MemberId = i.MemberId
);
GO

-- Insurance for the newer patients. A child and a 23-year-old are on a parent's plan;
-- MRN000009's plan ended with her job; MRN000012 has none on file yet (self-pay).
INSERT INTO dbo.PatientInsurance
    (PatientId, InsuranceCompany, MemberId, GroupNumber, PolicyholderName, PolicyholderDateOfBirth,
     InsurancePriority, CoverageStartDate, CoverageEndDate, VerificationStatus)
SELECT p.PatientId, i.Company, i.MemberId, i.GroupNumber, i.Holder, CAST(i.HolderDob AS DATE),
       i.Priority, CAST(i.StartDate AS DATE), CAST(i.EndDate AS DATE), i.Verification
FROM (
    VALUES
        (1, 'MRN000007', N'Federal Senior Care',     N'FSC-55120B',  NULL,       N'Carmen Rodriguez',  '1958-02-11', 'primary',   '2023-03-01', NULL,         'verified_active'),
        (2, 'MRN000007', N'Sun City Mutual',         N'SCM-447190',  N'GRP-5120', N'Carmen Rodriguez',  '1958-02-11', 'secondary', '2023-03-01', NULL,         'verified_active'),
        (3, 'MRN000008', N'Lone Star Health Plan',   N'LSH-7731042', N'GRP-2260', N'Thomas Walker',     '1971-02-14', 'primary',   '2026-01-01', NULL,         'verified_active'),
        (4, 'MRN000009', N'Desert Valley Insurance', N'DVI-882340',  N'GRP-0952', N'Linh Tran',         '1997-12-05', 'primary',   '2025-01-01', '2026-10-31', 'verified_inactive'),
        (5, 'MRN000010', N'Federal Senior Care',     N'FSC-30917C',  NULL,       N'Roberto Hernandez', '1950-06-17', 'primary',   '2015-07-01', NULL,         'verified_active'),
        (6, 'MRN000011', N'Sun City Mutual',         N'SCM-660918',  N'GRP-4410', N'Gabriela Flores',   '1986-09-03', 'primary',   '2025-01-01', NULL,         'unverified')
) AS i (Seq, Mrn, Company, MemberId, GroupNumber, Holder, HolderDob, Priority, StartDate, EndDate, Verification)
JOIN dbo.Patients p ON p.Mrn = i.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.PatientInsurance x WHERE x.PatientId = p.PatientId AND x.MemberId = i.MemberId
)
ORDER BY i.Seq;
GO

-- DELETION AUDIT: a few past delete requests by the dev admin
INSERT INTO dbo.DeletionAuditLog
    (OccurredAt, ActorUserId, ActorUsername, Resource, ResourceId, RequestPath, Outcome, StatusCode, ClientIp, Details)
SELECT d.OccurredAt, l.userid, l.username, d.Resource, d.ResourceId, d.RequestPath, d.Outcome, d.StatusCode, '127.0.0.1', d.Details
FROM (
    VALUES
        (CAST('2026-10-21T16:02:00' AS DATETIME2), N'drugs',    N'99', N'/drugs/99',    N'not_found', 404, NULL),
        (CAST('2026-10-22T09:15:00' AS DATETIME2), N'patients', N'6',  N'/patients/6',  N'cancelled', CAST(NULL AS INT), N'Confirmation dialog cancelled'),
        (CAST('2026-10-29T11:40:00' AS DATETIME2), N'rooms',    N'105', N'/rooms/105',  N'conflict',  409, NULL)
) AS d (OccurredAt, Resource, ResourceId, RequestPath, Outcome, StatusCode, Details)
JOIN dbo.T_Login l ON l.username = N'dev'
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.DeletionAuditLog x WHERE x.RequestPath = d.RequestPath AND x.OccurredAt = d.OccurredAt
);
GO

-- More delete requests by everyday users: a deleted case and assignment, a student
-- refused, and a cancelled confirmation. (Deleted ids no longer exist, as in real use.)
INSERT INTO dbo.DeletionAuditLog
    (OccurredAt, ActorUserId, ActorUsername, Resource, ResourceId, RequestPath, Outcome, StatusCode, ClientIp, Details)
SELECT d.OccurredAt, l.userid, l.username, d.Resource, d.ResourceId, d.RequestPath, d.Outcome, d.StatusCode, '127.0.0.1', d.Details
FROM (
    VALUES
        (CAST('2026-11-03T14:20:00' AS DATETIME2), N'admin',      N'cases',       N'15', N'/cases/15',       N'deleted',   204,               NULL),
        (CAST('2026-11-10T10:05:00' AS DATETIME2), N'student',    N'patients',    N'3',  N'/patients/3',     N'denied',    403,               N'Missing permission patient.delete'),
        (CAST('2026-11-19T16:45:00' AS DATETIME2), N'instructor', N'assignments', N'27', N'/assignments/27', N'deleted',   204,               NULL),
        (CAST('2026-11-25T09:30:00' AS DATETIME2), N'admin',      N'staff',       N'9',  N'/staff/9',        N'cancelled', CAST(NULL AS INT), N'Confirmation dialog cancelled')
) AS d (OccurredAt, Username, Resource, ResourceId, RequestPath, Outcome, StatusCode, Details)
JOIN dbo.T_Login l ON l.username = d.Username
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.DeletionAuditLog x WHERE x.RequestPath = d.RequestPath AND x.OccurredAt = d.OccurredAt
)
ORDER BY d.OccurredAt;
GO

-- NOTE ACCESS LOG: what the middleware would have written while the seeded notes
-- were worked on. Built from the notes themselves, so ids and times line up:
-- the student opening their note, submitting it, the instructor reading it and
-- signing it off; plus a refused read by another student, a request with no
-- session, and an admin viewing the log.
INSERT INTO dbo.NoteAccessLog
    (OccurredAt, ActorUserId, ActorUsername, ActorRole, Action, Outcome, StatusCode,
     NoteId, PatientId, NoteType, Method, RequestPath, ClientIp, Details, Flagged)
SELECT e.OccurredAt, e.ActorUserId, l.username, r.RoleName, e.Action, e.Outcome, e.StatusCode,
       e.NoteId, e.PatientId, e.NoteType, e.Method, e.RequestPath, '127.0.0.1', e.Details, 0
FROM (
    -- the student opens the note
    SELECT DATEADD(MINUTE, 1, n.CreatedAt) AS OccurredAt, n.AuthorUserId AS ActorUserId, N'read' AS Action,
           N'success' AS Outcome, 200 AS StatusCode, n.NoteId, n.PatientId, n.NoteType, N'GET' AS Method,
           N'/assignments/' + CAST(a.AssignmentId AS NVARCHAR(20)) + N'/note' AS RequestPath,
           N'Assignment ' + CAST(a.AssignmentId AS NVARCHAR(20)) AS Details
    FROM dbo.ClinicalNotes n JOIN dbo.Assignment a ON a.EncounterId = n.EncounterId
    UNION ALL
    -- the student submits it
    SELECT DATEADD(MINUTE, 5, n.LastModifiedAt), n.AuthorUserId, N'submit', N'success', 200, n.NoteId, n.PatientId, n.NoteType, N'POST',
           N'/assignments/' + CAST(a.AssignmentId AS NVARCHAR(20)) + N'/submit',
           N'Assignment ' + CAST(a.AssignmentId AS NVARCHAR(20))
    FROM dbo.ClinicalNotes n JOIN dbo.Assignment a ON a.EncounterId = n.EncounterId
    WHERE a.EncounterStatus IN ('submitted', 'signed')
    UNION ALL
    -- the instructor reads it
    SELECT DATEADD(HOUR, 3, n.LastModifiedAt), ins.UserId, N'read', N'success', 200, n.NoteId, n.PatientId, n.NoteType, N'GET',
           N'/assignments/' + CAST(a.AssignmentId AS NVARCHAR(20)) + N'/note',
           N'Assignment ' + CAST(a.AssignmentId AS NVARCHAR(20))
    FROM dbo.ClinicalNotes n JOIN dbo.Assignment a ON a.EncounterId = n.EncounterId
    JOIN dbo.Staff ins ON ins.StaffId = a.AssignedBy
    WHERE a.EncounterStatus IN ('submitted', 'signed')
    UNION ALL
    -- the instructor signs it off
    SELECT n.ApprovedAt, n.ApprovedByUserId, N'review', N'success', 200, n.NoteId, n.PatientId, n.NoteType, N'PATCH',
           N'/assignments/' + CAST(a.AssignmentId AS NVARCHAR(20)) + N'/status',
           N'Assignment ' + CAST(a.AssignmentId AS NVARCHAR(20))
    FROM dbo.ClinicalNotes n JOIN dbo.Assignment a ON a.EncounterId = n.EncounterId
    WHERE a.EncounterStatus = 'signed' AND n.ApprovedAt IS NOT NULL
    UNION ALL
    -- another pharmacy student tries to open Ana's signed note: refused
    SELECT CAST('2026-11-05T20:14:00' AS DATETIME2), lu.userid, N'read', N'denied', 403, n.NoteId, n.PatientId, n.NoteType, N'GET',
           N'/clinical-notes/' + CAST(n.NoteId AS NVARCHAR(20)), N'Not the author of this note'
    FROM dbo.ClinicalNotes n
    JOIN dbo.T_Login au ON au.userid = n.AuthorUserId AND au.username = N'ana'
    JOIN dbo.Encounters en ON en.EncounterId = n.EncounterId
    JOIN dbo.Patients p ON p.PatientId = en.PatientId AND p.Mrn = 'MRN000001'
    CROSS JOIN (SELECT userid FROM dbo.T_Login WHERE username = N'luis') AS lu
    UNION ALL
    -- a request with no session
    SELECT CAST('2026-11-06T02:41:00' AS DATETIME2), NULL, N'read', N'unauthenticated', 401, n.NoteId, n.PatientId, n.NoteType, N'GET',
           N'/clinical-notes/' + CAST(n.NoteId AS NVARCHAR(20)), NULL
    FROM dbo.ClinicalNotes n
    JOIN dbo.T_Login au ON au.userid = n.AuthorUserId AND au.username = N'daniel'
    JOIN dbo.Encounters en ON en.EncounterId = n.EncounterId
    JOIN dbo.Patients p ON p.PatientId = en.PatientId AND p.Mrn = 'MRN000001'
    UNION ALL
    -- an admin reviews the log
    SELECT CAST('2026-11-28T09:00:00' AS DATETIME2), ad.userid, N'view_log', N'success', 200, NULL, NULL, NULL, N'GET',
           N'/audit/note-access', NULL
    FROM dbo.T_Login ad WHERE ad.username = N'admin'
) AS e
LEFT JOIN dbo.T_Login l ON l.userid = e.ActorUserId
LEFT JOIN dbo.Staff s   ON s.UserId = e.ActorUserId
LEFT JOIN dbo.Roles r   ON r.RoleId = s.RoleId
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.NoteAccessLog x
    WHERE x.RequestPath = e.RequestPath AND x.OccurredAt = e.OccurredAt AND x.Method = e.Method
)
ORDER BY e.OccurredAt, e.RequestPath;
GO
