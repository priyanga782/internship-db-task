-- 003_negative_tests.sql (Negative SQL Tests — Each statement should FAIL)

-- TEST 1: Orphan record (non-existent intern_id) -> Expected: FOREIGN KEY violation
INSERT INTO submissions (intern_id, task_id, repo_url, status)
VALUES (999999, 1, 'https://github.com/example/orphan-intern', 'SUBMITTED');

-- TEST 2: Orphan record (non-existent task_id) -> Expected: FOREIGN KEY violation
INSERT INTO submissions (intern_id, task_id, repo_url, status)
VALUES (1, 999999, 'https://github.com/example/orphan-task', 'SUBMITTED');

-- TEST 3: Duplicate submission for same intern & task -> Expected: UNIQUE violation
INSERT INTO submissions (intern_id, task_id, repo_url, status)
VALUES (1, 1, 'https://github.com/example/duplicate-submission', 'SUBMITTED');

-- TEST 4: Blank intern full_name -> Expected: CHECK violation (chk_intern_name)
INSERT INTO interns (cohort_id, full_name, email, status)
VALUES (1, '   ', 'blank.name@example.com', 'ACTIVE');

-- TEST 5: Invalid task max_score (0 or negative) -> Expected: CHECK violation (chk_task_max_score)
INSERT INTO tasks (track_id, title, max_score)
VALUES (1, 'Zero Score Task', 0);

-- TEST 6: Negative submission score -> Expected: CHECK violation (chk_submission_score)
INSERT INTO submissions (intern_id, task_id, repo_url, status, score)
VALUES (2, 2, 'https://github.com/example/negative-score', 'SUBMITTED', -5);

-- TEST 7: Invalid intern status -> Expected: CHECK violation (chk_intern_status)
INSERT INTO interns (cohort_id, full_name, email, status)
VALUES (1, 'Invalid Status Intern', 'bad.status@example.com', 'INVALID_STATE');

-- TEST 8: Revert an APPROVED submission to RE