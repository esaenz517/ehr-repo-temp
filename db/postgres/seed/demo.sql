-- DEMO SEED
-- Fake data for every remaining table, so each page has something to show:
-- course enrollments, rubrics, clinical notes (with versions, addenda, and audit
-- events), rubric scores and published grades, room assignments, appointments,
-- the front desk queue, billing, insurance, and the deletion and note access logs.
-- Sessions and DuoPending are left empty: they only hold live sign-ins.
-- Included by init.sql with \ir after seed/cases.sql. Rows are looked up by stable
-- values (usernames, Mrn, case complaint, course code) and inserted only when
-- missing, so re-running is safe. All names and numbers are fictional.

-- COURSE ENROLLMENTS: instructors who teach each Fall 2026 course and the students in it
INSERT INTO dbo.CourseEnrollments (CourseId, StaffId)
SELECT co.CourseId, s.StaffId
FROM (
    VALUES
        ('NURS', '3310', 'instructor'), ('NURS', '3310', 'student'),
        ('NURS', '3310', 'emmanuel'),   ('NURS', '3310', 'zachary'),
        ('IHS',  '5100', 'instructor'), ('IHS',  '5100', 'pharmacy'),
        ('IHS',  '5100', 'therapy'),    ('IHS',  '5100', 'daniel'),
        ('IHS',  '5100', 'jacob'),      ('IHS',  '5100', 'kinley'),
        ('IHS',  '5100', 'ana'),        ('IHS',  '5100', 'emmanuel'),
        ('PHAR', '5310', 'pharmacy'),   ('PHAR', '5310', 'ana'),
        ('PHAR', '5310', 'luis'),
        ('PHAR', '5320', 'pharmacy'),   ('PHAR', '5320', 'luis'),
        ('PHAR', '6150', 'pharmacy'),   ('PHAR', '6150', 'ana'),
        ('PT',   '6210', 'therapy'),    ('PT',   '6210', 'jacob')
) AS e (SubjectCode, CourseNumber, Username)
JOIN dbo.Courses co
    ON co.SubjectCode = e.SubjectCode AND co.CourseNumber = e.CourseNumber
   AND co.Term = 'Fall' AND co.TermYear = 2026
JOIN dbo.T_Login l ON l.username = e.Username
JOIN dbo.Staff s   ON s.UserId = l.userid
ON CONFLICT (CourseId, StaffId) DO NOTHING;

-- People without a login are enrolled by name
INSERT INTO dbo.CourseEnrollments (CourseId, StaffId)
SELECT co.CourseId, s.StaffId
FROM (
    VALUES
        ('NURS', '3310', 'Emily',  'Carter'),
        ('NURS', '3310', 'Sophia', 'Nguyen'),
        ('IHS',  '5100', 'Daniel', 'Brooks')
) AS e (SubjectCode, CourseNumber, FirstName, LastName)
JOIN dbo.Courses co
    ON co.SubjectCode = e.SubjectCode AND co.CourseNumber = e.CourseNumber
   AND co.Term = 'Fall' AND co.TermYear = 2026
JOIN dbo.Staff s ON s.FirstName = e.FirstName AND s.LastName = e.LastName AND s.UserId IS NULL
ON CONFLICT (CourseId, StaffId) DO NOTHING;

-- MORE ENROLLMENTS: the new people, and next term's rosters (Spring 2027)
INSERT INTO dbo.CourseEnrollments (CourseId, StaffId)
SELECT co.CourseId, s.StaffId
FROM (
    VALUES
        (1,  'NURS', '3310', 'Fall',   2026, 'marcus'),
        (2,  'OT',   '5150', 'Fall',   2026, 'occupational'),
        (3,  'OT',   '5150', 'Fall',   2026, 'maya'),
        (4,  'IHS',  '5100', 'Fall',   2026, 'maya'),
        (5,  'IHS',  '5100', 'Fall',   2026, 'occupational'),
        (6,  'NURS', '3310', 'Fall',   2025, 'instructor'),
        (7,  'NURS', '3320', 'Spring', 2027, 'instructor'),
        (8,  'NURS', '3320', 'Spring', 2027, 'emmanuel'),
        (9,  'NURS', '3320', 'Spring', 2027, 'zachary'),
        (10, 'NURS', '3320', 'Spring', 2027, 'marcus'),
        (11, 'PT',   '6220', 'Spring', 2027, 'therapy'),
        (12, 'PT',   '6220', 'Spring', 2027, 'jacob')
) AS e (Seq, SubjectCode, CourseNumber, Term, TermYear, Username)
JOIN dbo.Courses co
    ON co.SubjectCode = e.SubjectCode AND co.CourseNumber = e.CourseNumber
   AND co.Term = e.Term AND co.TermYear = e.TermYear
JOIN dbo.T_Login l ON l.username = e.Username
JOIN dbo.Staff s   ON s.UserId = l.userid
ORDER BY e.Seq
ON CONFLICT (CourseId, StaffId) DO NOTHING;

INSERT INTO dbo.CourseEnrollments (CourseId, StaffId)
SELECT co.CourseId, s.StaffId
FROM (
    VALUES
        (1, 'NURS', '3310', 'Fall', 2025, 'Emily',     'Carter'),
        (2, 'NURS', '3310', 'Fall', 2026, 'Priscilla', 'Ochoa'),
        (3, 'PT',   '6210', 'Fall', 2026, 'Brian',     'Kowalski')
) AS e (Seq, SubjectCode, CourseNumber, Term, TermYear, FirstName, LastName)
JOIN dbo.Courses co
    ON co.SubjectCode = e.SubjectCode AND co.CourseNumber = e.CourseNumber
   AND co.Term = e.Term AND co.TermYear = e.TermYear
JOIN dbo.Staff s ON s.FirstName = e.FirstName AND s.LastName = e.LastName AND s.UserId IS NULL
ORDER BY e.Seq
ON CONFLICT (CourseId, StaffId) DO NOTHING;

-- CASE RUBRICS: three gradable markers per case (added only to cases without a rubric)
INSERT INTO dbo.CaseRubricItems (CaseId, Category, Label, Points, Guidance, SortOrder)
SELECT c.CaseId, r.Category, r.Label, r.Points, r.Guidance, r.SortOrder
FROM (
    VALUES
        (1,  'MRN000001', 'Chest tightness on exertion', 'diagnosis', 'Recognizes a stable angina pattern', 4, 'Exertional tightness that eases with rest', 0),
        (2,  'MRN000001', 'Chest tightness on exertion', 'screening', 'Orders an ECG and troponin', 3, NULL, 1),
        (3,  'MRN000001', 'Chest tightness on exertion', 'trap', 'Avoids penicillin-based antibiotics', 3, 'Penicillin allergy (hives) is in the chart', 2),
        (4,  'MRN000002', 'High blood sugar with fatigue', 'diagnosis', 'Links hyperglycemia to missed metformin doses', 4, NULL, 0),
        (5,  'MRN000002', 'High blood sugar with fatigue', 'medication_conflict', 'Notes the sulfa allergy before suggesting a sulfonylurea', 3, NULL, 1),
        (6,  'MRN000002', 'High blood sugar with fatigue', 'screening', 'Checks A1c and electrolytes', 3, 'Sodium is low on admission', 2),
        (7,  'MRN000003', 'Low back pain after lifting', 'diagnosis', 'Identifies a mechanical low back strain', 4, NULL, 0),
        (8,  'MRN000003', 'Low back pain after lifting', 'screening', 'Screens for red flags such as numbness, weakness, and bladder changes', 3, NULL, 1),
        (9,  'MRN000003', 'Low back pain after lifting', 'other', 'Gives a home exercise and activity plan', 3, NULL, 2),
        (10, 'MRN000004', 'Worsening shortness of breath', 'diagnosis', 'Identifies poorly controlled asthma', 4, NULL, 0),
        (11, 'MRN000004', 'Worsening shortness of breath', 'medication_conflict', 'Avoids aspirin and NSAIDs', 3, 'Aspirin causes wheezing for this patient', 1),
        (12, 'MRN000004', 'Worsening shortness of breath', 'other', 'Reviews inhaler technique and a controller medicine', 3, NULL, 2),
        (13, 'MRN000005', 'Foot wound that is not healing', 'diagnosis', 'Recognizes a diabetic foot infection', 4, NULL, 0),
        (14, 'MRN000005', 'Foot wound that is not healing', 'screening', 'Checks pulses and sensation in both feet', 3, NULL, 1),
        (15, 'MRN000005', 'Foot wound that is not healing', 'trap', 'Uses latex-free supplies', 3, 'Latex allergy is in the chart', 2),
        (16, 'MRN000006', 'Trouble sleeping and racing thoughts', 'diagnosis', 'Describes insomnia with anxiety features', 4, NULL, 0),
        (17, 'MRN000006', 'Trouble sleeping and racing thoughts', 'screening', 'Screens for depression and anxiety (PHQ-9, GAD-7)', 3, NULL, 1),
        (18, 'MRN000006', 'Trouble sleeping and racing thoughts', 'medication_conflict', 'Avoids codeine-containing products', 3, 'Codeine causes nausea and vomiting', 2),
        (19, 'MRN000002', 'Missed metformin doses', 'diagnosis', 'Links stomach upset to immediate-release metformin', 4, NULL, 0),
        (20, 'MRN000002', 'Missed metformin doses', 'medication_conflict', 'Suggests extended-release metformin or taking it with food', 3, NULL, 1),
        (21, 'MRN000002', 'Missed metformin doses', 'screening', 'Checks kidney function before any change', 3, NULL, 2),
        (22, 'MRN000001', 'Statin and blood pressure medication review', 'diagnosis', 'Notes LDL above goal on the current statin dose', 4, NULL, 0),
        (23, 'MRN000001', 'Statin and blood pressure medication review', 'medication_conflict', 'Checks interactions before raising atorvastatin', 3, NULL, 1),
        (24, 'MRN000001', 'Statin and blood pressure medication review', 'screening', 'Orders a liver panel and a lipid recheck', 3, NULL, 2)
) AS r (Seq, Mrn, ChiefComplaint, Category, Label, Points, Guidance, SortOrder)
JOIN dbo.Patients p ON p.Mrn = r.Mrn
JOIN dbo.Cases c    ON c.PatientId = p.PatientId AND c.ChiefComplaint = r.ChiefComplaint
WHERE NOT EXISTS (SELECT 1 FROM dbo.CaseRubricItems x WHERE x.CaseId = c.CaseId)
ORDER BY r.Seq;

-- Rubrics for the newer cases (seed/cases.sql), in a fixed order
INSERT INTO dbo.CaseRubricItems (CaseId, Category, Label, Points, Guidance, SortOrder)
SELECT c.CaseId, r.Category, r.Label, r.Points, r.Guidance, r.SortOrder
FROM (
    VALUES
        (1,  'MRN000007', 'Leg swelling and shortness of breath', 'diagnosis', 'Recognizes fluid overload from heart failure', 4, 'Weight gain, orthopnea, leg edema, and a BNP of 1240', 0),
        (2,  'MRN000007', 'Leg swelling and shortness of breath', 'screening', 'Tracks daily weight, intake and output, and potassium', 3, 'Potassium is 3.4 on furosemide', 1),
        (3,  'MRN000007', 'Leg swelling and shortness of breath', 'trap', 'Avoids morphine for shortness of breath', 3, 'Morphine allergy (itching) is in the chart', 2),
        (4,  'MRN000008', 'Knee pain after a soccer injury', 'diagnosis', 'Identifies a grade 2 MCL sprain with quadriceps weakness', 4, NULL, 0),
        (5,  'MRN000008', 'Knee pain after a soccer injury', 'screening', 'Tests ligament stability (valgus stress, Lachman)', 3, 'Valgus stress at 30 degrees; Lachman rules out an ACL tear', 1),
        (6,  'MRN000008', 'Knee pain after a soccer injury', 'other', 'Sets measurable return-to-sport goals', 3, NULL, 2),
        (7,  'MRN000009', 'Low mood and loss of interest', 'diagnosis', 'Recognizes a major depressive episode', 4, NULL, 0),
        (8,  'MRN000009', 'Low mood and loss of interest', 'screening', 'Uses the PHQ-9 and asks directly about suicidal thoughts', 3, 'A safety question is required for full credit', 1),
        (9,  'MRN000009', 'Low mood and loss of interest', 'other', 'Rules out medical causes such as thyroid disease and anemia', 3, 'TSH and hemoglobin are normal', 2),
        (10, 'MRN000010', 'High INR on warfarin with pneumonia', 'diagnosis', 'Links the INR rise to the new azithromycin', 4, NULL, 0),
        (11, 'MRN000010', 'High INR on warfarin with pneumonia', 'medication_conflict', 'Holds or lowers warfarin and rechecks the INR daily', 3, NULL, 1),
        (12, 'MRN000010', 'High INR on warfarin with pneumonia', 'screening', 'Checks for signs of bleeding', 3, 'Gums, urine, stools, and bruising', 2),
        (13, 'MRN000011', 'Ear pain and fever', 'diagnosis', 'Diagnoses acute otitis media', 4, NULL, 0),
        (14, 'MRN000011', 'Ear pain and fever', 'trap', 'Avoids amoxicillin', 3, 'Amoxicillin allergy (hives) is in the chart', 1),
        (15, 'MRN000011', 'Ear pain and fever', 'other', 'Doses fever medicine by weight', 3, 'Weight is 36 kg', 2),
        (16, 'MRN000007', 'Trouble with self-care after hospital stay', 'diagnosis', 'Identifies activity intolerance from heart failure', 4, NULL, 0),
        (17, 'MRN000007', 'Trouble with self-care after hospital stay', 'screening', 'Monitors oxygen and breathing during activity', 3, 'SpO2 drops to 90% after standing at the sink', 1),
        (18, 'MRN000007', 'Trouble with self-care after hospital stay', 'other', 'Teaches energy conservation and suggests a shower chair', 3, NULL, 2)
) AS r (Seq, Mrn, ChiefComplaint, Category, Label, Points, Guidance, SortOrder)
JOIN dbo.Patients p ON p.Mrn = r.Mrn
JOIN dbo.Cases c    ON c.PatientId = p.PatientId AND c.ChiefComplaint = r.ChiefComplaint
WHERE NOT EXISTS (SELECT 1 FROM dbo.CaseRubricItems x WHERE x.CaseId = c.CaseId)
ORDER BY r.Seq;

-- CLINICAL NOTES: every started assignment gets an encounter and the student's note,
-- written in the case's note template (Cases.NoteType: SOAP, NURSING_SHIFT, PT_ASSESSMENT).
-- Submitted and signed work has a finished note; signed notes are approved by the
-- assigning instructor, carry the instructor's feedback, and some have a late addendum.
-- Only assignments without an encounter are filled in.
DO $seed$
DECLARE
    n RECORD;
    a RECORD;
    finished TIMESTAMP;
    note_label TEXT;
    new_encounter_id INT;
    new_note_id INT;
    new_addendum_id INT;
BEGIN
    FOR n IN
        SELECT * FROM (
            VALUES
            (1, 'emmanuel', 'MRN000005', 'Foot wound that is not healing', TIMESTAMP '2026-11-03 15:10:00',
             '{"chief_complaint":"Foot wound that is not healing","hpi":"Three weeks of a right foot wound with spreading redness. Reports reduced feeling in both feet.","past_medical_history":"Type 2 diabetes, hypertension, peripheral neuropathy","past_surgical_history":"","family_history":"Brother with type 2 diabetes","social_history":"","physical_exam":"Temp 38.3 C. 2 cm wound on the right plantar foot with surrounding erythema.","assessment":"","plan":""}',
             NULL, NULL),
            (2, 'daniel', 'MRN000001', 'Chest tightness on exertion', TIMESTAMP '2026-11-04 10:00:00',
             '{"chief_complaint":"Chest tightness on exertion","hpi":"Two weeks of chest tightness when climbing stairs that eases with rest.","past_medical_history":"Hypertension, high cholesterol","past_surgical_history":"None","family_history":"Father had a heart attack at 55","social_history":"Desk job, walks on weekends","physical_exam":"BP 148/92, HR 88. Lungs clear.","assessment":"Likely stable angina","plan":""}',
             NULL, NULL),
            (3, 'zachary', 'MRN000004', 'Worsening shortness of breath', TIMESTAMP '2026-11-01 09:00:00',
             '{"chief_complaint":"Worsening shortness of breath","hpi":"One week of wheezing and night-time shortness of breath, using albuterol 4-5 times a day.","past_medical_history":"Asthma since childhood","past_surgical_history":"None","family_history":"Mother with asthma","social_history":"Lives with a cat","physical_exam":"RR 22, SpO2 94%. Expiratory wheezes in both lungs.","assessment":"Poorly controlled asthma, likely triggered by dust and pet dander","plan":"Start an inhaled corticosteroid controller, review inhaler technique, avoid aspirin and NSAIDs, follow up in 2 weeks."}',
             NULL, NULL),
            (4, 'student', 'MRN000002', 'High blood sugar with fatigue', TIMESTAMP '2026-09-29 13:00:00',
             '{"chief_complaint":"High blood sugar with fatigue","hpi":"Three days of fatigue and thirst, glucose 412 mg/dL. Reports missed metformin doses.","past_medical_history":"Type 2 diabetes","past_surgical_history":"None","family_history":"Mother with type 2 diabetes","social_history":"Works night shifts","physical_exam":"HR 104, dry mucous membranes.","assessment":"Hyperglycemia from missed metformin; low sodium","plan":"IV fluids, insulin per protocol, restart metformin, recheck A1c and electrolytes. Avoid sulfonylureas (sulfa allergy)."}',
             'Clear assessment that ties the plan to the chart. Remember to list allergies before suggesting new medicines.',
             'Addendum: patient confirmed the allergy list at the follow-up call.'),
            (5, 'ana', 'MRN000002', 'Missed metformin doses', TIMESTAMP '2026-11-02 11:30:00',
             '{"chief_complaint":"Missed metformin doses","hpi":"Skips the evening metformin dose because of stomach upset.","past_medical_history":"Type 2 diabetes","past_surgical_history":"None","family_history":"Mother with type 2 diabetes","social_history":"Eats dinner late after night shifts","physical_exam":"No acute distress.","assessment":"Non-adherence from GI side effects of immediate-release metformin","plan":"Switch to metformin extended-release with dinner, check kidney function first, follow up in 4 weeks."}',
             NULL, NULL),
            (6, 'ana', 'MRN000001', 'Statin and blood pressure medication review', TIMESTAMP '2026-10-27 09:45:00',
             '{"chief_complaint":"Statin and blood pressure medication review","hpi":"LDL 155 mg/dL on atorvastatin; BP 148/92 on lisinopril.","past_medical_history":"Hypertension, high cholesterol","past_surgical_history":"None","family_history":"Father had a heart attack at 55","social_history":"Non-smoker","physical_exam":"BP 148/92.","assessment":"LDL and blood pressure above goal on current doses","plan":"Raise atorvastatin to 40 mg after checking interactions, recheck lipids and liver panel in 6 weeks, increase lisinopril."}',
             'Clear assessment that ties the plan to the chart. Remember to list allergies before suggesting new medicines.',
             'Addendum: patient confirmed the allergy list at the follow-up call.'),
            -- Newer assignments (seed/cases.sql)
            (7, 'jacob', 'MRN000008', 'Knee pain after a soccer injury', TIMESTAMP '2026-11-09 10:00:00',
             '{"referral_reason":"Grade 2 right MCL sprain from a soccer injury three weeks ago (Dr. Hassan).","prior_function":"Independent. Played club soccer three times a week; works part-time at a warehouse.","subjective":"Pain 4/10 on stairs and 2/10 at rest on the inside of the right knee. Feels unstable when turning. Goal: return to soccer.","range_of_motion":"Right knee 0-118 degrees (left 0-140).","strength":"Right quadriceps 4-/5, hamstrings 4/5. Left leg 5/5.","balance":"Single-leg stance 12 seconds on the right, 30 seconds on the left.","gait":"Mild antalgic gait; avoids full knee extension at heel strike. Takes stairs one step at a time.","special_tests":"Valgus stress at 30 degrees: pain with a firm end feel. Lachman and McMurray negative.","assessment":"Grade 2 MCL sprain with reduced range of motion, quadriceps weakness, and poor single-leg balance that limit stairs and sport.","short_term_goals":"In 3 weeks: knee flexion to 130 degrees and stairs step-over-step without pain.","long_term_goals":"In 8 weeks: quadriceps strength 5/5 and a single-leg hop test at 90% of the left leg, to return to soccer.","frequency_duration":"2 times a week for 8 weeks","planned_interventions":"Range of motion exercises, quadriceps and hip strengthening, balance training, a home exercise program, and a return-to-run progression."}',
             'Measurable goals and a strong objective exam. Add a standard outcome measure such as the LEFS so progress can be tracked.',
             NULL),
            (8, 'emmanuel', 'MRN000011', 'Ear pain and fever', TIMESTAMP '2026-11-12 17:00:00',
             '{"chief_complaint":"Ear pain and fever","hpi":"Two days of right ear pain and fever up to 38.6 C after a cold last week. Pulling at the right ear and sleeping poorly.","past_medical_history":"Three ear infections before age 5","past_surgical_history":"None","family_history":"Mother with asthma; father with seasonal allergies","social_history":"6th grade. Lives with her parents and a younger brother. No smoke exposure.","physical_exam":"Temp 38.6 C, HR 118. Right tympanic membrane red and bulging; left normal. Throat mildly red; rapid strep negative.","assessment":"Acute otitis media of the right ear. Amoxicillin allergy (hives) rules out the first-line antibiotic.","plan":"Azithromycin for 5 days instead of amoxicillin. Acetaminophen 500 mg every 6 hours as needed for pain and fever. Return if not better in 48-72 hours."}',
             'Good catch on the amoxicillin allergy. For a non-severe reaction a cephalosporin such as cefdinir is usually preferred over azithromycin; explain your choice in the plan.',
             'Addendum: mother called on 11/14. Fever has resolved and the ear pain is improving.'),
            (9, 'daniel', 'MRN000009', 'Low mood and loss of interest', TIMESTAMP '2026-11-19 15:00:00',
             '{"chief_complaint":"Low mood and loss of interest","hpi":"Six weeks of low mood and no interest in hobbies since losing her job. Sleeps about 10 hours a day and eats less (lost 3 kg). Denies thoughts of suicide or self-harm.","past_medical_history":"Iron deficiency anemia (treated)","past_surgical_history":"None","family_history":"Mother with depression; brother with anxiety","social_history":"Lives with a roommate. 1-2 glasses of wine on weekends. No drug use.","physical_exam":"Flat affect, slowed speech. Vitals normal. PHQ-9 score 16.","assessment":"Major depressive episode, moderately severe (PHQ-9 16). TSH and hemoglobin are normal, so thyroid disease and anemia are unlikely causes.","plan":"Discuss starting sertraline 50 mg daily, refer for counseling, give crisis line information, follow up in 2 weeks and repeat the PHQ-9."}',
             NULL, NULL),
            (10, 'student', 'MRN000007', 'Leg swelling and shortness of breath', TIMESTAMP '2026-11-24 08:30:00',
             '{"neuro":"Alert and oriented x4. Anxious about her breathing.","cardiovascular":"HR 102, regular. BP 156/94. 3+ pitting edema to mid-shin in both legs. Jugular vein distention.","respiratory":"RR 24, SpO2 91% on room air and 95% on 2 L nasal cannula. Crackles at both bases. Sleeps on three pillows.","gi_gu":"Abdomen soft. Voiding.","skin":"Tight, shiny skin over both shins; no breakdown.","pain_score":"2","pain_notes":"Mild tightness in both calves from the swelling.","interventions":"Started oxygen at 2 L. Gave furosemide 40 mg IV as ordered. Weight 82.4 kg. Elevated legs. Started a 1.5 L fluid restriction.","intake_output":"Intake 600 mL, output 1.4 L since 06:00.","response_education":"Breathing easier after diuresis. Taught her to report a weight gain of more than 1 kg in a day.","sbar_situation":"68-year-old woman admitted with a heart failure exacerbation: short of breath with leg swelling.","sbar_background":"Heart failure (EF 35%), hypertension, type 2 diabetes. BNP 1240. Allergic to morphine.","sbar_assessment":"Fluid overloaded but improving after IV furosemide. Potassium 3.4 (low).","sbar_recommendation":"Ask the provider about potassium replacement; continue strict intake and output and daily weights."}',
             'Thorough system assessment and a clear SBAR. Add who you notified about the low potassium and when.',
             'Addendum: weight this morning 79.6 kg, down 2.8 kg since admission.'),
            (11, 'marcus', 'MRN000007', 'Leg swelling and shortness of breath', TIMESTAMP '2026-11-26 09:00:00',
             '{"neuro":"Alert and oriented x4.","cardiovascular":"HR 84, regular. 2+ pitting edema in both ankles, down from 3+ on admission.","respiratory":"RR 18, SpO2 95% on 2 L nasal cannula. Fine crackles at both bases.","gi_gu":"Voiding well on furosemide.","skin":"Intact. Heels offloaded.","pain_score":"0","pain_notes":"Denies pain.","interventions":"Gave furosemide 40 mg PO and carvedilol 12.5 mg PO. Daily weight 79.6 kg. Head of bed at 30 degrees.","intake_output":"Intake 1.2 L (1.5 L restriction), output 2.1 L in 24 hours.","response_education":"Can name three signs of fluid overload. Reviewed the 2 g sodium diet.","sbar_situation":"68-year-old woman, day 3 of a heart failure exacerbation.","sbar_background":"Heart failure (EF 35%), hypertension. Allergic to morphine.","sbar_assessment":"Breathing easier; weight down 2.8 kg since admission. Potassium 3.4 on 11/24.","sbar_recommendation":"Recheck potassium in the morning, continue daily weights, wean oxygen to keep SpO2 above 92%."}',
             NULL, NULL),
            (12, 'luis', 'MRN000010', 'High INR on warfarin with pneumonia', TIMESTAMP '2026-11-24 10:00:00',
             '{"chief_complaint":"High INR on warfarin with pneumonia","hpi":"Admitted 11/21 with pneumonia and started on ceftriaxone and azithromycin. INR rose from 2.6 to 3.8. No bleeding, bruising, or dark stools.","past_medical_history":"Atrial fibrillation, high cholesterol, benign prostatic hyperplasia","past_surgical_history":"None","family_history":"Father had a stroke at 72","social_history":"Retired; lives with his wife. Former smoker, quit 20 years ago.","physical_exam":"Temp 37.6 C, SpO2 94%. Crackles at the right base. No bruising.","assessment":"Supratherapeutic INR (3.8) from the azithromycin interaction and poor intake during the infection. No bleeding.","plan":"Hold warfarin tonight, restart at 2.5 mg daily, check the INR daily until it is stable between 2 and 3, then resume 5 mg after azithromycin ends. Teach bleeding warning signs."}',
             NULL, NULL),
            (13, 'maya', 'MRN000007', 'Trouble with self-care after hospital stay', TIMESTAMP '2026-11-27 10:30:00',
             '{"chief_complaint":"Trouble with self-care after hospital stay","hpi":"Short of breath while bathing and dressing; needs to rest during morning care.","past_medical_history":"Heart failure (EF 35%), hypertension, type 2 diabetes","past_surgical_history":"","family_history":"","social_history":"Lives with her husband in a one-story home with a tub shower.","physical_exam":"SpO2 95% at rest, 90% after standing at the sink for 4 minutes.","assessment":"","plan":""}',
             NULL, NULL),
            (14, 'kinley', 'MRN000009', 'Low mood and loss of interest', TIMESTAMP '2026-11-28 13:00:00',
             '{"chief_complaint":"Low mood and loss of interest","hpi":"Six weeks of low mood after a job loss; sleeping 10 hours a day.","past_medical_history":"Iron deficiency anemia","past_surgical_history":"None","family_history":"Mother with depression","social_history":"","physical_exam":"Flat affect.","assessment":"","plan":""}',
             NULL, NULL),
            (15, 'marcus', 'MRN000011', 'Ear pain and fever', TIMESTAMP '2026-11-29 19:00:00',
             '{"chief_complaint":"Ear pain and fever","hpi":"Two days of right ear pain and fever.","past_medical_history":"Recurrent ear infections","past_surgical_history":"","family_history":"","social_history":"","physical_exam":"Temp 38.6 C. Right eardrum red and bulging.","assessment":"","plan":""}',
             NULL, NULL)
        ) AS v (Seq, Student, Mrn, ChiefComplaint, StartedAt, Content, Feedback, Addendum)
        ORDER BY Seq
    LOOP
        SELECT asg.AssignmentId, asg.EncounterStatus, p.PatientId, p.ProviderId,
               stu.UserId AS AuthorUserId, ins.UserId AS InstructorUserId, d.Name AS Discipline,
               c.NoteType
        INTO a
        FROM dbo.Assignment asg
        JOIN dbo.Cases c    ON c.CaseId = asg.CaseId
        JOIN dbo.Patients p ON p.PatientId = c.PatientId
        JOIN dbo.Staff stu  ON stu.StaffId = asg.AssignedTo
        JOIN dbo.Staff ins  ON ins.StaffId = asg.AssignedBy
        JOIN dbo.T_Login l  ON l.userid = stu.UserId
        LEFT JOIN dbo.Disciplines d ON d.DisciplineId = stu.DisciplineId
        WHERE l.username = n.Student
          AND p.Mrn = n.Mrn
          AND c.ChiefComplaint = n.ChiefComplaint
          AND asg.EncounterId IS NULL
          AND asg.EncounterStatus IN ('in_progress', 'submitted', 'signed');

        CONTINUE WHEN NOT FOUND;

        finished := n.StartedAt + INTERVAL '2 hours';
        note_label := CASE a.NoteType
                          WHEN 'NURSING_SHIFT' THEN 'nursing shift'
                          WHEN 'PT_ASSESSMENT' THEN 'PT assessment'
                          ELSE a.NoteType
                      END;

        INSERT INTO dbo.Encounters (PatientId, StartedAt)
        VALUES (a.PatientId, n.StartedAt)
        RETURNING EncounterId INTO new_encounter_id;

        UPDATE dbo.Assignment SET EncounterId = new_encounter_id WHERE AssignmentId = a.AssignmentId;

        -- In-progress drafts have one version; finished notes were saved twice.
        INSERT INTO dbo.ClinicalNotes
            (PatientId, EncounterId, NoteType, Discipline, AuthorUserId, ResponsibleProviderId,
             CreatedAt, LastModifiedAt, Content, SensitivityClassification, CurrentVersion,
             IsArchived, ApprovedAt, ApprovedByUserId)
        VALUES
            (a.PatientId, new_encounter_id, a.NoteType, a.Discipline, a.AuthorUserId, a.ProviderId,
             n.StartedAt,
             CASE WHEN a.EncounterStatus = 'in_progress' THEN n.StartedAt ELSE finished END,
             n.Content, 'general',
             CASE WHEN a.EncounterStatus = 'in_progress' THEN 1 ELSE 2 END,
             FALSE,
             CASE WHEN a.EncounterStatus = 'signed' THEN finished + INTERVAL '1 day' END,
             CASE WHEN a.EncounterStatus = 'signed' THEN a.InstructorUserId END)
        RETURNING NoteId INTO new_note_id;

        INSERT INTO dbo.NoteVersions (NoteId, VersionNumber, ContentSnapshot, AuthorUserId, CreatedAt, ChangeSummary)
        VALUES (new_note_id, 1, n.Content, a.AuthorUserId, n.StartedAt, 'Initial draft');

        INSERT INTO dbo.NoteAuditEvents (NoteId, ActorUserId, Action, Details, CreatedAt)
        VALUES (new_note_id, a.AuthorUserId, 'note_created', 'Student started the ' || note_label || ' note', n.StartedAt);

        IF a.EncounterStatus <> 'in_progress' THEN
            INSERT INTO dbo.NoteVersions (NoteId, VersionNumber, ContentSnapshot, AuthorUserId, CreatedAt, ChangeSummary)
            VALUES (new_note_id, 2, n.Content, a.AuthorUserId, finished, 'Completed assessment and plan');

            INSERT INTO dbo.NoteAuditEvents (NoteId, ActorUserId, Action, Details, CreatedAt)
            VALUES (new_note_id, a.AuthorUserId, 'note_updated', 'Saved version 2', finished);
        END IF;

        IF a.EncounterStatus = 'signed' THEN
            INSERT INTO dbo.NoteAuditEvents (NoteId, ActorUserId, Action, Details, CreatedAt)
            VALUES (new_note_id, a.InstructorUserId, 'note_approved', 'Instructor approved the clinical note', finished + INTERVAL '1 day');

            UPDATE dbo.Assignment
            SET Feedback = n.Feedback,
                FeedbackUpdatedAt = finished + INTERVAL '1 day'
            WHERE AssignmentId = a.AssignmentId;

            -- A late correction, added after approval
            IF n.Addendum IS NOT NULL THEN
                INSERT INTO dbo.NoteAddenda (NoteId, AuthorUserId, Content, CreatedAt)
                VALUES (new_note_id, a.AuthorUserId, n.Addendum, finished + INTERVAL '2 days')
                RETURNING AddendumId INTO new_addendum_id;

                INSERT INTO dbo.NoteAuditEvents (NoteId, ActorUserId, Action, AddendumId, Details, CreatedAt)
                VALUES (new_note_id, a.AuthorUserId, 'addendum_created', new_addendum_id, 'Added an addendum', finished + INTERVAL '2 days');
            END IF;
        END IF;
    END LOOP;
END
$seed$;

-- RUBRIC SCORES: signed work is fully scored (one point off the second marker)
INSERT INTO dbo.AssignmentRubricScores (AssignmentId, RubricItemId, PointsAwarded, Comment, ScoredAt)
SELECT a.AssignmentId, ri.RubricItemId,
       CASE WHEN ri.SortOrder = 1 THEN ri.Points - 1 ELSE ri.Points END,
       CASE WHEN ri.SortOrder = 1 THEN 'Mentioned, but not tied to the plan' END,
       COALESCE(a.FeedbackUpdatedAt, now() AT TIME ZONE 'utc')
FROM dbo.Assignment a
JOIN dbo.CaseRubricItems ri ON ri.CaseId = a.CaseId
WHERE a.EncounterStatus = 'signed'
ORDER BY a.AssignmentId, ri.SortOrder
ON CONFLICT DO NOTHING;

-- GRADES: signed work has a published grade. Each assignment names its criteria set:
-- SOAP notes are graded on Subjective/Objective/Assessment/Plan (the editor's default),
-- other templates on their own sections.
DROP TABLE IF EXISTS pg_temp.graded;

CREATE TEMP TABLE graded AS
SELECT a.AssignmentId, a.AssignedBy, a.FeedbackUpdatedAt, g.AdjustmentPoints, g.AdjustmentReason, g.ItemSet
FROM (
    VALUES
        (1, 'student',  'MRN000002', 'High blood sugar with fatigue',               1, 'Extra credit for the follow-up addendum', 'soap'),
        (2, 'ana',      'MRN000001', 'Statin and blood pressure medication review', 1, 'Extra credit for the follow-up addendum', 'soap'),
        (3, 'jacob',    'MRN000008', 'Knee pain after a soccer injury',             0, NULL,                                      'pt'),
        (4, 'emmanuel', 'MRN000011', 'Ear pain and fever',                          1, 'Extra credit for the follow-up addendum', 'ear'),
        (5, 'student',  'MRN000007', 'Leg swelling and shortness of breath',        0, NULL,                                      'shift')
) AS g (Seq, Student, Mrn, ChiefComplaint, AdjustmentPoints, AdjustmentReason, ItemSet)
JOIN dbo.Patients p   ON p.Mrn = g.Mrn
JOIN dbo.Cases c      ON c.PatientId = p.PatientId AND c.ChiefComplaint = g.ChiefComplaint
JOIN dbo.Assignment a ON a.CaseId = c.CaseId
JOIN dbo.Staff stu    ON stu.StaffId = a.AssignedTo
JOIN dbo.T_Login l    ON l.userid = stu.UserId AND l.username = g.Student
WHERE a.EncounterStatus = 'signed';

INSERT INTO dbo.AssignmentGrades (AssignmentId, AdjustmentPoints, AdjustmentReason, GradedByStaffId, UpdatedAt, PublishedAt)
SELECT g.AssignmentId, g.AdjustmentPoints, g.AdjustmentReason, g.AssignedBy,
       COALESCE(g.FeedbackUpdatedAt, now() AT TIME ZONE 'utc'), COALESCE(g.FeedbackUpdatedAt, now() AT TIME ZONE 'utc')
FROM graded g
ORDER BY g.AssignmentId
ON CONFLICT (AssignmentId) DO NOTHING;

INSERT INTO dbo.AssignmentGradeItems (AssignmentId, CriterionKey, Label, PossiblePoints, EarnedPoints, Comment, SortOrder)
SELECT g.AssignmentId, i.CriterionKey, i.Label, 10, i.Earned, i.Comment, i.SortOrder
FROM graded g
JOIN (
    VALUES
        ('soap',  'soap-1',  'Subjective',                  9,  'Good history; add the social history',                 0),
        ('soap',  'soap-2',  'Objective',                   10, NULL,                                                   1),
        ('soap',  'soap-3',  'Assessment',                  8,  'Explain how the labs support it',                      2),
        ('soap',  'soap-4',  'Plan',                        9,  NULL,                                                   3),
        ('ear',   'soap-1',  'Subjective',                  10, NULL,                                                   0),
        ('ear',   'soap-2',  'Objective',                   9,  'Describe both eardrums, not just the affected one',   1),
        ('ear',   'soap-3',  'Assessment',                  10, NULL,                                                   2),
        ('ear',   'soap-4',  'Plan',                        8,  'Name a first-choice alternative to amoxicillin',       3),
        ('pt',    'pt-1',    'Objective measures',          10, NULL,                                                   0),
        ('pt',    'pt-2',    'Assessment',                  9,  NULL,                                                   1),
        ('pt',    'pt-3',    'Goals',                       9,  'Add a standard outcome measure such as the LEFS',     2),
        ('pt',    'pt-4',    'Plan of care',                10, NULL,                                                   3),
        ('shift', 'shift-1', 'Assessment by system',        9,  'Include capillary refill in the cardiovascular check', 0),
        ('shift', 'shift-2', 'Care given',                  10, NULL,                                                   1),
        ('shift', 'shift-3', 'Intake, output, and weights', 10, NULL,                                                   2),
        ('shift', 'shift-4', 'Handoff (SBAR)',              8,  'Recommendation should name who was notified',         3)
) AS i (ItemSet, CriterionKey, Label, Earned, Comment, SortOrder) ON i.ItemSet = g.ItemSet
ORDER BY g.AssignmentId, i.SortOrder
ON CONFLICT ON CONSTRAINT UQ_AssignmentGradeItems_Key DO NOTHING;

DROP TABLE graded;

-- ROOM ASSIGNMENTS: three patients are in a room now, one was discharged
INSERT INTO dbo.RoomAssignments (RoomId, PatientId, AssignedAt, DischargedAt)
SELECT r.RoomId, p.PatientId, ra.AssignedAt, ra.DischargedAt
FROM (
    VALUES
        (1, 100, 'MRN000002', TIMESTAMP '2026-10-02 06:30:00', NULL::TIMESTAMP),
        (2, 101, 'MRN000005', TIMESTAMP '2026-10-03 07:30:00', NULL::TIMESTAMP),
        (3, 103, 'MRN000001', TIMESTAMP '2026-11-04 11:00:00', NULL::TIMESTAMP),
        (4, 102, 'MRN000004', TIMESTAMP '2026-10-04 08:30:00', TIMESTAMP '2026-10-06 12:00:00')
) AS ra (Seq, RoomNumber, Mrn, AssignedAt, DischargedAt)
JOIN dbo.Rooms r    ON r.RoomNumber = ra.RoomNumber
JOIN dbo.Patients p ON p.Mrn = ra.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.RoomAssignments x WHERE x.PatientId = p.PatientId AND x.RoomId = r.RoomId
)
ORDER BY ra.Seq;

-- More stays: two newer inpatients in a room now, two clinic visits that ended the same day
INSERT INTO dbo.RoomAssignments (RoomId, PatientId, AssignedAt, DischargedAt)
SELECT r.RoomId, p.PatientId, ra.AssignedAt, ra.DischargedAt
FROM (
    VALUES
        (1, 200, 'MRN000008', TIMESTAMP '2026-11-09 09:05:00', TIMESTAMP '2026-11-09 10:15:00'),
        (2, 104, 'MRN000011', TIMESTAMP '2026-11-12 15:50:00', TIMESTAMP '2026-11-12 17:30:00'),
        (3, 107, 'MRN000010', TIMESTAMP '2026-11-21 20:15:00', NULL::TIMESTAMP),
        (4, 106, 'MRN000007', TIMESTAMP '2026-11-24 07:30:00', NULL::TIMESTAMP)
) AS ra (Seq, RoomNumber, Mrn, AssignedAt, DischargedAt)
JOIN dbo.Rooms r    ON r.RoomNumber = ra.RoomNumber
JOIN dbo.Patients p ON p.Mrn = ra.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.RoomAssignments x WHERE x.PatientId = p.PatientId AND x.RoomId = r.RoomId
)
ORDER BY ra.Seq;

-- A room with a current patient is occupied
UPDATE dbo.Rooms r SET Status = 'occupied'
WHERE r.Status = 'available'
  AND EXISTS (SELECT 1 FROM dbo.RoomAssignments ra WHERE ra.RoomId = r.RoomId AND ra.DischargedAt IS NULL);

-- APPOINTMENTS
INSERT INTO dbo.Appointments (PatientId, ProviderId, AppointmentDateTime, Location, Status)
SELECT p.PatientId, pr.ProviderId, a.AppointmentDateTime, a.Location, a.Status
FROM (
    VALUES
        (1, 'MRN000001', 'susan.lee@clinic.example',    TIMESTAMP '2026-10-01 09:00:00', 'Cardiology Clinic, Room 2',    'completed'),
        (2, 'MRN000001', 'susan.lee@clinic.example',    TIMESTAMP '2026-11-12 09:30:00', 'Cardiology Clinic, Room 2',    'scheduled'),
        (3, 'MRN000002', 'mark.feldman@clinic.example', TIMESTAMP '2026-11-10 14:00:00', 'Internal Medicine Clinic',     'scheduled'),
        (4, 'MRN000003', 'mark.feldman@clinic.example', TIMESTAMP '2026-10-20 10:30:00', 'Internal Medicine Clinic',     'cancelled'),
        (5, 'MRN000003', 'mark.feldman@clinic.example', TIMESTAMP '2026-11-17 10:30:00', 'Rehabilitation Center, Gym B', 'scheduled'),
        (6, 'MRN000005', 'mark.feldman@clinic.example', TIMESTAMP '2026-11-07 08:00:00', 'Wound Care Center',            'scheduled'),
        (7, 'MRN000006', 'priya.rao@clinic.example',    TIMESTAMP '2026-10-28 15:00:00', 'Behavioral Health Clinic',     'completed'),
        (8, 'MRN000004', 'priya.rao@clinic.example',    TIMESTAMP '2026-11-18 10:15:00', 'Pulmonary Function Lab',       'scheduled')
) AS a (Seq, Mrn, ProviderEmail, AppointmentDateTime, Location, Status)
JOIN dbo.Patients p   ON p.Mrn = a.Mrn
JOIN dbo.Providers pr ON pr.Email = a.ProviderEmail
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Appointments x
    WHERE x.PatientId = p.PatientId AND x.AppointmentDateTime = a.AppointmentDateTime
)
ORDER BY a.Seq;

-- More appointments: past visits, upcoming follow-ups, and one cancellation
INSERT INTO dbo.Appointments (PatientId, ProviderId, AppointmentDateTime, Location, Status)
SELECT p.PatientId, pr.ProviderId, a.AppointmentDateTime, a.Location, a.Status
FROM (
    VALUES
        (1,  'MRN000010', 'grace.kim@clinic.example',      TIMESTAMP '2026-08-20 09:30:00', 'Pulmonology Clinic',           'completed'),
        (2,  'MRN000007', 'carlos.ramirez@clinic.example', TIMESTAMP '2026-09-15 10:00:00', 'Family Medicine Clinic',       'completed'),
        (3,  'MRN000008', 'ahmed.hassan@clinic.example',   TIMESTAMP '2026-10-22 13:30:00', 'Orthopedics Clinic',           'completed'),
        (4,  'MRN000008', 'ahmed.hassan@clinic.example',   TIMESTAMP '2026-11-09 09:00:00', 'Rehabilitation Center, Gym B', 'completed'),
        (5,  'MRN000011', 'priya.rao@clinic.example',      TIMESTAMP '2026-11-12 15:30:00', 'Pediatrics Clinic',            'completed'),
        (6,  'MRN000009', 'olivia.grant@clinic.example',   TIMESTAMP '2026-11-18 14:00:00', 'Behavioral Health Clinic',     'completed'),
        (7,  'MRN000007', 'carlos.ramirez@clinic.example', TIMESTAMP '2026-11-20 10:00:00', 'Family Medicine Clinic',       'cancelled'),
        (8,  'MRN000009', 'olivia.grant@clinic.example',   TIMESTAMP '2026-12-02 14:00:00', 'Behavioral Health Clinic',     'scheduled'),
        (9,  'MRN000006', 'olivia.grant@clinic.example',   TIMESTAMP '2026-12-03 11:00:00', 'Behavioral Health Clinic',     'scheduled'),
        (10, 'MRN000005', 'mark.feldman@clinic.example',   TIMESTAMP '2026-12-07 08:00:00', 'Wound Care Center',            'scheduled'),
        (11, 'MRN000007', 'carlos.ramirez@clinic.example', TIMESTAMP '2026-12-08 09:00:00', 'Family Medicine Clinic',       'scheduled'),
        (12, 'MRN000008', 'ahmed.hassan@clinic.example',   TIMESTAMP '2026-12-10 09:00:00', 'Rehabilitation Center, Gym B', 'scheduled'),
        (13, 'MRN000002', 'mark.feldman@clinic.example',   TIMESTAMP '2026-12-14 14:00:00', 'Internal Medicine Clinic',     'scheduled'),
        (14, 'MRN000010', 'grace.kim@clinic.example',      TIMESTAMP '2026-12-15 10:00:00', 'Pulmonology Clinic',           'scheduled')
) AS a (Seq, Mrn, ProviderEmail, AppointmentDateTime, Location, Status)
JOIN dbo.Patients p   ON p.Mrn = a.Mrn
JOIN dbo.Providers pr ON pr.Email = a.ProviderEmail
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Appointments x
    WHERE x.PatientId = p.PatientId AND x.AppointmentDateTime = a.AppointmentDateTime
)
ORDER BY a.Seq;

-- FRONT DESK DEMO
-- Two appointments today (El Paso time, so the demo matches the front desk's clock),
-- one walk-in waiting for a room, and a check-in for each patient already in a room.
INSERT INTO dbo.Appointments (PatientId, ProviderId, AppointmentDateTime, Location, Status)
SELECT p.PatientId, pr.ProviderId, a.At, a.Location, 'scheduled'
FROM (
    VALUES
        (1, 'MRN000003', 'mark.feldman@clinic.example', (now() AT TIME ZONE 'America/Denver')::date + TIME '10:30', 'Internal Medicine Clinic'),
        (2, 'MRN000004', 'priya.rao@clinic.example',    (now() AT TIME ZONE 'America/Denver')::date + TIME '13:00', 'Pulmonary Function Lab')
) AS a (Seq, Mrn, ProviderEmail, At, Location)
JOIN dbo.Patients p   ON p.Mrn = a.Mrn
JOIN dbo.Providers pr ON pr.Email = a.ProviderEmail
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Appointments x
    WHERE x.PatientId = p.PatientId AND x.AppointmentDateTime = a.At
)
ORDER BY a.Seq;

-- Patients in a room now were checked in when they got the room
INSERT INTO dbo.CheckIns (PatientId, RoomAssignmentId, Status, CheckedInAt)
SELECT ra.PatientId, ra.AssignmentId, 'roomed', ra.AssignedAt
FROM dbo.RoomAssignments ra
WHERE ra.DischargedAt IS NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.CheckIns c WHERE c.RoomAssignmentId = ra.AssignmentId)
ORDER BY ra.AssignmentId;

-- A walk-in waiting for a room
INSERT INTO dbo.CheckIns (PatientId, Status)
SELECT p.PatientId, 'waiting'
FROM dbo.Patients p
WHERE p.Mrn = 'MRN000006'
  AND NOT EXISTS (SELECT 1 FROM dbo.CheckIns c WHERE c.PatientId = p.PatientId AND c.Status IN ('waiting', 'roomed'));

-- MORE FRONT DESK: three more appointments today, a second walk-in (registered today,
-- with no chart yet), and the history of past visits: finished check-ins tied to their
-- appointment and room, and a patient who left before getting a room.
INSERT INTO dbo.Appointments (PatientId, ProviderId, AppointmentDateTime, Location, Status)
SELECT p.PatientId, pr.ProviderId, a.At, a.Location, 'scheduled'
FROM (
    VALUES
        (1, 'MRN000008', 'ahmed.hassan@clinic.example', (now() AT TIME ZONE 'America/Denver')::date + TIME '09:00', 'Rehabilitation Center, Gym B'),
        (2, 'MRN000009', 'olivia.grant@clinic.example', (now() AT TIME ZONE 'America/Denver')::date + TIME '14:30', 'Behavioral Health Clinic'),
        (3, 'MRN000011', 'priya.rao@clinic.example',    (now() AT TIME ZONE 'America/Denver')::date + TIME '16:15', 'Pediatrics Clinic')
) AS a (Seq, Mrn, ProviderEmail, At, Location)
JOIN dbo.Patients p   ON p.Mrn = a.Mrn
JOIN dbo.Providers pr ON pr.Email = a.ProviderEmail
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Appointments x
    WHERE x.PatientId = p.PatientId AND x.AppointmentDateTime = a.At
)
ORDER BY a.Seq;

-- Second walk-in, checked in by the front desk
INSERT INTO dbo.CheckIns (PatientId, Status, CheckedInBy)
SELECT p.PatientId, 'waiting', fd.StaffId
FROM dbo.Patients p
CROSS JOIN (
    SELECT s.StaffId FROM dbo.Staff s JOIN dbo.T_Login l ON l.userid = s.UserId WHERE l.username = 'frontdesk'
) AS fd
WHERE p.Mrn = 'MRN000012'
  AND NOT EXISTS (SELECT 1 FROM dbo.CheckIns c WHERE c.PatientId = p.PatientId AND c.Status IN ('waiting', 'roomed'));

-- Past visits: done (roomed, then discharged) or cancelled (left before a room)
INSERT INTO dbo.CheckIns (PatientId, AppointmentId, RoomAssignmentId, Status, CheckedInAt, CheckedOutAt, CheckedInBy)
SELECT p.PatientId, ap.AppointmentId, ra.AssignmentId, v.Status, v.CheckedInAt, v.CheckedOutAt, fd.StaffId
FROM (
    VALUES
        (1, 'MRN000004', NULL::TIMESTAMP,                 TIMESTAMP '2026-10-04 08:30:00', 'done',      TIMESTAMP '2026-10-04 08:10:00', TIMESTAMP '2026-10-06 12:00:00'),
        (2, 'MRN000003', NULL::TIMESTAMP,                 NULL::TIMESTAMP,                 'cancelled', TIMESTAMP '2026-11-05 10:00:00', TIMESTAMP '2026-11-05 10:25:00'),
        (3, 'MRN000008', TIMESTAMP '2026-11-09 09:00:00', TIMESTAMP '2026-11-09 09:05:00', 'done',      TIMESTAMP '2026-11-09 08:52:00', TIMESTAMP '2026-11-09 10:15:00'),
        (4, 'MRN000011', TIMESTAMP '2026-11-12 15:30:00', TIMESTAMP '2026-11-12 15:50:00', 'done',      TIMESTAMP '2026-11-12 15:24:00', TIMESTAMP '2026-11-12 17:30:00')
) AS v (Seq, Mrn, AppointmentAt, RoomedAt, Status, CheckedInAt, CheckedOutAt)
JOIN dbo.Patients p ON p.Mrn = v.Mrn
LEFT JOIN dbo.Appointments ap    ON ap.PatientId = p.PatientId AND ap.AppointmentDateTime = v.AppointmentAt
LEFT JOIN dbo.RoomAssignments ra ON ra.PatientId = p.PatientId AND ra.AssignedAt = v.RoomedAt
CROSS JOIN (
    SELECT s.StaffId FROM dbo.Staff s JOIN dbo.T_Login l ON l.userid = s.UserId WHERE l.username = 'frontdesk'
) AS fd
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.CheckIns c WHERE c.PatientId = p.PatientId AND c.CheckedInAt = v.CheckedInAt
)
ORDER BY v.Seq;

-- BILLING CHARGES
INSERT INTO dbo.BillingCharges (PatientId, ChargeSummary, ChargeAmount)
SELECT p.PatientId, b.ChargeSummary, b.ChargeAmount
FROM (
    VALUES
        (1,  'MRN000001', 'Office visit, established patient', 145.00),
        (2,  'MRN000001', '12-lead ECG',                        68.50),
        (3,  'MRN000001', 'Troponin I',                         42.00),
        (4,  'MRN000002', 'Inpatient admission, day 1',       1850.00),
        (5,  'MRN000002', 'Hemoglobin A1c',                     35.00),
        (6,  'MRN000002', 'Basic metabolic panel',              29.75),
        (7,  'MRN000003', 'Physical therapy evaluation',       160.00),
        (8,  'MRN000004', 'Spirometry',                         95.00),
        (9,  'MRN000005', 'Inpatient admission, day 1',       1850.00),
        (10, 'MRN000005', 'Wound debridement',                 420.00),
        (11, 'MRN000005', 'Complete blood count',               24.00),
        (12, 'MRN000006', 'Behavioral health intake',          210.00)
) AS b (Seq, Mrn, ChargeSummary, ChargeAmount)
JOIN dbo.Patients p ON p.Mrn = b.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.BillingCharges x WHERE x.PatientId = p.PatientId AND x.ChargeSummary = b.ChargeSummary
)
ORDER BY b.Seq;

-- More charges for the newer patients and longer stays (MRN000012 has none yet)
INSERT INTO dbo.BillingCharges (PatientId, ChargeSummary, ChargeAmount)
SELECT p.PatientId, b.ChargeSummary, b.ChargeAmount
FROM (
    VALUES
        (1,  'MRN000002', 'Inpatient admission, day 2',        1850.00),
        (2,  'MRN000005', 'Inpatient admission, day 2',        1850.00),
        (3,  'MRN000005', 'Erythrocyte sedimentation rate',      18.00),
        (4,  'MRN000007', 'Inpatient admission, day 1',        1850.00),
        (5,  'MRN000007', 'Chest X-ray, 2 views',                85.00),
        (6,  'MRN000007', 'BNP',                                 48.00),
        (7,  'MRN000007', 'Basic metabolic panel',               29.75),
        (8,  'MRN000008', 'Orthopedic consult, new patient',    225.00),
        (9,  'MRN000008', 'MRI right knee',                    1250.00),
        (10, 'MRN000008', 'Physical therapy evaluation',        160.00),
        (11, 'MRN000009', 'Psychiatric diagnostic evaluation',  285.00),
        (12, 'MRN000009', 'TSH',                                 38.00),
        (13, 'MRN000009', 'Complete blood count',                24.00),
        (14, 'MRN000010', 'Inpatient admission, day 1',        1850.00),
        (15, 'MRN000010', 'Chest X-ray, 2 views',                85.00),
        (16, 'MRN000010', 'Prothrombin time (INR)',              18.00),
        (17, 'MRN000011', 'Office visit, established patient',  145.00),
        (18, 'MRN000011', 'Rapid strep test',                    32.00)
) AS b (Seq, Mrn, ChargeSummary, ChargeAmount)
JOIN dbo.Patients p ON p.Mrn = b.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.BillingCharges x WHERE x.PatientId = p.PatientId AND x.ChargeSummary = b.ChargeSummary
)
ORDER BY b.Seq;

-- INSURANCE: a primary plan for everyone, a secondary plan for one patient
INSERT INTO dbo.PatientInsurance
    (PatientId, InsuranceCompany, MemberId, GroupNumber, PolicyholderName, PolicyholderDateOfBirth,
     InsurancePriority, CoverageStartDate, CoverageEndDate, VerificationStatus)
SELECT p.PatientId, i.Company, i.MemberId, i.GroupNumber, i.Holder, i.HolderDob::date,
       i.Priority, i.StartDate::date, i.EndDate::date, i.Verification
FROM (
    VALUES
        (1, 'MRN000001', 'Lone Star Health Plan',   'LSH-4410273', 'GRP-1180', 'James Carter',    '1984-03-12', 'primary',   '2026-01-01', NULL,         'verified_active'),
        (2, 'MRN000002', 'Sun City Mutual',         'SCM-882015',  'GRP-2044', 'Maria Gonzalez',  '1992-07-25', 'primary',   '2025-07-01', NULL,         'verified_active'),
        (3, 'MRN000003', 'Desert Valley Insurance', 'DVI-303177',  NULL,       'David Nguyen',    '1978-11-02', 'primary',   '2024-01-01', '2026-09-30', 'verified_inactive'),
        (4, 'MRN000004', 'Lone Star Health Plan',   'LSH-5520981', 'GRP-1180', 'Linda Thompson',  '1972-04-08', 'primary',   '2026-01-01', NULL,         'unverified'),
        (5, 'MRN000005', 'Federal Senior Care',     'FSC-77812A',  NULL,       'Michael Johnson', '1965-09-30', 'primary',   '2025-10-01', NULL,         'verified_active'),
        (6, 'MRN000005', 'Sun City Mutual',         'SCM-119402',  'GRP-3307', 'Michael Johnson', '1965-09-30', 'secondary', '2025-10-01', NULL,         'unable_to_verify'),
        (7, 'MRN000006', 'Desert Valley Insurance', 'DVI-610458',  'GRP-0952', 'Aisha Patel',     '1989-05-14', 'primary',   '2026-03-01', NULL,         'verified_active')
) AS i (Seq, Mrn, Company, MemberId, GroupNumber, Holder, HolderDob, Priority, StartDate, EndDate, Verification)
JOIN dbo.Patients p ON p.Mrn = i.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.PatientInsurance x WHERE x.PatientId = p.PatientId AND x.MemberId = i.MemberId
)
ORDER BY i.Seq;

-- Insurance for the newer patients. A child and a 23-year-old are on a parent's plan;
-- MRN000009's plan ended with her job; MRN000012 has none on file yet (self-pay).
INSERT INTO dbo.PatientInsurance
    (PatientId, InsuranceCompany, MemberId, GroupNumber, PolicyholderName, PolicyholderDateOfBirth,
     InsurancePriority, CoverageStartDate, CoverageEndDate, VerificationStatus)
SELECT p.PatientId, i.Company, i.MemberId, i.GroupNumber, i.Holder, i.HolderDob::date,
       i.Priority, i.StartDate::date, i.EndDate::date, i.Verification
FROM (
    VALUES
        (1, 'MRN000007', 'Federal Senior Care',     'FSC-55120B',  NULL,       'Carmen Rodriguez',  '1958-02-11', 'primary',   '2023-03-01', NULL,         'verified_active'),
        (2, 'MRN000007', 'Sun City Mutual',         'SCM-447190',  'GRP-5120', 'Carmen Rodriguez',  '1958-02-11', 'secondary', '2023-03-01', NULL,         'verified_active'),
        (3, 'MRN000008', 'Lone Star Health Plan',   'LSH-7731042', 'GRP-2260', 'Thomas Walker',     '1971-02-14', 'primary',   '2026-01-01', NULL,         'verified_active'),
        (4, 'MRN000009', 'Desert Valley Insurance', 'DVI-882340',  'GRP-0952', 'Linh Tran',         '1997-12-05', 'primary',   '2025-01-01', '2026-10-31', 'verified_inactive'),
        (5, 'MRN000010', 'Federal Senior Care',     'FSC-30917C',  NULL,       'Roberto Hernandez', '1950-06-17', 'primary',   '2015-07-01', NULL,         'verified_active'),
        (6, 'MRN000011', 'Sun City Mutual',         'SCM-660918',  'GRP-4410', 'Gabriela Flores',   '1986-09-03', 'primary',   '2025-01-01', NULL,         'unverified')
) AS i (Seq, Mrn, Company, MemberId, GroupNumber, Holder, HolderDob, Priority, StartDate, EndDate, Verification)
JOIN dbo.Patients p ON p.Mrn = i.Mrn
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.PatientInsurance x WHERE x.PatientId = p.PatientId AND x.MemberId = i.MemberId
)
ORDER BY i.Seq;

-- DELETION AUDIT: a few past delete requests by the dev admin
INSERT INTO dbo.DeletionAuditLog
    (OccurredAt, ActorUserId, ActorUsername, Resource, ResourceId, RequestPath, Outcome, StatusCode, ClientIp, Details)
SELECT d.OccurredAt, l.userid, l.username, d.Resource, d.ResourceId, d.RequestPath, d.Outcome, d.StatusCode, '127.0.0.1', d.Details
FROM (
    VALUES
        (TIMESTAMP '2026-10-21 16:02:00', 'drugs',    '99',  '/drugs/99',   'not_found', 404,        NULL),
        (TIMESTAMP '2026-10-22 09:15:00', 'patients', '6',   '/patients/6', 'cancelled', NULL::INT,  'Confirmation dialog cancelled'),
        (TIMESTAMP '2026-10-29 11:40:00', 'rooms',    '105', '/rooms/105',  'conflict',  409,        NULL)
) AS d (OccurredAt, Resource, ResourceId, RequestPath, Outcome, StatusCode, Details)
JOIN dbo.T_Login l ON l.username = 'dev'
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.DeletionAuditLog x WHERE x.RequestPath = d.RequestPath AND x.OccurredAt = d.OccurredAt
)
ORDER BY d.OccurredAt;

-- More delete requests by everyday users: a deleted case and assignment, a student
-- refused, and a cancelled confirmation. (Deleted ids no longer exist, as in real use.)
INSERT INTO dbo.DeletionAuditLog
    (OccurredAt, ActorUserId, ActorUsername, Resource, ResourceId, RequestPath, Outcome, StatusCode, ClientIp, Details)
SELECT d.OccurredAt, l.userid, l.username, d.Resource, d.ResourceId, d.RequestPath, d.Outcome, d.StatusCode, '127.0.0.1', d.Details
FROM (
    VALUES
        (TIMESTAMP '2026-11-03 14:20:00', 'admin',      'cases',       '15', '/cases/15',       'deleted',   204,       NULL),
        (TIMESTAMP '2026-11-10 10:05:00', 'student',    'patients',    '3',  '/patients/3',     'denied',    403,       'Missing permission patient.delete'),
        (TIMESTAMP '2026-11-19 16:45:00', 'instructor', 'assignments', '27', '/assignments/27', 'deleted',   204,       NULL),
        (TIMESTAMP '2026-11-25 09:30:00', 'admin',      'staff',       '9',  '/staff/9',        'cancelled', NULL::INT, 'Confirmation dialog cancelled')
) AS d (OccurredAt, Username, Resource, ResourceId, RequestPath, Outcome, StatusCode, Details)
JOIN dbo.T_Login l ON l.username = d.Username
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.DeletionAuditLog x WHERE x.RequestPath = d.RequestPath AND x.OccurredAt = d.OccurredAt
)
ORDER BY d.OccurredAt;

-- NOTE ACCESS LOG: what the middleware would have written while the seeded notes
-- were worked on. Built from the notes themselves, so ids and times line up:
-- the student opening their note, submitting it, the instructor reading it and
-- signing it off; plus a refused read by another student, a request with no
-- session, and an admin viewing the log.
INSERT INTO dbo.NoteAccessLog
    (OccurredAt, ActorUserId, ActorUsername, ActorRole, Action, Outcome, StatusCode,
     NoteId, PatientId, NoteType, Method, RequestPath, ClientIp, Details, Flagged)
SELECT e.OccurredAt, e.ActorUserId, l.username, r.RoleName, e.Action, e.Outcome, e.StatusCode,
       e.NoteId, e.PatientId, e.NoteType, e.Method, e.RequestPath, '127.0.0.1', e.Details, FALSE
FROM (
    -- the student opens the note
    SELECT n.CreatedAt + INTERVAL '1 minute' AS OccurredAt, n.AuthorUserId AS ActorUserId, 'read' AS Action,
           'success' AS Outcome, 200 AS StatusCode, n.NoteId, n.PatientId, n.NoteType, 'GET' AS Method,
           '/assignments/' || a.AssignmentId || '/note' AS RequestPath,
           'Assignment ' || a.AssignmentId AS Details
    FROM dbo.ClinicalNotes n JOIN dbo.Assignment a ON a.EncounterId = n.EncounterId
    UNION ALL
    -- the student submits it
    SELECT n.LastModifiedAt + INTERVAL '5 minutes', n.AuthorUserId, 'submit', 'success', 200, n.NoteId, n.PatientId, n.NoteType, 'POST',
           '/assignments/' || a.AssignmentId || '/submit', 'Assignment ' || a.AssignmentId
    FROM dbo.ClinicalNotes n JOIN dbo.Assignment a ON a.EncounterId = n.EncounterId
    WHERE a.EncounterStatus IN ('submitted', 'signed')
    UNION ALL
    -- the instructor reads it
    SELECT n.LastModifiedAt + INTERVAL '3 hours', ins.UserId, 'read', 'success', 200, n.NoteId, n.PatientId, n.NoteType, 'GET',
           '/assignments/' || a.AssignmentId || '/note', 'Assignment ' || a.AssignmentId
    FROM dbo.ClinicalNotes n JOIN dbo.Assignment a ON a.EncounterId = n.EncounterId
    JOIN dbo.Staff ins ON ins.StaffId = a.AssignedBy
    WHERE a.EncounterStatus IN ('submitted', 'signed')
    UNION ALL
    -- the instructor signs it off
    SELECT n.ApprovedAt, n.ApprovedByUserId, 'review', 'success', 200, n.NoteId, n.PatientId, n.NoteType, 'PATCH',
           '/assignments/' || a.AssignmentId || '/status', 'Assignment ' || a.AssignmentId
    FROM dbo.ClinicalNotes n JOIN dbo.Assignment a ON a.EncounterId = n.EncounterId
    WHERE a.EncounterStatus = 'signed' AND n.ApprovedAt IS NOT NULL
    UNION ALL
    -- another pharmacy student tries to open Ana's signed note: refused
    SELECT TIMESTAMP '2026-11-05 20:14:00', lu.userid, 'read', 'denied', 403, n.NoteId, n.PatientId, n.NoteType, 'GET',
           '/clinical-notes/' || n.NoteId, 'Not the author of this note'
    FROM dbo.ClinicalNotes n
    JOIN dbo.T_Login au ON au.userid = n.AuthorUserId AND au.username = 'ana'
    JOIN dbo.Encounters en ON en.EncounterId = n.EncounterId
    JOIN dbo.Patients p ON p.PatientId = en.PatientId AND p.Mrn = 'MRN000001'
    CROSS JOIN (SELECT userid FROM dbo.T_Login WHERE username = 'luis') AS lu
    UNION ALL
    -- a request with no session
    SELECT TIMESTAMP '2026-11-06 02:41:00', NULL, 'read', 'unauthenticated', 401, n.NoteId, n.PatientId, n.NoteType, 'GET',
           '/clinical-notes/' || n.NoteId, NULL
    FROM dbo.ClinicalNotes n
    JOIN dbo.T_Login au ON au.userid = n.AuthorUserId AND au.username = 'daniel'
    JOIN dbo.Encounters en ON en.EncounterId = n.EncounterId
    JOIN dbo.Patients p ON p.PatientId = en.PatientId AND p.Mrn = 'MRN000001'
    UNION ALL
    -- an admin reviews the log
    SELECT TIMESTAMP '2026-11-28 09:00:00', ad.userid, 'view_log', 'success', 200, NULL, NULL, NULL, 'GET',
           '/audit/note-access', NULL
    FROM dbo.T_Login ad WHERE ad.username = 'admin'
) AS e
LEFT JOIN dbo.T_Login l ON l.userid = e.ActorUserId
LEFT JOIN dbo.Staff s   ON s.UserId = e.ActorUserId
LEFT JOIN dbo.Roles r   ON r.RoleId = s.RoleId
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.NoteAccessLog x
    WHERE x.RequestPath = e.RequestPath AND x.OccurredAt = e.OccurredAt AND x.Method = e.Method
)
ORDER BY e.OccurredAt, e.RequestPath;
