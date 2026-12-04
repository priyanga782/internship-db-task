# Rule-to-Constraint Matrix

| # | Business Rule | Target Table(s) | DB Constraint / Mechanism | Expected Rejection Behavior |
| :- | :--- | :--- | :--- | :--- |
| 1 | Every intern must have a unique email and a non-empty full name | `interns` | `UNIQUE` on `email`, `CHECK (length(trim(full_name)) > 0)` | Duplicate email or blank name is rejected |
| 2 | A submission cannot reference a missing intern or missing task (no orphans) | `submissions` | `FOREIGN KEY (intern_id)` & `FOREIGN KEY (task_id)` with `ON DELETE RESTRICT` | Invalid foreign key insert or referenced parent delete fails |
| 3 | Task `max_score` must be `> 0`, and submission `score` (when set) must be `>= 0` | `tasks`, `submissions` | `CHECK (max_score > 0)`, `CHECK (score IS NULL OR score >= 0)` | Zero/negative `max_score` or negative `score` fails |
| 4 | An intern can submit at most once per task | `submissions` | `UNIQUE (intern_id, task_id)` | Second submission for the same intern + task fails |
| 5 | Once a submission is `APPROVED`, its status cannot revert to `SUBMITTED` or `REJECTED` | `submissions` | `BEFORE UPDATE` trigger (`trg_prevent_unapprove_submission`) | Updating status away from `APPROVED` raises an exception |