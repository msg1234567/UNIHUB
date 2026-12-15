-- UniHub M.Tech. CSE | Synthetic Academic Activity (Semester I, 2026-2027 ODD)
-- Demo snapshot: 2026-11-22 (16 complete weeks from 2026-08-03) + 2 PLANNED weeks.
-- 100-minute labs count as 2 attendance units; 50-minute lectures count as 1 unit.
-- MST and Quiz marks published; EST and Lab/Project marks pending.
DECLARE
    n NUMBER;
    PROCEDURE assert_count(actual NUMBER, expected NUMBER, label VARCHAR2) IS
    BEGIN
        IF actual <> expected THEN
            RAISE_APPLICATION_ERROR(-20003, label || ': expected ' || expected || ', got ' || actual);
        END IF;
    END;
BEGIN
    SELECT COUNT(*) INTO n FROM STUDENTS;
    assert_count(n, 75, 'STUDENTS precheck');
    SELECT COUNT(*) INTO n FROM COURSE_OFFERINGS;
    assert_count(n, 18, 'COURSE_OFFERINGS precheck');
    SELECT COUNT(*) INTO n FROM TEACHING_ASSIGNMENTS;
    assert_count(n, 36, 'TEACHING_ASSIGNMENTS precheck');
    SELECT COUNT(*) INTO n FROM ENROLLMENTS;
    assert_count(n, 450, 'ENROLLMENTS precheck');
    SELECT COUNT(*) INTO n FROM TIMETABLE;
    assert_count(n, 0, 'TIMETABLE precheck');
    SELECT COUNT(*) INTO n FROM CLASS_SESSIONS;
    assert_count(n, 0, 'CLASS_SESSIONS precheck');
    SELECT COUNT(*) INTO n FROM ATTENDANCE;
    assert_count(n, 0, 'ATTENDANCE precheck');
    SELECT COUNT(*) INTO n FROM ASSESSMENTS;
    assert_count(n, 0, 'ASSESSMENTS precheck');
    SELECT COUNT(*) INTO n FROM MARKS;
    assert_count(n, 0, 'MARKS precheck');

    -- Clash-free weekly timetable (66 slots across 1MT1, 1MT2, 1MT3)
    -- Subgroup 1MT1 (22 slots)
    INSERT INTO timetable VALUES (1,  1,  'F002', 1, 480, 580, 'LAB',     'CSED-LAB1', 2);
    INSERT INTO timetable VALUES (2,  4,  'F003', 1, 580, 630, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (3,  7,  'F005', 1, 630, 680, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (4,  10, 'F007', 1, 680, 730, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (5,  16, 'F011', 1, 840, 890, 'LECTURE', 'LT-101',    1);

    INSERT INTO timetable VALUES (6,  4,  'F004', 2, 480, 580, 'LAB',     'CSED-AI-L', 2);
    INSERT INTO timetable VALUES (7,  7,  'F005', 2, 580, 630, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (8,  10, 'F007', 2, 630, 680, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (9,  13, 'F009', 2, 680, 730, 'LECTURE', 'LT-101',    1);

    INSERT INTO timetable VALUES (10, 7,  'F006', 3, 480, 580, 'LAB',     'CSED-LAB2', 2);
    INSERT INTO timetable VALUES (11, 10, 'F007', 3, 580, 630, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (12, 13, 'F009', 3, 630, 680, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (13, 1,  'F001', 3, 680, 730, 'LECTURE', 'LT-101',    1);

    INSERT INTO timetable VALUES (14, 10, 'F008', 4, 480, 580, 'LAB',     'CSED-LAB3', 2);
    INSERT INTO timetable VALUES (15, 13, 'F009', 4, 580, 630, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (16, 1,  'F001', 4, 630, 680, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (17, 4,  'F003', 4, 680, 730, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (18, 16, 'F011', 4, 840, 890, 'LECTURE', 'LT-101',    1);

    INSERT INTO timetable VALUES (19, 13, 'F010', 5, 480, 580, 'LAB',     'CSED-DS-L', 2);
    INSERT INTO timetable VALUES (20, 1,  'F001', 5, 580, 630, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (21, 4,  'F003', 5, 630, 680, 'LECTURE', 'LT-101',    1);
    INSERT INTO timetable VALUES (22, 7,  'F005', 5, 680, 730, 'LECTURE', 'LT-101',    1);

    -- Subgroup 1MT2 (22 slots)
    INSERT INTO timetable VALUES (23, 5,  'F004', 1, 480, 580, 'LAB',     'CSED-AI-L', 2);
    INSERT INTO timetable VALUES (24, 8,  'F005', 1, 580, 630, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (25, 11, 'F007', 1, 630, 680, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (26, 14, 'F009', 1, 680, 730, 'LECTURE', 'LT-102',    1);

    INSERT INTO timetable VALUES (27, 8,  'F006', 2, 480, 580, 'LAB',     'CSED-LAB2', 2);
    INSERT INTO timetable VALUES (28, 11, 'F007', 2, 580, 630, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (29, 14, 'F009', 2, 630, 680, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (30, 2,  'F001', 2, 680, 730, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (31, 17, 'F011', 2, 840, 890, 'LECTURE', 'LT-102',    1);

    INSERT INTO timetable VALUES (32, 11, 'F008', 3, 480, 580, 'LAB',     'CSED-LAB3', 2);
    INSERT INTO timetable VALUES (33, 14, 'F009', 3, 580, 630, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (34, 2,  'F001', 3, 630, 680, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (35, 5,  'F003', 3, 680, 730, 'LECTURE', 'LT-102',    1);

    INSERT INTO timetable VALUES (36, 14, 'F010', 4, 480, 580, 'LAB',     'CSED-DS-L', 2);
    INSERT INTO timetable VALUES (37, 2,  'F001', 4, 580, 630, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (38, 5,  'F003', 4, 630, 680, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (39, 8,  'F005', 4, 680, 730, 'LECTURE', 'LT-102',    1);

    INSERT INTO timetable VALUES (40, 2,  'F002', 5, 480, 580, 'LAB',     'CSED-LAB1', 2);
    INSERT INTO timetable VALUES (41, 5,  'F003', 5, 580, 630, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (42, 8,  'F005', 5, 630, 680, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (43, 11, 'F007', 5, 680, 730, 'LECTURE', 'LT-102',    1);
    INSERT INTO timetable VALUES (44, 17, 'F011', 5, 840, 890, 'LECTURE', 'LT-102',    1);

    -- Subgroup 1MT3 (22 slots — Mehar Singh Gurdatta's group)
    INSERT INTO timetable VALUES (45, 9,  'F006', 1, 480, 580, 'LAB',     'CSED-LAB2', 2);
    INSERT INTO timetable VALUES (46, 12, 'F007', 1, 580, 630, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (47, 15, 'F009', 1, 630, 680, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (48, 3,  'F001', 1, 680, 730, 'LECTURE', 'LP-106',    1);

    INSERT INTO timetable VALUES (49, 12, 'F008', 2, 480, 580, 'LAB',     'CSED-LAB3', 2);
    INSERT INTO timetable VALUES (50, 15, 'F009', 2, 580, 630, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (51, 3,  'F001', 2, 630, 680, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (52, 6,  'F003', 2, 680, 730, 'LECTURE', 'LP-106',    1);

    INSERT INTO timetable VALUES (53, 15, 'F010', 3, 480, 580, 'LAB',     'CSED-DS-L', 2);
    INSERT INTO timetable VALUES (54, 3,  'F001', 3, 580, 630, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (55, 6,  'F003', 3, 630, 680, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (56, 9,  'F005', 3, 680, 730, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (57, 18, 'F011', 3, 840, 890, 'LECTURE', 'LT-401',    1);

    INSERT INTO timetable VALUES (58, 3,  'F002', 4, 480, 580, 'LAB',     'CSED-LAB1', 2);
    INSERT INTO timetable VALUES (59, 6,  'F003', 4, 580, 630, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (60, 9,  'F005', 4, 630, 680, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (61, 12, 'F007', 4, 680, 730, 'LECTURE', 'LP-106',    1);

    INSERT INTO timetable VALUES (62, 6,  'F004', 5, 480, 580, 'LAB',     'CSED-AI-L', 2);
    INSERT INTO timetable VALUES (63, 9,  'F005', 5, 580, 630, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (64, 12, 'F007', 5, 630, 680, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (65, 15, 'F009', 5, 680, 730, 'LECTURE', 'LP-106',    1);
    INSERT INTO timetable VALUES (66, 18, 'F011', 5, 900, 950, 'LECTURE', 'LT-401',    1);

    -- Generate 18 weeks of dated sessions (16 HELD + 2 PLANNED = 1,188 sessions)
    INSERT INTO class_sessions (session_id, offering_id, timetable_id, faculty_id,
        start_at, end_at, session_type, session_status, attendance_units)
    SELECT (w.week_no - 1) * 66 + t.timetable_id,
           t.offering_id, t.timetable_id, t.faculty_id,
           CAST(a.start_date + (w.week_no - 1) * 7 + t.weekday_no - 1 AS TIMESTAMP)
                + NUMTODSINTERVAL(t.start_minute, 'MINUTE'),
           CAST(a.start_date + (w.week_no - 1) * 7 + t.weekday_no - 1 AS TIMESTAMP)
                + NUMTODSINTERVAL(t.end_minute, 'MINUTE'),
           t.session_type, CASE WHEN w.week_no <= 16 THEN 'HELD' ELSE 'PLANNED' END,
           t.attendance_units
    FROM timetable t JOIN course_offerings o ON o.offering_id = t.offering_id
    JOIN academic_terms a ON a.term_id = o.term_id
    CROSS JOIN (SELECT LEVEL AS week_no FROM dual CONNECT BY LEVEL <= 18) w;

    -- Repeatable synthetic attendance (26,400 rows)
    INSERT INTO attendance (enrollment_id, session_id, offering_id, attendance_status)
    SELECT e.enrollment_id, cs.session_id, e.offering_id,
           CASE WHEN ORA_HASH(TO_CHAR(e.enrollment_id) || ':' || TO_CHAR(cs.session_id), 99, 43)
                 < 60 + ORA_HASH(TO_CHAR(e.enrollment_id), 36, 7)
                THEN 'PRESENT' ELSE 'ABSENT' END
    FROM enrollments e JOIN class_sessions cs ON cs.offering_id = e.offering_id
    WHERE cs.session_status = 'HELD';

    -- 4 assessments per offering (72 assessments total, each offering summing to 100)
    INSERT INTO assessments (assessment_id, offering_id, faculty_id, assessment_name,
                             assessment_type, max_marks, assessment_date)
    SELECT (o.offering_id - 1) * 4 + a.seq, o.offering_id, ta.faculty_id,
           CASE a.seq WHEN 1 THEN 'Mid-Semester Test' WHEN 2 THEN 'End-Semester Test'
                WHEN 3 THEN 'Theory Quiz' ELSE
                    CASE WHEN o.course_code IN ('PCS206','PCS111','PCS114','PHU004')
                         THEN 'Course Project' ELSE 'Lab Evaluation' END END,
           CASE a.seq WHEN 1 THEN 'MST' WHEN 2 THEN 'EST' WHEN 3 THEN 'QUIZ' ELSE
                    CASE WHEN o.course_code IN ('PCS206','PCS111','PCS114','PHU004')
                         THEN 'PROJECT' ELSE 'LAB' END END,
           CASE a.seq WHEN 1 THEN 30 WHEN 2 THEN 40 ELSE 15 END,
           CASE a.seq WHEN 1 THEN DATE '2026-09-21' WHEN 2 THEN DATE '2026-12-10'
                      WHEN 3 THEN DATE '2026-11-10' ELSE DATE '2026-11-30' END
    FROM course_offerings o
    CROSS JOIN (SELECT LEVEL AS seq FROM dual CONNECT BY LEVEL <= 4) a
    JOIN teaching_assignments ta ON ta.offering_id = o.offering_id
        AND ta.teaching_role = CASE WHEN a.seq = 4 THEN 'LAB' ELSE 'THEORY' END;

    -- Published MST and Quiz marks (900 marks rows); EST and Lab/Project remain pending
    INSERT INTO marks (enrollment_id, assessment_id, offering_id, marks_obtained)
    SELECT e.enrollment_id, a.assessment_id, e.offering_id,
           LEAST(a.max_marks, ROUND(a.max_marks * (
               0.35 + ORA_HASH(e.student_id, 48, 19) / 100
                    + ORA_HASH(TO_CHAR(e.enrollment_id)||':'||TO_CHAR(a.assessment_id), 18, 31) / 100)))
    FROM enrollments e JOIN assessments a ON a.offering_id = e.offering_id
    WHERE a.assessment_type IN ('MST','QUIZ');

    -- Postchecks
    SELECT COUNT(*) INTO n FROM TIMETABLE;
    assert_count(n, 66, 'TIMETABLE postcheck');
    SELECT COUNT(*) INTO n FROM CLASS_SESSIONS;
    assert_count(n, 1188, 'CLASS_SESSIONS postcheck');
    SELECT COUNT(*) INTO n FROM ATTENDANCE;
    assert_count(n, 26400, 'ATTENDANCE postcheck');
    SELECT COUNT(*) INTO n FROM ASSESSMENTS;
    assert_count(n, 72, 'ASSESSMENTS postcheck');
    SELECT COUNT(*) INTO n FROM MARKS;
    assert_count(n, 900, 'MARKS postcheck');
    SELECT COUNT(*) INTO n FROM marks m JOIN assessments a ON a.assessment_id = m.assessment_id
        WHERE m.marks_obtained > a.max_marks;
    assert_count(n, 0, 'Scores above assessment maximum');
    SELECT COUNT(*) INTO n FROM attendance a JOIN class_sessions s ON s.session_id = a.session_id
        WHERE s.session_status <> 'HELD';
    assert_count(n, 0, 'Attendance for unheld sessions');
    SELECT COUNT(*) INTO n FROM (
        SELECT offering_id FROM assessments GROUP BY offering_id HAVING SUM(max_marks) <> 100
    );
    assert_count(n, 0, 'Assessment schemes not totaling 100');
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/
