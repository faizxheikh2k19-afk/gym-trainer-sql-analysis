create database gym_trainer ;
SELECT * FROM `gym_club_raw_data 1 for portfolio`;
SELECT * FROM PAYMENTS ;
SELECT COUNT(*) FROM payments;
SELECT * FROM CHECKINS;
USE gym_trainer;
-- for rename table name
RENAME TABLE `gym_club_raw_data 1 for portfolio` TO members;

SELECT 
    Plan, 
    COUNT(*) AS total_members
FROM members
GROUP BY Plan;
-- HAR GYM BRANCH ME KITNE MEMBERS REGISTERD HAIN,
SELECT 
    branch, 
    COUNT(*) AS total_members
FROM members
GROUP BY branch;
-- MALE AUR FEMALE KI COUNT KE LIYE,
SELECT 
    gender, 
    COUNT(*) AS total_members
FROM members
GROUP BY gender;
-- HAR GYM BRANCH ME KITNE HAR PLAN KE KITNE MEMBERS HAIN;
SELECT 
    branch, 
    plan, 
    COUNT(*) AS total_members
FROM members
GROUP BY branch, plan
ORDER BY branch, plan;
-- TOTAL KITNI PAYMENT HUI HAI AUR GYM KA TOTAL REVENUE KIA HAI,
SELECT 
    COUNT(*) AS total_payments, 
    SUM(amount) AS total_revenue
FROM payments;
-- payments aur members table ko Member_Id se jor kar sab se ziada se sab se kam nikali (desc) me ,
SELECT 
    member_id, 
    SUM(amount) AS total_amount
FROM payments
GROUP BY member_id
ORDER BY total_amount DESC;
-- Sirf un members ko dikhana jinhon ne total 15,000 se zyada payment ki hai (HAVING filter).
SELECT 
    member_id, 
    SUM(amount) AS total_amount
FROM payments
GROUP BY member_id
HAVING SUM(amount) > 15000;
-- Kis hour mein sabse zyada check-ins hote hain (peak hours), sabse busy ghanta upar.
SELECT 
    Checkin_Hour, 
    COUNT(*) AS total_checkins
FROM checkins
GROUP BY Checkin_Hour
ORDER BY total_checkins DESC;
-- Har hour ke total check-ins aur average workout duration (1 decimal place tak), hour ke order mein.
SELECT 
    Checkin_Hour, 
    COUNT(*) AS total_checkins,
    ROUND(AVG(Duration_Min), 1) AS avg_duration_min
FROM checkins
GROUP BY Checkin_Hour
ORDER BY Checkin_Hour;
-- Top 5 members jinhon ne gym mein sabse zyada total workout time (minutes) guzara aur unke total check-ins.
SELECT 
    Member_Id, 
    COUNT(*) AS total_checkins,
    SUM(Duration_Min) AS total_duration_min
FROM checkins
GROUP BY Member_Id
ORDER BY total_duration_min DESC
LIMIT 5
-- payments aur members ko Member_Id se jor kar har branch ka total revenue nikaalna.
SELECT 
    m.Branch, 
    SUM(p.Amount) AS total_revenue
FROM payments p
INNER JOIN members m 
    ON p.Member_Id = m.Member_Id
GROUP BY m.Branch
ORDER BY total_revenue DESC;
-- payments aur members ko Member_Id se jor (INNER JOIN) kar har branch ka total revenue nikaalna.
SELECT 
    m.Branch, 
    SUM(p.Amount) AS total_revenue
FROM payments p
INNER JOIN members m 
    ON p.Member_Id = m.Member_Id
GROUP BY m.Branch;

-- 1. Parent table (members) mein Member_Id ko Primary Key banana
ALTER TABLE members
ADD PRIMARY KEY (Member_Id);

-- 2. Child table (payments) ko Parent table (members) se Foreign Key ke zariye jorna
ALTER TABLE payments
ADD CONSTRAINT fk_payments_member
FOREIGN KEY (Member_Id) REFERENCES members(Member_Id);

-- 3. Doosre Child table (checkins) ko bhi Parent table (members) se jorna
ALTER TABLE checkins
ADD CONSTRAINT fk_checkins_member
FOREIGN KEY (Member_Id) REFERENCES members(Member_Id);

-- DHA branch mein Yearly ya Quarterly plan wale total members ki ginti nikaalna.
SELECT COUNT(*) AS total_members
FROM members
WHERE branch = 'DHA' 
  AND (Plan = 'Yearly' OR Plan = 'Quarterly');
  
  -- Shaam 6 baje (Checkin_Hour = 18) hone wale workouts ki sabse kam (MIN) aur sabse zyada (MAX) duration nikaalna.
SELECT 
    MIN(Duration_Min) AS min_duration,
    MAX(Duration_Min) AS max_duration
FROM checkins
WHERE Checkin_Hour = 18;

-- Har payment ko amount ke hisab se 'High Payment' (> 5000) ya 'Normal Payment' category dena.
SELECT 
    member_id, 
    amount, 
    CASE 
        WHEN amount > 5000 THEN 'High Payment' 
        ELSE 'Normal Payment' 
    END AS payment_category 
FROM payments
-- Har member ko uski payment ke saath dikhana (chahe usne payment ki ho ya na ki ho).
SELECT m.member_id, m.branch, p.amount 
FROM members m 
LEFT JOIN payments p 
    ON m.member_id = p.member_id;
    
    -- Payments ke saath members ko RIGHT JOIN karke member_id, branch aur payment amount dikhana.
SELECT 
    m.member_id, 
    m.branch, 
    p.amount 
FROM payments p 
RIGHT JOIN members m 
    ON p.member_id = m.member_id;

-- FULL JOIN (MySQL mein LEFT JOIN aur RIGHT JOIN ko UNION se jor kar).
SELECT 
    m.member_id, 
    m.branch, 
    p.amount 
FROM members m 
LEFT JOIN payments p 
    ON m.member_id = p.member_id
UNION
SELECT 
    m.member_id, 
    m.branch, 
    p.amount 
FROM members m 
RIGHT JOIN payments p 
    ON m.member_id = p.member_id;
    
    -- Ek hi branch ke do alag-alag members ke pairs nikaalna (SELF JOIN).
SELECT 
    a.member_id AS member_1, 
    b.member_id AS member_2, 
    a.branch
FROM members a 
JOIN members b 
    ON a.branch = b.branch 
   AND a.member_id < b.member_id 
LIMIT 20;

-- CROSS JOIN: Members aur payments ke combinations dikhana (bina ON condition ke).
SELECT 
    m.member_id, 
    m.branch, 
    p.amount
FROM members m
CROSS JOIN payments p
LIMIT 20;

DESCRIBE MEMBERS;
DESCRIBE PAYMENTS;
DESCRIBE CHECKINS;

-- 1. ROW_NUMBER(): Har member ki payments ko date ke hisab se sequence number dena
SELECT 
    p.Payment_Id,
    m.Member_Id,
    m.Name,
    p.Pay_Date,
    p.Amount,
    ROW_NUMBER() OVER (
        PARTITION BY m.Member_Id 
        ORDER BY p.Pay_Date ASC, p.Payment_Id ASC
    ) AS payment_number
FROM payments p
JOIN members m ON p.Member_Id = m.Member_Id;

-- 2. RANK(): Sabse zyada payment amount ki ranking (tie par number skip hota hai)
SELECT 
    p.Payment_Id,
    m.Name,
    p.Amount,
    RANK() OVER (ORDER BY p.Amount DESC) AS payment_rank
FROM payments p
JOIN members m ON p.Member_Id = m.Member_Id;

-- 3. DENSE_RANK(): Payment amount ke hisab se lagatar ranking (bina gap ke)
SELECT 
    p.Payment_Id,
    m.Name,
    p.Amount,
    DENSE_RANK() OVER (ORDER BY p.Amount DESC) AS dense_payment_rank
FROM payments p
JOIN members m ON p.Member_Id = m.Member_Id;

-- 4. LAG(): Har member ki pichhli payment amount aur current payment ka farq dekhna
SELECT 
    p.Payment_Id,
    m.Member_Id,
    m.Name,
    p.Pay_Date,
    p.Amount AS current_amount,
    LAG(p.Amount) OVER (
        PARTITION BY m.Member_Id 
        ORDER BY p.Pay_Date ASC, p.Payment_Id ASC
    ) AS previous_amount,
    p.Amount - LAG(p.Amount) OVER (
        PARTITION BY m.Member_Id 
        ORDER BY p.Pay_Date ASC, p.Payment_Id ASC
    ) AS amount_difference
FROM payments p
JOIN members m ON p.Member_Id = m.Member_Id;

-- 5. LEAD(): Har member ki agli check-in date dekhna taake workout gap pata chale
SELECT 
    c.Checkin_Id,
    m.Member_Id,
    m.Name,
    c.Checkin_Date AS current_checkin,
    c.Duration_Min,
    LEAD(c.Checkin_Date) OVER (
        PARTITION BY m.Member_Id 
        ORDER BY c.Checkin_Date ASC, c.Checkin_Id ASC
    ) AS next_checkin_date
FROM checkins c
JOIN members m ON c.Member_Id = m.Member_Id;
