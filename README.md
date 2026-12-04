# Internship Management System — Relational Database Model

A PostgreSQL-based relational database schema implementing core business rules, referential integrity, state validation, and trigger-enforced invariants for an Internship Management System.

## Entities & Schema Overview

- **`tracks`**: Internship domains/streams (e.g., Backend Engineering, Full-Stack Development).
- **`cohorts`**: Time-bound internship batches associated with tracks.
- **`interns`**: Enrolled interns linked to a cohort, with unique email enforcement and lifecycle status (`ACTIVE`, `COMPLETED`, `DROPPED`).
- **`tasks`**: Assignments defined per track with positive `max_score` validation.
- **`submissions`**: Intern task submissions enforcing one submission per `(intern_id, task_id)`, non-negative scores, and immutable `APPROVED` states.

## Business Rules & Database Enforcement

1. **Referential Integrity (No Orphan Records):** Foreign keys prevent submissions or interns from referencing non-existent tracks, cohorts, interns, or tasks.
2. **Unique Submissions & Identities:** `UNIQUE` constraints prevent duplicate intern emails and duplicate `(intern_id, task_id)` submissions.
3. **Domain & Score Validation:** `CHECK` constraints reject blank intern names, zero/negative task `max_score`, negative submission scores, and invalid status values.
4. **Immutable Approved Submissions:** A `BEFORE UPDATE` trigger (`trg_prevent_unapprove_submission`) blocks reverting or modifying the status of an already `APPROVED` submission.
5. **Repeatable Migrations:** Schema and seed scripts are idempotent and can be re-executed safely.

## Repository Structure

```text
├── 001_schema.sql               # DDL tables, constraints, and triggers
├── 002_seed.sql                 # Representative fixture data
├── 003_negative_tests.sql       # Negative SQL tests verifying constraint/trigger rejections
├── er-diagram.md                # Conceptual Entity-Relationship model
├── rule-to-constraint-matrix.md # Mapping of business rules to DB constraints/triggers
└── README.md                    # Project overview and setup instructions
