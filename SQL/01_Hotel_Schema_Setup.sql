-- ============================================================
-- 01_Hotel_Schema_Setup.sql
-- Table creation + data insertion for Hotel Management System
-- Run this FIRST before 02_Hotel_Queries.sql
-- Compatible with: MySQL 8+, MariaDB
-- ============================================================
 
DROP TABLE IF EXISTS booking_commercials;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS items;
DROP TABLE IF EXISTS users;
 
-- users
CREATE TABLE users (
    user_id         VARCHAR(50)  PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    phone_number    VARCHAR(15),
    mail_id         VARCHAR(100),
    billing_address TEXT
);
 
-- items
CREATE TABLE items (
    item_id   VARCHAR(50)   PRIMARY KEY,
    item_name VARCHAR(100)  NOT NULL,
    item_rate DECIMAL(10,2) NOT NULL
);
 
-- bookings
CREATE TABLE bookings (
    booking_id   VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME    NOT NULL,
    room_no      VARCHAR(50) NOT NULL,
    user_id      VARCHAR(50) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
 
-- booking_commercials
CREATE TABLE booking_commercials (
    id            VARCHAR(50)    PRIMARY KEY,
    booking_id    VARCHAR(50)    NOT NULL,
    bill_id       VARCHAR(50)    NOT NULL,
    bill_date     DATETIME       NOT NULL,
    item_id       VARCHAR(50)    NOT NULL,
    item_quantity DECIMAL(10,2)  NOT NULL,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id)    REFERENCES items(item_id)
);
 
-- ── Sample Data ───────────────────────────────────────────────
INSERT INTO users VALUES
('usr-001','John Doe',   '9711111111','john.doe@example.com',   '12, MG Road, Hyderabad'),
('usr-002','Jane Smith', '9722222222','jane.smith@example.com', '45, Park Ave, Mumbai'),
('usr-003','Raj Kumar',  '9733333333','raj.kumar@example.com',  '88, Anna Nagar, Chennai'),
('usr-004','Priya Nair', '9744444444','priya.nair@example.com', '22, FC Road, Pune');
 
INSERT INTO items VALUES
('itm-001','Tawa Paratha',    18.00),
('itm-002','Mix Veg',         89.00),
('itm-003','Butter Chicken', 250.00),
('itm-004','Masala Chai',     30.00),
('itm-005','Paneer Tikka',   180.00),
('itm-006','Dal Tadka',       95.00),
('itm-007','Veg Biryani',    160.00),
('itm-008','Lassi',           60.00);
 
-- Multiple bookings per user so Q1 (last room) is testable
INSERT INTO bookings VALUES
('bk-001','2021-09-10 14:00:00','rm-101','usr-001'),
('bk-002','2021-09-23 07:36:48','rm-102','usr-002'),
('bk-003','2021-10-05 09:15:00','rm-103','usr-003'),
('bk-004','2021-10-18 11:00:00','rm-104','usr-004'),
('bk-005','2021-11-02 08:30:00','rm-105','usr-001'),  -- usr-001 latest → rm-105
('bk-006','2021-11-15 16:00:00','rm-101','usr-002'),  -- usr-002 latest → rm-101
('bk-007','2021-11-20 10:45:00','rm-106','usr-003'),  -- usr-003 latest → rm-106
('bk-008','2021-12-01 13:00:00','rm-102','usr-004');  -- usr-004 latest → rm-102
 
-- Sept bookings
INSERT INTO booking_commercials VALUES
('bc-001','bk-001','bl-001','2021-09-10 15:00:00','itm-001',3),
('bc-002','bk-001','bl-001','2021-09-10 15:00:00','itm-002',2),
('bc-003','bk-001','bl-001','2021-09-10 15:00:00','itm-004',4),
('bc-004','bk-002','bl-002','2021-09-23 12:03:22','itm-003',1),
('bc-005','bk-002','bl-002','2021-09-23 12:03:22','itm-005',2),
-- Oct: bl-003 total=1750 (>1000 ✓), bl-004 total=180 (<1000 excluded from Q3)
('bc-006','bk-003','bl-003','2021-10-06 09:00:00','itm-003',3),
('bc-007','bk-003','bl-003','2021-10-06 09:00:00','itm-005',2),
('bc-008','bk-003','bl-003','2021-10-06 09:00:00','itm-007',4),
('bc-009','bk-004','bl-004','2021-10-18 12:00:00','itm-001',5),
('bc-010','bk-004','bl-004','2021-10-18 12:00:00','itm-004',3),
-- Nov bookings (appear in Q2)
('bc-011','bk-005','bl-005','2021-11-02 09:00:00','itm-003',2),
('bc-012','bk-005','bl-005','2021-11-02 09:00:00','itm-006',3),
('bc-013','bk-005','bl-005','2021-11-02 09:00:00','itm-008',2),
('bc-014','bk-006','bl-006','2021-11-15 17:00:00','itm-005',3),
('bc-015','bk-006','bl-006','2021-11-15 17:00:00','itm-007',2),
('bc-016','bk-006','bl-006','2021-11-15 17:00:00','itm-002',4),
('bc-017','bk-007','bl-007','2021-11-20 11:30:00','itm-001',6),
('bc-018','bk-007','bl-007','2021-11-20 11:30:00','itm-004',5),
('bc-019','bk-007','bl-007','2021-11-20 11:30:00','itm-008',3),
-- Dec booking
('bc-020','bk-008','bl-008','2021-12-01 14:00:00','itm-003',1),
('bc-021','bk-008','bl-008','2021-12-01 14:00:00','itm-006',2);
 



