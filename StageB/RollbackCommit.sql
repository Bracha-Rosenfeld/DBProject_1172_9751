-- ============================================================================
-- Stage B: Transactions (ROLLBACK & COMMIT)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Part A: ROLLBACK Demonstration
-- Update a ward's contact phone inside a transaction and revert the change.
-- ----------------------------------------------------------------------------
BEGIN;


-- 1. Check state before update:
SELECT ward_id, ward_name, contact_phone 
FROM wards 
WHERE ward_id = 1;


-- 2. Perform update:
UPDATE wards 
SET contact_phone = '000-0000000' 
WHERE ward_id = 1;


-- 3. Verify temporary state after update:
SELECT ward_id, ward_name, contact_phone 
FROM wards 
WHERE ward_id = 1;


-- 4. Rollback transaction:
ROLLBACK;


-- 5. Verify database reverted to original state:
SELECT ward_id, ward_name, contact_phone 
FROM wards 
WHERE ward_id = 1;




-- ----------------------------------------------------------------------------
-- Part B: COMMIT Demonstration
-- Update a ward's contact phone inside a transaction and save permanently.
-- ----------------------------------------------------------------------------
BEGIN;


-- 1. Check state before update:
SELECT ward_id, ward_name, contact_phone 
FROM wards 
WHERE ward_id = 1;


-- 2. Perform update:
UPDATE wards 
SET contact_phone = '04-8889999' 
WHERE ward_id = 1;


-- 3. Verify state before commit:
SELECT ward_id, ward_name, contact_phone 
FROM wards 
WHERE ward_id = 1;


-- 4. Commit transaction permanently:
COMMIT;


-- 5. Verify change persisted after commit:
SELECT ward_id, ward_name, contact_phone 
FROM wards 
WHERE ward_id = 1;