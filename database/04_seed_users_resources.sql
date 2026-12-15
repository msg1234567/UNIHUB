-- UniHub Phase 3C: demo accounts and sample learning resources.
-- Run once after 03_seed_academic_activity.sql. No deletes or DDL.
-- Password hashes: scrypt$<hex salt>$<hex derived key>.
-- Node.js verification: scryptSync(password, Buffer.from(saltHex, 'hex'), 64)
-- with default N=16384, r=8, p=1; compare using timingSafeEqual.
-- Demo credentials are separately supplied; do not commit them.
DECLARE
    n NUMBER;
BEGIN
    SELECT COUNT(*) INTO n FROM users;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20011, 'USERS not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM resources;
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20011, 'RESOURCES not empty; seed aborted'); END IF;
    SELECT COUNT(*) INTO n FROM course_offerings;
    IF n <> 18 THEN RAISE_APPLICATION_ERROR(-20011, 'Expected 18 offerings'); END IF;
    INSERT INTO users (user_id, login_name, password_hash, user_role, student_id, faculty_id, is_active) VALUES (1, 'st001', 'scrypt$765c0f6aad2107c595386c11f59bab91$cb8e746cfbf2fad74232abb9c5b6d73c296f667071b8f4c74d62e414935094db011e6b13592cb6dae607a150cd17793c23c80b3726878db6eb307e2fa6a23d4b', 'STUDENT', 'ST051', NULL, 'Y');
    INSERT INTO users (user_id, login_name, password_hash, user_role, student_id, faculty_id, is_active) VALUES (2, 'f001', 'scrypt$f552c379fb1d82b87041eaa9b16852ea$814e464351152046de7986bf8269658189eece9f6a0d51f56330231891c28a3cfd4fdf932253d203d46726c8e521c6da12f06eead99ae6e87298ae5f5aa61e77', 'FACULTY', NULL, 'F001', 'Y');
    INSERT INTO users (user_id, login_name, password_hash, user_role, student_id, faculty_id, is_active) VALUES (3, 'admin', 'scrypt$23199018317c35089bceac92d74c4acb$d8bab28bd11ab741940d20306f86ec713b92a3c2d08899846cfb8b2f901aec2c7487bbe2a82d73ca144fd0d3ace8cc05455b726cf2015bbc31a08f8f75acd853', 'ADMIN', NULL, NULL, 'Y');
    -- A sample study guide is shared across all three M.Tech. CSE subgroup offerings of each Sem 1 course.
    INSERT INTO resources (resource_id, offering_id, faculty_id, resource_title, resource_type, resource_url)
    SELECT o.offering_id, o.offering_id, t.faculty_id,
           c.course_name || ' - M.Tech. Revision Guide', 'NOTES',
           '/resources/' || c.course_code || '-notes.md'
    FROM course_offerings o
    JOIN courses c ON c.course_code = o.course_code
    JOIN teaching_assignments t ON t.offering_id = o.offering_id AND t.teaching_role = 'THEORY'
    WHERE o.term_id = 1
      AND c.course_code IN ('PCS108','PCS206','PCS111','PCS113','PCS114','PHU004');
    SELECT COUNT(*) INTO n FROM users;
    IF n <> 3 THEN RAISE_APPLICATION_ERROR(-20012, 'Expected 3 users'); END IF;
    SELECT COUNT(*) INTO n FROM resources;
    IF n <> 18 THEN RAISE_APPLICATION_ERROR(-20012, 'Expected 18 resource entries'); END IF;
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/
SELECT user_role, COUNT(*) AS account_count FROM users GROUP BY user_role ORDER BY user_role;
SELECT 'USERS' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL SELECT 'RESOURCES', COUNT(*) FROM resources;
