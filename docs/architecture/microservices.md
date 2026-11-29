# Microservices

| Component | Responsibility | Main port | Database |
|---|---|---:|---|
| API Gateway | Route `/api/**` requests to backend services | 8080 | None |
| Auth Service | Registration, login, JWT validation, role synchronization | 8081 | `auth_db` |
| User Service | Profiles, profile images, user activities, Kafka consumer | 8082 | `user_db` |
| Course Service | Courses, modules, enrollment, progress, certificates, outbox events | 8083 | `course_db` |
| Quiz Service | Quizzes, questions, attempts, quiz-result submission | 8084 | `quiz_db` |
| React frontend | Browser UI | 5173 direct / 3001 Compose / 30080 Kind | None |

## API Gateway

Spring Cloud Gateway routes:

- `/api/auth/**` to the auth service.
- `/api/users/**` to the user service.
- `/api/courses/**`, `/api/modules/**`, `/api/students/**`, and `/api/certificates/**` to the course service.
- `/api/quizzes/**` and `/api/questions/**` to the quiz service.

The gateway management port is `9080`.

## Auth Service

- Registers and authenticates users.
- Issues HS256 JWTs.
- Supports user role updates and user deletion.
- Seeds an initial administrator only when configured.
- Synchronizes registration and role changes with the user service using `LMS_AUTH_SERVICE_TOKEN`.

## User Service

- Stores profile and activity data.
- Handles profile image uploads.
- Exposes current-user and administrator profile operations.
- Consumes `lms.course.student-enrolled` enrollment events.

## Course Service

- Creates and lists courses.
- Restricts course mutations to authorized administrators/owners.
- Manages modules and module completion.
- Records enrollment and progress.
- Generates certificates.
- Publishes enrollment events through a transactional outbox.

The course service has no module-deletion endpoint in its current implementation.

## Quiz Service

- Creates and manages quizzes and questions.
- Publishes quizzes.
- Returns published or unlocked content according to authorization rules.
- Limits attempts and records quiz attempts.
- Sends completed quiz results to the course service using `LMS_QUIZ_SERVICE_TOKEN`.
