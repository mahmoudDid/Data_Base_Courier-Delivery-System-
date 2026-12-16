-- User 1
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
