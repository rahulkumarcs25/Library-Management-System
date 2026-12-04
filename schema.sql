CREATE DATABASE IF NOT EXISTS library_management
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE library_management;

CREATE TABLE IF NOT EXISTS students (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  student_id VARCHAR(40) NOT NULL,
  username VARCHAR(60) NOT NULL,
  email VARCHAR(254) NOT NULL,
  password_hash VARCHAR(60) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_students_student_id (student_id),
  UNIQUE KEY uq_students_username (username),
  UNIQUE KEY uq_students_email (email)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS sessions (
  sid VARCHAR(128) NOT NULL,
  expires BIGINT UNSIGNED NOT NULL,
  data MEDIUMTEXT NOT NULL,
  PRIMARY KEY (sid),
  KEY idx_sessions_expires (expires)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS student_profiles (
  student_id BIGINT UNSIGNED NOT NULL,
  full_name VARCHAR(80) NOT NULL,
  course VARCHAR(100) NOT NULL DEFAULT '',
  membership_type VARCHAR(40) NOT NULL DEFAULT 'Student',
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (student_id),
  CONSTRAINT fk_student_profiles_student
    FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS books (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  slug VARCHAR(40) NOT NULL,
  title VARCHAR(180) NOT NULL,
  author VARCHAR(140) NOT NULL,
  category VARCHAR(80) NOT NULL,
  description TEXT NOT NULL,
  shelf VARCHAR(40) NOT NULL DEFAULT '',
  total_copies INT UNSIGNED NOT NULL DEFAULT 0,
  available_copies INT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_books_slug (slug),
  KEY idx_books_title (title),
  KEY idx_books_author (author),
  KEY idx_books_category (category),
  CONSTRAINT chk_books_available_copies CHECK (available_copies <= total_copies)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS loans (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  student_id BIGINT UNSIGNED NOT NULL,
  book_id BIGINT UNSIGNED NOT NULL,
  issue_date DATE NOT NULL,
  due_date DATE NOT NULL,
  return_date DATE NULL,
  status ENUM('borrowed', 'returned') NOT NULL DEFAULT 'borrowed',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_loans_student_status (student_id, status),
  KEY idx_loans_book_status (book_id, status),
  KEY idx_loans_due_date (due_date),
  CONSTRAINT fk_loans_student
    FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
  CONSTRAINT fk_loans_book
    FOREIGN KEY (book_id) REFERENCES books (id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fines (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  loan_id BIGINT UNSIGNED NOT NULL,
  student_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(10, 2) NOT NULL,
  days_overdue INT UNSIGNED NOT NULL,
  daily_rate DECIMAL(8, 2) NOT NULL,
  status ENUM('pending', 'paid') NOT NULL DEFAULT 'pending',
  payment_method VARCHAR(30) NULL,
  paid_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_fines_loan (loan_id),
  KEY idx_fines_student_status (student_id, status),
  CONSTRAINT chk_fines_amount CHECK (amount >= 0),
  CONSTRAINT fk_fines_loan
    FOREIGN KEY (loan_id) REFERENCES loans (id) ON DELETE CASCADE,
  CONSTRAINT fk_fines_student
    FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT IGNORE INTO books
  (slug, title, author, category, description, shelf, total_copies, available_copies)
VALUES
  ('b1', 'The Midnight Library', 'Matt Haig', 'Fiction', 'A novel about choices, second chances, and the many lives we could live.', 'FIC · A12', 4, 4),
  ('b2', 'Atomic Habits', 'James Clear', 'Self-help', 'Small changes, remarkable results: a practical guide to building better habits.', 'NF · C08', 3, 3),
  ('b3', 'The Thursday Murder Club', 'Richard Osman', 'Mystery', 'Four unlikely friends meet weekly to investigate cold cases. Until one turns hot.', 'MYS · B04', 2, 0),
  ('b4', 'Educated', 'Tara Westover', 'Memoir', 'A memoir about family, self-invention, and the transformative power of education.', 'BIO · D11', 3, 3),
  ('b5', 'Project Hail Mary', 'Andy Weir', 'Science fiction', 'One astronaut. One impossible mission. A science-fiction adventure on a grand scale.', 'SCI · F03', 2, 2),
  ('b6', 'The Song of Achilles', 'Madeline Miller', 'Historical fiction', 'A lyrical retelling of the friendship and love between Achilles and Patroclus.', 'FIC · A18', 2, 2),
  ('b7', 'The Creative Act', 'Rick Rubin', 'Art & creativity', 'A generous, open-ended course of ideas for anyone who creates anything.', 'ART · E02', 3, 3),
  ('b8', 'The Alchemist', 'Paulo Coelho', 'Fiction', 'A timeless fable about listening to your heart and following your dreams.', 'FIC · A02', 4, 4);
