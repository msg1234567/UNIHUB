-- UniHub M.Tech. CSE | Master Data Seed (TIET 2025 Course Scheme & Syllabus)
-- Synthetic M.Tech. CSE student & faculty roster (75 students across 3 subgroups).
-- Includes Mehar Singh Gurdatta (ST051, Roll No. 8026320051) in subgroup 1MT3.
-- Run once on empty tables. If any insert fails, the block rolls back all inserts.
DECLARE
    n NUMBER;
    PROCEDURE add_student(p_id VARCHAR2, p_name VARCHAR2, p_group NUMBER, p_roll VARCHAR2) IS
    BEGIN
        INSERT INTO students (student_id, student_name, subgroup_id, institution_enrollment_no)
        VALUES (p_id, p_name, p_group, p_roll);
    END;
BEGIN
    SELECT COUNT(*) INTO n FROM PROGRAMMES;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'PROGRAMMES is not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM ACADEMIC_TERMS;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'ACADEMIC_TERMS is not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM SUBGROUPS;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'SUBGROUPS is not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM STUDENTS;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'STUDENTS is not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM COURSES;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'COURSES is not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM FACULTY;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'FACULTY is not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM COURSE_OFFERINGS;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'COURSE_OFFERINGS is not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM TEACHING_ASSIGNMENTS;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'TEACHING_ASSIGNMENTS is not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM ENROLLMENTS;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20001, 'ENROLLMENTS is not empty; seed aborted'); END IF;

    -- 1. Programme & Current Term
    INSERT INTO programmes (programme_id, programme_name, duration_semesters)
    VALUES ('MTECH-CSE', 'M.Tech. Computer Science & Engineering', 4);

    INSERT INTO academic_terms (term_id, academic_year, term_name, start_date, end_date)
    VALUES (1, '2026-2027', 'ODD', DATE '2026-08-03', DATE '2026-12-31');

    -- 2. Three M.Tech. CSE Subgroups (2026 intake)
    INSERT INTO subgroups (subgroup_id, programme_id, intake_year, subgroup_code) VALUES (1, 'MTECH-CSE', 2026, '1MT1');
    INSERT INTO subgroups (subgroup_id, programme_id, intake_year, subgroup_code) VALUES (2, 'MTECH-CSE', 2026, '1MT2');
    INSERT INTO subgroups (subgroup_id, programme_id, intake_year, subgroup_code) VALUES (3, 'MTECH-CSE', 2026, '1MT3');

    -- 3. 75 Synthetic M.Tech. CSE Students (Roll Nos. 8026320001 - 8026320075)
    -- Subgroup 1MT1 (25 students)
    add_student('ST001', 'Aarav Sharma', 1, '8026320001');
    add_student('ST002', 'Aditi Kulkarni', 1, '8026320002');
    add_student('ST003', 'Akashdeep Singh', 1, '8026320003');
    add_student('ST004', 'Amandeep Kaur', 1, '8026320004');
    add_student('ST005', 'Ananya Deshmukh', 1, '8026320005');
    add_student('ST006', 'Aniket Bansal', 1, '8026320006');
    add_student('ST007', 'Anmolpreet Kaur', 1, '8026320007');
    add_student('ST008', 'Arjun Malhotra', 1, '8026320008');
    add_student('ST009', 'Arshdeep Gill', 1, '8026320009');
    add_student('ST010', 'Avneet Kaur Sandhu', 1, '8026320010');
    add_student('ST011', 'Ayush Verma', 1, '8026320011');
    add_student('ST012', 'Bhavya Jindal', 1, '8026320012');
    add_student('ST013', 'Chirag Gupta', 1, '8026320013');
    add_student('ST014', 'Devansh Chopra', 1, '8026320014');
    add_student('ST015', 'Divya Nair', 1, '8026320015');
    add_student('ST016', 'Ekjot Singh', 1, '8026320016');
    add_student('ST017', 'Gaurav Singla', 1, '8026320017');
    add_student('ST018', 'Gunjan Arora', 1, '8026320018');
    add_student('ST019', 'Harmanpreet Singh', 1, '8026320019');
    add_student('ST020', 'Harshita Goyal', 1, '8026320020');
    add_student('ST021', 'Ishaan Bhatia', 1, '8026320021');
    add_student('ST022', 'Jasleen Kaur', 1, '8026320022');
    add_student('ST023', 'Kabir Khanna', 1, '8026320023');
    add_student('ST024', 'Kanika Sethi', 1, '8026320024');
    add_student('ST025', 'Kartikeya Joshi', 1, '8026320025');

    -- Subgroup 1MT2 (25 students)
    add_student('ST026', 'Komalpreet Kaur', 2, '8026320026');
    add_student('ST027', 'Kunal Mahajan', 2, '8026320027');
    add_student('ST028', 'Lakshay Garg', 2, '8026320028');
    add_student('ST029', 'Manav Kapoor', 2, '8026320029');
    add_student('ST030', 'Manpreet Singh Brar', 2, '8026320030');
    add_student('ST031', 'Meera Iyer', 2, '8026320031');
    add_student('ST032', 'Mohit Sood', 2, '8026320032');
    add_student('ST033', 'Muskan Aggarwal', 2, '8026320033');
    add_student('ST034', 'Nandini Thakur', 2, '8026320034');
    add_student('ST035', 'Navjot Singh Sidhu', 2, '8026320035');
    add_student('ST036', 'Nikhil Bhardwaj', 2, '8026320036');
    add_student('ST037', 'Nimrat Kaur', 2, '8026320037');
    add_student('ST038', 'Palak Mittal', 2, '8026320038');
    add_student('ST039', 'Parthiv Rao', 2, '8026320039');
    add_student('ST040', 'Prabhjot Singh', 2, '8026320040');
    add_student('ST041', 'Pranav Chawla', 2, '8026320041');
    add_student('ST042', 'Priya Tiwari', 2, '8026320042');
    add_student('ST043', 'Raghavendra Menon', 2, '8026320043');
    add_student('ST044', 'Rajveer Singh Grewal', 2, '8026320044');
    add_student('ST045', 'Rhea Kapoor', 2, '8026320045');
    add_student('ST046', 'Rishabh Saxena', 2, '8026320046');
    add_student('ST047', 'Rohan Malhotra', 2, '8026320047');
    add_student('ST048', 'Saanvi Mehta', 2, '8026320048');
    add_student('ST049', 'Sahil Bedi', 2, '8026320049');
    add_student('ST050', 'Samarth Luthra', 2, '8026320050');

    -- Subgroup 1MT3 (25 students, including Mehar Singh Gurdatta)
    add_student('ST051', 'Mehar Singh Gurdatta', 3, '8026320051');
    add_student('ST052', 'Sanya Duggal', 3, '8026320052');
    add_student('ST053', 'Sehajpreet Kaur', 3, '8026320053');
    add_student('ST054', 'Shashank Pandey', 3, '8026320054');
    add_student('ST055', 'Shivam Tandon', 3, '8026320055');
    add_student('ST056', 'Shreya Banerjee', 3, '8026320056');
    add_student('ST057', 'Siddharth Kohli', 3, '8026320057');
    add_student('ST058', 'Simranjeet Kaur', 3, '8026320058');
    add_student('ST059', 'Sneha Chauhan', 3, '8026320059');
    add_student('ST060', 'Sukhmanpreet Singh', 3, '8026320060');
    add_student('ST061', 'Tanishq Grover', 3, '8026320061');
    add_student('ST062', 'Tanvi Sharma', 3, '8026320062');
    add_student('ST063', 'Taranjot Singh', 3, '8026320063');
    add_student('ST064', 'Udayvir Gill', 3, '8026320064');
    add_student('ST065', 'Utkarsh Mishra', 3, '8026320065');
    add_student('ST066', 'Vaibhav Goel', 3, '8026320066');
    add_student('ST067', 'Vanshika Puri', 3, '8026320067');
    add_student('ST068', 'Varun Ahluwalia', 3, '8026320068');
    add_student('ST069', 'Vidushi Jain', 3, '8026320069');
    add_student('ST070', 'Vikramaditya Rana', 3, '8026320070');
    add_student('ST071', 'Yashika Walia', 3, '8026320071');
    add_student('ST072', 'Yuvraj Singh Sekhon', 3, '8026320072');
    add_student('ST073', 'Zoya Khan', 3, '8026320073');
    add_student('ST074', 'Aryan Dhillon', 3, '8026320074');
    add_student('ST075', 'Neha Vashisht', 3, '8026320075');

    -- 4. Full 4-Semester M.Tech. (ME CSE 2025) Course Catalogue (23 courses)
    -- Semester I (Total Credits: 22)
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS108', 'MTECH-CSE', 'Advanced Data Structures', 1, 4, 3, 0, 2, 'CORE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS206', 'MTECH-CSE', 'Machine Learning', 1, 4, 3, 0, 2, 'CORE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS111', 'MTECH-CSE', 'Software Project Management', 1, 4, 3, 0, 2, 'CORE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS113', 'MTECH-CSE', 'Linear Algebra and Applied Statistical Methods', 1, 4, 3, 0, 2, 'CORE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS114', 'MTECH-CSE', 'Data Science', 1, 4, 3, 0, 2, 'CORE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PHU004', 'MTECH-CSE', 'Research Methodology, Ethics and IPR', 1, 2, 2, 0, 0, 'CORE');

    -- Semester II Core (16 credits) + Elective-I & Elective-II Baskets (8 credits taken = 24 credits)
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS220', 'MTECH-CSE', 'Multimedia Processing', 2, 4, 3, 0, 2, 'CORE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS222', 'MTECH-CSE', 'Deep Learning', 2, 4, 3, 0, 2, 'CORE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS109', 'MTECH-CSE', 'Advanced Algorithms', 2, 4, 3, 0, 2, 'CORE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS223', 'MTECH-CSE', 'Advanced Computer Networks', 2, 4, 3, 0, 2, 'CORE');
    -- Elective-I
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS212', 'MTECH-CSE', 'Secure Coding', 2, 4, 3, 0, 2, 'ELECTIVE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS217', 'MTECH-CSE', 'Continuous Delivery and DevOps', 2, 4, 3, 0, 2, 'ELECTIVE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS221', 'MTECH-CSE', 'Cloud Infrastructure and Services', 2, 4, 3, 0, 2, 'ELECTIVE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS224', 'MTECH-CSE', 'Natural Language Processing', 2, 4, 3, 0, 2, 'ELECTIVE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS225', 'MTECH-CSE', 'Quantum Computing', 2, 4, 3, 0, 2, 'ELECTIVE');
    -- Elective-II
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS210', 'MTECH-CSE', 'Block Chain Technologies', 2, 4, 3, 0, 2, 'ELECTIVE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS226', 'MTECH-CSE', 'Source Code Management', 2, 4, 3, 0, 2, 'ELECTIVE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS252', 'MTECH-CSE', 'GPU Computing', 2, 4, 3, 0, 2, 'ELECTIVE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS227', 'MTECH-CSE', 'Generative AI', 2, 4, 3, 0, 2, 'ELECTIVE');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS228', 'MTECH-CSE', 'Quantum Machine Learning', 2, 4, 3, 0, 2, 'ELECTIVE');

    -- Semester III (Total Credits: 8)
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS397', 'MTECH-CSE', 'Dissertation/Internship Interim Report', 3, 4, NULL, NULL, NULL, 'PROJECT');
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS391', 'MTECH-CSE', 'Seminar', 3, 4, NULL, NULL, NULL, 'PROJECT');

    -- Semester IV (Total Credits: 16)
    INSERT INTO courses (course_code, programme_id, course_name, curriculum_semester, credits, lecture_hours, tutorial_hours, practical_hours, course_type) VALUES ('PCS392', 'MTECH-CSE', 'Project Semester/Dissertation', 4, 16, NULL, NULL, NULL, 'PROJECT');

    -- 5. 12 Synthetic Faculty Members (CSE & Humanities/Research)
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F001', 'Dr. Rajeshwar Sharma', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F002', 'Prof. Gurpreet Kaur', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F003', 'Dr. Ananya Verma', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F004', 'Prof. Manish Kumar', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F005', 'Dr. Harpreet Singh Gill', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F006', 'Prof. Neha Jindal', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F007', 'Dr. Vikramjit Singh', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F008', 'Prof. Pooja Bansal', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F009', 'Dr. Siddharth Arora', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F010', 'Prof. Simranjeet Kaur', 'CSE');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F011', 'Dr. Kavita Malhotra', 'SHSS');
    INSERT INTO faculty (faculty_id, faculty_name, department) VALUES ('F012', 'Prof. Deepak Chhabra', 'SHSS');

    -- 6. Semester I Course Offerings (6 courses x 3 subgroups = 18 offerings)
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (1, 'PCS108', 1, 1);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (2, 'PCS108', 1, 2);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (3, 'PCS108', 1, 3);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (4, 'PCS206', 1, 1);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (5, 'PCS206', 1, 2);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (6, 'PCS206', 1, 3);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (7, 'PCS111', 1, 1);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (8, 'PCS111', 1, 2);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (9, 'PCS111', 1, 3);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (10, 'PCS113', 1, 1);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (11, 'PCS113', 1, 2);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (12, 'PCS113', 1, 3);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (13, 'PCS114', 1, 1);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (14, 'PCS114', 1, 2);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (15, 'PCS114', 1, 3);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (16, 'PHU004', 1, 1);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (17, 'PHU004', 1, 2);
    INSERT INTO course_offerings (offering_id, course_code, term_id, subgroup_id) VALUES (18, 'PHU004', 1, 3);

    -- 7. Teaching Assignments (36 rows: Theory + Lab/Evaluation per offering)
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (1, 'F001', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (1, 'F002', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (2, 'F001', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (2, 'F002', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (3, 'F001', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (3, 'F002', 'LAB');

    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (4, 'F003', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (4, 'F004', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (5, 'F003', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (5, 'F004', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (6, 'F003', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (6, 'F004', 'LAB');

    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (7, 'F005', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (7, 'F006', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (8, 'F005', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (8, 'F006', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (9, 'F005', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (9, 'F006', 'LAB');

    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (10, 'F007', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (10, 'F008', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (11, 'F007', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (11, 'F008', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (12, 'F007', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (12, 'F008', 'LAB');

    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (13, 'F009', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (13, 'F010', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (14, 'F009', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (14, 'F010', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (15, 'F009', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (15, 'F010', 'LAB');

    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (16, 'F011', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (16, 'F012', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (17, 'F011', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (17, 'F012', 'LAB');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (18, 'F011', 'THEORY');
    INSERT INTO teaching_assignments (offering_id, faculty_id, teaching_role) VALUES (18, 'F012', 'LAB');

    -- 8. Enrollments (75 students x 6 courses = 450 rows)
    INSERT INTO enrollments (enrollment_id, student_id, offering_id, enrollment_status, grade_points)
    SELECT ROW_NUMBER() OVER (ORDER BY s.student_id, o.offering_id), s.student_id, o.offering_id, 'ACTIVE', NULL
    FROM students s JOIN course_offerings o ON o.subgroup_id = s.subgroup_id
    WHERE o.term_id = 1;

    -- 9. Post-insert validations
    SELECT COUNT(*) INTO n FROM PROGRAMMES;
    IF n <> 1 THEN RAISE_APPLICATION_ERROR(-20002, 'PROGRAMMES count mismatch'); END IF;
    SELECT COUNT(*) INTO n FROM ACADEMIC_TERMS;
    IF n <> 1 THEN RAISE_APPLICATION_ERROR(-20002, 'ACADEMIC_TERMS count mismatch'); END IF;
    SELECT COUNT(*) INTO n FROM SUBGROUPS;
    IF n <> 3 THEN RAISE_APPLICATION_ERROR(-20002, 'SUBGROUPS count mismatch'); END IF;
    SELECT COUNT(*) INTO n FROM STUDENTS;
    IF n <> 75 THEN RAISE_APPLICATION_ERROR(-20002, 'STUDENTS count mismatch'); END IF;
    SELECT COUNT(*) INTO n FROM COURSES;
    IF n <> 23 THEN RAISE_APPLICATION_ERROR(-20002, 'COURSES count mismatch'); END IF;
    SELECT COUNT(*) INTO n FROM FACULTY;
    IF n <> 12 THEN RAISE_APPLICATION_ERROR(-20002, 'FACULTY count mismatch'); END IF;
    SELECT COUNT(*) INTO n FROM COURSE_OFFERINGS;
    IF n <> 18 THEN RAISE_APPLICATION_ERROR(-20002, 'COURSE_OFFERINGS count mismatch'); END IF;
    SELECT COUNT(*) INTO n FROM TEACHING_ASSIGNMENTS;
    IF n <> 36 THEN RAISE_APPLICATION_ERROR(-20002, 'TEACHING_ASSIGNMENTS count mismatch'); END IF;
    SELECT COUNT(*) INTO n FROM ENROLLMENTS;
    IF n <> 450 THEN RAISE_APPLICATION_ERROR(-20002, 'ENROLLMENTS count mismatch'); END IF;
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/
