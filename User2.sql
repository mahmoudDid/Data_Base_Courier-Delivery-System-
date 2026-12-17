INSERT INTO USER1.Deliveries (DeliveryID, PackageID, CustomerID, CourierID, DeliveryDate, Fee, Status)
VALUES (
    USER1.seq_deliveries.NEXTVAL,
    1,
    1,
    1,
    TO_TIMESTAMP('2026-12-01 09:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT ShippingFee FROM USER1.Packages WHERE PackageID = 1),
    'DELIVERED'
);

INSERT INTO USER1.Deliveries (DeliveryID, PackageID, CustomerID, CourierID, DeliveryDate, Fee, Status)
VALUES (
    USER1.seq_deliveries.NEXTVAL,
    2,
    2,
    2,
    TO_TIMESTAMP('2026-12-02 11:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT ShippingFee FROM USER1.Packages WHERE PackageID = 2),
    'DELIVERED'
);

INSERT INTO USER1.Deliveries (DeliveryID, PackageID, CustomerID, CourierID, DeliveryDate, Fee, Status)
VALUES (
    USER1.seq_deliveries.NEXTVAL,
    1,
    3,
    3,
    TO_TIMESTAMP('2026-12-10 10:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT ShippingFee FROM USER1.Packages WHERE PackageID = 1),
    'SCHEDULED'
);

INSERT INTO USER1.Deliveries (DeliveryID, PackageID, CustomerID, CourierID, DeliveryDate, Fee, Status)
VALUES (
    USER1.seq_deliveries.NEXTVAL,
    3,
    1,
    4,
    TO_TIMESTAMP('2026-12-11 14:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT ShippingFee FROM USER1.Packages WHERE PackageID = 3),
    'SCHEDULED'
);

INSERT INTO USER1.Deliveries (DeliveryID, PackageID, CustomerID, CourierID, DeliveryDate, Fee, Status)
VALUES (
    USER1.seq_deliveries.NEXTVAL,
    4,
    4,
    5,
    TO_TIMESTAMP('2026-12-03 16:00', 'YYYY-MM-DD HH24:MI'),
    (SELECT ShippingFee FROM USER1.Packages WHERE PackageID = 4),
    'CANCELLED'
);

COMMIT;

--Display sys and tab privs given to user2
SELECT PRIVILEGE, ADMIN_OPTION
FROM USER_SYS_PRIVS
ORDER BY PRIVILEGE;

SELECT OWNER, TABLE_NAME, PRIVILEGE, GRANTABLE
FROM USER_TAB_PRIVS_RECD
ORDER BY TABLE_NAME, PRIVILEGE;

--Task I : Blocking
UPDATE USER1.Deliveries
SET Fee = Fee + 2
WHERE DeliveryID = 1;

COMMIT;

--Task J : Deadlock

UPDATE USER1.Packages
SET ShippingFee = ShippingFee + 1
WHERE PackageID = 1;

UPDATE USER1.Deliveries
SET Fee = Fee + 2
WHERE DeliveryID = 1;

ROLLBACK;