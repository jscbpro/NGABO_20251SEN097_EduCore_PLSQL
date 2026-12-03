# EduCore Research Log

**Project:** EduCore: An Atomic Oracle Database and Modular PL/SQL Engine for E-Learning Academic Rule Enforcement  
**Student:** Ngabo (ID: `20251SEN097`)  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**Target Requirement:** 6+ verified sources (including peer-reviewed research papers, dataset/working paper documentation, and technical references)

---

## Summary Matrix

| # | Short Citation | Source Type | Focus Area | Primary Gap Identified for EduCore |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Nouraey & Al-Badi (2023) | Research Paper | E-learning problems vs. challenges framework | Covers learner/educator/institutional barriers, not 3NF schema enforcement, atomic concurrency, or PL/SQL rules |
| 2 | Ouadoud, Rida, & Chafiq (2021) | Research Paper | E-learning platforms, modalities, & standards | Covers platform architectures, LMS/MOOC/VLE models, & standards, not relational integrity or PL/SQL enforcement |
| 3 | HarvardX & MITx (2014) | Dataset | 641,138 de-identified person-course records | Flat dataset lacks enforced relational prerequisites, seat capacity limits, and immutable audit trails |
| 4 | Ho et al. (2014) | Working Paper | First-year HarvardX/MITx MOOC findings | Reports empirical MOOC enrollment/completion patterns, not Oracle 3NF/PL/SQL transaction enforcement |
| 5 | Oracle Corporation (2024) | Technical Docs | Oracle PL/SQL language & database engine | Provides language specifications; does not model e-learning academic rules or cohort evaluation workflows |
| 6 | Codd (1970) | Foundational Paper | Relational data model & normalization | Establishes relational integrity and normalization principles; EduCore operationalizes them in Oracle PL/SQL for e-learning* |

---

## Detailed Source Entries

### 1. Nouraey & Al-Badi (2023)
* **APA Citation:** Nouraey, P., & Al-Badi, A. (2023). Challenges and problems of e-Learning: A conceptual framework. *The Electronic Journal of e-Learning*, *21*(3), 189–199.
* **Source Type:** Research Paper (Peer-Reviewed Journal Article)
* **Method & Scope:** Synthesizes 116 literature sources using lemma/keyword consolidation and 15 semi-structured interviews (10 students, 5 educators) to separate e-learning problems from challenges.
* **Key Findings:** Classifies 18 problems (device/internet limits, lab/practical constraints, reduced interaction, monitoring limits, attendance excuses, withdrawals/dropouts, privacy/storage issues, physical fatigue) and 11 challenges (home workspace, infrastructure, coordination/scheduling, cost, recognition, assessments, material approvals, boredom/fatigue, class duration, home distractions, special needs); notes small interview sample size despite reaching data saturation.
* **Gap & Relevance to EduCore:** Focuses on pedagogical, behavioral, and institutional factors rather than backend 3NF schema design, row-level concurrency control, or PL/SQL business-rule enforcement; supports tracking withdrawals (`ENROLLMENTS`), evaluation outcomes, and immutable accountability (`AUDIT_LOG`).

### 2. Ouadoud, Rida, & Chafiq (2021)
* **APA Citation:** Ouadoud, M., Rida, N., & Chafiq, T. (2021). Overview of E-learning Platforms for Teaching and Learning. *International Journal of Engineering Pedagogy (iJES)*, *9*(1), 50–69. https://doi.org/10.3991/ijes.v9i1.21111
* **Source Type:** Research Paper (Peer-Reviewed Journal Article)
* **Method & Scope:** Reviews e-learning definitions, synchronous/asynchronous/hybrid modalities, platform architecture layers, actor roles, free vs. proprietary platforms, interoperability standards, and MOOC/PLE/VLE/C3MS systems, drawing on Moroccan university distance learning experience.
* **Key Findings:** Details technical, pedagogical, administrative, and modeling considerations; surveys standards (ISO 9126, IEEE LTSC, IMS, LOM/LOMFR, SCORM, IMS-LD, IMS-QTI); compares cMOOCs and xMOOCs; and highlights high dropout/low completion rates (~10% completing initial university setups), calling for personalized support.
* **Gap & Relevance to EduCore:** Focuses on platform models, roles, and content/data exchange standards rather than normalized 3NF relational tables, atomic transactions, or PL/SQL package/trigger enforcement; aligns with **EduCore's** learner, course, grading, and certification entities.

### 3. HarvardX & MITx (2014)
* **APA Citation:** HarvardX, & MITx. (2014). *HarvardX–MITx Person-Course Academic Year 2013 De-Identified dataset, version 2.0* [Data set]. Harvard Dataverse / Kaggle. https://www.kaggle.com/datasets/thedevastator/online-course-user-engagement-data
* **Source Type:** Primary Dataset
* **Key Findings:** Provides 641,138 de-identified records across 16 course offerings and 476,532 learners (`userid_DI`), including demographics, engagement metrics (`viewed`, `explored`, `nevents`, `ndays_act`, `nplay_video`, `nchapters`, `nforum_posts`), grades, and certification indicators.
* **Gap & Relevance to EduCore:** Raw tabular records contain noise/missing fields and lack enforced relational integrity, prerequisite chains, seat caps, or append-only audit logs; serves as the realistic workload for ETL staging and 3NF loading in **EduCore**.

### 4. Ho et al. (2014)
* **APA Citation:** Ho, A. D., Reich, J., Nesterko, S., Seaton, D. T., Mullaney, T., Waldo, J., & Chuang, I. (2014). *HarvardX and MITx: The first year of open online courses, Fall 2012–Summer 2013* (HarvardX and MITx Working Paper No. 1). SSRN.
* **Source Type:** Working Paper / Empirical Baseline
* **Key Findings:** Documents enrollment, engagement, certification, and retention patterns across the first year of HarvardX and MITx open online courses.
* **Gap & Relevance to EduCore:** Explains educational participation and completion metrics at a macro level rather than database-level transactional enforcement; helps ground realistic grade/certification thresholds and workload behavior in **EduCore**.

### 5. Oracle Corporation (2024)
* **APA Citation:** Oracle Corporation. (2024). *Oracle Database PL/SQL Language Reference (21c/23ai)*. Oracle Help Center. https://docs.oracle.com/en/database/oracle/oracle-database/
* **Source Type:** Technical Documentation
* **Key Findings:** Specifies PL/SQL package architecture, explicit cursors, `BULK COLLECT` and `FORALL` bulk DML, `SELECT ... FOR UPDATE` row locking, triggers, and user-defined exceptions.
* **Gap & Relevance to EduCore:** Provides the core PL/SQL constructs needed to implement `PKG_ENROLLMENT`, `PKG_GRADING`, `PKG_CERTIFICATION`, `TRG_ENROLLMENT_AUDIT`, and `TRG_CERT_IMMUTABLE` cleanly inside the Oracle PDB.

### 6. Codd (1970)
* **APA Citation:** Codd, E. F. (1970). A relational model of data for large shared data banks. *Communications of the ACM*, *13*(6), 377–387. https://doi.org/10.1145/362384.362685
* **Source Type:** Foundational Peer-Reviewed Research Paper
* **Key Findings:** Introduces the relational data model, data independence, normal forms to eliminate update/insertion/deletion anomalies, and declarative integrity constraints for large shared databases.
* **Gap & Relevance to EduCore:** Provides the theoretical foundation for normalizing the 641k-record HarvardX–MITx dataset into 7 3NF tables (`LEARNERS`, `COURSES`, `COURSE_PREREQUISITES`, `ENROLLMENTS`, `ENGAGEMENT_METRICS`, `CERTIFICATES`, `AUDIT_LOG`), which **EduCore** extends with active PL/SQL business-rule packages and audit triggers.