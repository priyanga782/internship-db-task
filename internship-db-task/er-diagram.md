# Internship Management — Conceptual ER Diagram

```mermaid
erDiagram
    TRACKS ||--o{ COHORTS : "has"
    TRACKS ||--o{ TASKS : "defines"
    COHORTS ||--o{ INTERNS : "enrolls"
    INTERNS ||--o{ SUBMISSIONS : "makes"
    TASKS ||--o{ SUBMISSIONS : "receives"

    TRACKS {
        int track_id PK
        string code UK
        string title
        timestamptz created_at
    }

    COHORTS {
        int cohort_id PK
        int track_id FK
        string name
        date start_date
        date end_date
    }

    INTERNS {
        int intern_id PK
        int cohort_id FK
        string full_name
        string email UK
        string status
        timestamptz joined_at
    }

    TASKS {
        int task_id PK
        int track_id FK
        string title
        int max_score
    }

    SUBMISSIONS {
        int submission_id PK
        int intern_id FK
        int task_id FK
        string repo_url
        string status
        int score
        timestamptz submitted_at
    }