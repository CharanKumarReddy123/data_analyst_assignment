-- ============================================================
-- 03_Clinic_Schema_Setup.sql
-- Table creation + data insertion for Clinic Management System
-- Run this FIRST before 04_Clinic_Queries.sql
-- ============================================================
 
DROP TABLE IF EXISTS clinic_sales;
DROP TABLE IF EXISTS expenses;
DROP TABLE IF EXISTS clinics;
DROP TABLE IF EXISTS customer;
 
-- clinics
CREATE TABLE clinics (
    cid         VARCHAR(50)  PRIMARY KEY,
    clinic_name VARCHAR(100) NOT NULL,
    city        VARCHAR(100),
    state       VARCHAR(100),
    country     VARCHAR(100)
);
 
-- customer
CREATE TABLE customer (
    uid    VARCHAR(50)  PRIMARY KEY,
    name   VARCHAR(100) NOT NULL,
    mobile VARCHAR(15)
);
 
-- clinic_sales
CREATE TABLE clinic_sales (
    oid          VARCHAR(50)    PRIMARY KEY,
    uid          VARCHAR(50)    NOT NULL,
    cid          VARCHAR(50)    NOT NULL,
    amount       DECIMAL(12,2)  NOT NULL,
    datetime     DATETIME       NOT NULL,
    sales_channel VARCHAR(50)   NOT NULL,
    FOREIGN KEY (uid) REFERENCES customer(uid),
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);
 
-- expenses
CREATE TABLE expenses (
    eid         VARCHAR(50)    PRIMARY KEY,
    cid         VARCHAR(50)    NOT NULL,
    description VARCHAR(200),
    amount      DECIMAL(12,2)  NOT NULL,
    datetime    DATETIME       NOT NULL,
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);
 
-- ── Sample Data ───────────────────────────────────────────────
-- 2 clinics per city, 2+ cities per state → Q4 & Q5 have meaning
 
INSERT INTO clinics VALUES
('cnc-001','Apollo Clinic',   'Hyderabad','Telangana',   'India'),
('cnc-002','MedLife Clinic',  'Hyderabad','Telangana',   'India'),
('cnc-003','Care Clinic',     'Warangal', 'Telangana',   'India'),
('cnc-004','HealthFirst',     'Mumbai',   'Maharashtra', 'India'),
('cnc-005','CityCare Clinic', 'Mumbai',   'Maharashtra', 'India'),
('cnc-006','Wellness Hub',    'Pune',     'Maharashtra', 'India'),
('cnc-007','Green Cross',     'Bangalore','Karnataka',   'India'),
('cnc-008','LifeCare Clinic', 'Mysuru',   'Karnataka',   'India');
 
INSERT INTO customer VALUES
('cust-001','Aarav Shah',   '9800000001'),
('cust-002','Meena Iyer',   '9800000002'),
('cust-003','Ravi Reddy',   '9800000003'),
('cust-004','Sunita Patel', '9800000004'),
('cust-005','Kiran Desai',  '9800000005'),
('cust-006','Ananya Roy',   '9800000006');
 
INSERT INTO clinic_sales VALUES
-- Sept 2021
('ord-001','cust-001','cnc-001',24999,'2021-09-05 10:00:00','online'),
('ord-002','cust-002','cnc-001',15000,'2021-09-12 11:30:00','walk-in'),
('ord-003','cust-003','cnc-002', 8000,'2021-09-15 14:00:00','online'),
('ord-004','cust-004','cnc-003',12000,'2021-09-20 09:00:00','referral'),
('ord-005','cust-001','cnc-004',30000,'2021-09-03 08:00:00','online'),
('ord-006','cust-005','cnc-005',18000,'2021-09-18 15:00:00','walk-in'),
('ord-007','cust-006','cnc-006', 5000,'2021-09-25 12:00:00','referral'),
('ord-008','cust-002','cnc-007',22000,'2021-09-07 10:30:00','online'),
('ord-009','cust-003','cnc-008', 9500,'2021-09-22 16:00:00','walk-in'),
-- Oct 2021
('ord-010','cust-001','cnc-001',35000,'2021-10-10 09:00:00','online'),
('ord-011','cust-004','cnc-004',27000,'2021-10-14 11:00:00','walk-in'),
('ord-012','cust-005','cnc-007',19000,'2021-10-20 14:00:00','referral'),
('ord-013','cust-002','cnc-002',11000,'2021-10-25 10:00:00','online'),
-- Nov 2021
('ord-014','cust-006','cnc-005',42000,'2021-11-05 08:30:00','online'),
('ord-015','cust-003','cnc-001',28000,'2021-11-12 13:00:00','walk-in'),
('ord-016','cust-001','cnc-003', 7500,'2021-11-18 15:30:00','referral');
 
INSERT INTO expenses VALUES
-- Sept 2021
('exp-001','cnc-001','Staff salaries',  8000,'2021-09-30 23:59:00'),
('exp-002','cnc-001','Medical supplies',3500,'2021-09-15 10:00:00'),
('exp-003','cnc-002','Rent',            5000,'2021-09-01 08:00:00'),
('exp-004','cnc-003','Utilities',       2000,'2021-09-10 09:00:00'),
('exp-005','cnc-004','Staff salaries', 12000,'2021-09-30 23:59:00'),
('exp-006','cnc-005','First-aid',         557,'2021-09-23 07:36:48'),
('exp-007','cnc-006','Utilities',       3000,'2021-09-20 11:00:00'),
('exp-008','cnc-007','Staff salaries',  9000,'2021-09-30 23:59:00'),
('exp-009','cnc-008','Rent',            4000,'2021-09-01 08:00:00'),
-- Oct 2021
('exp-010','cnc-001','Staff salaries',  8000,'2021-10-31 23:59:00'),
('exp-011','cnc-004','Medical supplies',6000,'2021-10-15 10:00:00'),
('exp-012','cnc-007','Staff salaries',  9000,'2021-10-31 23:59:00'),
('exp-013','cnc-002','Utilities',       1500,'2021-10-20 09:00:00'),
-- Nov 2021
('exp-014','cnc-005','Staff salaries', 10000,'2021-11-30 23:59:00'),
('exp-015','cnc-001','Rent',            6000,'2021-11-01 08:00:00'),
('exp-016','cnc-003','Medical supplies',2500,'2021-11-10 10:00:00');