-- UniHub | Oracle SQL | Phase 2: relational schema
-- Run once in your personal FreeSQL schema using Run Script.
-- No DROP statements: existing tables (including EMP) are not modified.
-- All identifiers in the demo dataset must be fictional.

-- 1. Programme catalogue
CREATE TABLE programmes (
    programme_id VARCHAR2(12) PRIMARY KEY,
    programme_name VARCHAR2(100) NOT NULL,
    duration_semesters NUMBER(2) NOT NULL CHECK (duration_semesters > 0)
);

-- 2. Academic calendar terms (calendar term, not student semester number)
CREATE TABLE academic_terms (
    term_id NUMBER(8) PRIMARY KEY,
    academic_year VARCHAR2(9) NOT NULL,
    term_name VARCHAR2(20) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CONSTRAINT uq_uh_term UNIQUE (academic_year, term_name),
    CONSTRAINT ck_uh_term_dates CHECK (end_date >= start_date)
);

-- 3. Cohort/subgroup (e.g. 1MT3 for the 2026 M.Tech. CSE intake)
CREATE TABLE subgroups (
    subgroup_id NUMBER(8) PRIMARY KEY,
    programme_id VARCHAR2(12) NOT NULL REFERENCES programmes(programme_id),
    intake_year NUMBER(4) NOT NULL,
    subgroup_code VARCHAR2(20) NOT NULL,
    CONSTRAINT uq_uh_group UNIQUE (programme_id, intake_year, subgroup_code)
);

-- 4. Student master; programme and intake are obtained via subgroup
CREATE TABLE students (
    student_id VARCHAR2(20) PRIMARY KEY,
    student_name VARCHAR2(120) NOT NULL,
    subgroup_id NUMBER(8) NOT NULL REFERENCES subgroups(subgroup_id),
    institution_enrollment_no VARCHAR2(20) CONSTRAINT uq_uh_inst_enroll UNIQUE
);

-- 5. Course catalogue; a course belongs to one programme in this MVP
CREATE TABLE courses (
    course_code VARCHAR2(12) PRIMARY KEY,
    programme_id VARCHAR2(12) NOT NULL REFERENCES programmes(programme_id),
    course_name VARCHAR2(150) NOT NULL,
    curriculum_semester NUMBER(2) NOT NULL CHECK (curriculum_semester > 0),
    credits NUMBER(4,1) NOT NULL CHECK (credits >= 0),
    lecture_hours NUMBER(2) CHECK (lecture_hours >= 0),
    tutorial_hours NUMBER(2) CHECK (tutorial_hours >= 0),
    practical_hours NUMBER(2) CHECK (practical_hours >= 0),
    course_type VARCHAR2(15) NOT NULL
        CHECK (course_type IN ('CORE','ELECTIVE','BRIDGE','PROJECT','ALTERNATE'))
);

-- 6. Faculty master
CREATE TABLE faculty (
    faculty_id VARCHAR2(20) PRIMARY KEY,
    faculty_name VARCHAR2(120) NOT NULL,
    department VARCHAR2(100) NOT NULL
);

-- 7. User accounts. Passwords must be hashed by the backend, never plaintext.
CREATE TABLE users (
    user_id NUMBER(10) PRIMARY KEY,
    login_name VARCHAR2(100) NOT NULL UNIQUE,
    password_hash VARCHAR2(255) NOT NULL,
    user_role VARCHAR2(10) NOT NULL CHECK (user_role IN ('STUDENT','FACULTY','ADMIN')),
    student_id VARCHAR2(20) UNIQUE REFERENCES students(student_id),
    faculty_id VARCHAR2(20) UNIQUE REFERENCES faculty(faculty_id),
    is_active CHAR(1) DEFAULT 'Y' NOT NULL CHECK (is_active IN ('Y','N')),
    CONSTRAINT ck_uh_user_role_link CHECK (
        (user_role = 'STUDENT' AND student_id IS NOT NULL AND faculty_id IS NULL)
        OR (user_role = 'FACULTY' AND faculty_id IS NOT NULL AND student_id IS NULL)
        OR (user_role = 'ADMIN' AND student_id IS NULL AND faculty_id IS NULL)
    )
);

-- 8. Offerings: a course delivered to a subgroup in a calendar term.
CREATE TABLE course_offerings (
    offering_id NUMBER(10) PRIMARY KEY,
    course_code VARCHAR2(12) NOT NULL REFERENCES courses(course_code),
    term_id NUMBER(8) NOT NULL REFERENCES academic_terms(term_id),
    subgroup_id NUMBER(8) NOT NULL REFERENCES subgroups(subgroup_id),
    CONSTRAINT uq_uh_offering UNIQUE (course_code, term_id, subgroup_id),
    CONSTRAINT uq_uh_offering_group UNIQUE (offering_id, subgroup_id)
);

-- 9. Faculty can teach several offerings and one offering can have several instructors.
CREATE TABLE teaching_assignments (
    offering_id NUMBER(10) NOT NULL REFERENCES course_offerings(offering_id),
    faculty_id VARCHAR2(20) NOT NULL REFERENCES faculty(faculty_id),
    teaching_role VARCHAR2(10) NOT NULL CHECK (teaching_role IN ('THEORY','LAB','BOTH')),
    CONSTRAINT pk_uh_teach PRIMARY KEY (offering_id, faculty_id)
);

-- 10. Enrollments resolve student/course-offering many-to-many relationships.
-- Grade points remain NULL until a final grade is actually assigned.
CREATE TABLE enrollments (
    enrollment_id NUMBER(12) PRIMARY KEY,
    student_id VARCHAR2(20) NOT NULL REFERENCES students(student_id),
    offering_id NUMBER(10) NOT NULL REFERENCES course_offerings(offering_id),
    enrollment_status VARCHAR2(12) DEFAULT 'ACTIVE' NOT NULL
        CHECK (enrollment_status IN ('ACTIVE','COMPLETED','WITHDRAWN')),
    grade_points NUMBER(4,2) CHECK (grade_points BETWEEN 0 AND 10),
    CONSTRAINT uq_uh_enrollment UNIQUE (student_id, offering_id),
    CONSTRAINT uq_uh_enrollment_offer UNIQUE (enrollment_id, offering_id),
    CONSTRAINT ck_uh_grade_status CHECK (grade_points IS NULL OR enrollment_status = 'COMPLETED')
);

-- 11. Weekly schedule. Minutes since midnight, e.g. 08:00 = 480.
-- A lab block can be 100 minutes; attendance units are explicitly configurable.
CREATE TABLE timetable (
    timetable_id NUMBER(10) PRIMARY KEY,
    offering_id NUMBER(10) NOT NULL REFERENCES course_offerings(offering_id),
    faculty_id VARCHAR2(20) NOT NULL,
    weekday_no NUMBER(1) NOT NULL CHECK (weekday_no BETWEEN 1 AND 7),
    start_minute NUMBER(4) NOT NULL CHECK (start_minute BETWEEN 0 AND 1439),
    end_minute NUMBER(4) NOT NULL CHECK (end_minute BETWEEN 1 AND 1440),
    session_type VARCHAR2(10) NOT NULL CHECK (session_type IN ('LECTURE','LAB','TUTORIAL')),
    room_no VARCHAR2(30),
    attendance_units NUMBER(2) DEFAULT 1 NOT NULL CHECK (attendance_units > 0),
    CONSTRAINT ck_uh_timetable_time CHECK (end_minute > start_minute),
    CONSTRAINT fk_uh_timetable_teacher FOREIGN KEY (offering_id, faculty_id)
        REFERENCES teaching_assignments(offering_id, faculty_id),
    CONSTRAINT uq_uh_timetable_slot UNIQUE (offering_id, weekday_no, start_minute),
    CONSTRAINT uq_uh_timetable_offer UNIQUE (timetable_id, offering_id)
);

-- 12. Actual or planned dated class sessions, including cancellations.
CREATE TABLE class_sessions (
    session_id NUMBER(12) PRIMARY KEY,
    offering_id NUMBER(10) NOT NULL REFERENCES course_offerings(offering_id),
    timetable_id NUMBER(10),
    faculty_id VARCHAR2(20) NOT NULL,
    start_at TIMESTAMP NOT NULL,
    end_at TIMESTAMP NOT NULL,
    session_type VARCHAR2(10) NOT NULL CHECK (session_type IN ('LECTURE','LAB','TUTORIAL')),
    session_status VARCHAR2(10) DEFAULT 'PLANNED' NOT NULL
        CHECK (session_status IN ('PLANNED','HELD','CANCELLED')),
    attendance_units NUMBER(2) DEFAULT 1 NOT NULL CHECK (attendance_units > 0),
    CONSTRAINT ck_uh_session_time CHECK (end_at > start_at),
    CONSTRAINT fk_uh_session_teacher FOREIGN KEY (offering_id, faculty_id)
        REFERENCES teaching_assignments(offering_id, faculty_id),
    CONSTRAINT fk_uh_session_schedule FOREIGN KEY (timetable_id, offering_id)
        REFERENCES timetable(timetable_id, offering_id),
    CONSTRAINT uq_uh_session_slot UNIQUE (offering_id, start_at),
    CONSTRAINT uq_uh_session_offer UNIQUE (session_id, offering_id)
);

-- 13. Attendance: exactly one recorded status per enrollment and session.
-- No row means unrecorded, not absent. Composite FKs enforce same offering.
CREATE TABLE attendance (
    enrollment_id NUMBER(12) NOT NULL,
    session_id NUMBER(12) NOT NULL,
    offering_id NUMBER(10) NOT NULL,
    attendance_status VARCHAR2(8) NOT NULL CHECK (attendance_status IN ('PRESENT','ABSENT')),
    CONSTRAINT pk_uh_attendance PRIMARY KEY (enrollment_id, session_id),
    CONSTRAINT fk_uh_att_enroll FOREIGN KEY (enrollment_id, offering_id)
        REFERENCES enrollments(enrollment_id, offering_id),
    CONSTRAINT fk_uh_att_session FOREIGN KEY (session_id, offering_id)
        REFERENCES class_sessions(session_id, offering_id)
);

-- 14. Flexible assessment definitions. Default: MST 30, EST 40, QUIZ 15, LAB/PROJECT 15.
CREATE TABLE assessments (
    assessment_id NUMBER(12) PRIMARY KEY,
    offering_id NUMBER(10) NOT NULL REFERENCES course_offerings(offering_id),
    faculty_id VARCHAR2(20) NOT NULL,
    assessment_name VARCHAR2(100) NOT NULL,
    assessment_type VARCHAR2(12) NOT NULL
        CHECK (assessment_type IN ('MST','EST','QUIZ','LAB','PROJECT','ASSIGNMENT')),
    max_marks NUMBER(6,2) NOT NULL CHECK (max_marks > 0 AND max_marks <= 100),
    assessment_date DATE,
    CONSTRAINT fk_uh_assess_teacher FOREIGN KEY (offering_id, faculty_id)
        REFERENCES teaching_assignments(offering_id, faculty_id),
    CONSTRAINT uq_uh_assess_name UNIQUE (offering_id, assessment_name),
    CONSTRAINT uq_uh_assess_offer UNIQUE (assessment_id, offering_id)
);

-- 15. Marks. Missing/unpublished scores are not automatically zero.
-- The assessment-specific upper bound is enforced in a later PL/SQL trigger.
CREATE TABLE marks (
    enrollment_id NUMBER(12) NOT NULL,
    assessment_id NUMBER(12) NOT NULL,
    offering_id NUMBER(10) NOT NULL,
    marks_obtained NUMBER(6,2) NOT NULL CHECK (marks_obtained BETWEEN 0 AND 100),
    CONSTRAINT pk_uh_marks PRIMARY KEY (enrollment_id, assessment_id),
    CONSTRAINT fk_uh_marks_enroll FOREIGN KEY (enrollment_id, offering_id)
        REFERENCES enrollments(enrollment_id, offering_id),
    CONSTRAINT fk_uh_marks_assess FOREIGN KEY (assessment_id, offering_id)
        REFERENCES assessments(assessment_id, offering_id)
);

-- 16. Academic resource metadata and authorized links (not entire PDF files).
CREATE TABLE resources (
    resource_id NUMBER(12) PRIMARY KEY,
    offering_id NUMBER(10) NOT NULL REFERENCES course_offerings(offering_id),
    faculty_id VARCHAR2(20) NOT NULL,
    resource_title VARCHAR2(200) NOT NULL,
    resource_type VARCHAR2(15) NOT NULL
        CHECK (resource_type IN ('NOTES','PYQ','SYLLABUS','ASSIGNMENT','OTHER')),
    resource_url VARCHAR2(1000) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT fk_uh_resource_teacher FOREIGN KEY (offering_id, faculty_id)
        REFERENCES teaching_assignments(offering_id, faculty_id)
);

-- Verification: expect 16 rows for the UniHub tables, independent of existing tables.
SELECT table_name
FROM user_tables
WHERE table_name IN (
    'PROGRAMMES','ACADEMIC_TERMS','SUBGROUPS','STUDENTS','COURSES','FACULTY','USERS',
    'COURSE_OFFERINGS','TEACHING_ASSIGNMENTS','ENROLLMENTS','TIMETABLE','CLASS_SESSIONS',
    'ATTENDANCE','ASSESSMENTS','MARKS','RESOURCES'
)
ORDER BY table_name;