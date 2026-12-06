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
    
    INSERT INTO Deliveries_Log (LogId, DeliveryId, ActionType, ActionTime)
    VALUES (seq_deliveries_log.NEXTVAL, :NEW.DeliveryId, v_action, SYSDATE);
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