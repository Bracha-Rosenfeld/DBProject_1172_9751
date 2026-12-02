-- ============================================================================
-- Stage B: Database Constraints & Violation Tests
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Constraint 1: Ensure expiration_date is strictly after collection_date
-- ----------------------------------------------------------------------------
ALTER TABLE blood_inventory
ADD CONSTRAINT chk_expiry_after_collection
CHECK (expiration_date > collection_date);


-- Violation test (Expected ERROR: violates check constraint "chk_expiry_after_collection"):
INSERT INTO blood_inventory (
    unit_id, component_type, collection_date, expiration_date, volume_ml, 
    status, hemoglobin, weight, blood_pressure, pulse, donor_id
)
VALUES (
    'UNIT-ERR-01', 'Whole Blood', '2026-05-10', '2026-05-01', 450, 
    'Available', 14.0, 70, '120/80', 70, (SELECT donor_id FROM donor LIMIT 1)
);




-- ----------------------------------------------------------------------------
-- Constraint 2: Ensure requested blood quantity is always positive (> 0)
-- ----------------------------------------------------------------------------
ALTER TABLE blood_requests
ADD CONSTRAINT chk_positive_quantity
CHECK (quantity > 0);


-- Violation test (Expected ERROR: violates check constraint "chk_positive_quantity"):
INSERT INTO blood_requests (
    request_id, requested_blood_type, quantity, urgency_level, requested_date, 
    requested_rh, patient_name, patient_mrn, ordering_physician, ward_id
)
VALUES (
    99999, 'O', 0, 'Routine', CURRENT_DATE, 
    '+', 'Test Patient', 'MRN-000', 'Dr. Test', (SELECT ward_id FROM wards LIMIT 1)
);




-- ----------------------------------------------------------------------------
-- Constraint 3: Restrict donor rh_factor strictly to '+' or '-'
-- ----------------------------------------------------------------------------
ALTER TABLE donor
ADD CONSTRAINT chk_valid_rh_factor
CHECK (rh_factor IN ('+', '-'));


-- Violation test (Expected ERROR: violates check constraint "chk_valid_rh_factor"):
INSERT INTO donor (
    donor_id, first_name, last_name, date_of_birth, blood_type, 
    rh_factor, phone, last_donation_date, gender
)
VALUES (
    '999999999', 'Test', 'Donor', '1995-01-01', 'A', 
    'X', '050-0000000', CURRENT_DATE, 'F'
);