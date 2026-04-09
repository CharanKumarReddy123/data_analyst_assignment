-- ============================================================
-- 02_Hotel_Queries.sql
-- Solutions for Part A — Hotel Management System (Q1–Q5)
-- Run 01_Hotel_Schema_Setup.sql first
-- ============================================================
 
-- ────────────────────────────────────────────────────────────
-- Q1. For every user, get user_id and last booked room_no
-- Logic: Find latest booking_date per user → get its room_no
-- ────────────────────────────────────────────────────────────
 
-- Method A: Correlated subquery using MAX(booking_date)
SELECT
    u.user_id,
    b.room_no AS last_booked_room
FROM users u
JOIN bookings b ON u.user_id = b.user_id
WHERE b.booking_date = (
    SELECT MAX(b2.booking_date)
    FROM bookings b2
    WHERE b2.user_id = u.user_id
);
 
-- Method B: ROW_NUMBER window function (MySQL 8+)
SELECT user_id, room_no AS last_booked_room
FROM (
    SELECT
        user_id,
        room_no,
        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY booking_date DESC
        ) AS rn
    FROM bookings
) t
WHERE rn = 1;
 
-- Expected output:
-- usr-001 | rm-105
-- usr-002 | rm-101
-- usr-003 | rm-106
-- usr-004 | rm-102
 
 
-- ────────────────────────────────────────────────────────────
-- Q2. booking_id and total billing amount for every booking
--     created in November 2021
-- Logic: JOIN bookings + booking_commercials + items,
--        filter MONTH=11 YEAR=2021, SUM(qty * rate)
-- ────────────────────────────────────────────────────────────
 
SELECT
    bc.booking_id,
    ROUND(SUM(bc.item_quantity * i.item_rate), 2) AS total_billing_amount
FROM booking_commercials bc
JOIN items    i ON bc.item_id    = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
WHERE
    YEAR(b.booking_date)  = 2021
    AND MONTH(b.booking_date) = 11
GROUP BY bc.booking_id;
 
-- Expected output (sample data):
-- bk-005 | 975.00   (2*250 + 3*95 + 2*60 = 500+285+120)
-- bk-006 | 1,177.00 (3*180 + 2*160 + 4*89 = 540+320+356)
-- bk-007 | 588.00   (6*18 + 5*30 + 3*60 = 108+150+180)
 
 
-- ────────────────────────────────────────────────────────────
-- Q3. bill_id and bill amount of all bills in October 2021
--     where bill amount > 1000
-- Logic: Filter bill_date to Oct 2021, GROUP BY bill_id,
--        use HAVING to keep only those > 1000
-- ────────────────────────────────────────────────────────────
 
SELECT
    bc.bill_id,
    ROUND(SUM(bc.item_quantity * i.item_rate), 2) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE
    YEAR(bc.bill_date)  = 2021
    AND MONTH(bc.bill_date) = 10
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;
 
-- Expected output:
-- bl-003 | 1750.00  (3*250 + 2*180 + 4*160 = 750+360+640)
-- bl-004 is 180.00 → excluded by HAVING
 
 
-- ────────────────────────────────────────────────────────────
-- Q4. Most ordered and least ordered item of each month, 2021
-- Logic: SUM qty per item per month, then RANK() both ways
-- ────────────────────────────────────────────────────────────
 
WITH monthly_totals AS (
    SELECT
        MONTH(bc.bill_date)   AS month_num,
        i.item_id,
        i.item_name,
        SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY MONTH(bc.bill_date), i.item_id, i.item_name
),
ranked AS (
    SELECT
        month_num,
        item_name,
        total_qty,
        RANK() OVER (PARTITION BY month_num ORDER BY total_qty DESC) AS rank_most,
        RANK() OVER (PARTITION BY month_num ORDER BY total_qty ASC)  AS rank_least
    FROM monthly_totals
)
SELECT
    month_num,
    MAX(CASE WHEN rank_most  = 1 THEN item_name END) AS most_ordered_item,
    MAX(CASE WHEN rank_least = 1 THEN item_name END) AS least_ordered_item
FROM ranked
WHERE rank_most = 1 OR rank_least = 1
GROUP BY month_num
ORDER BY month_num;
 
-- Note: RANK() handles ties automatically. If multiple items tie,
-- remove MAX() and GROUP BY to see all tied items.
 
 
-- ────────────────────────────────────────────────────────────
-- Q5. Customer with the SECOND highest bill value each month
-- Logic: Aggregate total bill per customer per month,
--        DENSE_RANK descending, filter where rank = 2
-- ────────────────────────────────────────────────────────────
 
WITH customer_monthly AS (
    SELECT
        u.user_id,
        u.name,
        MONTH(bc.bill_date)                           AS month_num,
        ROUND(SUM(bc.item_quantity * i.item_rate), 2) AS bill_value
    FROM booking_commercials bc
    JOIN items    i ON bc.item_id    = i.item_id
    JOIN bookings b ON bc.booking_id = b.booking_id
    JOIN users    u ON b.user_id     = u.user_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY u.user_id, u.name, MONTH(bc.bill_date)
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY month_num
            ORDER BY bill_value DESC
        ) AS dr
    FROM customer_monthly
)
SELECT
    month_num,
    user_id,
    name,
    bill_value AS second_highest_bill_value
FROM ranked
WHERE dr = 2
ORDER BY month_num;
 
-- DENSE_RANK is preferred over RANK here so that if 2 customers
-- tie for 1st, the next distinct value still gets rank=2.