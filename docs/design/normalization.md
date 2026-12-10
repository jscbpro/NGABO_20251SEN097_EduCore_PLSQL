# Step-by-Step Normalization (`UNF` → `1NF` → `2NF` → `3NF`)

## 1. Unnormalized Form (`UNF`)
In the raw CSV (`Courses.csv`), each row represents a flat learner-course record containing learner profile fields, course identifiers, enrollment/completion flags, engagement counts, and a `NULL`-only `roles` column. Notice how `MHxPC130442623` appears across multiple course rows (`2` rows shown here) and `MHxPC130275857` appears across `3` rows, while `course_id` packs institution, course code, and term into a single slash-delimited string.

| index | Random | course_id | userid_DI | registered | viewed | explored | certified | final_cc_cname_DI | LoE_DI | YoB | gender | grade | start_time_DI | last_event_DI | nevents | ndays_act | nplay_video | nchapters | nforum_posts | roles | incomplete_flag |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 0 | 86 | HarvardX/CB22x/2013_Spring | MHxPC130442623 | 1 | 0 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 12/19/2012 | 11/17/2013 | NULL | 9.0 | NULL | NULL | 0 | NULL | 1.0 |
| 1 | 7 | HarvardX/CS50x/2012 | MHxPC130442623 | 1 | 1 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 10/15/2012 | NULL | NULL | 9.0 | NULL | 1.0 | 0 | NULL | 1.0 |
| 2 | 70 | HarvardX/CB22x/2013_Spring | MHxPC130275857 | 1 | 0 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 2/8/2013 | 11/17/2013 | NULL | 16.0 | NULL | NULL | 0 | NULL | 1.0 |
| 3 | 60 | HarvardX/CS50x/2012 | MHxPC130275857 | 1 | 0 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 9/17/2012 | NULL | NULL | 16.0 | NULL | NULL | 0 | NULL | 1.0 |
| 4 | 3 | HarvardX/ER22x/2013_Spring | MHxPC130275857 | 1 | 0 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 12/19/2012 | NULL | NULL | 16.0 | NULL | NULL | 0 | NULL | 1.0 |

---

## 2. First Normal Form (`1NF`)
To reach `1NF`, every column holds an atomic scalar value, rows are uniquely identified by `(userid_DI, course_id)` (with `index` retained as the raw row reference), and slash-delimited course identifiers are broken into distinct atomic attributes.

| userid_DI | course_id | institution_code | course_number | offering_term | registered | viewed | explored | certified | final_cc_cname_DI | LoE_DI | YoB | gender | grade | start_time_DI | last_event_DI | nevents | ndays_act | nplay_video | nchapters | nforum_posts | incomplete_flag |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| MHxPC130442623 | HarvardX/CB22x/2013_Spring | HarvardX | CB22x | 2013_Spring | 1 | 0 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 12/19/2012 | 11/17/2013 | NULL | 9.0 | NULL | NULL | 0 | 1.0 |
| MHxPC130442623 | HarvardX/CS50x/2012 | HarvardX | CS50x | 2012 | 1 | 1 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 10/15/2012 | NULL | NULL | 9.0 | NULL | 1.0 | 0 | 1.0 |
| MHxPC130275857 | HarvardX/CB22x/2013_Spring | HarvardX | CB22x | 2013_Spring | 1 | 0 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 2/8/2013 | 11/17/2013 | NULL | 16.0 | NULL | NULL | 0 | 1.0 |
| MHxPC130275857 | HarvardX/CS50x/2012 | HarvardX | CS50x | 2012 | 1 | 0 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 9/17/2012 | NULL | NULL | 16.0 | NULL | NULL | 0 | 1.0 |
| MHxPC130275857 | HarvardX/ER22x/2013_Spring | HarvardX | ER22x | 2013_Spring | 1 | 0 | 0 | 0 | United States | NULL | NULL | NULL | 0 | 12/19/2012 | NULL | NULL | 16.0 | NULL | NULL | 0 | 1.0 |

* **Split reasoning:** Split the compound slash-delimited `course_id` string (`HarvardX/CB22x/2013_Spring`) into atomic columns (`institution_code`, `course_number`, `offering_term`) so each column stores a single atomic value.

---

## 3. Second Normal Form (`2NF`)
In `1NF`, the functional key for a learner-course row is `(userid_DI, course_id)`. Attributes that describe only the learner (`final_cc_cname_DI`, `LoE_DI`, `YoB`, `gender`) or only the course (`institution_code`, `course_number`, `offering_term`) depend on only part of `(userid_DI, course_id)` rather than the full learner-course pair.

### Learner Attributes (depend on `userid_DI`)
| userid_DI | final_cc_cname_DI | LoE_DI | YoB | gender |
| :--- | :--- | :--- | :--- | :--- |
| MHxPC130442623 | United States | NULL | NULL | NULL |
| MHxPC130275857 | United States | NULL | NULL | NULL |

* **Split reasoning:** Removed the partial dependency of `final_cc_cname_DI`, `LoE_DI`, `YoB`, and `gender` on `userid_DI` alone by moving them out of the `(userid_DI, course_id)` enrollment relation.

### Course Attributes (depend on `course_id`)
| course_id | institution_code | course_number | offering_term |
| :--- | :--- | :--- | :--- |
| HarvardX/CB22x/2013_Spring | HarvardX | CB22x | 2013_Spring |
| HarvardX/CS50x/2012 | HarvardX | CS50x | 2012 |
| HarvardX/ER22x/2013_Spring | HarvardX | ER22x | 2013_Spring |

* **Split reasoning:** Removed the partial dependency of `institution_code`, `course_number`, and `offering_term` on `course_id` alone by separating course metadata from learner-course enrollment data.

### Enrollment & Engagement Attributes (depend on `(userid_DI, course_id)`)
| userid_DI | course_id | registered | viewed | explored | certified | grade | start_time_DI | last_event_DI | nevents | ndays_act | nplay_video | nchapters | nforum_posts | incomplete_flag |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| MHxPC130442623 | HarvardX/CB22x/2013_Spring | 1 | 0 | 0 | 0 | 0 | 12/19/2012 | 11/17/2013 | NULL | 9.0 | NULL | NULL | 0 | 1.0 |
| MHxPC130442623 | HarvardX/CS50x/2012 | 1 | 1 | 0 | 0 | 0 | 10/15/2012 | NULL | NULL | 9.0 | NULL | 1.0 | 0 | 1.0 |
| MHxPC130275857 | HarvardX/CB22x/2013_Spring | 1 | 0 | 0 | 0 | 0 | 2/8/2013 | 11/17/2013 | NULL | 16.0 | NULL | NULL | 0 | 1.0 |
| MHxPC130275857 | HarvardX/CS50x/2012 | 1 | 0 | 0 | 0 | 0 | 9/17/2012 | NULL | NULL | 16.0 | NULL | NULL | 0 | 1.0 |
| MHxPC130275857 | HarvardX/ER22x/2013_Spring | 1 | 0 | 0 | 0 | 0 | 12/19/2012 | NULL | NULL | 16.0 | NULL | NULL | 0 | 1.0 |

---

## 4. Third Normal Form (`3NF`)
To reach `3NF`, we eliminate transitive dependencies (non-key attributes depending on other non-key attributes or separate lifecycle concerns) across our target **EduCore** tables (`LEARNERS`, `COURSES`, `COURSE_PREREQUISITES`, `ENROLLMENTS`, `ENGAGEMENT_METRICS`, `CERTIFICATES`, `AUDIT_LOG`).

### `LEARNERS`
| learner_id | external_user_code | country_name | education_level | birth_year | gender |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | MHxPC130442623 | United States | NULL | NULL | NULL |
| 2 | MHxPC130275857 | United States | NULL | NULL | NULL |

* **Split reasoning:** Removed the transitive dependency of derived/alternative identifiers and learner profile attributes on `external_user_code` so every attribute in `LEARNERS` depends directly on `learner_id`.

### `COURSES`
| course_id | course_code | institution_code | offering_term | seat_limit |
| :--- | :--- | :--- | :--- | :--- |
| 1 | HarvardX/CB22x/2013_Spring | HarvardX | 2013_Spring | NULL |
| 2 | HarvardX/CS50x/2012 | HarvardX | 2012 | NULL |
| 3 | HarvardX/ER22x/2013_Spring | HarvardX | 2013_Spring | NULL |

* **Split reasoning:** Removed the transitive dependency of course offering terms and seat policy attributes on `course_code` by anchoring them directly to `course_id` in `COURSES`.

### `ENROLLMENTS`
| enrollment_id | learner_id | course_id | enrollment_status | numeric_grade | certified_flag | start_date | last_activity_date |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 1 | 1 | incomplete | 0 | 0 | 2012-12-19 | 2013-11-17 |
| 2 | 1 | 2 | incomplete | 0 | 0 | 2012-10-15 | NULL |
| 3 | 2 | 1 | incomplete | 0 | 0 | 2013-02-08 | 2013-11-17 |
| 4 | 2 | 2 | incomplete | 0 | 0 | 2012-09-17 | NULL |
| 5 | 2 | 3 | incomplete | 0 | 0 | 2012-12-19 | NULL |

* **Split reasoning:** Removed the transitive dependency of activity/engagement counters (`viewed`, `explored`, `nevents`, `ndays_act`, `nplay_video`, `nchapters`, `nforum_posts`) and certificate issuance attributes on enrollment status/grade by separating engagement metrics and certificates into dedicated tables.

### `ENGAGEMENT_METRICS`
| engagement_id | enrollment_id | viewed_flag | explored_flag | total_events | active_days | video_plays | chapters_viewed | forum_posts |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 1 | 0 | 0 | NULL | 9 | NULL | NULL | 0 |
| 2 | 2 | 1 | 0 | NULL | 9 | NULL | 1 | 0 |
| 3 | 3 | 0 | 0 | NULL | 16 | NULL | NULL | 0 |
| 4 | 4 | 0 | 0 | NULL | 16 | NULL | NULL | 0 |
| 5 | 5 | 0 | 0 | NULL | 16 | NULL | NULL | 0 |

* **Split reasoning:** Removed the transitive dependency of detailed interaction metrics (`viewed_flag`, `explored_flag`, `total_events`, `active_days`, `video_plays`, `chapters_viewed`, `forum_posts`) from enrollment/grade state by isolating them per `enrollment_id`.

*(Note: `COURSE_PREREQUISITES`, `CERTIFICATES`, and `AUDIT_LOG` complete the 7-table 3NF schema in EduCore to enforce prerequisite rules, track issued credentials, and log DML changes.)*

---

## 5. Raw Field-to-Table Mapping & Phase IV Cleaning Checklist
| Raw Column | Target Table & Column (or `DROPPED`) | Phase IV Cleaning & Type Conversion Notes |
| :--- | :--- | :--- |
| `index` | `DROPPED` | Row index from export; not a domain attribute in the normalized schema |
| `Random` | `DROPPED` | Extra randomized hash/token column; not needed for core relational domain |
| `course_id` | `COURSES.course_code` | Trim whitespace; enforce uniqueness; derive/parse institution and term metadata |
| `userid_DI` | `LEARNERS.external_user_code` | Trim whitespace; enforce uniqueness; map to surrogate `learner_id` |
| `registered` | `ENROLLMENTS.enrollment_status` | Convert integer/flag to normalized status/indicator; validate domain values |
| `viewed` | `ENGAGEMENT_METRICS.viewed_flag` | Convert flag to normalized boolean/integer indicator (`0`/`1`) |
| `explored` | `ENGAGEMENT_METRICS.explored_flag` | Convert flag to normalized boolean/integer indicator (`0`/`1`) |
| `certified` | `ENROLLMENTS.certified_flag` | Convert flag to normalized indicator (`0`/`1`) and link qualifying records to `CERTIFICATES` |
| `final_cc_cname_DI` | `LEARNERS.country_name` | Trim whitespace; standardize country/region naming; handle nulls |
| `LoE_DI` | `LEARNERS.education_level` | Standardize education level labels across the 5 distinct values; handle nulls |
| `YoB` | `LEARNERS.birth_year` | Convert numeric/float text to integer year; handle nulls and check outlier birth years |
| `gender` | `LEARNERS.gender` | Standardize `f`, `m`, `o` codes; handle nulls |
| `grade` | `ENROLLMENTS.numeric_grade` | Trim strings; convert empty/whitespace strings (`9,028` rows) or non-numeric values to `NULL`/number cleanly |
| `start_time_DI` | `ENROLLMENTS.start_date` | Parse date strings (`MM/DD/YYYY` / `M/D/YYYY`) into `DATE` type |
| `last_event_DI` | `ENROLLMENTS.last_activity_date` | Parse date strings into `DATE` type; handle nulls (`178,954` rows) |
| `nevents` | `ENGAGEMENT_METRICS.total_events` | Convert float/numeric values to `NUMBER`; decide null vs. `0` handling for `199,151` nulls |
| `ndays_act` | `ENGAGEMENT_METRICS.active_days` | Convert float/numeric values to `NUMBER`; handle `162,743` nulls |
| `nplay_video` | `ENGAGEMENT_METRICS.video_plays` | Convert float/numeric values to `NUMBER`; handle `457,530` nulls |
| `nchapters` | `ENGAGEMENT_METRICS.chapters_viewed` | Convert float/numeric values to `NUMBER`; handle `258,753` nulls |
| `nforum_posts` | `ENGAGEMENT_METRICS.forum_posts` | Convert integer/numeric values to `NUMBER`; validate non-negative counts |
| `roles` | `DROPPED` | `100%` null (`641,138` of `641,138` rows); no population in raw dataset |
| `incomplete_flag` | `ENROLLMENTS.enrollment_status` | Convert float/flag (`540,977` nulls) into clean enrollment status/flag logic |