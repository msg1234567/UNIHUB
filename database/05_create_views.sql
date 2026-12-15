-- UniHub Phase 4A: reporting views. Oracle SQL / FreeSQL.
-- Run Script after the four preceding scripts. Safe to rerun.
-- Views are reporting objects, NOT per-user authorization boundaries.
-- Backend must apply authenticated student_id / faculty_id filters.

-- 1. Attendance: aggregate class sessions separately from marks.
-- A missing attendance record is UNRECORDED, never automatically absent.
-- Percentage remains NULL until all HELD attendance units are recorded.
CREATE OR REPLACE VIEW v_student_attendance AS
SELECT e.enrollment_id, e.student_id, e.offering_id,
       NVL(SUM(CASE WHEN cs.session_status = 'HELD' THEN cs.attendance_units ELSE 0 END),0) AS held_units,
       NVL(SUM(CASE WHEN cs.session_status = 'HELD' AND a.attendance_status = 'PRESENT' THEN cs.attendance_units ELSE 0 END),0) AS attended_units,
       NVL(SUM(CASE WHEN cs.session_status = 'HELD' AND a.attendance_status = 'ABSENT' THEN cs.attendance_units ELSE 0 END),0) AS absent_units,
       NVL(SUM(CASE WHEN cs.session_status = 'HELD' AND a.enrollment_id IS NULL THEN cs.attendance_units ELSE 0 END),0) AS unrecorded_units,
       NVL(SUM(CASE WHEN cs.session_status = 'PLANNED' THEN cs.attendance_units ELSE 0 END),0) AS planned_units,
       CASE WHEN SUM(CASE WHEN cs.session_status = 'HELD' AND a.enrollment_id IS NULL THEN cs.attendance_units ELSE 0 END) = 0
            THEN ROUND(100 * SUM(CASE WHEN cs.session_status = 'HELD' AND a.attendance_status = 'PRESENT' THEN cs.attendance_units ELSE 0 END)
                  / NULLIF(SUM(CASE WHEN cs.session_status = 'HELD' THEN cs.attendance_units ELSE 0 END),0),2)
       END AS attendance_percentage
FROM enrollments e
LEFT JOIN class_sessions cs ON cs.offering_id = e.offering_id
LEFT JOIN attendance a ON a.enrollment_id = e.enrollment_id AND a.session_id = cs.session_id
WHERE e.enrollment_status <> 'WITHDRAWN'
GROUP BY e.enrollment_id, e.student_id, e.offering_id;

-- 2. Assessment results: pending assessments are not zero marks.
CREATE OR REPLACE VIEW v_student_marks AS
SELECT e.enrollment_id, e.student_id, e.offering_id,
       COUNT(a.assessment_id) AS total_assessments,
       COUNT(m.assessment_id) AS published_assessments,
       SUM(a.max_marks) AS course_max_marks,
       SUM(CASE WHEN m.assessment_id IS NOT NULL THEN a.max_marks ELSE 0 END) AS published_max_marks,
       SUM(m.marks_obtained) AS published_marks,
       SUM(CASE WHEN a.assessment_type = 'MST' THEN m.marks_obtained END) AS mst_marks,
       SUM(CASE WHEN a.assessment_type = 'EST' THEN m.marks_obtained END) AS est_marks,
       SUM(CASE WHEN a.assessment_type = 'QUIZ' THEN m.marks_obtained END) AS quiz_marks,
       SUM(CASE WHEN a.assessment_type IN ('LAB','PROJECT') THEN m.marks_obtained END) AS practical_marks,
       ROUND(100 * SUM(m.marks_obtained) / NULLIF(SUM(CASE WHEN m.assessment_id IS NOT NULL THEN a.max_marks ELSE 0 END),0),2) AS published_percentage,
       CASE WHEN COUNT(a.assessment_id) > 0 AND COUNT(m.assessment_id) = COUNT(a.assessment_id)
            THEN SUM(m.marks_obtained) END AS final_marks
FROM enrollments e
LEFT JOIN assessments a ON a.offering_id = e.offering_id
LEFT JOIN marks m ON m.enrollment_id = e.enrollment_id AND m.assessment_id = a.assessment_id
WHERE e.enrollment_status <> 'WITHDRAWN'
GROUP BY e.enrollment_id, e.student_id, e.offering_id;

-- 3. Combined student/course summary: one row per enrollment.
-- Pre-aggregation avoids attendance x assessment row multiplication.
CREATE OR REPLACE VIEW v_student_course_summary AS
SELECT e.enrollment_id, s.student_id, s.student_name, g.subgroup_code,
       o.offering_id, o.term_id, c.course_code, c.course_name,
       c.curriculum_semester, c.credits, e.enrollment_status, e.grade_points,
       atn.held_units, atn.attended_units, atn.absent_units, atn.unrecorded_units,
       atn.planned_units, atn.attendance_percentage,
       m.total_assessments, m.published_assessments, m.course_max_marks,
       m.published_max_marks, m.published_marks, m.published_percentage,
       m.mst_marks, m.est_marks, m.quiz_marks, m.practical_marks, m.final_marks
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
JOIN subgroups g ON g.subgroup_id = s.subgroup_id
JOIN course_offerings o ON o.offering_id = e.offering_id
JOIN courses c ON c.course_code = o.course_code
JOIN v_student_attendance atn ON atn.enrollment_id = e.enrollment_id
JOIN v_student_marks m ON m.enrollment_id = e.enrollment_id;

-- 4. Faculty reporting scope: one row per assigned faculty and enrollment.
-- Always filter faculty_id using authenticated identity on server.
CREATE OR REPLACE VIEW v_faculty_student_summary AS
SELECT ta.faculty_id, ta.teaching_role, sc.*
FROM teaching_assignments ta
JOIN v_student_course_summary sc ON sc.offering_id = ta.offering_id;

-- 5. Term-wide summary: weighted attendance, weighted SGPA only after all
-- credit-bearing enrollments in this term have final grade points.
CREATE OR REPLACE VIEW v_student_term_summary AS
SELECT student_id, student_name, subgroup_code, term_id,
       COUNT(*) AS course_count, SUM(credits) AS registered_credits,
       SUM(held_units) AS held_units, SUM(attended_units) AS attended_units,
       SUM(unrecorded_units) AS unrecorded_units,
       CASE WHEN SUM(unrecorded_units) = 0
            THEN ROUND(100 * SUM(attended_units) / NULLIF(SUM(held_units),0),2)
       END AS overall_attendance,
       SUM(CASE WHEN credits > 0 AND grade_points IS NOT NULL THEN credits ELSE 0 END) AS graded_credits,
       CASE WHEN SUM(CASE WHEN credits > 0 AND grade_points IS NULL THEN 1 ELSE 0 END) = 0
            THEN ROUND(SUM(credits * grade_points) / NULLIF(SUM(credits),0),2)
       END AS sgpa
FROM v_student_course_summary
GROUP BY student_id, student_name, subgroup_code, term_id;

-- 6. Student assessment detail, including pending results.
CREATE OR REPLACE VIEW v_student_assessment_detail AS
SELECT e.student_id, e.enrollment_id, o.offering_id, o.term_id,
       o.course_code, c.course_name, a.assessment_id, a.assessment_name,
       a.assessment_type, a.assessment_date, a.max_marks, m.marks_obtained,
       CASE WHEN m.assessment_id IS NULL THEN 'PENDING' ELSE 'PUBLISHED' END AS result_status
FROM enrollments e
JOIN course_offerings o ON o.offering_id = e.offering_id
JOIN courses c ON c.course_code = o.course_code
JOIN assessments a ON a.offering_id = e.offering_id
LEFT JOIN marks m ON m.enrollment_id = e.enrollment_id AND m.assessment_id = a.assessment_id
WHERE e.enrollment_status <> 'WITHDRAWN';

-- Verify six views exist and are valid.
SELECT object_name, status FROM user_objects
WHERE object_type = 'VIEW' AND object_name IN (
 'V_STUDENT_ATTENDANCE','V_STUDENT_MARKS','V_STUDENT_COURSE_SUMMARY',
 'V_FACULTY_STUDENT_SUMMARY','V_STUDENT_TERM_SUMMARY','V_STUDENT_ASSESSMENT_DETAIL')
ORDER BY object_name;

-- Expected current M.Tech. seed counts: 450, 450, 450, 900, 75, 1800 respectively.
SELECT 'V_STUDENT_ATTENDANCE' AS view_name, COUNT(*) AS row_count FROM v_student_attendance
UNION ALL SELECT 'V_STUDENT_MARKS', COUNT(*) FROM v_student_marks
UNION ALL SELECT 'V_STUDENT_COURSE_SUMMARY', COUNT(*) FROM v_student_course_summary
UNION ALL SELECT 'V_FACULTY_STUDENT_SUMMARY', COUNT(*) FROM v_faculty_student_summary
UNION ALL SELECT 'V_STUDENT_TERM_SUMMARY', COUNT(*) FROM v_student_term_summary
UNION ALL SELECT 'V_STUDENT_ASSESSMENT_DETAIL', COUNT(*) FROM v_student_assessment_detail;
