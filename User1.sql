GRANT CREATE SESSION TO USER2;

CREATE SEQUENCE seq_packages START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_customers START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_couriers START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_deliveries START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_deliveries_log START WITH 1 INCREMENT BY 1;

CREATE TABLE Packages (
    PackageId NUMBER                CONSTRAINT pk_packages PRIMARY KEY,
    Description VARCHAR2(100)       CONSTRAINT nn_pkg_desc NOT NULL,
    Category VARCHAR2(20)           CONSTRAINT nn_pkg_cat NOT NULL,
    ShippingFee NUMBER(10,2)        CONSTRAINT chk_pkg_fee CHECK (ShippingFee > 0) NOT NULL
);

CREATE TABLE Customers (
    CustomerId NUMBER   CONSTRAINT pk_customers PRIMARY KEY,
    Name VARCHAR2(100)  CONSTRAINT nn_cust_name NOT NULL,
    Phone VARCHAR2(20)  CONSTRAINT uq_cust_phone UNIQUE NOT NULL
);

CREATE TABLE Couriers (
    CourierId NUMBER        CONSTRAINT pk_couriers PRIMARY KEY,
    Name VARCHAR2(100)      CONSTRAINT nn_cour_name NOT NULL, 
    Phone VARCHAR2(20)      CONSTRAINT uq_cour_phone UNIQUE NOT NULL
);

CREATE TABLE Deliveries (
    DeliveryId NUMBER       CONSTRAINT pk_deliveries PRIMARY KEY,
    PackageId NUMBER        CONSTRAINT fk_del_pkg REFERENCES Packages(PackageId) NOT NULL,
    CustomerId NUMBER       CONSTRAINT fk_del_cust REFERENCES Customers(CustomerId) NOT NULL,
    CourierId NUMBER        CONSTRAINT fk_del_cour REFERENCES Couriers(CourierId) NOT NULL,
    DeliveryDate DATE       CONSTRAINT nn_del_date NOT NULL,
    Fee NUMBER(10,2)        CONSTRAINT chk_del_fee CHECK (Fee > 0) NOT NULL,
    Status VARCHAR2(20)     DEFAULT 'SCHEDULED' CONSTRAINT chk_del_status CHECK (Status IN ('SCHEDULED', 'DELIVERED', 'CANCELLED')) NOT NULL
);

CREATE INDEX idx_del_pkg_id     ON Deliveries(PackageId);
CREATE INDEX idx_del_cust_id    ON Deliveries(CustomerId);
CREATE INDEX idx_del_cour_id    ON Deliveries(CourierId);

CREATE UNIQUE INDEX uq_active_courier_slot ON Deliveries (
    CASE WHEN STATUS != 'CANCELLED' THEN CourierId END,
    CASE WHEN STATUS != 'CANCELLED' THEN DeliveryDate END
);

CREATE TABLE Deliveries_Log (
    LogId NUMBER                                 CONSTRAINT pk_del_log PRIMARY KEY,
    DeliveryId NUMBER                            CONSTRAINT fk_del_log_delivery REFERENCES Deliveries(DeliveryId) NOT NULL,
    ActionType VARCHAR2(20)                      CONSTRAINT chk_log_action CHECK (ActionType IN ('INSERT', 'UPDATE')) NOT NULL,
    ActionTime TIMESTAMP DEFAULT SYSTIMESTAMP    CONSTRAINT nn_log_action_time NOT NULL
);

CREATE INDEX idx_del_log_del_id ON Deliveries_Log(DeliveryId);

--ADD TO PACKAGES
INSERT INTO Packages VALUES (seq_packages.NEXTVAL, 'Laptop Box', 'Electronics', 150.00);
INSERT INTO Packages VALUES (seq_packages.NEXTVAL, 'Smartphone Parcel', 'Electronics', 100.00);
INSERT INTO Packages VALUES (seq_packages.NEXTVAL,'Legal Contracts', 'Documents', 50.00);
INSERT INTO Packages VALUES (seq_packages.NEXTVAL, 'Glass Vase', 'Fragile', 200.00);
INSERT INTO Packages VALUES (seq_packages.NEXTVAL, 'Winter Jacket', 'Clothing', 75.00);

--ADD TO CUSTOMERS 
INSERT INTO Customers VALUES (seq_customers.NEXTVAL, 'Ahmed Hassan', '01011112222');
INSERT INTO Customers VALUES (seq_customers.NEXTVAL, 'Sara Mahmoud', '01122223333');
INSERT INTO Customers VALUES (seq_customers.NEXTVAL, 'Omar Khaled', '01233334444');
INSERT INTO Customers VALUES (seq_customers.NEXTVAL, 'Mona Adel', '01544445555');
INSERT INTO Customers VALUES (seq_customers.NEXTVAL, 'Youssef Tarek', '01055556666');

--ADD TO COURIERS
INSERT INTO Couriers VALUES (seq_couriers.NEXTVAL, 'Mostafa Ali', '01099991111');
INSERT INTO Couriers VALUES (seq_couriers.NEXTVAL, 'Karim Nabil', '01188882222');
INSERT INTO Couriers VALUES (seq_couriers.NEXTVAL, 'Tamer Said', '01277773333');
INSERT INTO Couriers VALUES (seq_couriers.NEXTVAL, 'Hany Samir', '01566664444');
INSERT INTO Couriers VALUES (seq_couriers.NEXTVAL, 'Mahmoud Fathy', '01055557777');

COMMIT;

--Test

SELECT table_name FROM user_tables;
SELECT sequence_name FROM user_sequences;

SELECT * FROM Packages;
SELECT * FROM Customers;
SELECT * FROM Couriers;

--Grant Select to USER2
GRANT SELECT ON Packages TO USER2 WITH GRANT OPTION;
GRANT SELECT ON Customers TO USER2; 
GRANT SELECT ON Couriers TO USER2;
GRANT SELECT, INSERT, UPDATE ON Deliveries TO USER2;
GRANT UPDATE ON Packages TO USER2;
GRANT SELECT ON seq_deliveries TO USER2;

--Display Table Privs User1 gave to User2
SELECT GRANTEE, TABLE_NAME, PRIVILEGE, GRANTABLE
FROM USER_TAB_PRIVS_MADE
WHERE GRANTEE = 'USER2'
ORDER BY TABLE_NAME, PRIVILEGE;

--Part D (Functions)
CREATE OR REPLACE FUNCTION fn_avg_fee_by_category (
    p_category IN VARCHAR2
) RETURN NUMBER
IS
    v_avg_fee NUMBER;
BEGIN
    SELECT NVL(AVG(d.Fee), 0)
    INTO v_avg_fee
    FROM Deliveries d
    JOIN Packages p ON d.PackageId = p.PackageId
    WHERE p.Category = p_category
      AND d.Status <> 'CANCELLED';

    RETURN v_avg_fee;
END fn_avg_fee_by_category;
/

CREATE OR REPLACE FUNCTION fn_total_fee_by_customer (
    p_customer_id IN NUMBER
) RETURN NUMBER
IS
    v_total_fee NUMBER;
BEGIN
    SELECT NVL(SUM(d.Fee), 0)
    INTO v_total_fee
    FROM Deliveries d
    WHERE d.CustomerId = p_customer_id
      AND d.Status <> 'CANCELLED';

    RETURN v_total_fee;
END fn_total_fee_by_customer;
/

CREATE OR REPLACE FUNCTION fn_most_frequent_category
RETURN VARCHAR2
IS
    v_category Packages.Category%TYPE;
BEGIN
    SELECT Category
    INTO v_category
    FROM (
        SELECT p.Category
        FROM Deliveries d
        JOIN Packages p ON d.PackageId = p.PackageId
        WHERE d.Status <> 'CANCELLED'
        GROUP BY p.Category
        ORDER BY COUNT(*) DESC, MIN(p.PackageId) ASC
    )
    WHERE ROWNUM = 1;

    RETURN v_category;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END fn_most_frequent_category;
/

SELECT fn_avg_fee_by_category('Electronics') AS avg_electronics_fee FROM dual;
SELECT fn_avg_fee_by_category('Documents') AS avg_documents_fee FROM dual;
SELECT fn_avg_fee_by_category('Fragile') AS avg_fragile_fee FROM dual;
SELECT fn_avg_fee_by_category('Clothing') AS avg_clothing_fee FROM dual;

SELECT fn_total_fee_by_customer(1) AS customer_1_total FROM dual;
SELECT fn_total_fee_by_customer(2) AS customer_2_total FROM dual;
SELECT fn_total_fee_by_customer(4) AS customer_4_total FROM dual;
SELECT fn_total_fee_by_customer(5) AS customer_5_total FROM dual;

SELECT fn_most_frequent_category AS most_frequent_category FROM dual;

-- Part E: run as USER1 (after CreatingTables.sql)
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE SCHEDULE_DELIVERY (
    p_package_id    IN Deliveries.PackageId%TYPE,
    p_customer_id   IN Deliveries.CustomerId%TYPE,
    p_delivery_date IN Deliveries.DeliveryDate%TYPE
)
IS
    v_fee        Packages.ShippingFee%TYPE;
    v_courier_id Couriers.CourierId%TYPE;
    v_count      NUMBER;
BEGIN
    -- Package must exist (also gives us the fee)
    BEGIN
        SELECT ShippingFee INTO v_fee
        FROM Packages
        WHERE PackageId = p_package_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20002, 'Package ' || p_package_id || ' does not exist.');
    END;

    -- Customer must exist
    SELECT COUNT(*) INTO v_count
    FROM Customers
    WHERE CustomerId = p_customer_id;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Customer ' || p_customer_id || ' does not exist.');
    END IF;

    -- First courier who is free at this exact date and time
    SELECT MIN(c.CourierId) INTO v_courier_id
    FROM Couriers c
    WHERE NOT EXISTS (
        SELECT 1
        FROM Deliveries d
        WHERE d.CourierId = c.CourierId
          AND d.DeliveryDate = p_delivery_date
          AND d.Status <> 'CANCELLED'
    );

    IF v_courier_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20001, 'All couriers are busy at '
            || TO_CHAR(p_delivery_date, 'YYYY-MM-DD HH24:MI') || '.');
    END IF;

    INSERT INTO Deliveries (DeliveryId, PackageId, CustomerId, CourierId, DeliveryDate, Fee, Status)
    VALUES (seq_deliveries.NEXTVAL, p_package_id, p_customer_id, v_courier_id,
            p_delivery_date, v_fee, 'SCHEDULED');

    DBMS_OUTPUT.PUT_LINE('Delivery scheduled with courier ' || v_courier_id);
END SCHEDULE_DELIVERY;
/
SHOW ERRORS;

GRANT EXECUTE ON SCHEDULE_DELIVERY TO USER2;

-- TEST 1: success. Books all 5 couriers in the same slot
BEGIN
    FOR i IN 1..5 LOOP
        SCHEDULE_DELIVERY(i, i, TO_DATE('2026-12-20 10:00', 'YYYY-MM-DD HH24:MI'));
    END LOOP;
    COMMIT;
END;
/

SELECT * FROM Deliveries
WHERE DeliveryDate = TO_DATE('2026-12-20 10:00', 'YYYY-MM-DD HH24:MI')
ORDER BY CourierId;

-- TEST 2: fails with -20001 (6th booking, no courier left)
BEGIN
    SCHEDULE_DELIVERY(1, 1, TO_DATE('2026-12-20 10:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
END;
/

-- TEST 3: fails with -20002 (unknown package)
BEGIN
    SCHEDULE_DELIVERY(999, 1, TO_DATE('2026-12-21 10:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
END;
/

-- TEST 4: fails with -20003 (unknown customer)
BEGIN
    SCHEDULE_DELIVERY(1, 999, TO_DATE('2026-12-21 10:00', 'YYYY-MM-DD HH24:MI'));
    COMMIT;
END;
/

-- part f

SET SERVEROUTPUT ON;

BEGIN
    FOR rec IN (
        SELECT
            d.DeliveryID,
            c.Name AS CustomerName,
            p.Description AS PackageDescription,
            p.Category,
            k.Name AS CourierName,
            d.DeliveryDate,
            d.Fee,
            d.Status
        FROM Deliveries d
        JOIN Customers c
            ON d.CustomerID = c.CustomerID
        JOIN Packages p
            ON d.PackageID = p.PackageID
        JOIN Couriers k
            ON d.CourierID = k.CourierID
        ORDER BY d.DeliveryID
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Delivery ID: ' || rec.DeliveryID ||
            ' | Customer: ' || rec.CustomerName ||
            ' | Package: ' || rec.PackageDescription ||
            ' | Category: ' || rec.Category ||
            ' | Courier: ' || rec.CourierName ||
            ' | Fee: ' || rec.Fee  ||
            ' | Delivery Date: ' || TO_CHAR(rec.DeliveryDate, 'YYYY-MM-DD HH24:MI') 
        );

        IF rec.Status = 'SCHEDULED' THEN
            DBMS_OUTPUT.PUT_LINE('Status: Pending');

        ELSIF rec.Status = 'DELIVERED' THEN
            DBMS_OUTPUT.PUT_LINE('Status: Delivered successfully');

        ELSIF rec.Status = 'CANCELLED' THEN
            DBMS_OUTPUT.PUT_LINE('Status: Cancelled');
        END IF;

        DBMS_OUTPUT.PUT_LINE('--------------------------');
    END LOOP;
END;
/

--G number of cancelled deliveries

SELECT k.CourierID, k.Name AS courier_name , COUNT(d.DeliveryID) AS cancelled_deliveries
FROM Couriers k
JOIN Deliveries d ON d.CourierID = k.CourierID AND d.Status = 'CANCELLED'
GROUP BY k.CourierID, k.Name;

-- Views (h): Create View Delivery Details and View Delivery Summary
CREATE OR REPLACE VIEW V_Deliveries_DETAILS AS
SELECT d.DeliveryID, d.DeliveryDate, d.Fee, d.Status,c.Name AS customer_name,p.Description AS package_description,p.Category,k.Name AS courier_name
FROM Deliveries d
JOIN Customers c ON c.CustomerID = d.CustomerID
JOIN Packages  p ON p.PackageID  = d.PackageID
LEFT JOIN Couriers k ON k.CourierID = d.CourierID;

CREATE OR REPLACE VIEW V_Deliveries_SUMMARY AS
SELECT p.Category,COUNT(*) AS num_deliveries,SUM(d.Fee) AS total_fee
FROM Deliveries d
JOIN Packages p ON p.PackageID = d.PackageID
WHERE d.Status != 'CANCELLED'
GROUP BY p.Category;

SELECT * FROM V_Deliveries_DETAILS;
SELECT * FROM V_Deliveries_SUMMARY;

-- PART I: BLOCKING DEMONSTRATION

UPDATE Deliveries
SET Fee = Fee + 1
WHERE DeliveryID = 1;

COMMIT;

-- PART J: DEADLOCK DEMONSTRATION

UPDATE Deliveries
SET Fee = Fee + 1
WHERE DeliveryID = 1;

UPDATE Packages
SET ShippingFee = ShippingFee + 2
WHERE PackageID = 1;

ROLLBACK;

--CREATE TRIGGER
CREATE OR REPLACE TRIGGER trg_deliveries_log
AFTER INSERT OR UPDATE ON Deliveries
FOR EACH ROW 
DECLARE 
    v_action VARCHAR2(20);
BEGIN 
    IF INSERTING THEN 
        v_action := 'INSERT';
    ELSIF UPDATING THEN 
        v_action := 'UPDATE';
    END IF;
    
    INSERT INTO Deliveries_Log (LogId, DeliveryId, ActionType)
    VALUES (seq_deliveries_log.NEXTVAL, :NEW.DeliveryId, v_action);
END;
/

--CHECK TRIGGER 
SELECT trigger_name, status 
FROM user_triggers 
WHERE trigger_name = 'TRG_DELIVERIES_LOG';

--TEST TRIGGER
INSERT INTO Deliveries (
    DeliveryId, PackageId, CustomerId, CourierId, DeliveryDate, Fee, Status
) VALUES (
    seq_deliveries.NEXTVAL, 1, 1, 1, DATE '2026-12-10', 150.00, 'SCHEDULED'
);

UPDATE Deliveries
SET Status = 'DELIVERED'
WHERE DeliveryId = (SELECT MAX(DeliveryId) FROM Deliveries);

SELECT * FROM Deliveries_Log ORDER BY LogId;
COMMIT;

