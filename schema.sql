PRAGMA foreign_keys = ON;

CREATE TABLE departments (
  dept_id   INTEGER PRIMARY KEY,
  dept_name TEXT NOT NULL UNIQUE
);
CREATE TABLE students (
  student_id INTEGER PRIMARY KEY,
  name       TEXT NOT NULL,
  dept_id    INTEGER NOT NULL REFERENCES departments(dept_id),
  cgpa       REAL NOT NULL CHECK (cgpa BETWEEN 0 AND 10)
);
CREATE TABLE companies (
  company_id   INTEGER PRIMARY KEY,
  company_name TEXT NOT NULL UNIQUE,
  sector       TEXT NOT NULL
);
CREATE TABLE drives (
  drive_id   INTEGER PRIMARY KEY,
  company_id INTEGER NOT NULL REFERENCES companies(company_id),
  role       TEXT NOT NULL,
  drive_date TEXT NOT NULL,
  min_cgpa   REAL NOT NULL,
  ctc_lpa    REAL NOT NULL CHECK (ctc_lpa > 0)
);
CREATE TABLE applications (
  application_id INTEGER PRIMARY KEY,
  student_id     INTEGER NOT NULL REFERENCES students(student_id),
  drive_id       INTEGER NOT NULL REFERENCES drives(drive_id),
  status         TEXT NOT NULL CHECK (status IN ('Applied','Shortlisted','Interviewed','Selected','Rejected')),
  UNIQUE (student_id, drive_id)
);

CREATE INDEX idx_app_drive_status ON applications(drive_id, status);

-- Block applications from students below the CGPA cutoff
CREATE TRIGGER trg_check_eligibility
BEFORE INSERT ON applications
WHEN (SELECT cgpa FROM students WHERE student_id = NEW.student_id)
   < (SELECT min_cgpa FROM drives WHERE drive_id = NEW.drive_id)
BEGIN
  SELECT RAISE(ABORT, 'Student not eligible: CGPA below cutoff');
END;

CREATE VIEW v_offers AS
SELECT s.student_id, s.name, d.dept_name, c.company_name, dr.role, dr.ctc_lpa, dr.drive_date
FROM applications a
JOIN students s     ON s.student_id = a.student_id
JOIN departments d  ON d.dept_id = s.dept_id
JOIN drives dr      ON dr.drive_id = a.drive_id
JOIN companies c    ON c.company_id = dr.company_id
WHERE a.status = 'Selected';
