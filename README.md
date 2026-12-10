# NGABO_20251SEN097_EduCore
 
**EduCore: An Atomic Oracle Database and Modular PL/SQL Engine for E-Learning Academic Rule Enforcement**
 
| | |
|---|---|
| **Student** | Ngabo (ID: 20251SEN097) |
| **Course** | INSY 8311 – Database Development with PL/SQL |
| **Instructor** | Eric Maniraguha |
 
EduCore is a normalized (3NF) Oracle schema with modular PL/SQL packages. It enforces e-learning academic rules inside atomic database transactions: prerequisite validation, cohort seat limits, grade evaluation and certificate issuance.
 
## Overview
Online learning systems often enforce academic rules in application code rather than in the database. When learners enroll in a full course at the same time, or when grade updates and certificate issuance run as separate queries, race conditions and partial writes can cause:
 
- prerequisite bypasses
- seat over-allocation
- inconsistent completion states
- certificates that cannot be verified and have no audit trail
 
**EduCore** fixes this by moving integrity checks, atomic transactions, bulk cohort evaluation and trigger-driven auditing into an Oracle Pluggable Database (PDB). Applications call stored PL/SQL APIs rather than writing to tables directly.
 
## Key Features
- **Enrollment Control:** `PKG_ENROLLMENT.enroll_learner` locks the course row (`SELECT … FOR UPDATE`), then checks completed prerequisites and seat availability before committing. This prevents over-enrollment.
- **Batch Grading:** `PKG_GRADING.evaluate_cohort_batch` evaluates scores and engagement across a whole cohort using explicit cursors, `BULK COLLECT` and `FORALL`.
- **Certification & Immutability:** `PKG_CERTIFICATION.issue_certificate` verifies eligibility, then issues a uniquely coded certificate. `TRG_CERT_IMMUTABLE` blocks any update or delete of an issued certificate.
- **Immutable Audit Trail:** `TRG_ENROLLMENT_AUDIT` writes every DML change to an append-only `AUDIT_LOG` table.
- **Custom Exceptions:** `e_course_full`, `e_prereq_not_met`, `e_already_enrolled` and `e_ineligible_for_cert` roll back invalid operations with clear error codes.
 
**Scope:** authentication and session management are out of scope. The project focuses on schema design, atomic transactions and business-rule enforcement.
 
## Data Source
The **HarvardX–MITx Person-Course Academic Year 2013 De-Identified Dataset** (`Courses.csv`, via [Kaggle](https://www.kaggle.com/datasets/thedevastator/online-course-user-engagement-data)) contains:
 
- 641,138 enrollment records
- 16 course offerings
- 476,532 de-identified learners
 
An ETL staging step removes empty or noisy values (for example null roles and whitespace grades) before loading the 3NF tables.
 
## Schema (7 Tables)
| Table | Purpose |
|---|---|
| `LEARNERS` | Unique de-identified learner profiles |
| `COURSES` | Course offerings and seat limits |
| `COURSE_PREREQUISITES` | Prerequisite rules with minimum required grade |
| `ENROLLMENTS` | Enrollment status, grade, certified flag, last activity |
| `ENGAGEMENT_METRICS` | Activity data: events, active days, video plays, chapters, forum posts |
| `CERTIFICATES` | Issued certificates with unique codes |
| `AUDIT_LOG` | Append-only record of every data change |
 
## Project Structure
```text
NGABO_20251SEN097_EduCore/
├── schema/       # DDL scripts for tables, constraints, indexes and sequences
├── packages/     # PL/SQL package specifications (.pks) and bodies (.pkb)
├── triggers/     # Audit and data-integrity triggers
├── data/         # Staging and loader scripts for the HarvardX–MITx dataset
├── tests/        # PL/SQL test blocks and exception verification scripts
├── docs/
│   └── business_process/
│       ├── business_process_diagram.pdf
│       └── business_process_explanation.pdf
└── README.md
```
 
## Phase I – Business Process Modeling
 
### Selected Business Process: Course Enrollment to Certification
This process follows a learner from course setup to a verified certificate. It covers six stages:
 
1. **Course setup:** the Academic Registrar creates the course with its seat limit and prerequisites.
2. **Enrollment:** `PKG_ENROLLMENT.enroll_learner` locks the course row, then checks for a duplicate enrollment, unmet prerequisites and seat availability. Any failure raises a custom exception and rolls the transaction back.
3. **Learning:** the learner's activity updates `ENGAGEMENT_METRICS`. A withdrawal sets the enrollment to `WITHDRAWN`, so the record is archived rather than deleted.
4. **Evaluation:** `PKG_GRADING.evaluate_cohort_batch` grades the whole cohort in bulk, marking each learner `COMPLETED` or `FAILED`.
5. **Certification:** `PKG_CERTIFICATION.issue_certificate` checks eligibility, then stores a unique certificate that `TRG_CERT_IMMUTABLE` protects from edits and deletes.
6. **Verification:** an external verifier checks a certificate code.
 
`TRG_ENROLLMENT_AUDIT` records every insert and update in `AUDIT_LOG`.
 
**Actors (swimlanes):** Learner · Academic Registrar · Instructor · EduCore Web Portal · Oracle Database (PL/SQL packages) · Audit & Governance (triggers) · External Verifier
 
**Data operations marked in the diagram:**
- **Create:** enrollments, engagement records, certificates, audit entries
- **Read:** prerequisite, seat and eligibility checks; certificate verification
- **Update:** engagement data, grades, enrollment status
- **Archive:** withdrawal, stored as a soft delete
 
### Modeling Tool
[draw.io (diagrams.net)](https://www.drawio.com/), using BPMN 2.0 notation with swimlanes.
 
### Deliverables
| Item | Link |
|---|---|
| Published diagram | [View the BPMN diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&target=blank&highlight=0000ff&edit=_blank&layers=1&nav=1&title=business_process_diagram.drawio&dark=auto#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) |
| Diagram (PDF) | [business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf) |
| Process explanation | [business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf) |
 
## References
- HarvardX, & MITx. (2014). *HarvardX–MITx Person-Course Academic Year 2013 De-Identified dataset, version 2.0* [Data set]. Harvard Dataverse / Kaggle.
- Ho, A. D., Reich, J., Nesterko, S., Seaton, D. T., Mullaney, T., Waldo, J., & Chuang, I. (2014). *HarvardX and MITx: The first year of open online courses, Fall 2012–Summer 2013* (Working Paper No. 1). SSRN.
- Nouraey, P., & Al-Badi, A. (2023). Challenges and problems of e-Learning: A conceptual framework. *The Electronic Journal of e-Learning, 21*(3), 189–199.
- Oracle Corporation. (2024). *Oracle Database PL/SQL Language Reference (21c/23ai)*. Oracle Help Center.
- Ouadoud, M., Rida, N., & Chafiq, T. (2021). Overview of E-learning platforms for teaching and learning. *International Journal of Engineering Pedagogy, 9*(1), 50–69.
 