ALTER SESSION SET CONTAINER = XEPDB1;

-------------------------------------------------------------------------------------------Check Users and Roles-----------------------------------------------------------------------------------------
SELECT USERNAME
FROM DBA_USERS WHERE USERNAME = 'MANAGER_USER';

SELECT ROLE
FROM DBA_ROLES
WHERE ROLE = 'MANAGER_ROLE';

SELECT USERNAME
FROM DBA_USERS
WHERE COMMON = 'NO';

SELECT ROLE
FROM DBA_ROLES
WHERE ROLE = 'MANAGER_ROLE';

----------------------------------------------------------------------------------------Create Manager Role and Manager User----------------------------------------------------------------------------------------------------
CREATE USER MANAGER_USER IDENTIFIED BY Manager123;
CREATE ROLE MANAGER_ROLE;
GRANT CREATE SESSION, CREATE USER, ALTER USER, GRANT ANY PRIVILEGE TO MANAGER_ROLE;
GRANT SELECT ON SYS.V_$SESSION TO MANAGER_ROLE;
GRANT MANAGER_ROLE TO MANAGER_USER;
GRANT SELECT ON DBA_USERS TO MANAGER_USER; 

-- Display roles granted to each user
SELECT GRANTEE, GRANTED_ROLE, ADMIN_OPTION
FROM DBA_ROLE_PRIVS
WHERE GRANTEE IN ('MANAGER_USER', 'USER1', 'USER2')
ORDER BY GRANTEE, GRANTED_ROLE;

-- Display system privileges granted to users and roles
SELECT GRANTEE, PRIVILEGE, ADMIN_OPTION
FROM DBA_SYS_PRIVS
WHERE GRANTEE IN ('MANAGER_ROLE', 'MANAGER_USER', 'USER1', 'USER2')
ORDER BY GRANTEE, PRIVILEGE;

-- Display table privileges granted to users and roles
SELECT GRANTEE, OWNER, TABLE_NAME, PRIVILEGE, GRANTABLE
FROM DBA_TAB_PRIVS
WHERE GRANTEE IN ('MANAGER_ROLE', 'MANAGER_USER', 'USER1', 'USER2')
ORDER BY GRANTEE, TABLE_NAME, PRIVILEGE;