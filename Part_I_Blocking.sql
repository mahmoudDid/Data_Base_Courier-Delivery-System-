
-- PART I: BLOCKING DEMONSTRATION


-- STEP 1 - SESSION A: USER1
-- Run this UPDATE as USER1.
-- DO NOT COMMIT OR ROLLBACK YET.

UPDATE Deliveries
SET Fee = Fee + 1
WHERE DeliveryID = 1;

-- Leave this transaction open and switch to the USER2 connection.

-- STEP 2 - SESSION B: USER2
-- Run this UPDATE as USER2 while USER1's transaction is still open.

UPDATE USER1.Deliveries
SET Fee = Fee + 2
WHERE DeliveryID = 1;


-- STEP 3 - SESSION C: MANAGER_USER
-- Run this query while USER2's UPDATE is waiting.
-- It reports the waiting session and the session blocking it, including
-- both SID and SERIAL# values.
SELECT
    USERNAME,
    SID,
    SERIAL#,
    EVENT,
    BLOCKING_SESSION
FROM V$SESSION
WHERE USERNAME IN ('USER1', 'USER2');

-- A screenshot of this output is taken for Part I.


-- STEP 4 - SESSION A: USER1
-- Return to USER1 and release the lock.

COMMIT;

--USER2's waiting UPDATE should now finish.


-- STEP 5 - SESSION B: USER2
-- Return to USER2 after its UPDATE has completed.
-- Commit its transaction.

COMMIT;

-- Expected: USER2's UPDATE is now committed.


