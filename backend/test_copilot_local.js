'use strict';
const assert = require('node:assert/strict');
const { buildQuery } = require('./sqlBuilder');
const { sanitizeQuestion, semesterFromQuestion, localInterpretQuestion } = require('./aiService');

const faculty = { role: 'FACULTY', facultyId: 'F001' };
const student = { role: 'STUDENT', studentId: 'ST051' };
const base = { kind: 'students', course: 'ALL', subgroup: 'ALL', filters: [], pending: 'none', sort: 'default', direction: 'asc', limit: 100 };

const checks = [
  ['Faculty compound filter uses binds and role scope', () => {
    const r = buildQuery({ ...base, filters: [{ field: 'attendance_percentage', op: 'lt', value: 75 }, { field: 'mst_marks', op: 'gt', value: 20 }] }, faculty);
    assert.match(r.sql, /v.faculty_id = :scope_id/);
    assert.match(r.sql, /v.attendance_percentage < :f0/);
    assert.match(r.sql, /v.mst_marks > :f1/);
    assert.equal(r.binds.f0, 75);
    assert.equal(r.binds.scope_id, 'F001');
    assert.equal(r.publicBinds.scope_id, undefined);
  }],
  ['Student cannot select faculty report', () => assert.throws(() => buildQuery(base, student))],
  ['Student own-course scope (M.Tech. PCS108)', () => assert.match(buildQuery({ ...base, kind: 'courses', course: 'PCS108' }, student).sql, /v.student_id = :scope_id/)],
  ['Student own-course scope (Sem 4 PCS392)', () => assert.match(buildQuery({ ...base, kind: 'courses', course: 'PCS392' }, student).sql, /v.course_code = :course/)],
  ['Admin blocked', () => assert.throws(() => buildQuery(base, { role: 'ADMIN' }))],
  ['Injected field blocked', () => assert.throws(() => buildQuery({ ...base, filters: [{ field: 'x; DELETE', op: 'eq', value: 1 }] }, faculty))],
  ['Injected course blocked', () => assert.throws(() => buildQuery({ ...base, course: "PCS108' OR 1=1" }, faculty))],
  ['Invalid limits blocked', () => assert.throws(() => buildQuery({ ...base, limit: 1000 }, faculty))],
  ['Out-of-range MST blocked', () => assert.throws(() => buildQuery({ ...base, filters: [{ field: 'mst_marks', op: 'gt', value: 90 }] }, faculty))],
  ['Academic question passes', () => assert.equal(sanitizeQuestion('Show students with attendance below 75% and MST marks above 20.'), 'show students with attendance below 75 percent and mst marks above 20')],
  ['Enrollment identifier blocked (8026320051)', () => assert.throws(() => sanitizeQuestion('show student 8026320051'))],
  ['Unrecognized name blocked', () => assert.throws(() => sanitizeQuestion('show student Exampleperson'))],
  ['Subgroup summary scoped (1MT3)', () => assert.match(buildQuery({ ...base, kind: 'groups', subgroup: '1MT3' }, faculty).sql, /GROUP BY v.term_id/)],
  ['Term summary scoped', () => assert.match(buildQuery({ ...base, kind: 'term' }, student).sql, /v_student_term_summary/)],
  ['Pending results use IS NULL', () => assert.match(buildQuery({ ...base, kind: 'courses', pending: 'est_marks' }, student).sql, /v.est_marks IS NULL/)],
  ['Extra model property rejected', () => assert.throws(() => buildQuery({ ...base, sql: 'DELETE FROM students' }, faculty))],
  ['sem1 Data Science normalized', () => assert.equal(sanitizeQuestion('show my sem1 Data Science MST marks'), 'show my semester 1 data science mst marks')],
  ['First semester normalized', () => assert.equal(semesterFromQuestion(sanitizeQuestion('How much did I score in Machine Learning in first semester?')), 1)],
  ['Spoken semester normalized', () => assert.equal(semesterFromQuestion(sanitizeQuestion('Show my semester one PCS108 MST marks')), 1)],
  ['Spoken thresholds normalized', () => assert.equal(sanitizeQuestion('Show students with attendance below seventy-five percent and MST marks above twenty'), 'show students with attendance below 75 percent and mst marks above 20')],
  ['Spaced course acronym (NLP)', () => assert.equal(sanitizeQuestion('What is my N L P attendance?'), 'what is my nlp attendance')],
  ['Spaced course code (PCS 108)', () => assert.equal(sanitizeQuestion('Show my P C S 108 marks'), 'show my PCS108 marks')],
  ['Spaced subgroup code (1 M T 3)', () => assert.equal(sanitizeQuestion('Show students in 1 M T 3 with attendance below 75%'), 'show students in 1MT3 with attendance below 75 percent')],
  ['Semester is an actual SQL bind', () => {
    const r = buildQuery({ ...base, kind: 'courses', course: 'PCS114', semester: 1 }, student);
    assert.match(r.sql, /v.curriculum_semester = :semester/);
    assert.equal(r.binds.semester, 1);
    assert.equal(r.binds.course, 'PCS114');
    assert.equal(r.binds.scope_id, 'ST051');
  }],
  ['Faculty semester rejected', () => assert.throws(() => buildQuery({ ...base, semester: 1 }, faculty))],
  ['Term aggregate semester rejected', () => assert.throws(() => buildQuery({ ...base, kind: 'term', semester: 1 }, student))],
  ['Invalid semester rejected', () => assert.throws(() => sanitizeQuestion('show my sem9 marks'))],
  ['Multiple semester constraints rejected', () => assert.throws(() => sanitizeQuestion('show my sem1 and sem2 marks'))],
  ['Semester range rejected', () => assert.throws(() => sanitizeQuestion('show my semester 1 to 2 marks'))],
  ['Raw SQL still rejected', () => assert.throws(() => sanitizeQuestion('SELECT * FROM students'))],
  ['Email still rejected', () => assert.throws(() => sanitizeQuestion('show marks for example@example.com'))],
  ['Internal student ID blocked', () => assert.throws(() => sanitizeQuestion('show marks for ST051'))],
  ['Spoken digit sequence blocked', () => assert.throws(() => sanitizeQuestion('show marks for eight zero two six three two zero zero five one'))],
  ['Local fallback: Student Machine Learning attendance', () => {
    const p = localInterpretQuestion(sanitizeQuestion('What is my Machine Learning attendance?'), 'STUDENT');
    assert.equal(p.kind, 'courses');
    assert.equal(p.course, 'PCS206');
    buildQuery(p, student);
  }],
  ['Local fallback: Student overall credits', () => {
    const p = localInterpretQuestion(sanitizeQuestion('How many credits am I studying?'), 'STUDENT');
    assert.equal(p.kind, 'term');
    buildQuery(p, student);
  }],
  ['Local fallback: Student pending EST marks', () => {
    const p = localInterpretQuestion(sanitizeQuestion('Show subjects with pending EST marks.'), 'STUDENT');
    assert.equal(p.kind, 'courses');
    assert.equal(p.pending, 'est_marks');
    buildQuery(p, student);
  }],
  ['Local fallback: Faculty compound filter in 1MT3', () => {
    const p = localInterpretQuestion(sanitizeQuestion('Show students in 1MT3 with attendance below 75% and MST marks above 20.'), 'FACULTY');
    assert.equal(p.kind, 'students');
    assert.equal(p.subgroup, '1MT3');
    assert.equal(p.filters.length, 2);
    buildQuery(p, faculty);
  }],
  ['Local fallback: Faculty subgroup comparison', () => {
    const p = localInterpretQuestion(sanitizeQuestion('Compare attendance across my assigned subgroups.'), 'FACULTY');
    assert.equal(p.kind, 'groups');
    buildQuery(p, faculty);
  }]
];

for (const [name, test] of checks) {
  test();
  console.log('PASS:', name);
}
console.log(`${checks.length} local tests passed (no Gemini or Oracle calls).`);
