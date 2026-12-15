-- UniHub | M.Tech. CSE Synthetic Roster Verification & Identity Note
-- Note: 02_seed_master_data.sql now populates all 75 synthetic M.Tech. CSE students
-- directly with institution_enrollment_no (8026320001..8026320075), including
-- Mehar Singh Gurdatta (ST051, 8026320051) in subgroup 1MT3.
-- This script ensures ST051 is set correctly and verifies uniqueness.

SELECT COUNT(*) AS total_students,
       COUNT(institution_enrollment_no) AS populated_numbers,
       COUNT(DISTINCT institution_enrollment_no) AS unique_numbers
FROM students;

SELECT student_id, institution_enrollment_no, student_name, subgroup_id
FROM students
WHERE student_id = 'ST051';
