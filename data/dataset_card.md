# Dataset Card: HarvardX–MITx Person-Course Academic Year 2013

## Overview
* **Raw File Location:** `data/raw/Courses.csv` (stored untouched; read-only reference)
* **Source Link:** https://www.kaggle.com/datasets/thedevastator/online-course-user-engagement-data (HarvardX–MITx Person-Course Academic Year 2013 De-Identified dataset, version 2.0)
* **Licence:** Other (specified in description)
* **Format & Size:** CSV; `641,138` rows across `22` columns
* **Date Collected:** `2023-12-21` (per local file timestamp on `data/raw/Courses.csv`)
* **Anonymization Status:** De-identified via `userid_DI` (no personal names, phone numbers, or national IDs in raw records)
* **What One Record Represents:** One learner's enrollment, engagement, grade, and completion record for a specific course offering in Academic Year 2013 across `16` distinct offerings (`HarvardX` and `MITx`).

## Data Quality Audit (Counts Only — No Modifications Applied Yet)
* **Total Rows / Columns:** `641,138` rows, `22` columns
* **Exact Duplicate Rows:** `0`
* **Duplicate `(userid_DI, course_id)` Pairs:** `0`
* **Missing / Null Values by Field:**
  * `roles`: `641,138` (100% null/empty across all rows)
  * `incomplete_flag`: `540,977`
  * `nplay_video`: `457,530`
  * `nchapters`: `258,753`
  * `nevents`: `199,151`
  * `last_event_DI`: `178,954`
  * `ndays_act`: `162,743`
  * `LoE_DI`: `106,008`
  * `YoB`: `96,605`
  * `gender`: `86,806`
  * `grade`: `48,372`
* **Formatting / Representation Anomalies:**
  * Whitespace-only strings in `grade`: `9,028` rows
  * Distinct `course_id` values (`16`): `HarvardX/CB22x/2013_Spring`, `HarvardX/CS50x/2012`, `HarvardX/ER22x/2013_Spring`, `HarvardX/PH207x/2012_Fall`, `HarvardX/PH278x/2013_Spring`, `MITx/14.73x/2013_Spring`, `MITx/2.01x/2013_Spring`, `MITx/3.091x/2012_Fall`, `MITx/3.091x/2013_Spring`, `MITx/6.002x/2012_Fall`, `MITx/6.002x/2013_Spring`, `MITx/6.00x/2012_Fall`, `MITx/6.00x/2013_Spring`, `MITx/7.00x/2013_Spring`, `MITx/8.02x/2013_Spring`, `MITx/8.MReV/2013_Summer`
  * Distinct `LoE_DI` values (`5`): `Bachelor's`, `Doctorate`, `Less than Secondary`, `Master's`, `Secondary`
  * Distinct `gender` values (`3`): `f`, `m`, `o`