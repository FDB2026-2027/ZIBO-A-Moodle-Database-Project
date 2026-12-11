-- ============================================================
-- Foundations of Databases A.Y. 2026-2027 - Homework 3
-- Group ZIBO - "A Moodle Database"
-- File 03_queries.sql : principal queries and constraint tests
-- Run after 01_schema.sql and 02_populate.sql.
-- ============================================================
USE zibo_moodle;

-- ------------------------------------------------------------
-- Query 1. Students who did not submit an assignment.
-- For every assignment whose deadline has passed, list the
-- students enrolled in its course for which NO submission exists.
-- ------------------------------------------------------------
SELECT c.code                                  AS course,
       a.title                                 AS assignment,
       a.due_at,
       CONCAT(u.first_name, ' ', u.last_name)  AS student,
       u.email
FROM assignments a
JOIN courses c      ON c.course_id = a.course_id
JOIN enrollments e  ON e.course_id = a.course_id
                   AND e.role = 'STUDENT'
JOIN users u        ON u.user_id = e.user_id
WHERE a.due_at < NOW()
  AND NOT EXISTS (SELECT 1
                  FROM submissions s
                  WHERE s.assignment_id = a.assignment_id
                    AND s.user_id = e.user_id)
ORDER BY c.code, a.due_at, student;

-- ------------------------------------------------------------
-- Query 2. Late submissions per course.
-- A submission is late when submitted_at > due_at (is_late is not
-- stored, see the redundancy analysis). Every published course
-- is shown, also when it has no late submissions.
-- ------------------------------------------------------------
SELECT c.code                                           AS course,
       c.title,
       COUNT(s.user_id)                                 AS submissions,
       COUNT(CASE WHEN s.submitted_at > a.due_at THEN 1 END) AS late,
       ROUND(100 * COUNT(CASE WHEN s.submitted_at > a.due_at THEN 1 END)
             / NULLIF(COUNT(s.user_id), 0), 1)          AS late_pct
FROM courses c
LEFT JOIN assignments a ON a.course_id = c.course_id
LEFT JOIN submissions s ON s.assignment_id = a.assignment_id
WHERE c.status = 'PUBLISHED'
GROUP BY c.course_id, c.code, c.title
ORDER BY late DESC, c.code;

-- Query 2b. Detail of the late submissions, with the delay.
SELECT c.code                                  AS course,
       a.title                                 AS assignment,
       CONCAT(u.first_name, ' ', u.last_name)  AS student,
       s.submitted_at,
       a.due_at,
       TIMESTAMPDIFF(HOUR, a.due_at, s.submitted_at) AS hours_late
FROM submissions s
JOIN assignments a ON a.assignment_id = s.assignment_id
JOIN courses c     ON c.course_id = a.course_id
JOIN users u       ON u.user_id = s.user_id
WHERE s.submitted_at > a.due_at
ORDER BY c.code, a.due_at, hours_late DESC;

-- ------------------------------------------------------------
-- Query 3. Average grade per assignment.
-- Only graded submissions are averaged (AVG ignores NULL);
-- the percentage makes assignments with different max_points
-- comparable.
-- ------------------------------------------------------------
SELECT c.code                         AS course,
       a.title                        AS assignment,
       a.max_points,
       COUNT(s.grade)                 AS graded,
       ROUND(AVG(s.grade), 2)         AS avg_grade,
       ROUND(100 * AVG(s.grade) / a.max_points, 1) AS avg_pct,
       MIN(s.grade)                   AS min_grade,
       MAX(s.grade)                   AS max_grade
FROM assignments a
JOIN courses c          ON c.course_id = a.course_id
LEFT JOIN submissions s ON s.assignment_id = a.assignment_id
GROUP BY a.assignment_id, c.code, a.title, a.max_points
ORDER BY c.code, a.assignment_id;

-- ------------------------------------------------------------
-- Query 4. Participants per course and role.
-- One row per course with the number of teachers and students;
-- the LEFT JOIN keeps courses without participants.
-- ------------------------------------------------------------
SELECT c.code                                        AS course,
       c.title,
       c.status,
       COUNT(CASE WHEN e.role = 'TEACHER' THEN 1 END) AS teachers,
       COUNT(CASE WHEN e.role = 'STUDENT' THEN 1 END) AS students,
       COUNT(e.user_id)                               AS participants
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.code, c.title, c.status
ORDER BY c.code;

-- Query 4b. Same information as a list of (course, role, count).
SELECT c.code AS course, e.role, COUNT(*) AS participants
FROM courses c
JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.code, e.role
ORDER BY c.code, e.role;

-- ------------------------------------------------------------
-- Query 5. Final grade of the students of a course, computed by
-- the view v_final_grades (result of the redundancy analysis).
-- ------------------------------------------------------------
SELECT course_code, student, graded, missing, pending,
       points, max_points, percentage
FROM v_final_grades
WHERE course_code = 'FDB-101'
ORDER BY percentage DESC;

-- ============================================================
-- Constraint tests: each statement below must FAIL.
-- ============================================================
-- T1 (trigger EC1): Henry is not enrolled in DSA-102.
-- INSERT INTO submissions (user_id, assignment_id, submitted_at)
-- VALUES (8, 4, '2026-10-20 10:00:00');

-- T2 (trigger EC1): Karim is a TEACHER, not a STUDENT, in FDB-101.
-- INSERT INTO submissions (user_id, assignment_id, submitted_at)
-- VALUES (11, 1, '2026-10-20 10:00:00');

-- T3 (trigger EC2): grade 25 is above max_points 20.
-- UPDATE submissions SET grade = 25, graded_at = '2026-10-25 10:00:00'
-- WHERE user_id = 3 AND assignment_id = 1;

-- T4 (primary key): Carol already submitted assignment 1.
-- INSERT INTO submissions (user_id, assignment_id, submitted_at)
-- VALUES (3, 1, '2026-10-19 22:00:00');

-- T5 (CHECK ck_submissions_graded): grade without graded_at.
-- UPDATE submissions SET grade = 10 WHERE user_id = 8 AND assignment_id = 2;
