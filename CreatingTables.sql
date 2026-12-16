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