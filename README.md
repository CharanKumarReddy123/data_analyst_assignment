# Data Analyst Assignment

This repository contains SQL schema setup files and query solutions for two sample case studies:

- Hotel Management System
- Clinic Management System

## Project Structure

`SQL/01_Hotel_Schema_Setup.sql`
Creates the hotel-related tables and inserts sample data.

`SQL/02_Hotel_Queries.sql`
Contains SQL solutions for hotel business questions.

`SQL/03_Clinic_Schema_Setup.sql`
Creates the clinic-related tables and inserts sample data.

`SQL/04_Clinic_Queries.sql`
Contains SQL solutions for clinic business questions.

`SQL/Python/`
Contains supporting Python utility scripts included in the assignment.

## How to Run

1. Run the schema setup file first.
2. Run the corresponding queries file next.

Example order:

- Hotel: `01_Hotel_Schema_Setup.sql` then `02_Hotel_Queries.sql`
- Clinic: `03_Clinic_Schema_Setup.sql` then `04_Clinic_Queries.sql`

## Notes

- SQL scripts are written for MySQL 8+ / MariaDB-style syntax.
- Some queries use window functions such as `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()`.
