# Courier Delivery System (Oracle Database)

![Oracle Database](https://img.shields.io/badge/Oracle%20Database-12c%2B%20(PDB)-F80000?style=flat-square&logo=oracle&logoColor=white)
![SQL & PL/SQL](https://img.shields.io/badge/Language-SQL%20%26%20PL%2FSQL-00758F?style=flat-square)
![Project](https://img.shields.io/badge/Project-18%20%E2%80%94%20Courier%20Delivery%20System-2D3748?style=flat-square)
![Progress](https://img.shields.io/badge/Status-Parts%20A%2C%20C%20%26%20D%20Implemented-2E7D32?style=flat-square)

---

## Project Overview

The **Courier Delivery System** (Project 18) is an Oracle Database application designed to manage package catalogues, customer records, courier assignments, and delivery transactions inside an Oracle Pluggable Database (PDB).

Beyond core data storage, the system demonstrates complete enterprise-style database practices in an academic setting: multi-user role and privilege governance, relational integrity constraints, PL/SQL analytical functions, slot-aware delivery scheduling procedures, cursor-driven reporting, summary views, lock/deadlock diagnostics, and automatic row-level DML audit logging.

---

## Business Problem

A courier delivery service processes recurring shipments across multiple package categories, customers, and delivery couriers. Without centralized database constraints and transactional logic, the business faces several operational risks:

- **Double-booked couriers:** Assigning two active deliveries to the same courier at the exact same date and time slot causes fulfillment conflicts.
- **Inconsistent pricing history:** Updating a package type's shipping fee in the catalogue could corrupt historical delivery billing unless the fee is captured at transaction time.
- **Excessive user privileges:** Allowing data-entry operators to own schemas or modify audit tables compromises data security and separation of duties.
- **Missing visibility and auditability:** Managers require clear operational summaries, active session monitoring, concurrency conflict diagnostics, and automated audit logs for every insert and update.

---

## Project Objectives

- Establish strict separation of duties across `DBA`, `MANAGER_USER`, `USER1` (owner), and `USER2` (data entry) accounts using custom roles, direct PL/SQL grants, `WITH ADMIN OPTION`, and `WITH GRANT OPTION`.
- Design a normalized relational schema (`Packages`, `Customers`, `Couriers`, `Deliveries`, and `Deliveries_LOG`) enforced by primary keys, foreign keys, `UNIQUE`, `NOT NULL`, and `CHECK` constraints.
- Implement PL/SQL stored functions and procedures to compute delivery metrics and automate conflict-free courier scheduling.
- Provide formatted procedural reports via Cursor `FOR LOOP` constructs and reusable reporting views (`V_Deliveries_DETAILS` and `V_Deliveries_SUMMARY`).
- Diagnose real-time row blocking via `V$SESSION`, reproduce and resolve a two-table deadlock (`ORA-00060`), and record all transaction changes automatically using a row-level trigger.

---

## System Features

- **Role-Based Access Control:** Segregated administration, schema ownership, and data-entry permissions verified through Oracle Data Dictionary views.
- **Package Catalogue & Fee Snapshot:** Reusable package definitions whose `ShippingFee` is copied into each delivery transaction at creation time.
- **Exact Date-Time Slot Scheduling:** Courier availability validation down to exact date-and-time `DATE` values, freeing slots automatically when deliveries are cancelled.
- **PL/SQL Analytics & Validation:** Category average fees, customer total fees, top package category lookup, and custom error codes (`-20001`) when all couriers are occupied.
- **Reporting & Views:** Cursor-based status reporting (`Pending`, `DELIVERED`, `CANCELLED`) alongside detail and summary views.
- **Concurrency & Auditing:** Controlled blocking and deadlock labs using uncommitted transactions plus automatic `INSERT`/`UPDATE` audit logging into `Deliveries_LOG`.

---

## Technologies Used

| Component | Technology / Tool |
|---|---|
| **Database Engine** | Oracle Database 12c or later (Pluggable Database / PDB) |
| **Query & Administration** | Oracle SQL (DDL, DML, DCL, TCL) |
| **Procedural Logic** | Oracle PL/SQL (Functions, Procedures, Cursors, Triggers) |
| **Monitoring & Metadata** | Oracle Data Dictionary (`DBA_*`, `USER_*`) & `V$SESSION` |
| **Database Clients** | SQL\*Plus / Oracle SQL Developer |
| **Documentation** | Markdown & Mermaid Diagrams |

---

## Complete Database Architecture

The system operates inside an Oracle **Pluggable Database (PDB)** using a four-layer account and object architecture:

```mermaid
flowchart LR
    DBA["DBA (SYS / SYSTEM / PDB Admin)"] -->|"Grants role privileges"| ROLE["MANAGER_ROLE"]
    ROLE -->|"Assigned to"| MGR["MANAGER_USER"]
    MGR -->|"Creates and grants direct DDL and ADMIN privileges"| U1["USER1 (Schema Owner)"]
    MGR -->|"Creates and manages via ALTER USER"| U2["USER2 (Data Entry)"]
    U1 -->|"Grants CREATE SESSION via ADMIN OPTION"| U2
    U1 -->|"Owns"| OBJ["Tables, Sequences, Functions, Procedure, Views, Trigger"]
    U1 -->|"Grants SELECT, INSERT, UPDATE, EXECUTE and GRANT OPTION"| U2
    U2 -->|"Inserts and updates rows"| OBJ
    OBJ -->|"DML Trigger logs changes"| LOG["Deliveries_LOG"]
    MGR -->|"Monitors sessions and locks"| VSESS["V$SESSION"]
```

1. **Administration Layer (`DBA` & `MANAGER_USER`):** The DBA provisions `MANAGER_ROLE` and `MANAGER_USER`. The Manager provisions `USER1` and `USER2`, allocates `USERS` tablespace quota, runs `ALTER USER` administration, and queries `V$SESSION` for session/lock monitoring.
2. **Schema & Logic Layer (`USER1`):** Owns all core tables, sequences, views, stored functions, stored procedure, and triggers.
3. **Transaction Layer (`USER2`):** Connects using session privileges delegated by `USER1`, inserts valid records into `Deliveries`, and executes concurrent updates during lock/deadlock tests.
4. **Audit & Diagnostic Layer:** Row-level DML changes on `Deliveries` write automatically to `Deliveries_LOG` under owner rights, while `V$SESSION` exposes active session IDs and blocking locks.

---

## Database Tables and Relationships

### Table Definitions

| Table | Role | Columns | Data Types & Constraints |
|---|---|---|---|
| **Packages** | Catalogue of reusable package types | `PackageID`, `Description`, `Category`, `ShippingFee` | `PackageID` (`NUMBER`, PK), `Description` (`VARCHAR2`, `NOT NULL`), `Category` (`VARCHAR2`, `NOT NULL`), `ShippingFee` (`NUMBER(10,2)`, `>= 0`) |
| **Customers** | Customer directory | `CustomerID`, `Name`, `Phone` | `CustomerID` (`NUMBER`, PK), `Name` (`VARCHAR2`, `NOT NULL`), `Phone` (`VARCHAR2`, `NOT NULL`, `UNIQUE`) |
| **Couriers** | Courier directory *(added per design notes)* | `CourierID`, `Name`, `Phone` | `CourierID` (`NUMBER`, PK), `Name` (`VARCHAR2`, `NOT NULL`), `Phone` (`VARCHAR2`, `NOT NULL`, `UNIQUE`) |
| **Deliveries** | Main transaction table | `DeliveryID`, `PackageID`, `CustomerID`, `CourierID`, `DeliveryDate`, `Fee`, `Status` | `DeliveryID` (PK), `PackageID` (FK), `CustomerID` (FK), `CourierID` (FK, added), `DeliveryDate` (`DATE`, `NOT NULL`), `Fee` (`NUMBER(10,2)`, `>= 0`), `Status` (`VARCHAR2`, `CHECK (Status IN ('SCHEDULED', 'DELIVERED', 'CANCELLED'))`) |
| **Deliveries_LOG** | Trigger audit table *(Part B / K)* | `LogID`, `DeliveryID`, `ActionType`, `ActionTime` | `LogID` (PK), `DeliveryID` (`NUMBER`, `NOT NULL`), `ActionType` (`CHECK (ActionType IN ('INSERT', 'UPDATE'))`), `ActionTime` (`TIMESTAMP DEFAULT SYSTIMESTAMP`) |

### Primary and Foreign Keys

- **Primary Keys:** Every table defines a single-column primary key (`PackageID`, `CustomerID`, `CourierID`, `DeliveryID`, `LogID`) populated via Oracle sequences (such as `deliveries_seq`) or identity columns.
- **Foreign Keys on `Deliveries`:**
  - `Deliveries.PackageID` references `Packages.PackageID` (`1:N` — one package type can be shipped many times).
  - `Deliveries.CustomerID` references `Customers.CustomerID` (`1:N` — one customer can have many deliveries).
  - `Deliveries.CourierID` references `Couriers.CourierID` (`1:N` — one courier handles many deliveries across different slots).

---

## Entity-Relationship Diagram

```mermaid
erDiagram
    PACKAGES ||--o{ DELIVERIES : "catalogued in"
    CUSTOMERS ||--o{ DELIVERIES : "places"
    COURIERS ||--o{ DELIVERIES : "delivers"

    PACKAGES {
        number PackageID PK
        varchar2 Description
        varchar2 Category
        number ShippingFee
    }
    CUSTOMERS {
        number CustomerID PK
        varchar2 Name
        varchar2 Phone
    }
    COURIERS {
        number CourierID PK
        varchar2 Name
        varchar2 Phone
    }
    DELIVERIES {
        number DeliveryID PK
        number PackageID FK
        number CustomerID FK
        number CourierID FK
        date DeliveryDate
        number Fee
        varchar2 Status
    }
```

---

## Business Rules and Constraints

- **Courier Addition & Sample Size:** `Couriers` and `Deliveries.CourierID` are required additions so slot availability can be enforced. Each reference table (`Packages`, `Customers`, `Couriers`) holds at least 5 sample rows across mixed categories.
- **Time-Slot Granularity:** `DeliveryDate` is an Oracle `DATE` storing both date and time. One slot equals one exact `DeliveryDate` value, and a courier may handle at most one non-cancelled delivery per slot.
- **Status Lifecycle:** Allowed values are `'SCHEDULED'`, `'DELIVERED'`, and `'CANCELLED'`. Cancelled deliveries free the courier's slot for rebooking and are excluded from all Part D functions.
- **Catalogue Fee Copying:** Each `Packages` row defines a catalogue entry rather than an individual physical parcel. When a delivery is inserted or scheduled, `Deliveries.Fee` is copied from `Packages.ShippingFee`.
- **Direct Inserts vs. Procedure:** Direct `INSERT` statements by `USER2` must satisfy all table constraints and point to valid reference rows; slot availability validation is enforced by the stored procedure.

---

## Database Users, Roles, and Privileges

| Account / Role | Created By | System Privileges | Object Privileges | Notes |
|---|---|---|---|---|
| **MANAGER_ROLE** | DBA | `CREATE SESSION`, `CREATE USER`, `ALTER USER`, `GRANT ANY PRIVILEGE` | `SELECT ON SYS.V_$SESSION` | Role privileges suffice for SQL management statements |
| **MANAGER_USER** | DBA | Granted `MANAGER_ROLE` | Inherited via `MANAGER_ROLE` | Creates `USER1`/`USER2`, modifies `USER2`, inspects `V$SESSION` |
| **USER1** | `MANAGER_USER` | `CREATE SESSION WITH ADMIN OPTION`, `CREATE TABLE`, `CREATE SEQUENCE`, `CREATE VIEW`, `CREATE PROCEDURE`, `CREATE TRIGGER` + `QUOTA UNLIMITED ON USERS` | Owns all project objects | Direct grants required for PL/SQL ownership |
| **USER2** | `MANAGER_USER` | `CREATE SESSION` (granted by `USER1` using `ADMIN OPTION`) | `SELECT` on all tables (`WITH GRANT OPTION` on `Packages`); `INSERT`, `UPDATE` on `Deliveries`; `UPDATE` on `Packages`; `SELECT` on `deliveries_seq`; `EXECUTE` on `SCHEDULE_DELIVERY` | Needs no privilege on `Deliveries_LOG` because trigger runs with owner rights |

Privilege setup is verified against `DBA_USERS`, `DBA_ROLES`, `DBA_ROLE_PRIVS`, `DBA_SYS_PRIVS`, `DBA_TAB_PRIVS`, `USER_TAB_PRIVS_MADE`, `USER_SYS_PRIVS`, and `USER_TAB_PRIVS_RECD`.

---

## SQL and PL/SQL Functions *(Implemented — Part D)*

Owned by `USER1`, three stored functions compute delivery metrics while ignoring `'CANCELLED'` rows:

1. **Average Delivery Fee by Category:** Accepts a package category (`VARCHAR2`), returns `NUMBER` (`0` via `NVL` if no matching non-cancelled deliveries exist).
2. **Total Delivery Fees by Customer:** Accepts a customer ID, returns `NUMBER` (`0` via `NVL` when no matching non-cancelled deliveries exist).
3. **Most Frequently Delivered Package Category:** Returns the winning `Category` name (`VARCHAR2`), breaking ties by the smallest ID.

All functions are tested using `SELECT fn(...) FROM dual`.

---

## Stored Procedures *(Planned — Part E)*

Owned by `USER1`:

- **`SCHEDULE_DELIVERY(p_package_id, p_customer_id, p_delivery_date)`**
  - Searches `Couriers` for a courier who has no non-cancelled delivery (`Status <> 'CANCELLED'`) at the exact `p_delivery_date`.
  - If every courier is busy at that slot, stops execution with `RAISE_APPLICATION_ERROR(-20001, '...')`.
  - Otherwise inserts a new row into `Deliveries` using that `CourierID`, copying `Packages.ShippingFee` into `Fee`, and setting `Status = 'SCHEDULED'`.
  - Does **not** `COMMIT` inside the procedure; transaction control remains with the caller.
  - Demonstrated with both a successful booking and a failing `-20001` call.

---

## Cursors and Reporting *(Planned — Parts F & G)*

- **Cursor `FOR LOOP` Reporting Block (Part F):**
  - Runs with `SET SERVEROUTPUT ON` over a joined query across `Deliveries`, `Customers`, `Packages`, and `Couriers`.
  - Prints Customer Name, Package Description, Category, Delivery Date, Fee, and Status via `DBMS_OUTPUT.PUT_LINE`.
  - Uses an `IF / ELSIF` chain inside the loop to print `'Pending'` for `'SCHEDULED'` alongside distinct labels for `'DELIVERED'` and `'CANCELLED'` deliveries.
- **Additional Multi-Table Join Query (Part G):**
  - Joins project tables to report analytical data distinct from `V_Deliveries_DETAILS` (for example, each courier with total deliveries handled and total delivery fees).

---

## Database Views *(Planned — Part H)*

Owned by `USER1` and verified with `SELECT *`:

- **`V_Deliveries_DETAILS`:** Combines `Deliveries` with `Customer Name`, `Package Description`, `Category`, and `Courier Name`.
- **`V_Deliveries_SUMMARY`:** Aggregates the number of deliveries and total `Fee` grouped by `Package Category`.

---

## Transaction Management, Blocking, and Deadlock Scenarios *(Planned — Parts I & J)*

- **Transaction Control:** Uncommitted DML operations hold row-level (`TX`) locks until `COMMIT` or `ROLLBACK`.
- **Blocking Scenario (Part I):**
  1. Session A (`USER1`) runs an `UPDATE` on a row in `Deliveries` without committing.
  2. Session B (`USER2`) runs an `UPDATE` on the same row and enters a lock wait state.
  3. Session C (`MANAGER_USER` or `DBA`) queries `V$SESSION` for `USERNAME`, `SID`, `SERIAL#`, `EVENT` (`enq: TX - row lock contention`), and `BLOCKING_SESSION`, clearly identifying blocker and waiter.
  4. Session A issues `COMMIT` (or `ROLLBACK`), allowing Session B's update to complete.
- **Deadlock Scenario (Part J):**
  1. `USER1` updates row A in `Deliveries` (uncommitted).
  2. `USER2` updates row R in `Packages` (uncommitted).
  3. `USER1` attempts to update row R and waits.
  4. `USER2` attempts to update row A, causing Oracle to detect a cycle and raise **`ORA-00060: deadlock detected while waiting for resource`**.
  5. Both sessions issue `ROLLBACK` to clear their transactions (since Oracle rolls back only the failed statement, not the full transaction).

---

## Triggers and Audit Logging *(Planned — Part K)*

- **`Deliveries_LOG` Table:** Stores `LogID` (PK), `DeliveryID`, `ActionType` (`'INSERT'` or `'UPDATE'`), and `ActionTime` (`TIMESTAMP DEFAULT SYSTIMESTAMP`).
- **Row-Level Audit Trigger:** An `AFTER INSERT OR UPDATE ON Deliveries FOR EACH ROW` trigger owned by `USER1` uses `INSERTING` and `UPDATING` predicates to insert an audit record on every change.
- Because triggers execute with their owner's privileges, `USER2` requires no direct privileges on `Deliveries_LOG`.
- Demonstrated by executing one new `INSERT` and one `UPDATE` and displaying the resulting `Deliveries_LOG` rows.

---

## Project Structure & Roadmap

### Current Repository Files

```text
Data_Base_Courier-Delivery-System-/
├── Part_A.sql    # Completed: DBA/Manager/User setup, privileges, initial deliveries, dictionary checks
├── Part_C.sql    # Completed: Manager ALTER USER demo & V$SESSION query
├── Part_D.sql    # Completed: 3 PL/SQL functions owned by USER1 & dual test queries
└── README.md     # Project documentation
```

### Implementation Status (Parts A–K)

| Part | Scope | Executing Account(s) | Status |
|---|---|---|---|
| **Part A** | Users, `MANAGER_ROLE`, system/object privileges (`ADMIN` & `GRANT` options), 5 `Deliveries` rows, dictionary checks | `DBA`, `MANAGER_USER`, `USER1`, `USER2` | Completed (`Part_A.sql`) |
| **Part B** | Tables (`Packages`, `Customers`, `Couriers`, `Deliveries`, `Deliveries_LOG`), sequences, constraints, reference data | `USER1` | Planned |
| **Part C** | `ALTER USER` on `USER2` and `V$SESSION` lookup via `SYS_CONTEXT('USERENV','SID')` | `MANAGER_USER` | Completed (`Part_C.sql`) |
| **Part D** | 3 PL/SQL functions (category average fee, customer total fees, top category) | `USER1` | Completed (`Part_D.sql`) |
| **Part E** | `SCHEDULE_DELIVERY` procedure (`-20001` validation) and test calls | `USER1` | Planned |
| **Part F** | Cursor `FOR LOOP` reporting block with `IF / ELSIF` status labels | `USER1` | Planned |
| **Part G** | Additional multi-table analytical join query | `USER1` | Planned |
| **Part H** | `V_Deliveries_DETAILS` and `V_Deliveries_SUMMARY` views | `USER1` | Planned |
| **Part I** | Blocking lock demonstration and `V$SESSION` diagnosis | `USER1`, `USER2`, `MANAGER_USER`/`DBA` | Planned |
| **Part J** | Two-table deadlock (`Deliveries` & `Packages`) showing `ORA-00060` | `USER1`, `USER2` | Planned |
| **Part K** | `AFTER INSERT OR UPDATE` row trigger logging into `Deliveries_LOG` | `USER1` | Planned |

---

## Setup and Execution Instructions

1. **Connect to a Pluggable Database (PDB):**
   Ensure your Oracle client (SQL\*Plus or Oracle SQL Developer) is connected to a PDB (not `CDB$ROOT`) so local user and role names work without `C##` prefixes.
2. **Run Part A — Initial Setup (before Part B):**
   - As **DBA**, execute the `-- DBA` section of `Part_A.sql`.
   - As **`MANAGER_USER`**, execute the `-- Manager` section of `Part_A.sql`.
   - As **`USER1`**, execute the first `-- User 1` statement (`GRANT CREATE SESSION TO USER2`).
3. **Run Part C — Manager Administration:**
   - As **`MANAGER_USER`**, execute `Part_C.sql` (can be run immediately after Step 2 or after Part A completes).
4. **Run Part B *(when added)*:**
   - As **`USER1`**, create `Packages`, `Customers`, `Couriers`, `Deliveries`, `Deliveries_LOG`, and `deliveries_seq` (starting at `1`), then load at least 5 reference rows (`ID`s `1..5`) into each reference table.
5. **Run Part A — Post-Schema Grants, Data Entry, and Verification:**
   - As **`USER1`**, execute the `-- After Part B` grants in `Part_A.sql`.
   - As **`USER2`**, execute the `-- User 2` delivery `INSERT` statements and `COMMIT` in `Part_A.sql`.
   - As **DBA**, **`USER1`**, and **`USER2`**, run the `-- Check privileges` queries at the bottom of `Part_A.sql`.
6. **Run Parts D–K *(when added)*:**
   - As **`USER1`**, deploy the functions, `SCHEDULE_DELIVERY` procedure (plus `GRANT EXECUTE ON SCHEDULE_DELIVERY TO USER2`), reporting block, join query, views, and audit trigger, then run the Part I and Part J multi-session concurrency demonstrations.
