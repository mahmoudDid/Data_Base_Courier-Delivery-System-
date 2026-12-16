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