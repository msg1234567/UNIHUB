-- UniHub Phase 4B | Run Script after 06_plsql_operations.sql.
-- Tests roll back all test DML. Run in a clean worksheet transaction.
SET SERVEROUTPUT ON
DECLARE
    v_enrollment NUMBER;
    v_assessment NUMBER;
    v_max NUMBER;
    v_faculty VARCHAR2(20);
    v_original NUMBER;
    v_actual NUMBER;
    v_session NUMBER;
    v_att_faculty VARCHAR2(20);
    v_att_enrollment NUMBER;
    v_att_original VARCHAR2(8);
    v_att_actual VARCHAR2(8);
    v_att_new VARCHAR2(8);
    v_planned_session NUMBER;
    v_planned_enrollment NUMBER;
    v_planned_faculty VARCHAR2(20);
BEGIN
    SAVEPOINT unihub_test;
    IF fn_project_attendance(71,80,0,5) <> 83.53
       OR fn_units_to_target(39,80,75) <> 84
       OR fn_max_miss_units(71,80,75) <> 14
       OR fn_units_to_target(39,80,100) IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(-20040, 'Attendance function test failed');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: Attendance functions');

    SELECT m.enrollment_id, m.assessment_id, a.max_marks, a.faculty_id, m.marks_obtained
    INTO v_enrollment, v_assessment, v_max, v_faculty, v_original
    FROM marks m JOIN assessments a ON a.assessment_id = m.assessment_id
    JOIN enrollments e ON e.enrollment_id = m.enrollment_id
    WHERE e.enrollment_status = 'ACTIVE' AND a.max_marks < 100 AND ROWNUM = 1;
    pr_record_marks(v_faculty, v_enrollment, v_assessment, v_max);
    SELECT marks_obtained INTO v_actual FROM marks
    WHERE enrollment_id = v_enrollment AND assessment_id = v_assessment;
    IF v_actual <> v_max THEN RAISE_APPLICATION_ERROR(-20041, 'Marks procedure failed'); END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: Marks procedure');
    BEGIN
        pr_record_marks(v_faculty, v_enrollment, v_assessment, v_max + 1);
        RAISE_APPLICATION_ERROR(-20042, 'Invalid mark accepted');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE <> -20021 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('PASS: Marks trigger rejects excessive marks');
    END;

    SELECT a.enrollment_id, a.session_id, cs.faculty_id, a.attendance_status
    INTO v_att_enrollment, v_session, v_att_faculty, v_att_original
    FROM attendance a JOIN class_sessions cs ON cs.session_id = a.session_id
    JOIN enrollments e ON e.enrollment_id = a.enrollment_id
    WHERE e.enrollment_status = 'ACTIVE' AND cs.session_status = 'HELD' AND ROWNUM = 1;
    v_att_new := CASE WHEN v_att_original = 'PRESENT' THEN 'ABSENT' ELSE 'PRESENT' END;
    pr_record_attendance(v_att_faculty, v_att_enrollment, v_session, v_att_new);
    SELECT attendance_status INTO v_att_actual FROM attendance
    WHERE enrollment_id = v_att_enrollment AND session_id = v_session;
    IF v_att_actual <> v_att_new THEN RAISE_APPLICATION_ERROR(-20043, 'Attendance procedure failed'); END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: Attendance procedure');

    SELECT cs.session_id, e.enrollment_id, cs.faculty_id
    INTO v_planned_session, v_planned_enrollment, v_planned_faculty
    FROM class_sessions cs JOIN enrollments e ON e.offering_id = cs.offering_id
    WHERE cs.session_status = 'PLANNED' AND e.enrollment_status = 'ACTIVE' AND ROWNUM = 1;
    BEGIN
        pr_record_attendance(v_planned_faculty, v_planned_enrollment, v_planned_session, 'PRESENT');
        RAISE_APPLICATION_ERROR(-20044, 'Attendance accepted for planned session');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE <> -20022 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('PASS: Attendance trigger rejects planned sessions');
    END;
    ROLLBACK TO unihub_test;
    SELECT marks_obtained INTO v_actual FROM marks
    WHERE enrollment_id = v_enrollment AND assessment_id = v_assessment;
    SELECT attendance_status INTO v_att_actual FROM attendance
    WHERE enrollment_id = v_att_enrollment AND session_id = v_session;
    IF v_actual <> v_original OR v_att_actual <> v_att_original THEN
        RAISE_APPLICATION_ERROR(-20045, 'Rollback verification failed');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: Transaction rollback restored original data');
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO unihub_test;
    RAISE;
END;
/
