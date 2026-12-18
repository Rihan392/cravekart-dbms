# CraveKart – DBMS Project (MySQL 8)

**Student Name:** MOHAMMAD RIHAN CHOUDHARY  
**Roll Number:** 2510992848  
**Section:** G16  
**Domain:** Online Food Ordering, Cloud Kitchen & Delivery Fulfillment System  

## Files Included

1. `01_schema.sql` – Database creation (`cravekart_db`) and all 13 BCNF-normalized tables with primary keys, foreign keys, UNIQUE constraints, CHECK constraints, and MySQL 8 `VIRTUAL` generated columns.
2. `02_sample_data.sql` – Sample `INSERT` records across all 13 tables.
3. `03_stored_programs.sql` – Phase 4 MySQL stored programs:
   - **Cursors:** `sp_cursor_loyalty_report`, `sp_cursor_category_revenue`
   - **Stored Procedures:** `sp_place_order_summary`, `sp_update_order_status`
   - **Functions:** `fn_calculate_delivery_fee`, `fn_calculate_cravepoints`
   - **Triggers:** `trg_after_order_delivered_points`, `trg_prevent_cancelled_to_delivered`
4. `04_verification_queries.sql` – Verification, multi-table JOINs, function tests, and stored procedure calls.

## How to Run in MySQL / VS Code Terminal

```bash
mysql -u root -p < 01_schema.sql
mysql -u root -p < 02_sample_data.sql
mysql -u root -p < 03_stored_programs.sql
mysql -u root -p < 04_verification_queries.sql
```
