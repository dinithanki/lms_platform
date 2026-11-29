# Database Architecture

PostgreSQL is shared as one server but divided into four service-owned databases:

| Database | Owner service | Principal tables |
|---|---|---|
| `auth_db` | Auth Service | `users` |
| `user_db` | User Service | `users`, `user_activities` |
| `course_db` | Course Service | `courses`, `modules`, `enrollments`, `module_progress`, `quiz_results`, `certificates`, `outbox_events` |
| `quiz_db` | Quiz Service | `quizzes`, `questions`, `quiz_attempts` |

Flyway migrations are located under each service's `src/main/resources/db/migration`.

```mermaid
erDiagram
    COURSES ||--o{ MODULES : contains
    COURSES ||--o{ ENROLLMENTS : has
    MODULES ||--o{ MODULE_PROGRESS : tracks
    COURSES ||--o{ QUIZ_RESULTS : summarizes
    COURSES ||--o{ CERTIFICATES : issues
    QUIZZES ||--o{ QUESTIONS : contains
    QUIZZES ||--o{ QUIZ_ATTEMPTS : records
```

The diagram is logical: databases are not joined across service boundaries. For example, course and quiz services each store course IDs but do not share an enrollment or user table.

## Docker Compose storage

- PostgreSQL data: named volume `lms_postgres_data`.
- Profile uploads: named volume `lms_user_uploads`.
- PostgreSQL is created with PostgreSQL 18 and databases are initialized from `infra/lms/postgres/init/01-create-databases.sql`.

## Restore behavior

The optional `lms-db-restore` Compose profile uses an external backup directory and restores custom-format backups. It refuses to create or clean a target database. It is not normal startup and should not be used merely to reset local data.
