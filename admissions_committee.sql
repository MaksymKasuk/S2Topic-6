-- Варіант 10. Приймальна комісія ВУЗА
-- SQL-скрипт для SQLite: створення та заповнення реляційної БД.
PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS vw_application_overview;
DROP TABLE IF EXISTS applicant_documents;
DROP TABLE IF EXISTS applicant_benefits;
DROP TABLE IF EXISTS external_test_results;
DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS document_types;
DROP TABLE IF EXISTS benefits;
DROP TABLE IF EXISTS test_subjects;
DROP TABLE IF EXISTS study_forms;
DROP TABLE IF EXISTS specialties;
DROP TABLE IF EXISTS faculties;
DROP TABLE IF EXISTS applicants;

CREATE TABLE faculties (
    faculty_id INTEGER PRIMARY KEY,
    faculty_name TEXT NOT NULL UNIQUE,
    dean_name TEXT NOT NULL
);

CREATE TABLE specialties (
    specialty_id INTEGER PRIMARY KEY,
    faculty_id INTEGER NOT NULL,
    specialty_code TEXT NOT NULL UNIQUE,
    specialty_name TEXT NOT NULL,
    annual_capacity INTEGER NOT NULL CHECK (annual_capacity > 0),
    FOREIGN KEY (faculty_id) REFERENCES faculties(faculty_id)
);

CREATE TABLE study_forms (
    study_form_id INTEGER PRIMARY KEY,
    form_name TEXT NOT NULL UNIQUE
);

CREATE TABLE applicants (
    applicant_id INTEGER PRIMARY KEY,
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    birth_date DATE NOT NULL,
    email TEXT NOT NULL UNIQUE,
    phone TEXT NOT NULL,
    registration_date DATE NOT NULL
);

CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    applicant_id INTEGER NOT NULL,
    specialty_id INTEGER NOT NULL,
    study_form_id INTEGER NOT NULL,
    submission_date DATE NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('Подано', 'Допущено', 'Рекомендовано', 'Зараховано', 'Відхилено')),
    UNIQUE (applicant_id, specialty_id, study_form_id),
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id),
    FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id),
    FOREIGN KEY (study_form_id) REFERENCES study_forms(study_form_id)
);

CREATE TABLE test_subjects (
    subject_id INTEGER PRIMARY KEY,
    subject_name TEXT NOT NULL UNIQUE,
    min_score INTEGER NOT NULL CHECK (min_score BETWEEN 100 AND 200)
);

CREATE TABLE external_test_results (
    applicant_id INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    score REAL NOT NULL CHECK (score BETWEEN 100 AND 200),
    certificate_year INTEGER NOT NULL CHECK (certificate_year >= 2020),
    PRIMARY KEY (applicant_id, subject_id),
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id),
    FOREIGN KEY (subject_id) REFERENCES test_subjects(subject_id)
);

CREATE TABLE benefits (
    benefit_id INTEGER PRIMARY KEY,
    benefit_name TEXT NOT NULL UNIQUE,
    description TEXT NOT NULL
);

CREATE TABLE applicant_benefits (
    applicant_id INTEGER NOT NULL,
    benefit_id INTEGER NOT NULL,
    confirmed_date DATE NOT NULL,
    PRIMARY KEY (applicant_id, benefit_id),
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id),
    FOREIGN KEY (benefit_id) REFERENCES benefits(benefit_id)
);

CREATE TABLE document_types (
    document_type_id INTEGER PRIMARY KEY,
    document_name TEXT NOT NULL UNIQUE,
    mandatory INTEGER NOT NULL CHECK (mandatory IN (0, 1))
);

CREATE TABLE applicant_documents (
    applicant_document_id INTEGER PRIMARY KEY,
    applicant_id INTEGER NOT NULL,
    document_type_id INTEGER NOT NULL,
    document_number TEXT NOT NULL,
    received_date DATE NOT NULL,
    verified INTEGER NOT NULL DEFAULT 0 CHECK (verified IN (0, 1)),
    UNIQUE (applicant_id, document_type_id),
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id),
    FOREIGN KEY (document_type_id) REFERENCES document_types(document_type_id)
);

INSERT INTO faculties VALUES
    (1, 'Факультет інформаційних технологій', 'Олена Марченко'),
    (2, 'Економічний факультет', 'Ігор Бондар'),
    (3, 'Факультет гуманітарних наук', 'Наталія Романенко');

INSERT INTO specialties VALUES
    (1, 1, '121', 'Інженерія програмного забезпечення', 60),
    (2, 1, '122', 'Комп''ютерні науки', 50),
    (3, 2, '072', 'Фінанси, банківська справа та страхування', 45),
    (4, 3, '035', 'Філологія', 35);

INSERT INTO study_forms VALUES (1, 'Денна'), (2, 'Заочна');
INSERT INTO test_subjects VALUES (1, 'Українська мова', 120), (2, 'Математика', 120), (3, 'Історія України', 120), (4, 'Англійська мова', 120);
INSERT INTO benefits VALUES
    (1, 'Пільга 1 категорії', 'Позаконкурсний розгляд відповідно до підтвердних документів'),
    (2, 'Сільська квота', 'Квотне місце для вступника із сільської місцевості');
INSERT INTO document_types VALUES
    (1, 'Паспорт', 1), (2, 'Документ про освіту', 1), (3, 'Сертифікат НМТ', 1), (4, 'Документ про пільгу', 0);

INSERT INTO applicants VALUES
    (1, 'Кравець', 'Марія', '2008-04-17', 'm.kravets@example.edu.ua', '+380671112233', '2026-07-01'),
    (2, 'Іваненко', 'Олег', '2008-11-03', 'o.ivanenko@example.edu.ua', '+380671112234', '2026-07-01'),
    (3, 'Петренко', 'Анна', '2007-02-25', 'a.petrenko@example.edu.ua', '+380671112235', '2026-07-02'),
    (4, 'Савчук', 'Дмитро', '2008-08-10', 'd.savchuk@example.edu.ua', '+380671112236', '2026-07-03'),
    (5, 'Бойко', 'Софія', '2008-05-19', 's.boiko@example.edu.ua', '+380671112237', '2026-07-03'),
    (6, 'Мельник', 'Артем', '2007-12-01', 'a.melnyk@example.edu.ua', '+380671112238', '2026-07-04');

INSERT INTO applications VALUES
    (1, 1, 1, 1, '2026-07-01', 'Допущено'),
    (2, 2, 2, 1, '2026-07-01', 'Подано'),
    (3, 3, 3, 2, '2026-07-02', 'Рекомендовано'),
    (4, 4, 1, 1, '2026-07-03', 'Допущено'),
    (5, 5, 4, 1, '2026-07-03', 'Зараховано'),
    (6, 6, 2, 2, '2026-07-04', 'Відхилено');

INSERT INTO external_test_results VALUES
    (1,1,188,2026),(1,2,192,2026),(1,3,179,2026),(1,4,185,2026),
    (2,1,171,2026),(2,2,181,2026),(2,3,170,2026),(2,4,164,2026),
    (3,1,195,2026),(3,2,166,2026),(3,3,188,2026),(3,4,190,2026),
    (4,1,159,2026),(4,2,173,2026),(4,3,162,2026),(4,4,155,2026),
    (5,1,184,2026),(5,2,148,2026),(5,3,191,2026),(5,4,196,2026),
    (6,1,119,2026),(6,2,130,2026),(6,3,128,2026),(6,4,122,2026);

INSERT INTO applicant_benefits VALUES (1,2,'2026-07-01'),(5,1,'2026-07-03');
INSERT INTO applicant_documents (applicant_id,document_type_id,document_number,received_date,verified) VALUES
    (1,1,'ID-001','2026-07-01',1),(1,2,'EDU-001','2026-07-01',1),(1,3,'NMT-001','2026-07-01',1),(1,4,'BEN-001','2026-07-01',1),
    (2,1,'ID-002','2026-07-01',1),(2,2,'EDU-002','2026-07-01',1),(2,3,'NMT-002','2026-07-01',1),
    (3,1,'ID-003','2026-07-02',1),(3,2,'EDU-003','2026-07-02',1),(3,3,'NMT-003','2026-07-02',1),
    (4,1,'ID-004','2026-07-03',1),(4,2,'EDU-004','2026-07-03',1),(4,3,'NMT-004','2026-07-03',1),
    (5,1,'ID-005','2026-07-03',1),(5,2,'EDU-005','2026-07-03',1),(5,3,'NMT-005','2026-07-03',1),(5,4,'BEN-005','2026-07-03',1),
    (6,1,'ID-006','2026-07-04',1),(6,2,'EDU-006','2026-07-04',1),(6,3,'NMT-006','2026-07-04',1);

CREATE VIEW vw_application_overview AS
SELECT ap.application_id,
       a.last_name || ' ' || a.first_name AS applicant,
       f.faculty_name,
       s.specialty_code || ' ' || s.specialty_name AS specialty,
       sf.form_name,
       ap.status,
       ROUND(AVG(r.score), 2) AS average_test_score,
       COUNT(DISTINCT d.applicant_document_id) AS received_documents,
       COUNT(DISTINCT b.benefit_id) AS benefits_count
FROM applications ap
JOIN applicants a ON a.applicant_id = ap.applicant_id
JOIN specialties s ON s.specialty_id = ap.specialty_id
JOIN faculties f ON f.faculty_id = s.faculty_id
JOIN study_forms sf ON sf.study_form_id = ap.study_form_id
LEFT JOIN external_test_results r ON r.applicant_id = a.applicant_id
LEFT JOIN applicant_documents d ON d.applicant_id = a.applicant_id
LEFT JOIN applicant_benefits b ON b.applicant_id = a.applicant_id
GROUP BY ap.application_id;

-- Приклади аналітичних запитів.
SELECT * FROM vw_application_overview ORDER BY average_test_score DESC;
SELECT specialty, COUNT(*) AS applications_count, ROUND(AVG(average_test_score), 2) AS avg_score
FROM vw_application_overview GROUP BY specialty ORDER BY applications_count DESC;
SELECT applicant, specialty FROM vw_application_overview WHERE status = 'Зараховано';
