-- ============================================================
-- Foundations of Databases A.Y. 2026-2027 - Homework 3
-- Group ZIBO - "A Moodle Database"
-- File 01_schema.sql : physical schema (DDL)
-- Target DBMS: MySQL 8.0 (tested also on MariaDB 10.11)
-- ============================================================

-- Database creation
DROP DATABASE IF EXISTS zibo_moodle;
CREATE DATABASE zibo_moodle
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE zibo_moodle;

-- All tables use the InnoDB storage engine, which supports
-- transactions and enforces foreign keys. InnoDB automatically
-- builds an index on every primary key and on every foreign key.

-- ------------------------------------------------------------
-- users: every person registered in the platform.
-- The role is NOT stored here: it depends on the course and is
-- an attribute of enrollments.
-- ------------------------------------------------------------
CREATE TABLE users (
    user_id        INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    username       VARCHAR(50)   NOT NULL,
    email          VARCHAR(128)  NOT NULL,
    password_hash  CHAR(60)      NOT NULL,   -- bcrypt hash, never the clear password
    first_name     VARCHAR(50)   NOT NULL,
    last_name      VARCHAR(50)   NOT NULL,
    PRIMARY KEY (user_id),
    CONSTRAINT uq_users_username UNIQUE (username),
    CONSTRAINT uq_users_email    UNIQUE (email),
    CONSTRAINT ck_users_email    CHECK (email LIKE '_%@_%._%')
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- courses
-- ------------------------------------------------------------
CREATE TABLE courses (
    course_id   INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    code        VARCHAR(20)   NOT NULL,
    title       VARCHAR(200)  NOT NULL,
    status      ENUM('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
    start_date  DATE          NULL,
    end_date    DATE          NULL,
    PRIMARY KEY (course_id),
    CONSTRAINT uq_courses_code UNIQUE (code),
    CONSTRAINT ck_courses_dates
        CHECK (start_date IS NULL OR end_date IS NULL OR start_date < end_date)
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- enrollments: many-to-many association between users and
-- courses; the role (STUDENT or TEACHER) is per course.
-- The composite primary key guarantees one enrollment per
-- user and course.
-- ------------------------------------------------------------
CREATE TABLE enrollments (
    user_id      INT UNSIGNED  NOT NULL,
    course_id    INT UNSIGNED  NOT NULL,
    role         ENUM('STUDENT','TEACHER') NOT NULL,
    enrolled_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, course_id),
    CONSTRAINT fk_enrollments_user   FOREIGN KEY (user_id)
        REFERENCES users (user_id)     ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_enrollments_course FOREIGN KEY (course_id)
        REFERENCES courses (course_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- sections: parts of a course page (weeks, chapters).
-- ------------------------------------------------------------
CREATE TABLE sections (
    section_id  INT UNSIGNED       NOT NULL AUTO_INCREMENT,
    course_id   INT UNSIGNED       NOT NULL,
    position    SMALLINT UNSIGNED  NOT NULL,
    title       VARCHAR(200)       NOT NULL,
    summary     TEXT               NULL,
    PRIMARY KEY (section_id),
    CONSTRAINT uq_sections_position UNIQUE (course_id, position),
    CONSTRAINT fk_sections_course FOREIGN KEY (course_id)
        REFERENCES courses (course_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- resources: learning material published in a section.
-- location is a storage path (FILE) or a URL (LINK, VIDEO).
-- ------------------------------------------------------------
CREATE TABLE resources (
    resource_id  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    section_id   INT UNSIGNED  NOT NULL,
    title        VARCHAR(200)  NOT NULL,
    type         ENUM('FILE','LINK','VIDEO') NOT NULL,
    location     VARCHAR(500)  NOT NULL,
    PRIMARY KEY (resource_id),
    CONSTRAINT fk_resources_section FOREIGN KEY (section_id)
        REFERENCES sections (section_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_resources_location
        CHECK (type = 'FILE' OR location LIKE 'http%')
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- assignments: tasks published in a course.
-- ------------------------------------------------------------
CREATE TABLE assignments (
    assignment_id  INT UNSIGNED   NOT NULL AUTO_INCREMENT,
    course_id      INT UNSIGNED   NOT NULL,
    title          VARCHAR(200)   NOT NULL,
    due_at         DATETIME       NOT NULL,
    max_points     DECIMAL(5,2)   NOT NULL,
    PRIMARY KEY (assignment_id),
    CONSTRAINT uq_assignments_title UNIQUE (course_id, title),
    CONSTRAINT fk_assignments_course FOREIGN KEY (course_id)
        REFERENCES courses (course_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_assignments_points CHECK (max_points > 0)
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- submissions: work handed in by a student for an assignment,
-- together with its grade. A missing submission is simply the
-- absence of a row. The composite primary key guarantees at most
-- one submission per student and assignment.
-- ------------------------------------------------------------
CREATE TABLE submissions (
    user_id        INT UNSIGNED  NOT NULL,
    assignment_id  INT UNSIGNED  NOT NULL,
    submitted_at   DATETIME      NOT NULL,
    grade          DECIMAL(5,2)  NULL,      -- NULL = not graded yet
    feedback       TEXT          NULL,
    graded_at      DATETIME      NULL,
    PRIMARY KEY (user_id, assignment_id),
    CONSTRAINT fk_submissions_user FOREIGN KEY (user_id)
        REFERENCES users (user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_submissions_assignment FOREIGN KEY (assignment_id)
        REFERENCES assignments (assignment_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_submissions_grade_positive CHECK (grade IS NULL OR grade >= 0),
    CONSTRAINT ck_submissions_graded
        CHECK ((grade IS NULL AND graded_at IS NULL)
            OR (grade IS NOT NULL AND graded_at IS NOT NULL)),
    CONSTRAINT ck_submissions_graded_after
        CHECK (graded_at IS NULL OR graded_at >= submitted_at)
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- Secondary indexes (in addition to the ones InnoDB creates on
-- primary and foreign keys)
-- ------------------------------------------------------------
-- The PK of enrollments starts with user_id, so it does not help
-- when we look for the participants of a course with a given role
-- (queries 1, 4 and the final-grade view).
CREATE INDEX idx_enrollments_course_role ON enrollments (course_id, role);

-- Teachers list the assignments of a course by deadline, and the
-- queries select the assignments whose deadline has passed.
CREATE INDEX idx_assignments_course_due ON assignments (course_id, due_at);

-- ------------------------------------------------------------
-- Triggers: external constraints that cannot be written as CHECK
-- because they involve other tables.
--   EC1 - only a user enrolled as STUDENT in the course of the
--         assignment can hand in a submission;
--   EC2 - the grade cannot exceed the max_points of the assignment.
-- The check is in one procedure called by an INSERT and an UPDATE
-- trigger.
-- ------------------------------------------------------------
DELIMITER $$

CREATE PROCEDURE check_submission(IN p_user_id INT UNSIGNED,
                                  IN p_assignment_id INT UNSIGNED,
                                  IN p_grade DECIMAL(5,2))
BEGIN
    DECLARE v_max DECIMAL(5,2);

    IF NOT EXISTS (SELECT 1
                   FROM assignments a
                   JOIN enrollments e ON e.course_id = a.course_id
                   WHERE a.assignment_id = p_assignment_id
                     AND e.user_id = p_user_id
                     AND e.role = 'STUDENT') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'EC1: the user is not enrolled as STUDENT in the course of the assignment';
    END IF;

    SELECT max_points INTO v_max
    FROM assignments
    WHERE assignment_id = p_assignment_id;

    IF p_grade IS NOT NULL AND p_grade > v_max THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'EC2: the grade exceeds the max_points of the assignment';
    END IF;
END$$

CREATE TRIGGER trg_submissions_bi
BEFORE INSERT ON submissions
FOR EACH ROW
BEGIN
    CALL check_submission(NEW.user_id, NEW.assignment_id, NEW.grade);
END$$

CREATE TRIGGER trg_submissions_bu
BEFORE UPDATE ON submissions
FOR EACH ROW
BEGIN
    CALL check_submission(NEW.user_id, NEW.assignment_id, NEW.grade);
END$$

DELIMITER ;

-- ------------------------------------------------------------
-- View: final grade of every student in every course.
-- Result of the redundancy analysis: the final grade is NOT
-- stored, it is computed from the submissions.
-- Only closed assignments (deadline passed) count; a missing
-- submission counts 0 points; a submission not graded yet is
-- left out of the computation and reported as pending.
-- ------------------------------------------------------------
CREATE VIEW v_final_grades AS
SELECT c.code                                   AS course_code,
       u.user_id,
       CONCAT(u.first_name, ' ', u.last_name)   AS student,
       COUNT(CASE WHEN s.grade IS NOT NULL THEN 1 END)      AS graded,
       COUNT(CASE WHEN s.user_id IS NULL THEN 1 END)        AS missing,
       COUNT(CASE WHEN s.user_id IS NOT NULL
                   AND s.grade IS NULL THEN 1 END)          AS pending,
       COALESCE(SUM(s.grade), 0)                            AS points,
       SUM(CASE WHEN s.user_id IS NULL OR s.grade IS NOT NULL
                THEN a.max_points ELSE 0 END)               AS max_points,
       ROUND(100 * COALESCE(SUM(s.grade), 0)
             / NULLIF(SUM(CASE WHEN s.user_id IS NULL OR s.grade IS NOT NULL
                               THEN a.max_points ELSE 0 END), 0), 1) AS percentage
FROM enrollments e
JOIN users u        ON u.user_id   = e.user_id
JOIN courses c      ON c.course_id = e.course_id
JOIN assignments a  ON a.course_id = e.course_id
                   AND a.due_at < NOW()
LEFT JOIN submissions s ON s.user_id = e.user_id
                       AND s.assignment_id = a.assignment_id
WHERE e.role = 'STUDENT'
GROUP BY c.code, u.user_id, u.first_name, u.last_name;
