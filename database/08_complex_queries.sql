-- UniHub | Phase 4C | Oracle SQL reporting and viva query library
-- Read-only: safe to run repeatedly. Run one SELECT at a time to inspect results,
-- or Run Script for all results. ST001 and F001 are synthetic demo identities.
-- For the web app, replace sample identities/thresholds with validated bind values.
-- The backend must derive identity from authentication, never from AI or user text.

-- 1. Student directory: INNER JOIN across three master tables (75 rows).
SELECT s.student_id, s.student_name, g.subgroup_code, p.programme_name
FROM students s
JOIN subgroups g ON g.subgroup_id = s.subgroup_id
JOIN programmes p ON p.programme_id = g.programme_id
ORDER BY s.student_id;

-- 2. Subgroup population: LEFT JOIN, COUNT, GROUP BY (3 rows).
SELECT g.subgroup_code, COUNT(s.student_id) AS student_count
FROM subgroups g LEFT JOIN students s ON s.subgroup_id = g.subgroup_id
GROUP BY g.subgroup_code ORDER BY g.subgroup_code;

-- 3. Student attendance below 75%: multi-table reporting view + filter.
SELECT course_code, course_name, attendance_percentage
FROM v_student_course_summary
WHERE student_id = 'ST051' AND term_id = 1
  AND attendance_percentage < 75
ORDER BY attendance_percentage;

-- 4. Weighted overall attendance, credit count and SGPA (NULL while pending).
SELECT student_id, term_id, attended_units, held_units, overall_attendance,
       registered_credits, sgpa
FROM v_student_term_summary
WHERE student_id = 'ST051' AND term_id = 1;

-- 5. Published exam marks below 40% of their respective maximum, not 40 raw marks.
SELECT course_name, assessment_name, marks_obtained, max_marks,
       ROUND(100 * marks_obtained / max_marks, 2) AS score_pct
FROM v_student_assessment_detail
WHERE student_id = 'ST051' AND term_id = 1 AND result_status = 'PUBLISHED'
  AND 100 * marks_obtained < 40 * max_marks
ORDER BY score_pct, course_code;

-- 6. Faculty combined filter: restrict to assigned offerings.
SELECT student_id, student_name, course_name, attendance_percentage, mst_marks
FROM v_faculty_student_summary
WHERE faculty_id = 'F001' AND term_id = 1 AND course_code = 'PCS108'
  AND attendance_percentage < 75 AND mst_marks > 20
ORDER BY mst_marks DESC, student_id;

-- 7. Faculty course groups with average MST below 20/30: GROUP BY + HAVING.
SELECT course_code, subgroup_code, COUNT(mst_marks) AS scored_students,
       ROUND(AVG(mst_marks), 2) AS avg_mst
FROM v_faculty_student_summary
WHERE faculty_id = 'F001' AND term_id = 1
GROUP BY course_code, subgroup_code
HAVING AVG(mst_marks) < 20
ORDER BY avg_mst;

-- 8. Students above their own assigned offering's MST mean: correlated subquery.
SELECT x.student_id, x.student_name, x.course_code, x.subgroup_code, x.mst_marks
FROM v_faculty_student_summary x
WHERE x.faculty_id = 'F001' AND x.term_id = 1
  AND x.mst_marks > (SELECT AVG(y.mst_marks)
                    FROM v_faculty_student_summary y
                    WHERE y.faculty_id = x.faculty_id AND y.offering_id = x.offering_id)
ORDER BY x.course_code, x.subgroup_code, x.mst_marks DESC, x.student_id;

-- 9. Top three MST students per assigned offering (exactly 3 when available).
-- ROW_NUMBER breaks ties by student_id; DENSE_RANK would preserve ties.
WITH ranked AS (
    SELECT student_id, student_name, course_code, subgroup_code, mst_marks,
           ROW_NUMBER() OVER (PARTITION BY offering_id
                              ORDER BY mst_marks DESC, student_id) AS rank_no
    FROM v_faculty_student_summary
    WHERE faculty_id = 'F001' AND term_id = 1 AND mst_marks IS NOT NULL
)
SELECT * FROM ranked WHERE rank_no <= 3
ORDER BY course_code, subgroup_code, rank_no;

-- 10. Admin demo: students enrolled in PCS108 AND PCS206 (INTERSECT, 75 rows).
SELECT student_id FROM v_student_course_summary WHERE course_code = 'PCS108' AND term_id = 1
INTERSECT
SELECT student_id FROM v_student_course_summary WHERE course_code = 'PCS206' AND term_id = 1
ORDER BY student_id;

-- 11. Student pending assessments: NOT EXISTS against actual marks (12 rows for ST001).
SELECT c.course_name, a.assessment_name, a.max_marks, a.assessment_date
FROM enrollments e
JOIN course_offerings o ON o.offering_id = e.offering_id
JOIN courses c ON c.course_code = o.course_code
JOIN assessments a ON a.offering_id = e.offering_id
WHERE e.student_id = 'ST051' AND o.term_id = 1 AND e.enrollment_status <> 'WITHDRAWN'
  AND NOT EXISTS (SELECT 1 FROM marks m
                  WHERE m.enrollment_id = e.enrollment_id AND m.assessment_id = a.assessment_id)
ORDER BY a.assessment_date, c.course_code, a.assessment_id;

-- 12. Attendance recovery calculator: PL/SQL function, CASE and CTE.
WITH recovery AS (
    SELECT course_name, held_units, attended_units, planned_units, attendance_percentage,
           fn_units_to_target(attended_units, held_units, 75) AS units_needed
    FROM v_student_course_summary
    WHERE student_id = 'ST051' AND term_id = 1 AND attendance_percentage IS NOT NULL
)
SELECT recovery.*,
       CASE WHEN units_needed IS NULL THEN 'IMPOSSIBLE'
            WHEN units_needed <= planned_units THEN 'ACHIEVABLE'
            ELSE 'INSUFFICIENT PLANNED UNITS' END AS recovery_status
FROM recovery ORDER BY attendance_percentage;

-- 13. Attendance after five missed PCS108 units, capped safe-miss count.
-- If fewer than five units remain, the hypothetical projection is not scheduled-feasible.
SELECT course_name, attendance_percentage, planned_units,
       fn_project_attendance(attended_units, held_units, 0, 5) AS after_5_missed,
       LEAST(planned_units, fn_max_miss_units(attended_units, held_units, 75)) AS safe_miss_units,
       CASE WHEN planned_units >= 5 THEN 'WITHIN SCHEDULE' ELSE 'BEYOND SCHEDULE' END AS scenario_status
FROM v_student_course_summary
WHERE student_id = 'ST051' AND term_id = 1 AND course_code = 'PCS108'
  AND attendance_percentage IS NOT NULL;

-- 14. Student resources: EXISTS prevents duplicate resources from duplicate matches.
SELECT r.resource_title, c.course_name, r.resource_type, r.resource_url
FROM resources r JOIN course_offerings o ON o.offering_id = r.offering_id
JOIN courses c ON c.course_code = o.course_code
WHERE o.term_id = 1 AND EXISTS (
    SELECT 1 FROM enrollments e WHERE e.offering_id = r.offering_id
      AND e.student_id = 'ST051' AND e.enrollment_status <> 'WITHDRAWN'
)
ORDER BY c.course_code, r.resource_id;

-- 15. Student timetable: weekly timetable for student's active enrollments.
-- Number/character functions format minutes since midnight.
SELECT t.weekday_no, c.course_name, t.session_type, t.room_no,
       LPAD(TRUNC(t.start_minute / 60),2,'0') || ':' || LPAD(MOD(t.start_minute,60),2,'0') AS starts_at,
       LPAD(TRUNC(t.end_minute / 60),2,'0') || ':' || LPAD(MOD(t.end_minute,60),2,'0') AS ends_at
FROM timetable t JOIN course_offerings o ON o.offering_id = t.offering_id
JOIN courses c ON c.course_code = o.course_code
WHERE o.term_id = 1 AND EXISTS (
    SELECT 1 FROM enrollments e WHERE e.offering_id = t.offering_id
      AND e.student_id = 'ST051' AND e.enrollment_status <> 'WITHDRAWN'
)
ORDER BY t.weekday_no, t.start_minute;

-- 16. Admin demo: conditional aggregate for cross-course academic alerts.
SELECT course_code, course_name, COUNT(*) AS enrolled,
       SUM(CASE WHEN attendance_percentage < 75 THEN 1 ELSE 0 END) AS low_attendance,
       SUM(CASE WHEN mst_marks < 12 THEN 1 ELSE 0 END) AS low_mst,
       SUM(CASE WHEN attendance_percentage < 75 AND mst_marks < 12 THEN 1 ELSE 0 END) AS both_flags
FROM v_student_course_summary WHERE term_id = 1
GROUP BY course_code, course_name ORDER BY both_flags DESC, course_code;

-- 17. Admin demo: finalized course results below 40/100.
-- Expected zero rows now because EST and practical marks are pending.
SELECT student_id, course_name, final_marks
FROM v_student_course_summary
WHERE term_id = 1 AND course_max_marks = 100 AND final_marks < 40
ORDER BY final_marks, student_id;

-- 18. Database readiness: counts and compilation status.
SELECT object_type, COUNT(*) AS total_objects,
       SUM(CASE WHEN status = 'VALID' THEN 1 ELSE 0 END) AS valid_objects
FROM user_objects
WHERE (object_type = 'VIEW' AND object_name IN ('V_STUDENT_ATTENDANCE','V_STUDENT_MARKS','V_STUDENT_COURSE_SUMMARY','V_FACULTY_STUDENT_SUMMARY','V_STUDENT_TERM_SUMMARY','V_STUDENT_ASSESSMENT_DETAIL'))
   OR (object_type = 'FUNCTION' AND object_name IN ('FN_PROJECT_ATTENDANCE','FN_UNITS_TO_TARGET','FN_MAX_MISS_UNITS'))
   OR (object_type = 'PROCEDURE' AND object_name IN ('PR_RECORD_MARKS','PR_RECORD_ATTENDANCE'))
   OR (object_type = 'TRIGGER' AND object_name IN ('TRG_MARKS_LIMIT','TRG_ASSESSMENT_MAX_GUARD','TRG_ATTENDANCE_HELD','TRG_SESSION_STATUS_GUARD'))
GROUP BY object_type ORDER BY object_type;
