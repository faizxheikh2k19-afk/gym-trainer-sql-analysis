Markdown
# Gym Trainer SQL Analysis

SQL analysis on gym operational data using **MySQL**, covering member details, payment history, and check-in activity.

## Dataset & Tables
- **MEMBERS** (`Member_Id`, `Name`, `Join_Date`, `Plan`, `Gender`, `Branch`)
- **PAYMENTS** (`Payment_Id`, `Member_Id`, `Pay_Date`, `Amount`)
- **CHECKINS** (`Checkin_Id`, `Member_Id`, `Checkin_Date`, `Checkin_Hour`, `Duration_Min`)

## What’s Inside
- `GYM_TRAINER.sql` — SQL queries using table joins and window functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`) to track payment sequences, rank payment amounts, compare previous payments, and check gaps between member check-ins.
- Excel workbooks (`MEMBERS`, `PAYMENTS`, `CHECKINS`) used alongside the project data.

## Tools Used
- MySQL / SQL
- Microsoft Excel
