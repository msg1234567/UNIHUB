UniHub
Centralized Academic Management System with AI SQL Copilot

Full-stack web application · Oracle SQL & PL/SQL · AI-powered data retrieval

UniHub is a full-stack academic management prototype that brings attendance, examination results, courses, timetables and learning resources into one role-based portal. Its foundation is a relational Oracle SQL database, extended with PL/SQL business logic and an AI-assisted natural-language interface for academic data retrieval.

The project was inspired by the inconvenience of switching between separate academic portals. The application is an independent prototype with demonstration data, rather than an official university application or a live integration with Moodle or PeopleSoft.
Highlights
Database scope 	Baseline
Students 	137
Demonstration faculty 	12
Courses in the catalogue 	28
Course enrollments 	822
Attendance records 	50,416
Assessment marks records 	1,644
Total records across all tables 	55,494
Relational tables / SQL views 	16 / 6
PL/SQL functions / procedures / triggers 	3 / 2 / 4

These figures describe the original demonstration dataset, not current university records.
Features
Student portal 	Faculty portal 	Administrator portal
Academic dashboard and profile 	Assigned courses and student directory 	Institutional overview and database statistics
Course-wise attendance and results 	Attendance and marks analysis 	Student, faculty and course directories
Timetable and learning resources 	Subgroup comparisons and teaching timetable 	Course allocations
Attendance What-If Planner 	Scoped AI SQL Copilot 	Faculty catalogue CRUD
Personal AI SQL Copilot 	Academic records available in read-only mode 	Role-based administrative access
Attendance What-If Planner

Students can simulate future attendance without modifying their actual records. The planner calls Oracle PL/SQL functions to calculate:

    Projected attendance after attending or missing future class units.
    Minimum additional attended units required to reach a chosen threshold.
    Maximum additional class units that can be missed while maintaining the threshold.

For example, a student who has attended 71 out of 80 recorded units has 88.75% attendance. Missing five additional units would reduce projected attendance to 83.53%.

The planner accounts for the remaining schedule. Attendance thresholds and unit weighting are demonstration assumptions, not verified university policy.
AI SQL Copilot

Students and faculty can ask supported academic questions in natural language instead of manually navigating multiple pages or writing SQL.

Example student questions

    What is my DBMS attendance?
    Show my overall attendance.
    Which subject has my lowest attendance?
    Show subjects with pending EST marks.

Example faculty questions

    Show students with attendance below 75%.
    Show the top five students by MST marks.
    Find students with attendance below 75% and MST marks above 20.

The Copilot returns a dynamic results table, the generated SQL, an interpreted query plan and execution timing. Optional browser voice input populates the question field for review before submission.

Importantly, Gemini does not execute arbitrary SQL. It interprets the question as a structured query plan; the backend validates that plan and builds an approved, parameterized, read-only Oracle query. The authenticated user's identity determines the permitted data scope.
Technology stack
Layer 	Technologies
Frontend 	React, Vite, React Router, Axios, Recharts, CSS Modules
Backend 	Node.js 22, Express, REST APIs
Database 	Oracle FreeSQL, Oracle SQL, PL/SQL
Connectivity 	node-oracledb Thin driver, connection pooling
AI 	Google Gemini API, @google/genai SDK
Authentication 	HTTP-only session cookies, scrypt password hashing, role checks
Architecture

flowchart LR
    U["Student / Faculty / Admin"] --> R["React + Vite"]
    R <-->|"REST API + session cookie"| E["Node.js + Express"]
    E --> A["Authentication and role checks"]
    A --> Q["Parameterized SQL / PL/SQL"]
    Q <-->|"Connection pool"| O[("Oracle Database")]
    A --> P["Copilot request validation"]
    P --> G["Gemini API"]
    G --> V["Validate structured query plan"]
    V --> Q

The frontend communicates with the Express API; only the backend connects to Oracle or Gemini. SQL queries and role restrictions are enforced server-side. The application uses a connection pool to avoid opening a new database connection for each request.
Database design

UniHub separates the academic master data from transactional records and uses bridge tables to represent many-to-many relationships.

erDiagram
    PROGRAMMES ||--o{ SUBGROUPS : contains
    PROGRAMMES ||--o{ COURSES : offers
    SUBGROUPS ||--o{ STUDENTS : includes
    SUBGROUPS ||--o{ COURSE_OFFERINGS : receives
    COURSES ||--o{ COURSE_OFFERINGS : delivered_as
    ACADEMIC_TERMS ||--o{ COURSE_OFFERINGS : schedules
    STUDENTS ||--o{ ENROLLMENTS : registers
    COURSE_OFFERINGS ||--o{ ENROLLMENTS : includes
    FACULTY ||--o{ TEACHING_ASSIGNMENTS : teaches
    COURSE_OFFERINGS ||--o{ TEACHING_ASSIGNMENTS : assigns
    TEACHING_ASSIGNMENTS ||--o{ TIMETABLE : schedules
    TEACHING_ASSIGNMENTS ||--o{ CLASS_SESSIONS : conducts
    TIMETABLE o|--o{ CLASS_SESSIONS : generates
    ENROLLMENTS ||--o{ ATTENDANCE : records
    CLASS_SESSIONS ||--o{ ATTENDANCE : tracks
    TEACHING_ASSIGNMENTS ||--o{ ASSESSMENTS : sets
    ASSESSMENTS ||--o{ MARKS : contains
    ENROLLMENTS ||--o{ MARKS : earns
    TEACHING_ASSIGNMENTS ||--o{ RESOURCES : publishes
    STUDENTS o|--o| USERS : linked_account
    FACULTY o|--o| USERS : linked_account

Conceptual relationship diagram; the DDL scripts define the exact keys and constraints. Administrator accounts have neither a student nor a faculty association.
DBMS concepts demonstrated
Concept 	Application in UniHub
Primary and foreign keys 	Identify entities and enforce valid academic relationships.
Composite keys and constraints 	Prevent duplicate marks/attendance and cross-offering associations.
Normalization 	Separate student, course, faculty and activity data; resolve many-to-many relationships using bridge tables.
Joins and subqueries 	Combine academic records and retrieve comparative performance data.
Aggregation, GROUP BY and HAVING 	Summarize attendance, class sizes and performance trends.
SQL views 	Provide reusable student, faculty and term summaries.
PL/SQL functions 	Calculate attendance scenarios and recovery requirements.
Stored procedures 	Validate and record marks and attendance using MERGE.
Triggers 	Enforce assessment limits and class-session attendance rules.
Transactions 	Demonstrate COMMIT, SAVEPOINT and ROLLBACK.
CRUD 	Administrative faculty catalogue operations; SQL-level record manipulation.
Parameterized SQL 	Bind values rather than concatenating untrusted input.

The schema is mostly normalized, with deliberate repeated offering identifiers in marks and attendance to support composite referential-integrity constraints.
PL/SQL objects
Type 	Object 	Purpose
Function 	fn_project_attendance 	Calculate projected attendance
Function 	fn_units_to_target 	Calculate units needed to reach a threshold
Function 	fn_max_miss_units 	Calculate maximum theoretical missed units
Procedure 	pr_record_marks 	Validate and insert/update assessment scores
Procedure 	pr_record_attendance 	Validate and insert/update attendance
Trigger 	trg_marks_limit 	Reject scores above maximum marks
Trigger 	trg_assessment_max_guard 	Prevent reducing maximum marks below recorded scores
Trigger 	trg_attendance_held 	Reject attendance for non-held sessions
Trigger 	trg_session_status_guard 	Guard session status changes when attendance exists

The two procedures leave transaction control to the caller. Their database implementations are present, but faculty-facing marks and attendance editing is not exposed in the current application.
Example Oracle queries

Find course offerings with more than 25 enrolled students:

SELECT offering_id, COUNT(*) AS total_students
FROM enrollments
GROUP BY offering_id
HAVING COUNT(*) > 25;

Retrieve students within an authenticated faculty member's assigned offerings, filtered by attendance and MST marks:

SELECT student_name, course_name, attendance_percentage, mst_marks
FROM v_faculty_student_summary
WHERE faculty_id = :faculty_id
  AND attendance_percentage < :attendance
  AND mst_marks > :mst
ORDER BY mst_marks DESC;

Execute an attendance projection directly in Oracle:

SELECT fn_project_attendance(71, 80, 0, 5) AS projected_attendance
FROM dual;

The faculty query's bind values are supplied by the authorized backend. In Copilot, the faculty ID comes from the authenticated session, not the model.
Project structure

UniHub/
├── backend/              # Express API, authentication, Oracle and Gemini services
│   ├── server.js
│   ├── db.js
│   └── .env              # Local only — never commit
├── frontend/             # React/Vite application
│   ├── public/
│   ├── src/
│   └── vite.config.js
├── database/             # Schema, seed scripts, views, PL/SQL and SQL tests
├── data/                 # Sanitized synthetic academic data only
├── docs/                 # Public-safe documentation
└── README.md

This is the intended repository layout; keep private local data and configuration outside version control.
Getting started
1. Prerequisites

    Node.js 22 and npm.
    An authorized Oracle FreeSQL account or compatible Oracle schema with network connectivity.
    A Google Gemini API key for the optional AI Copilot.
    The project source and sanitized SQL scripts.

2. Initialize Oracle

Run the following scripts in script mode, in order, on a fresh Oracle schema:
Script 	Purpose
01_create_tables.sql 	Tables and integrity constraints
02_seed_master_data.sql 	Synthetic master data, offerings and enrollments
03_seed_academic_activity.sql 	Sessions, attendance, marks and timetable
04_seed_users_resources.sql 	Demo user entries and learning resource metadata
05_create_views.sql 	Reporting views
06_plsql_operations.sql 	Functions, procedures and triggers
09_add_demo_enrollment_ids.sql 	Synthetic institutional enrollment identifiers (if supplied)

The optional 07_test_plsql.sql and 08_complex_queries.sql validate database logic and demonstrate advanced queries. Read the script instructions before running them.

If the enrollment-ID migration is not included and the column does not yet exist, apply it once on the synthetic schema:

ALTER TABLE students ADD (
    institution_enrollment_no VARCHAR2(20)
    CONSTRAINT uq_uh_inst_enroll UNIQUE
);

UPDATE students
SET institution_enrollment_no = 'DEMO-' || student_id;

COMMIT;

Do not run the private real-student identity mapping script. Do not rerun the entire initialization against an existing populated schema.
3. Configure and start the backend

From the repository root, open a terminal:

cd backend
npm install

Create a local backend/.env file using your own values:

DB_USER=your_oracle_username
DB_PASSWORD=your_oracle_password
DB_CONNECTION_STRING=your_host:1521/your_service
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=your_enabled_gemini_model

Use the connection string supplied by your Oracle account. Select a model available to your Gemini API project; regular non-AI pages do not require a Gemini API key.

node server.js

The backend normally runs at http://localhost:5000. Check http://localhost:5000/api/health for database connectivity.
4. Start the frontend

In a second terminal, from the repository root:

cd frontend
npm install
npm run dev

Open http://localhost:3000, or the exact URL printed by Vite. The Vite proxy forwards /api requests to the backend on port 5000. Keep both terminals running.
5. Configure local demonstration logins

The sanitized public SQL archive intentionally disables demo accounts and excludes the original password hashes. On your own synthetic development schema, first inspect the users:

SELECT login_name, user_role, is_active
FROM users;

Generate a new random password and compatible scrypt hash locally using Node.js:

node -e "const c=require('node:crypto'); const p=c.randomBytes(18).toString('base64url'); const s=c.randomBytes(16); console.log('Password:',p); console.log('Hash:', ['scrypt',s.toString('hex'),c.scryptSync(p,s,64).toString('hex')].join(String.fromCharCode(36)))"

For each demo account you want to activate, generate a separate password/hash pair and update its row using the Oracle worksheet. For example, if the student demo login is st001:

UPDATE users
SET password_hash = 'PASTE_GENERATED_HASH_HERE',
    is_active = 'Y'
WHERE LOWER(login_name) = 'st001';

COMMIT;

Use the generated password to sign in. Repeat for the faculty and administrator demo accounts if present. Keep the passwords and hashes private. This is local demo setup, not a public registration flow.
Selected REST API endpoints
Method 	Endpoint 	Purpose
POST 	/api/auth/login 	Authenticate
GET 	/api/auth/me 	Restore session
POST 	/api/auth/logout 	End session
GET 	/api/student/dashboard 	Personal academic overview
POST 	/api/student/attendance-planner 	Calculate attendance scenarios
GET 	/api/faculty/students 	Scoped student filtering
GET 	/api/admin/dashboard 	Database statistics
GET / POST 	/api/admin/faculty 	List and create faculty records
PATCH / DELETE 	/api/admin/faculty/:id 	Update and delete faculty records
POST 	/api/ai/query 	Execute validated academic query
Testing and results

Development validation included:

    Successful creation of 16 relational tables, six views and nine PL/SQL objects.
    Successful student, faculty and administrator login and dashboard retrieval.
    Six reported PL/SQL validation checks and 15 original local Copilot validation checks passing.
    A live student overall-attendance query returning one term-summary row.
    A live faculty compound query returning 19 matching demonstration records for attendance below 75% and MST marks above 20.

These are development observations from the original project, not a comprehensive automated test suite or production readiness certification.
Security and responsible data use

    Student accounts are scoped to their own records; faculty accounts are scoped to assigned offerings.
    The AI path only permits validated read-only queries with bound parameters.
    Database credentials and Gemini API keys stay on the backend.
    Do not publish private student rosters, actual enrollment numbers, identifying screenshots or real academic records.
    Before making this repository public, ensure all shared datasets are synthetic and remove hardcoded demo passwords, private hashes and credentials from source, documentation and Git history.

At minimum, the repository's .gitignore should exclude:

node_modules/
dist/
.env
.env.*
!.env.example
*.log
09_update_student_identities_PRIVATE.sql
*Login_Credentials*.txt
demo_login_credentials.txt

Keep any private spreadsheets, identity maps and credentials outside the repository, regardless of their filenames. If a secret has already been committed, rotate it; deleting it from the latest commit alone is insufficient.
Current limitations and future scope

    The course catalogue spans multiple semesters; detailed academic activity is limited to the initial demonstration term.
    Copilot supports a restricted range of academic questions. Arbitrary conversation, complex unsupported filters and some spelling or voice-transcription cases may fail.
    Faculty marks/attendance editing and administrator student registration are future improvements.
    Further work includes improved natural-language coverage, audit logging, persistent sessions, verified academic policies, expanded semester data and secure production deployment.

Original contributors

    Mehar Singh Gurdatta

Development combined relational database design, full-stack implementation, AI-assisted development and SQL validation. Anyone extending the project should document their own contributions separately.
References

    Oracle Database Documentation
    node-oracledb Documentation
    Gemini API Documentation
    React Documentation
    Express Documentation

UniHub — One academic portal, one relational database, smarter access to academic information.

