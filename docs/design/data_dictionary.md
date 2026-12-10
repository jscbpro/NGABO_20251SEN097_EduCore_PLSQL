# EduCore Logical Data Dictionary
 
> Logical model only: Oracle physical data types and sizes are omitted here and added in Phase IV. Crow's-foot cardinality and optionality are shown in `docs/design/erd.png`.
 
## `LEARNERS`
| Column | Meaning | Required? | Unique? |
| :--- | :--- | :--- | :--- |
| `learner_id` | Internal surrogate identifier for a learner | Yes | Yes (PK) |
| `external_user_code` | De-identified learner identifier (`userid_DI`) from the source dataset | Yes | Yes |
| `birth_year` | Learner's year of birth (`YoB`) | No | No |
| `gender` | Recorded gender code (`gender`) | No | No |
| `country_name` | Learner's country or region classification (`final_cc_cname_DI`) | No | No |
| `education_level` | Highest education level recorded (`LoE_DI`) | No | No |
 
## `COURSES`
| Column | Meaning | Required? | Unique? |
| :--- | :--- | :--- | :--- |
| `course_id` | Internal surrogate identifier for a course offering | Yes | Yes (PK) |
| `course_code` | Unique course offering identifier (`course_id` in raw data) | Yes | Yes |
| `institution_code` | Offering institution code (such as `HarvardX` or `MITx`) | Yes | No |
| `term_label` | Academic term or session of the offering (such as `2012_Fall`) | Yes | No |
| `seat_limit` | Maximum number of active enrollments allowed; checked by `PKG_ENROLLMENT` before every enrollment | Yes | No |
 
## `COURSE_PREREQUISITES`
| Column | Meaning | Required? | Unique? |
| :--- | :--- | :--- | :--- |
| `course_id` | Course offering that enforces the prerequisite rule | Yes | Part of PK; FK to `COURSES` |
| `prerequisite_course_id` | Course offering that must be completed before enrollment | Yes | Part of PK; FK to `COURSES` |
| `min_required_grade` | Minimum grade the learner must have earned in the prerequisite course | Yes | No |
 
## `ENROLLMENTS`
| Column | Meaning | Required? | Unique? |
| :--- | :--- | :--- | :--- |
| `enrollment_id` | Internal surrogate identifier for a learner-course enrollment | Yes | Yes (PK) |
| `learner_id` | Reference to the enrolled learner | Yes | FK to `LEARNERS`; unique together with `course_id` |
| `course_id` | Reference to the enrolled course offering | Yes | FK to `COURSES`; unique together with `learner_id` |
| `enrollment_status` | Current state: `ENROLLED`, `WITHDRAWN`, `COMPLETED` or `FAILED` | Yes | No |
| `numeric_grade` | Learner's final grade for the course; empty until cohort evaluation | No | No |
| `certified_flag` | `Y` if the learner met the certification criteria, otherwise `N` | Yes | No |
| `last_activity_date` | Date of the learner's last recorded activity (`last_event_DI`) | No | No |
 
## `ENGAGEMENT_METRICS`
| Column | Meaning | Required? | Unique? |
| :--- | :--- | :--- | :--- |
| `engagement_id` | Internal surrogate identifier for an engagement record | Yes | Yes (PK) |
| `enrollment_id` | Reference to the enrollment this activity belongs to; one record per enrollment | Yes | Yes; FK to `ENROLLMENTS` |
| `viewed_flag` | Whether the learner viewed course content (`viewed`) | Yes | No |
| `explored_flag` | Whether the learner explored at least half the chapters (`explored`) | Yes | No |
| `total_events` | Number of logged interaction events (`nevents`); starts at 0 | Yes | No |
| `active_days` | Number of distinct days with activity (`ndays_act`); starts at 0 | Yes | No |
| `video_plays` | Number of video play events (`nplay_video`); starts at 0 | Yes | No |
| `chapters_viewed` | Number of chapters accessed (`nchapters`); starts at 0 | Yes | No |
| `forum_posts` | Number of forum posts (`nforum_posts`); starts at 0 | Yes | No |
 
## `CERTIFICATES`
| Column | Meaning | Required? | Unique? |
| :--- | :--- | :--- | :--- |
| `certificate_id` | Internal surrogate identifier for an issued certificate | Yes | Yes (PK) |
| `enrollment_id` | Reference to the enrollment that earned the certificate; at most one certificate per enrollment | Yes | Yes; FK to `ENROLLMENTS` |
| `certificate_code` | Unique verification code given to the learner and checked by external verifiers | Yes | Yes |
| `issued_date` | Date the certificate was issued | Yes | No |
| `issued_by` | Registrar or process that issued the certificate | Yes | No |
 
## `AUDIT_LOG`
| Column | Meaning | Required? | Unique? |
| :--- | :--- | :--- | :--- |
| `audit_id` | Internal surrogate identifier for an audit record | Yes | Yes (PK) |
| `table_name` | Name of the table that was changed | Yes | No |
| `record_id` | Primary key of the changed row in that table | Yes | No |
| `operation_type` | DML operation performed: `INSERT`, `UPDATE` or `DELETE` | Yes | No |
| `changed_at` | Date and time of the change | Yes | No |
| `db_user` | Database user that made the change | Yes | No |
| `old_summary` | Summary of the row before the change; empty for an `INSERT` | No | No |
| `new_summary` | Summary of the row after the change; empty for a `DELETE` | No | No |
 