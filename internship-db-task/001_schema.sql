-- 001_schema.sql (Repeatable PostgreSQL Schema)

CREATE TABLE IF NOT EXISTS tracks (
    track_id      SERIAL PRIMARY KEY,
    code          VARCHAR(30) NOT NULL UNIQUE,
    title         VARCHAR(120) NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_track_code CHECK (length(trim(code)) > 0),
    CONSTRAINT chk_track_title CHECK (length(trim(title)) > 0)
);

CREATE TABLE IF NOT EXISTS cohorts (
    cohort_id     SERIAL PRIMARY KEY,
    track_id      INT NOT NULL REFERENCES tracks(track_id) ON DELETE RESTRICT,
    name          VARCHAR(100) NOT NULL,
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    CONSTRAINT chk_cohort_name CHECK (length(trim(name)) > 0),
    CONSTRAINT chk_cohort_dates CHECK (end_date >= start_date),
    CONSTRAINT uq_cohort_track_name UNIQUE (track_id, name)
);

CREATE TABLE IF NOT EXISTS interns (
    intern_id     SERIAL PRIMARY KEY,
    cohort_id     INT NOT NULL REFERENCES cohorts(cohort_id) ON DELETE RESTRICT,
    full_name     VARCHAR(120) NOT NULL,
    email         VARCHAR(180) NOT NULL UNIQUE,
    status        VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    joined_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_intern_name CHECK (length(trim(full_name)) > 0),
    CONSTRAINT chk_intern_email CHECK (length(trim(email)) > 0),
    CONSTRAINT chk_intern_status CHECK (status IN ('ACTIVE', 'COMPLETED', 'WITHDRAWN'))
);

CREATE TABLE IF NOT EXISTS tasks (
    task_id       SERIAL PRIMARY KEY,
    track_id      INT NOT NULL REFERENCES tracks(track_id) ON DELETE RESTRICT,
    title         VARCHAR(150) NOT NULL,
    max_score     INT NOT NULL,
    CONSTRAINT chk_task_title CHECK (length(trim(title)) > 0),
    CONSTRAINT chk_task_max_score CHECK (max_score > 0),
    CONSTRAINT uq_task_track_title UNIQUE (track_id, title)
);

CREATE TABLE IF NOT EXISTS submissions (
    submission_id SERIAL PRIMARY KEY,
    intern_id     INT NOT NULL REFERENCES interns(intern_id) ON DELETE RESTRICT,
    task_id       INT NOT NULL REFERENCES tasks(task_id) ON DELETE RESTRICT,
    repo_url      TEXT NOT NULL,
    status        VARCHAR(20) NOT NULL DEFAULT 'SUBMITTED',
    score         INT,
    submitted_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_submission_repo_url CHECK (length(trim(repo_url)) > 0),
    CONSTRAINT chk_submission_status CHECK (status IN ('SUBMITTED', 'APPROVED', 'REJECTED')),
    CONSTRAINT chk_submission_score CHECK (score IS NULL OR score >= 0),
    CONSTRAINT uq_intern_task_submission UNIQUE (intern_id, task_id)
);

CREATE OR REPLACE FUNCTION prevent_unapprove_submission()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status = 'APPROVED' AND NEW.status <> 'APPROVED' THEN
        RAISE EXCEPTION 'Cannot change status of an APPROVED submission (id=%).', OLD.submission_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_prevent_unapprove_submission ON submissions;
CREATE TRIGGER trg_prevent_unapprove_submission
BEFORE UPDATE ON submissions
FOR EACH ROW
EXECUTE FUNCTION prevent_unapprove_submission();