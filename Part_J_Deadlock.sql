
-- PART J: DEADLOCK DEMONSTRATION


-- STEP 1 - SESSION A: USER1
-- Lock the Deliveries row first.
-- Run as USER1. DO NOT COMMIT OR ROLLBACK.
-- ===========================================================================
UPDATE Deliveries
SET Fee = Fee + 1
WHERE DeliveryID = 1;

-- USER1 now holds a lock on Deliveries.DeliveryID = 1.
-- Leave the transaction open and switch to USER2.

-- STEP 2 - SESSION B: USER2
-- Lock the Packages row first.
-- Run as USER2. DO NOT COMMIT OR ROLLBACK.

UPDATE USER1.Packages
SET ShippingFee = ShippingFee + 1
WHERE PackageID = 1;


-- USER2 now holds a lock on Packages.PackageID = 1.
-- Leave the transaction open and switch back to USER1.


-- STEP 3 - SESSION A: USER1
-- USER1 now requests the Packages row already locked by USER2.
-- Run this statement and leave it WAITING.

UPDATE Packages
SET ShippingFee = ShippingFee + 2
WHERE PackageID = 1;

-- Expected: this statement waits because USER2 holds the Packages row lock.
-- Do not cancel it. Leave it executing and switch to USER2.


-- STEP 4 - SESSION B: USER2
-- USER2 now requests the Deliveries row already locked by USER1.
-- Run this while USER1's second UPDATE is still waiting.

UPDATE USER1.Deliveries
SET Fee = Fee + 2
WHERE DeliveryID = 1;

-- Expected: Oracle detects the circular wait and raises:
--   ORA-00060: deadlock detected while waiting for resource
--
-- Capture a screenshot showing ORA-00060 for Part J.
-- Oracle rolls back the statement selected to break the deadlock.
-- It does NOT necessarily roll back the entire transaction.



-- STEP 5 - CLEAN-UP: BOTH SESSIONS
-- After ORA-00060 appears, execute ROLLBACK in USER1:

ROLLBACK;

-- Then execute ROLLBACK in USER2:
ROLLBACK;

-- These rollbacks clear any remaining uncommitted changes and release locks.
-- The original Fee and ShippingFee values should be restored because neither
-- session committed its test transaction.

