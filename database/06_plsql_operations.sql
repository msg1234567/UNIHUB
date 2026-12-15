-- UniHub Phase 4B | Oracle PL/SQL | Run Script after 05_create_views.sql.
-- Safe to rerun. CREATE OR REPLACE performs Oracle DDL implicit commits.
-- Procedures do not commit: the caller controls the transaction.
-- Faculty IDs must come from authenticated backend sessions, not user input.
-- Attendance is measured in units (a lab may count as two units).

-- 1. Projected attendance after attending/missing future units.
CREATE OR REPLACE FUNCTION fn_project_attendance (
    p_attended NUMBER, p_held NUMBER,
    p_future_attended NUMBER, p_future_missed NUMBER
) RETURN NUMBER DETERMINISTIC IS
BEGIN
    IF p_attended IS NULL OR p_held IS NULL OR p_future_attended IS NULL
       OR p_future_missed IS NULL OR p_attended < 0 OR p_held < p_attended
       OR p_future_attended < 0 OR p_future_missed < 0
       OR p_attended <> TRUNC(p_attended) OR p_held <> TRUNC(p_held)
       OR p_future_attended <> TRUNC(p_future_attended)
       OR p_future_missed <> TRUNC(p_future_missed) THEN
        RAISE_APPLICATION_ERROR(-20020, 'Invalid attendance unit counts');
    END IF;
    IF p_held + p_future_attended + p_future_missed = 0 THEN RETURN NULL; END IF;
    RETURN ROUND(100 * (p_attended + p_future_attended) /
        (p_held + p_future_attended + p_future_missed), 2);
END;
/

-- 2. Minimum additional units to attend consecutively to meet a target.
-- NULL = target cannot be reached in finite time (100% after an absence).
-- This is a theoretical result; compare it with planned_units for feasibility.
CREATE OR REPLACE FUNCTION fn_units_to_target (
    p_attended NUMBER, p_held NUMBER, p_target NUMBER DEFAULT 75
) RETURN NUMBER DETERMINISTIC IS
    v_check NUMBER;
BEGIN
    v_check := fn_project_attendance(p_attended, p_held, 0, 0);
    IF p_target IS NULL OR p_target <= 0 OR p_target > 100 THEN
        RAISE_APPLICATION_ERROR(-20023, 'Target must be greater than 0 and at most 100');
    END IF;
    IF p_held = 0 THEN RETURN 1; END IF;
    IF 100 * p_attended >= p_target * p_held THEN RETURN 0; END IF;
    IF p_target = 100 THEN RETURN NULL; END IF;
    RETURN CEIL((p_target * p_held - 100 * p_attended) / (100 - p_target));
END;
/

-- 3. Maximum extra units that may be missed without falling below target.
-- Zero when already below target; NULL when no classes have been held.
CREATE OR REPLACE FUNCTION fn_max_miss_units (
    p_attended NUMBER, p_held NUMBER, p_target NUMBER DEFAULT 75
) RETURN NUMBER DETERMINISTIC IS
    v_check NUMBER;
BEGIN
    v_check := fn_project_attendance(p_attended, p_held, 0, 0);
    IF p_target IS NULL OR p_target <= 0 OR p_target > 100 THEN
        RAISE_APPLICATION_ERROR(-20023, 'Target must be greater than 0 and at most 100');
    END IF;
    IF p_held = 0 THEN RETURN NULL; END IF;
    RETURN GREATEST(0, FLOOR((100 * p_attended - p_target * p_held) / p_target));
END;
/

-- 4. Trigger: marks cannot exceed their assessment's maximum.
CREATE OR REPLACE TRIGGER trg_marks_limit
BEFORE INSERT OR UPDATE OF marks_obtained, assessment_id, offering_id ON marks
FOR EACH ROW
DECLARE
    v_max assessments.max_marks%TYPE;
BEGIN
    SELECT max_marks INTO v_max FROM assessments
    WHERE assessment_id = :NEW.assessment_id AND offering_id = :NEW.offering_id
    FOR UPDATE;
    IF :NEW.marks_obtained < 0 OR :NEW.marks_obtained > v_max THEN
        RAISE_APPLICATION_ERROR(-20021, 'Marks outside assessment maximum');
    END IF;
EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20024, 'Assessment not found for this offering');
END;
/

-- Reverse guard: cannot reduce an assessment maximum below recorded marks.
CREATE OR REPLACE TRIGGER trg_assessment_max_guard
BEFORE UPDATE OF max_marks ON assessments
FOR EACH ROW
DECLARE
    v_max_recorded NUMBER;
BEGIN
    SELECT MAX(marks_obtained) INTO v_max_recorded FROM marks
    WHERE assessment_id = :OLD.assessment_id;
    IF :NEW.max_marks < v_max_recorded THEN
        RAISE_APPLICATION_ERROR(-20025, 'Maximum below existing student marks');
    END IF;
END;
/

-- 5. Trigger: attendance is valid only for held sessions.
CREATE OR REPLACE TRIGGER trg_attendance_held
BEFORE INSERT OR UPDATE ON attendance
FOR EACH ROW
DECLARE
    v_status class_sessions.session_status%TYPE;
BEGIN
    SELECT session_status INTO v_status FROM class_sessions
    WHERE session_id = :NEW.session_id AND offering_id = :NEW.offering_id
    FOR UPDATE;
    IF v_status <> 'HELD' THEN
        RAISE_APPLICATION_ERROR(-20022, 'Attendance allowed only for HELD sessions');
    END IF;
EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20026, 'Class session not found for this offering');
END;
/

-- Reverse guard: cannot cancel or replan a session with existing attendance.
CREATE OR REPLACE TRIGGER trg_session_status_guard
BEFORE UPDATE OF session_status ON class_sessions
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    IF :NEW.session_status <> 'HELD' THEN
        SELECT COUNT(*) INTO v_count FROM attendance WHERE session_id = :OLD.session_id;
        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(-20027, 'Remove attendance before changing held session status');
        END IF;
    END IF;
END;
/

-- 6. Procedure: insert/update marks for the assigned assessment instructor.
CREATE OR REPLACE PROCEDURE pr_record_marks (
    p_faculty_id VARCHAR2, p_enrollment_id NUMBER,
    p_assessment_id NUMBER, p_marks NUMBER
) IS
    v_offering_id NUMBER;
BEGIN
    SELECT a.offering_id INTO v_offering_id
    FROM assessments a JOIN enrollments e ON e.offering_id = a.offering_id
    WHERE a.assessment_id = p_assessment_id AND e.enrollment_id = p_enrollment_id
      AND a.faculty_id = p_faculty_id AND e.enrollment_status = 'ACTIVE';
    IF p_marks IS NULL THEN RAISE_APPLICATION_ERROR(-20028, 'Marks required'); END IF;
    MERGE INTO marks m
    USING (SELECT p_enrollment_id enrollment_id, p_assessment_id assessment_id FROM dual) src
    ON (m.enrollment_id = src.enrollment_id AND m.assessment_id = src.assessment_id)
    WHEN MATCHED THEN UPDATE SET m.marks_obtained = p_marks
    WHEN NOT MATCHED THEN INSERT (enrollment_id, assessment_id, offering_id, marks_obtained)
    VALUES (p_enrollment_id, p_assessment_id, v_offering_id, p_marks);
EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20029, 'No authorized active enrollment for this assessment');
END;
/

-- 7. Procedure: insert/update attendance for the assigned session instructor.
CREATE OR REPLACE PROCEDURE pr_record_attendance (
    p_faculty_id VARCHAR2, p_enrollment_id NUMBER,
    p_session_id NUMBER, p_status VARCHAR2
) IS
    v_offering_id NUMBER;
    v_status VARCHAR2(32767);
BEGIN
    v_status := UPPER(TRIM(p_status));
    IF v_status IS NULL OR v_status NOT IN ('PRESENT','ABSENT') THEN
        RAISE_APPLICATION_ERROR(-20030, 'Status must be PRESENT or ABSENT');
    END IF;
    SELECT cs.offering_id INTO v_offering_id
    FROM class_sessions cs JOIN enrollments e ON e.offering_id = cs.offering_id
    WHERE cs.session_id = p_session_id AND e.enrollment_id = p_enrollment_id
      AND cs.faculty_id = p_faculty_id AND e.enrollment_status = 'ACTIVE';
    MERGE INTO attendance a
    USING (SELECT p_enrollment_id enrollment_id, p_session_id session_id FROM dual) src
    ON (a.enrollment_id = src.enrollment_id AND a.session_id = src.session_id)
    WHEN MATCHED THEN UPDATE SET a.attendance_status = v_status
    WHEN NOT MATCHED THEN INSERT (enrollment_id, session_id, offering_id, attendance_status)
    VALUES (p_enrollment_id, p_session_id, v_offering_id, v_status);
EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20031, 'No authorized active enrollment for this session');
END;
/

-- 8. Verify compilation: expect 9 VALID objects and no rows in USER_ERRORS.
SELECT object_type, object_name, status FROM user_objects
WHERE object_name IN ('FN_PROJECT_ATTENDANCE','FN_UNITS_TO_TARGET','FN_MAX_MISS_UNITS',
 'PR_RECORD_MARKS','PR_RECORD_ATTENDANCE','TRG_MARKS_LIMIT','TRG_ASSESSMENT_MAX_GUARD',
 'TRG_ATTENDANCE_HELD','TRG_SESSION_STATUS_GUARD')
ORDER BY object_type, object_name;

SELECT name, type, line, position, text FROM user_errors
WHERE name IN ('FN_PROJECT_ATTENDANCE','FN_UNITS_TO_TARGET','FN_MAX_MISS_UNITS',
 'PR_RECORD_MARKS','PR_RECORD_ATTENDANCE','TRG_MARKS_LIMIT','TRG_ASSESSMENT_MAX_GUARD',
 'TRG_ATTENDANCE_HELD','TRG_SESSION_STATUS_GUARD')
ORDER BY name, sequence;

-- 9. Read-only attendance planner report. NULL when attendance is incomplete.
SELECT course_name, attendance_percentage, planned_units,
       CASE WHEN attendance_percentage IS NOT NULL THEN
          fn_project_attendance(attended_units, held_units, 0, 5) END AS after_missing_5,
       CASE WHEN attendance_percentage IS NOT NULL THEN
          fn_units_to_target(attended_units, held_units, 75) END AS units_to_75,
       CASE WHEN attendance_percentage IS NOT NULL THEN
          LEAST(planned_units, fn_max_miss_units(attended_units, held_units, 75)) END AS max_miss_now
FROM v_student_course_summary WHERE student_id = 'ST051' ORDER BY course_code;
