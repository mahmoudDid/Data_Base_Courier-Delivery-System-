--user 1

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