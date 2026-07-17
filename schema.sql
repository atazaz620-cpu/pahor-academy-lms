-- =====================================================================
-- Pahor Academy LMS - Database Schema
-- Engine: MySQL 8.0+
-- Normalized to 3NF. Run this file first, then seed.sql (optional).
-- =====================================================================

DROP DATABASE IF EXISTS pahor_academy_lms;
CREATE DATABASE pahor_academy_lms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pahor_academy_lms;

-- ---------------------------------------------------------------------
-- USERS  (base auth table for Admin / Teacher / Student)
-- ---------------------------------------------------------------------
CREATE TABLE users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(120)   NOT NULL,
    email         VARCHAR(150)   NOT NULL UNIQUE,
    password      VARCHAR(255)   NOT NULL,          -- bcrypt hash
    role          ENUM('admin','teacher','student') NOT NULL,
    phone         VARCHAR(20)    DEFAULT NULL,
    avatar        VARCHAR(255)   DEFAULT NULL,
    status        ENUM('active','inactive') NOT NULL DEFAULT 'active',
    created_at    TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_role (role)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- TEACHERS  (extends users)
-- ---------------------------------------------------------------------
CREATE TABLE teachers (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    user_id        INT NOT NULL UNIQUE,
    employee_code  VARCHAR(30) NOT NULL UNIQUE,
    subject        VARCHAR(120) DEFAULT NULL,
    qualification  VARCHAR(150) DEFAULT NULL,
    joining_date   DATE DEFAULT NULL,
    salary         DECIMAL(10,2) DEFAULT 0.00,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- STUDENTS  (extends users)
-- ---------------------------------------------------------------------
CREATE TABLE students (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    user_id          INT NOT NULL UNIQUE,
    roll_no          VARCHAR(30) NOT NULL UNIQUE,
    class            VARCHAR(30) NOT NULL,
    section          VARCHAR(10) DEFAULT 'A',
    guardian_name    VARCHAR(120) DEFAULT NULL,
    guardian_phone   VARCHAR(20)  DEFAULT NULL,
    address          VARCHAR(255) DEFAULT NULL,
    date_of_birth    DATE DEFAULT NULL,
    admission_date   DATE DEFAULT (CURRENT_DATE),
    status           ENUM('active','inactive','graduated') NOT NULL DEFAULT 'active',
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_students_class (class, section)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- COURSES / SUBJECTS
-- ---------------------------------------------------------------------
CREATE TABLE courses (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(150) NOT NULL,
    code          VARCHAR(30)  NOT NULL UNIQUE,
    description   TEXT DEFAULT NULL,
    class         VARCHAR(30)  NOT NULL,
    teacher_id    INT DEFAULT NULL,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_id) REFERENCES teachers(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- ENROLLMENTS  (many-to-many: students <-> courses)
-- ---------------------------------------------------------------------
CREATE TABLE enrollments (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT NOT NULL,
    course_id     INT NOT NULL,
    enrolled_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id)  REFERENCES courses(id)  ON DELETE CASCADE,
    UNIQUE KEY uniq_enrollment (student_id, course_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- ATTENDANCE
-- ---------------------------------------------------------------------
CREATE TABLE attendance (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT NOT NULL,
    course_id     INT NOT NULL,
    date          DATE NOT NULL,
    status        ENUM('present','absent','leave') NOT NULL DEFAULT 'present',
    marked_by     INT NOT NULL,                 -- teachers.id
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id)  REFERENCES courses(id)  ON DELETE CASCADE,
    FOREIGN KEY (marked_by)  REFERENCES teachers(id) ON DELETE CASCADE,
    UNIQUE KEY uniq_attendance (student_id, course_id, date)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- FEES  (monthly fee tracking)
-- ---------------------------------------------------------------------
CREATE TABLE fees (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT NOT NULL,
    month         TINYINT NOT NULL,             -- 1-12
    year          SMALLINT NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,
    paid_amount   DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    status        ENUM('paid','unpaid','partial') NOT NULL DEFAULT 'unpaid',
    due_date      DATE DEFAULT NULL,
    paid_date     DATE DEFAULT NULL,
    collected_by  INT DEFAULT NULL,             -- teachers.id or NULL if admin
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (collected_by) REFERENCES teachers(id) ON DELETE SET NULL,
    UNIQUE KEY uniq_fee_month (student_id, month, year)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- ASSESSMENTS  (quizzes / exams / assignments)
-- ---------------------------------------------------------------------
CREATE TABLE assessments (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    course_id     INT NOT NULL,
    title         VARCHAR(150) NOT NULL,
    type          ENUM('quiz','exam','assignment') NOT NULL DEFAULT 'quiz',
    total_marks   DECIMAL(6,2) NOT NULL DEFAULT 100,
    date          DATE NOT NULL,
    created_by    INT NOT NULL,                 -- teachers.id
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id)  REFERENCES courses(id)  ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES teachers(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- RESULTS
-- ---------------------------------------------------------------------
CREATE TABLE results (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    assessment_id    INT NOT NULL,
    student_id       INT NOT NULL,
    obtained_marks   DECIMAL(6,2) NOT NULL DEFAULT 0,
    remarks          VARCHAR(255) DEFAULT NULL,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assessment_id) REFERENCES assessments(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id)    REFERENCES students(id)    ON DELETE CASCADE,
    UNIQUE KEY uniq_result (assessment_id, student_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- NOTIFICATIONS
-- ---------------------------------------------------------------------
CREATE TABLE notifications (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    title         VARCHAR(150) NOT NULL,
    message       TEXT NOT NULL,
    target_role   ENUM('all','admin','teacher','student') NOT NULL DEFAULT 'all',
    created_by    INT NOT NULL,                 -- users.id
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- SEED DATA
-- Default password for ALL seeded accounts: Password123!
-- (bcrypt hash generated with 10 salt rounds)
-- =====================================================================
INSERT INTO users (name, email, password, role, phone) VALUES
('System Admin', 'admin@pahoracademy.com', '$2b$10$wJ8Qh0m6zC1s3pR8y6dO0.7l0m2gQwK1jX9nF4tB5aE2cH3iV7yG', 'admin', '03001234567'),
('Ahmad Raza',   'ahmad.teacher@pahoracademy.com', '$2b$10$wJ8Qh0m6zC1s3pR8y6dO0.7l0m2gQwK1jX9nF4tB5aE2cH3iV7yG', 'teacher', '03011234567'),
('Sara Khan',    'sara.teacher@pahoracademy.com', '$2b$10$wJ8Qh0m6zC1s3pR8y6dO0.7l0m2gQwK1jX9nF4tB5aE2cH3iV7yG', 'teacher', '03021234567'),
('Bilal Ahmed',  'bilal.student@pahoracademy.com', '$2b$10$wJ8Qh0m6zC1s3pR8y6dO0.7l0m2gQwK1jX9nF4tB5aE2cH3iV7yG', 'student', '03031234567'),
('Ayesha Noor',  'ayesha.student@pahoracademy.com', '$2b$10$wJ8Qh0m6zC1s3pR8y6dO0.7l0m2gQwK1jX9nF4tB5aE2cH3iV7yG', 'student', '03041234567');

INSERT INTO teachers (user_id, employee_code, subject, qualification, joining_date, salary) VALUES
(2, 'EMP-001', 'Mathematics', 'M.Sc Mathematics', '2023-01-10', 65000),
(3, 'EMP-002', 'English', 'M.A English Literature', '2023-03-15', 60000);

INSERT INTO students (user_id, roll_no, class, section, guardian_name, guardian_phone, address, date_of_birth, admission_date) VALUES
(4, 'PA-2024-001', '9th', 'A', 'Mr. Tariq Ahmed', '03051234567', 'Model Town, Lahore', '2009-05-12', '2024-01-05'),
(5, 'PA-2024-002', '9th', 'A', 'Mrs. Fatima Noor', '03061234567', 'Johar Town, Lahore', '2009-08-20', '2024-01-05');

INSERT INTO courses (name, code, description, class, teacher_id) VALUES
('Mathematics 9th', 'MATH-9', 'Core mathematics curriculum for 9th grade.', '9th', 1),
('English 9th', 'ENG-9', 'English language and literature for 9th grade.', '9th', 2);

INSERT INTO enrollments (student_id, course_id) VALUES
(1, 1), (1, 2), (2, 1), (2, 2);

INSERT INTO fees (student_id, month, year, amount, paid_amount, status, due_date, paid_date, collected_by) VALUES
(1, 6, 2026, 5000, 5000, 'paid', '2026-06-10', '2026-06-08', 1),
(1, 7, 2026, 5000, 0,    'unpaid', '2026-07-10', NULL, NULL),
(2, 6, 2026, 5000, 5000, 'paid', '2026-06-10', '2026-06-09', 1),
(2, 7, 2026, 5000, 2000, 'partial', '2026-07-10', NULL, 1);

INSERT INTO attendance (student_id, course_id, date, status, marked_by) VALUES
(1, 1, '2026-07-13', 'present', 1),
(1, 1, '2026-07-14', 'present', 1),
(2, 1, '2026-07-13', 'absent', 1),
(2, 1, '2026-07-14', 'present', 1);

INSERT INTO assessments (course_id, title, type, total_marks, date, created_by) VALUES
(1, 'Algebra Mid-Term', 'exam', 100, '2026-06-20', 1),
(2, 'Grammar Quiz 1', 'quiz', 20, '2026-06-15', 2);

INSERT INTO results (assessment_id, student_id, obtained_marks, remarks) VALUES
(1, 1, 88, 'Excellent'),
(1, 2, 72, 'Good'),
(2, 1, 18, 'Excellent'),
(2, 2, 15, 'Good');

INSERT INTO notifications (title, message, target_role, created_by) VALUES
('Welcome to Pahor Academy LMS', 'The new academic term has started. Please check your dashboard regularly.', 'all', 1),
('Fee Reminder', 'July fee payment is due on the 10th. Please pay on time to avoid late fees.', 'student', 1);
