-- ============================================================
-- 04_Clinic_Queries.sql
-- Solutions for Part B - Clinic Management System (Q1-Q5)
-- Run 03_Clinic_Schema_Setup.sql first
-- NOTE: Change year/month values where indicated
-- ============================================================

-- ------------------------------------------------------------
-- Q1. Revenue from each sales channel in a given year
-- Logic: GROUP BY sales_channel, SUM(amount)
-- ------------------------------------------------------------

SELECT
    sales_channel,
    ROUND(SUM(amount), 2) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel
ORDER BY total_revenue DESC;

-- Expected output (2021):
-- online   | 224999
-- walk-in  |  64500
-- referral |  24500


-- ------------------------------------------------------------
-- Q2. Top 10 most valuable customers for a given year
-- Logic: SUM spend per customer, ORDER DESC, LIMIT 10
-- ------------------------------------------------------------

SELECT
    cs.uid,
    c.name,
    c.mobile,
    ROUND(SUM(cs.amount), 2) AS total_spend
FROM clinic_sales cs
JOIN customer c ON cs.uid = c.uid
WHERE YEAR(cs.datetime) = 2021
GROUP BY cs.uid, c.name, c.mobile
ORDER BY total_spend DESC
LIMIT 10;

-- Expected output (2021):
-- cust-001 | Aarav Shah | 97499
-- cust-006 | Ananya Roy | 47000
-- cust-003 | Ravi Reddy | 45500


-- ------------------------------------------------------------
-- Q3. Month-wise revenue, expense, profit, status (2021)
-- Logic: Aggregate revenue and expenses separately by month,
--        UNION both month sets, compute profit = revenue - expense
-- ------------------------------------------------------------

WITH monthly_revenue AS (
    SELECT
        MONTH(datetime) AS month_num,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
),
monthly_expense AS (
    SELECT
        MONTH(datetime) AS month_num,
        SUM(amount) AS expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
)
SELECT
    COALESCE(r.month_num, e.month_num) AS month_num,
    ROUND(COALESCE(r.revenue, 0), 2) AS revenue,
    ROUND(COALESCE(e.expense, 0), 2) AS expense,
    ROUND(COALESCE(r.revenue, 0) - COALESCE(e.expense, 0), 2) AS profit,
    CASE
        WHEN COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) > 0 THEN 'Profitable'
        ELSE 'Not-Profitable'
    END AS status
FROM monthly_revenue r
LEFT JOIN monthly_expense e ON r.month_num = e.month_num

UNION

SELECT
    COALESCE(r.month_num, e.month_num) AS month_num,
    ROUND(COALESCE(r.revenue, 0), 2) AS revenue,
    ROUND(COALESCE(e.expense, 0), 2) AS expense,
    ROUND(COALESCE(r.revenue, 0) - COALESCE(e.expense, 0), 2) AS profit,
    CASE
        WHEN COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) > 0 THEN 'Profitable'
        ELSE 'Not-Profitable'
    END AS status
FROM monthly_expense e
LEFT JOIN monthly_revenue r ON e.month_num = r.month_num
ORDER BY month_num;

-- Expected output (2021):
-- month 9  | 144499 | 44057 | 100442 | Profitable
-- month 10 |  92000 | 24500 |  67500 | Profitable
-- month 11 |  77500 | 18500 |  59000 | Profitable


-- ------------------------------------------------------------
-- Q4. Most profitable clinic per city for a given month
-- Logic: Aggregate sales and expenses separately per clinic,
--        then rank clinics inside each city by profit
-- ------------------------------------------------------------

WITH monthly_sales AS (
    SELECT
        cid,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
      AND MONTH(datetime) = 9
    GROUP BY cid
),
monthly_expenses AS (
    SELECT
        cid,
        SUM(amount) AS expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
      AND MONTH(datetime) = 9
    GROUP BY cid
),
clinic_profit AS (
    SELECT
        cl.cid,
        cl.clinic_name,
        cl.city,
        ROUND(COALESCE(ms.revenue, 0), 2) AS revenue,
        ROUND(COALESCE(me.expense, 0), 2) AS expense,
        ROUND(COALESCE(ms.revenue, 0) - COALESCE(me.expense, 0), 2) AS profit
    FROM clinics cl
    LEFT JOIN monthly_sales ms ON cl.cid = ms.cid
    LEFT JOIN monthly_expenses me ON cl.cid = me.cid
),
ranked AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY city ORDER BY profit DESC) AS rk
    FROM clinic_profit
)
SELECT
    city,
    cid,
    clinic_name,
    revenue,
    expense,
    profit
FROM ranked
WHERE rk = 1
ORDER BY city;


-- ------------------------------------------------------------
-- Q5. Second least profitable clinic per state for a given month
-- Logic: Aggregate sales and expenses separately per clinic,
--        then DENSE_RANK ascending inside each state
-- ------------------------------------------------------------

WITH monthly_sales AS (
    SELECT
        cid,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
      AND MONTH(datetime) = 9
    GROUP BY cid
),
monthly_expenses AS (
    SELECT
        cid,
        SUM(amount) AS expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
      AND MONTH(datetime) = 9
    GROUP BY cid
),
clinic_profit AS (
    SELECT
        cl.cid,
        cl.clinic_name,
        cl.state,
        ROUND(COALESCE(ms.revenue, 0), 2) AS revenue,
        ROUND(COALESCE(me.expense, 0), 2) AS expense,
        ROUND(COALESCE(ms.revenue, 0) - COALESCE(me.expense, 0), 2) AS profit
    FROM clinics cl
    LEFT JOIN monthly_sales ms ON cl.cid = ms.cid
    LEFT JOIN monthly_expenses me ON cl.cid = me.cid
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS rk
    FROM clinic_profit
)
SELECT
    state,
    cid,
    clinic_name,
    revenue,
    expense,
    profit
FROM ranked
WHERE rk = 2
ORDER BY state;
