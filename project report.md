# Gym Operations & Member Retention — SQL Project Report

## 1. Project Overview & Dataset Summary
- **Objective:** Analyze gym member registrations, payment transactions, and check-in activity to track branch revenue, plan distribution, payment behavior, and member visit gaps.
- **Tools Used:** MySQL (`gym_trainer` database), Microsoft Excel workbooks, SQL Joins & Window Functions.
- **Dataset Scale:**
  - **MEMBERS:** 1,200 members (`Member_Id`, `Name`, `Join_Date`, `Plan`, `Gender`, `Branch`) across 4 branches (`Clifton`, `DHA`, `F-7`, `Gulberg`) and 3 plans (`Monthly`, `Quarterly`, `Yearly`).
  - **PAYMENTS:** 2,500 payment records (`Payment_Id`, `Member_Id`, `Pay_Date`, `Amount`) totaling **36,884,000** across **1,039** unique paying members (average payment **14,753.60**, median **10,000**, range **4,000** to **30,000**).
  - **CHECKINS:** 8,000 check-in records (`Checkin_Id`, `Member_Id`, `Checkin_Date`, `Checkin_Hour`, `Duration_Min`) across **1,184** unique members (average duration **84.6** minutes, median **85.0** minutes, range **20** to **150** minutes).

## 2. SQL Techniques & Queries Implemented
| Analysis Area | SQL Concepts Used | Purpose in Project |
| :--- | :--- | :--- |
| **Schema & Relational Integrity** | `CREATE DATABASE`, `RENAME TABLE`, `ALTER TABLE`, `PRIMARY KEY`, `FOREIGN KEY` | Structures `members`, `payments`, and `checkins` tables and enforces `Member_Id` relationships. |
| **Demographic & Plan Breakdown** | `GROUP BY`, `COUNT(*)`, `WHERE`, `AND`/`OR` | Counts members by branch, plan, gender, branch-plan combinations, and DHA `Yearly`/`Quarterly` members. |
| **Revenue & High-Value Members** | `SUM()`, `INNER JOIN`, `GROUP BY ... ORDER BY ... DESC`, `HAVING` | Calculates total revenue, branch-wise collections, per-member spend, and members spending over `15,000`. |
| **Peak Hours & Workout Duration** | `COUNT(*)`, `ROUND(AVG(Duration_Min), 1)`, `MIN()`, `MAX()`, `LIMIT 5` | Identifies busiest check-in hours, average session lengths, hour `18` min/max durations, and top 5 members by workout minutes. |
| **Join Variations & Categorization** | `CASE WHEN`, `LEFT JOIN`, `RIGHT JOIN`, `UNION` (Full Join), Self Join, `CROSS JOIN` | Classifies payments (`> 5000` as `High Payment` vs `Normal Payment`) and demonstrates relational join types. |
| **Window Functions** | `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `LAG()`, `LEAD()` | Tracks payment sequence per member, ranks payment amounts with/without gaps, compares previous payment amounts, and checks next check-in dates. |

## 3. Key Findings & Insights
- **Branch Revenue Leader:** **Gulberg** leads total revenue at **10,110,000** (**27.41%** of total collections across **645** payments, avg **15,674.42**), followed by **Clifton** (**9,584,000** across **675** payments), **F-7** (**9,386,000** across **642** payments), and **DHA** (**7,804,000** across **538** payments).
- **Plan & Member Distribution:** Out of **1,200** members, **Monthly** is the largest plan with **670** members (**55.83%**), followed by **Quarterly** (**364**) and **Yearly** (**166**); **DHA** has **107** members on `Yearly` or `Quarterly` plans combined. Gender split is **611 Male** (**50.92%**) and **589 Female** (**49.08%**).
- **High Spenders & Repeat Payments:** **721** members have a cumulative payment total above **15,000**. Across repeat transactions (`ROW_NUMBER > 1`, total **1,461** repeat payments across **735** members), **498** show an amount increase (`amount_difference > 0`) vs. previous payment, **447** decrease, and **516** stay unchanged.
- **Peak Check-In Hours & Top Workout Time:** Check-ins peak at **Hour 5** (**508** check-ins), followed by **Hour 8** (**462**), **Hour 15** (**462**), **Hour 12** (**460**), and **Hour 20** (**455**). At **Hour 18**, workout duration ranges from **20** to **150** minutes. By cumulative workout time, `Member_Id = 1` leads with **18,491** minutes across **223** check-ins.
- **Visit Intervals & Drop-Off Risk:** Across **6,816** consecutive check-in intervals (`LEAD`), the average gap is **43.8** days (median **24.0** days). **4,169** intervals exceed **14** days (affecting **1,123** members), and **2,955** intervals exceed **30** days (affecting **1,104** members).

## 4. Business Recommendations
- **Reduce Long Check-In Gaps:** Because median visit gap is **24** days and thousands of check-in intervals exceed **14–30** days, trigger automated reminders or trainer check-ins when a member crosses **14** days without a visit.
- **Convert Monthly to Longer Plans:** Since **55.83%** of members choose `Monthly` plans, offer structured upgrade incentives into `Quarterly` or `Yearly` plans to improve predictable cash flow and retention.
- **Staff Peak Hours Strategically:** Align front-desk and floor coverage around high-traffic slots (`5`, `8`, `12`, `15`, and `20` hours) and maintain quality floor support during busy evening hours like `18`.
