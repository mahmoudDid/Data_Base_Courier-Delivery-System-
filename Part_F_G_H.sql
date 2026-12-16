--user 1

-- part f
SET SERVEROUTPUT ON;
DECLARE CURSOR c_del IS 
SELECT * FROM Deliveries;
v_rec Deliveries%ROWTYPE;
v_status_desc VARCHAR2(50);
BEGIN
    FOR v_rec IN c_del LOOP
        IF v_rec.Status = 'SCHEDULED' THEN 
            v_status_desc := 'Pending';
        ELSIF v_rec.Status = 'DELIVERED' THEN 
            v_status_desc := 'Delivered successfully';
        ELSE 
            v_status_desc := 'Cancelled';
        END IF;
        DBMS_OUTPUT.PUT_LINE( 'Delivery ID: ' || v_rec.DeliveryId || ' - Status: ' || v_status_desc);
        END LOOP;
END;

--G number of cancelled deliveries

SELECT k.CourierID, k.Name AS courier_name, COUNT(d.DeliveryID) AS cancelled_deliveries
FROM Couriers k
JOIN Deliveries d ON d.CourierID = k.CourierID AND d.Status = 'CANCELLED'
GROUP BY k.CourierID, k.Name
ORDER BY total_fees DESC;

-- h
-- Views (h): name them V_<Transaction table>_DETAILS and V_<Transaction table>_SUMMARY. Show the output of SELECT * on each.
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