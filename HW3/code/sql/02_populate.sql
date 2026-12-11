-- ============================================================
-- Foundations of Databases A.Y. 2026-2027 - Homework 3
-- Group ZIBO - "A Moodle Database"
-- File 02_populate.sql : sample data
-- Run after 01_schema.sql. Tables are filled in foreign-key order.
-- Identifiers are given explicitly so that the data can be read
-- and the queries checked by hand.
-- ============================================================
USE zibo_moodle;

-- ---- users (11) ----
-- 2 teachers, 8 students, 1 tutor who is TEACHER in one course
-- and STUDENT in another (the role depends on the course).
INSERT INTO users (user_id, username, email, password_hash, first_name, last_name) VALUES
 ( 1, 'alice_teacher', 'alice@school.edu', '$2b$10$0gMr00dsp6QOcCU5.w044uzb6ETgsZmK.SxQ1tren2Of7jKqe5.oe', 'Alice', 'Anderson'),
 ( 2, 'bob_teacher',   'bob@school.edu',   '$2b$10$sgACfLZHfcTCYDINyPjJ7uTUWYow2xYsClunFaoHxmfiLIXQ70W.W', 'Bob',   'Brown'),
 ( 3, 'carol_student', 'carol@school.edu', '$2b$10$t/pD4Hme.M59XvAILeThVekWz06QCGLbM6AhBfgTcljkhwRDKAYZS', 'Carol', 'Clark'),
 ( 4, 'dave_student',  'dave@school.edu',  '$2b$10$Tl/ICCoyzQBZqLnvAAYfD.mRghMmoAaUhPTSUjmswBmBfPNfuiRpK', 'Dave',  'Dawson'),
 ( 5, 'eve_student',   'eve@school.edu',   '$2b$10$HyFTi7/E6FQD6aK9PWZqX.smlaGaeNWs8dcEmqNtzIQb7jifR8.vO', 'Eve',   'Evans'),
 ( 6, 'frank_student', 'frank@school.edu', '$2b$10$f3zV0wJaYd5VRdsOpU611erhDsIURRNKa17xGx.4n3pxzQDMjU6Q6', 'Frank', 'Fischer'),
 ( 7, 'grace_student', 'grace@school.edu', '$2b$10$b/iHmpVm/vgrRPV5.zETkeY0CWmk0nnovNLTxAglQ9Pr7Oetwp0FC', 'Grace', 'Green'),
 ( 8, 'henry_student', 'henry@school.edu', '$2b$10$2Rgpd2sHHk5.grU0SUNVDOshuh5XdymSBk262XLBjymMpt5gkwZPG', 'Henry', 'Hill'),
 ( 9, 'irene_student', 'irene@school.edu', '$2b$10$Igm7I7DUQ.84BMPfpses.Ow2cPjOyuywOoDS8Zys2WwBN1SAnYC5.', 'Irene', 'Ivanova'),
 (10, 'jack_student',  'jack@school.edu',  '$2b$10$WJQgcXyW49z2AuwAUIcjGeF.fpqFBUENg1K1b.VGbicbxner97no6', 'Jack',  'Jones'),
 (11, 'karim_tutor',   'karim@school.edu', '$2b$10$LWc99tG3HczmmyY/3DkmL.EACojKqtJrX.UVDYRH1Bosbzlo40rze', 'Karim', 'Khan');

-- ---- courses (5) ----
-- 4 published courses with participants, 1 draft course with a
-- teacher but no students yet.
INSERT INTO courses (course_id, code, title, status, start_date, end_date) VALUES
 (1, 'FDB-101', 'Introduction to Databases', 'PUBLISHED', '2026-09-28', '2026-12-21'),
 (2, 'DSA-102', 'Data Structures',           'PUBLISHED', '2026-09-28', '2026-12-18'),
 (3, 'LIN-103', 'Linear Algebra',            'PUBLISHED', '2026-10-01', '2027-01-15'),
 (4, 'CAL-104', 'Calculus I',                'DRAFT',     '2027-03-01', '2027-06-15'),
 (5, 'LIT-105', 'English Literature',        'PUBLISHED', '2026-10-05', '2026-12-20');

-- ---- enrollments (22) ----
INSERT INTO enrollments (user_id, course_id, role, enrolled_at) VALUES
 -- FDB-101: two teachers (Alice and the tutor Karim), five students
 ( 1, 1, 'TEACHER', '2026-09-15 10:00:00'),
 (11, 1, 'TEACHER', '2026-09-16 09:00:00'),
 ( 3, 1, 'STUDENT', '2026-09-28 09:00:00'),
 ( 4, 1, 'STUDENT', '2026-09-28 09:05:00'),
 ( 6, 1, 'STUDENT', '2026-09-29 14:20:00'),
 ( 7, 1, 'STUDENT', '2026-09-30 08:45:00'),
 ( 8, 1, 'STUDENT', '2026-10-02 11:10:00'),
 -- DSA-102: one teacher, four students
 ( 1, 2, 'TEACHER', '2026-09-15 10:05:00'),
 ( 3, 2, 'STUDENT', '2026-09-28 10:00:00'),
 ( 5, 2, 'STUDENT', '2026-09-28 10:30:00'),
 ( 9, 2, 'STUDENT', '2026-09-29 16:00:00'),
 (10, 2, 'STUDENT', '2026-10-01 12:00:00'),
 -- LIN-103: one teacher, four students (Karim is a STUDENT here)
 ( 2, 3, 'TEACHER', '2026-09-20 09:00:00'),
 ( 5, 3, 'STUDENT', '2026-10-01 09:00:00'),
 ( 6, 3, 'STUDENT', '2026-10-01 09:30:00'),
 (11, 3, 'STUDENT', '2026-10-02 10:00:00'),
 (10, 3, 'STUDENT', '2026-10-03 17:00:00'),
 -- CAL-104: draft course, only the teacher
 ( 2, 4, 'TEACHER', '2026-11-20 15:00:00'),
 -- LIT-105: one teacher, three students
 ( 1, 5, 'TEACHER', '2026-09-25 10:00:00'),
 ( 4, 5, 'STUDENT', '2026-10-05 09:00:00'),
 ( 7, 5, 'STUDENT', '2026-10-05 09:15:00'),
 ( 9, 5, 'STUDENT', '2026-10-06 18:00:00');

-- ---- sections (10) ----
INSERT INTO sections (section_id, course_id, position, title, summary) VALUES
 ( 1, 1, 1, 'Chapter 1: The Relational Model',   'Basics of relations, keys and schemas.'),
 ( 2, 1, 2, 'Chapter 2: SQL Basics',             'SELECT, JOIN and aggregation.'),
 ( 3, 1, 3, 'Chapter 3: Normalization',          'Functional dependencies and normal forms.'),
 ( 4, 2, 1, 'Week 1: Arrays and Lists',          'Contiguous vs linked storage.'),
 ( 5, 2, 2, 'Week 2: Stacks and Queues',         'LIFO and FIFO structures.'),
 ( 6, 3, 1, 'Lecture 1: Vectors and Spaces',     'Vector spaces and linear combinations.'),
 ( 7, 3, 2, 'Lecture 2: Matrices',               'Matrix operations and inverses.'),
 ( 8, 4, 1, 'Unit 1: Limits',                    NULL),
 ( 9, 5, 1, 'Unit 1: Introduction to Poetry',    'Reading and analyzing poems.'),
 (10, 5, 2, 'Unit 2: The Novel',                 'Narrative voice and structure.');

-- ---- resources (12) ----
INSERT INTO resources (resource_id, section_id, title, type, location) VALUES
 ( 1, 1, 'Lecture 1 slides',            'FILE',  'files/fdb101/lecture1_relational_model.pdf'),
 ( 2, 1, 'SQL tutorial',                'LINK',  'https://example.org/sql-tutorial'),
 ( 3, 2, 'Sample dataset',              'FILE',  'files/fdb101/sample_dataset.csv'),
 ( 4, 2, 'Recorded lecture: JOINs',     'VIDEO', 'https://video.example.org/fdb101/joins'),
 ( 5, 3, 'Normal forms cheat sheet',    'FILE',  'files/fdb101/normal_forms.pdf'),
 ( 6, 4, 'Week 1 slides',               'FILE',  'files/dsa102/week1_arrays_slides.pdf'),
 ( 7, 5, 'Visualising stacks',          'LINK',  'https://example.org/stack-visualiser'),
 ( 8, 6, 'Linear algebra notes',        'LINK',  'https://example.org/linear-algebra-notes'),
 ( 9, 6, 'Vectors worksheet',           'FILE',  'files/lin103/vectors_worksheet.pdf'),
 (10, 7, 'Recorded lecture: matrices',  'VIDEO', 'https://video.example.org/lin103/matrices'),
 (11, 9, 'Poems anthology',             'FILE',  'files/lit105/poems_anthology.pdf'),
 (12,10, 'Reading list',                'FILE',  'files/lit105/reading_list.pdf');

-- ---- assignments (7) ----
-- Assignment 3 has a deadline in the future (still open): it must
-- not appear among missing submissions.
INSERT INTO assignments (assignment_id, course_id, title, due_at, max_points) VALUES
 (1, 1, 'SQL Joins Homework',        '2026-10-20 23:59:00', 20.00),
 (2, 1, 'Normalization Exercise',    '2026-11-15 23:59:00', 15.00),
 (3, 1, 'Final Project Proposal',    '2027-03-01 23:59:00', 10.00),
 (4, 2, 'Array Implementation Task', '2026-10-25 23:59:00', 30.00),
 (5, 2, 'Linked List Lab',           '2026-11-22 23:59:00', 30.00),
 (6, 3, 'Vector Problems Set',       '2026-11-05 23:59:00', 25.00),
 (7, 5, 'Essay: Analyzing a Poem',   '2026-11-30 23:59:00', 40.00);

-- ---- submissions (22) ----
-- on time  : submitted_at <= due_at
-- late     : submitted_at >  due_at
-- missing  : no row (Henry/A1, Frank/A2, Jack/A4, Eve/A5)
-- pending  : row with grade NULL (Henry/A2, Carol/A3, Jack/A6)
INSERT INTO submissions (user_id, assignment_id, submitted_at, grade, feedback, graded_at) VALUES
 -- A1 SQL Joins Homework (due 2026-10-20)
 ( 3, 1, '2026-10-19 21:14:00', 18.00, 'Good use of outer joins.',        '2026-10-24 10:00:00'),
 ( 4, 1, '2026-10-20 23:40:00', 15.50, 'Query 4 returns duplicates.',     '2026-10-24 10:20:00'),
 ( 6, 1, '2026-10-22 08:03:00', 12.00, 'Late; GROUP BY is incomplete.',   '2026-10-24 10:40:00'),
 ( 7, 1, '2026-10-18 17:30:00', 20.00, 'Excellent.',                      '2026-10-24 11:00:00'),
 -- A2 Normalization Exercise (due 2026-11-15)
 ( 3, 2, '2026-11-14 19:00:00', 14.00, 'Correct 3NF decomposition.',      '2026-11-20 09:00:00'),
 ( 4, 2, '2026-11-17 12:30:00',  9.00, 'Late; BCNF part missing.',        '2026-11-20 09:15:00'),
 ( 7, 2, '2026-11-15 22:10:00', 13.50, 'Minor errors in the closure.',    '2026-11-20 09:30:00'),
 ( 8, 2, '2026-11-16 01:20:00',  NULL, NULL,                              NULL),
 -- A3 Final Project Proposal (open)
 ( 3, 3, '2026-12-03 16:45:00',  NULL, NULL,                              NULL),
 -- A4 Array Implementation Task (due 2026-10-25)
 ( 3, 4, '2026-10-24 20:00:00', 27.00, 'Clean code.',                     '2026-10-30 14:00:00'),
 ( 5, 4, '2026-10-25 18:20:00', 24.00, 'Missing tests for resize.',       '2026-10-30 14:10:00'),
 ( 9, 4, '2026-10-27 10:00:00', 18.00, 'Late; off-by-one in insert.',     '2026-10-30 14:20:00'),
 -- A5 Linked List Lab (due 2026-11-22)
 ( 3, 5, '2026-11-21 11:11:00', 28.00, 'Very good.',                      '2026-11-27 16:00:00'),
 ( 9, 5, '2026-11-22 20:45:00', 22.00, 'Remove() leaks a node.',          '2026-11-27 16:15:00'),
 (10, 5, '2026-11-24 09:30:00', 15.00, 'Late and incomplete.',            '2026-11-27 16:30:00'),
 -- A6 Vector Problems Set (due 2026-11-05)
 ( 5, 6, '2026-11-04 22:00:00', 22.00, 'Good.',                           '2026-11-10 12:00:00'),
 ( 6, 6, '2026-11-05 23:30:00', 19.00, 'Exercise 5 is wrong.',            '2026-11-10 12:10:00'),
 (11, 6, '2026-11-07 15:00:00', 20.00, 'Late but correct.',               '2026-11-10 12:20:00'),
 (10, 6, '2026-11-05 21:00:00',  NULL, NULL,                              NULL),
 -- A7 Essay: Analyzing a Poem (due 2026-11-30) - everybody on time
 ( 4, 7, '2026-11-29 18:00:00', 32.00, 'Clear structure.',                '2026-12-04 10:00:00'),
 ( 7, 7, '2026-11-30 12:00:00', 36.00, 'Insightful reading.',             '2026-12-04 10:20:00'),
 ( 9, 7, '2026-11-28 09:00:00', 30.00, 'Needs more quotations.',          '2026-12-04 10:40:00');
