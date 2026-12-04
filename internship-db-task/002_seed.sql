-- 002_seed.sql (Repeatable Sample Seed Fixtures)

INSERT INTO tracks (code, title) VALUES
    ('BE-SQL', 'Backend & Relational Modeling'),
    ('FS-WEB', 'Full-Stack Web Engineering')
ON CONFLICT (code) DO NOTHING;

INSERT INTO cohorts (track_id, name, start_date, end_date)
SELECT t.track_id, 'Cohort-2026-Q4', DATE '2026-10-01', DATE '2026-12-31'
FROM tracks t WHERE t.code = 'BE-SQL'
ON CONFLICT (track_id, name) DO NOTHING;

INSERT INTO cohorts (track_id, name, start_date, end_date)
SELECT t.track_id, 'Cohort-2026-Q4-Web', DATE '2026-10-01', DATE '2026-12-31'
FROM tracks t WHERE t.code = 'FS-WEB'
ON CONFLICT (track_id, name) DO NOTHING;

INSERT INTO interns (cohort_id, full_name, email, status)
SELECT c.cohort_id, 'Priyanga M', 'priyanga.test@example.com', 'ACTIVE'
FROM cohorts c WHERE c.name = 'Cohort-2026-Q4'
ON CONFLICT (email) DO NOTHING;

INSERT INTO interns (cohort_id, full_name, email, status)
SELECT c.cohort_id, 'Ilavarasan K', 'ilavarasan.test@example.com', 'ACTIVE'
FROM cohorts c WHERE c.name = 'Cohort-2026-Q4-Web'
ON CONFLICT (email) DO NOTHING;

INSERT INTO tasks (track_id, title, max_score)
SELECT t.track_id, 'Relational Schema & Constraints', 100
FROM tracks t WHERE t.code = 'BE-SQL'
ON CONFLICT (track_id, title) DO NOTHING;

INSERT INTO tasks (track_id, title, max_score)
SELECT t.track_id, 'REST API & Auth Module', 100
FROM tracks t WHERE t.code = 'FS-WEB'
ON CONFLICT (track_id, title) DO NOTHING;

INSERT INTO submissions (intern_id, task_id, repo_url, status, score)
SELECT i.intern_id, tk.task_id, 'https://github.com/example/sql-modeling-task', 'SUBMITTED', NULL
FROM interns i
JOIN tasks tk ON tk.title = 'Relational Schema & Constraints'
WHERE i.email = 'priyanga.test@example.com'
ON CONFLICT (intern_id, task_id) DO NOTHING;