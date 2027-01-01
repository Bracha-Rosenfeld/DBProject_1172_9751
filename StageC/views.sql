-- ----------------------------------------------------------------------------
-- 1. Backward Compatibility Views
--    Emulate legacy table schemas to allow Stage B queries (StageB/Queries.sql)
--    to run without any code modifications after the schema integration.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.wards AS
SELECT 
    department_id AS ward_id,
    department_name AS ward_name,
    phone AS contact_phone
FROM public.department;

CREATE OR REPLACE VIEW public.staff AS
SELECT 
    e.employee_id AS staff_id,
    e.first_name,
    e.last_name,
    r.role_name AS role_title
FROM public.employee e
LEFT JOIN public.role r ON e.role_id = r.role_id;

-- ----------------------------------------------------------------------------
-- 2. Operational View for the Blood Bank Department
--    Consolidates blood dispensing records with requesting department details,
--    donor blood group, component info, and the approving staff member's role.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_blood_bank_dispense_summary AS
SELECT 
    dl.dispense_id,
    dl.dispense_date,
    d.department_name,
    br.patient_name,
    br.urgency_level,
    bi.unit_id,
    bi.component_type,
    dn.blood_type || dn.rh_factor AS blood_group,
    e.first_name || ' ' || e.last_name AS staff_name,
    r.role_name
FROM public.dispense_log dl
JOIN public.blood_requests br ON dl.request_id = br.request_id
JOIN public.department d ON br.ward_id = d.department_id
JOIN public.blood_inventory bi ON dl.unit_id = bi.unit_id
JOIN public.donor dn ON bi.donor_id = dn.donor_id
JOIN public.employee e ON dl.staff_id = e.employee_id
LEFT JOIN public.role r ON e.role_id = r.role_id;

-- Query 1.1: Count urgent ('Stat') dispenses by department and blood group to identify high-demand areas
SELECT 
    department_name,
    blood_group,
    COUNT(dispense_id) AS stat_dispenses
FROM public.v_blood_bank_dispense_summary
WHERE urgency_level = 'Stat'
GROUP BY department_name, blood_group
ORDER BY stat_dispenses DESC;

-- Query 1.2: Rank the top 10 staff members and their roles by total number of approved dispenses
SELECT 
    role_name,
    staff_name,
    COUNT(dispense_id) AS total_dispenses
FROM public.v_blood_bank_dispense_summary
GROUP BY role_name, staff_name
ORDER BY total_dispenses DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- 3. Management View for the Human Resources (HR) Department
--    Provides a centralized overview of hospital personnel including department,
--    role, base salary, total distinct shifts, average training grade, and net pay.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_hr_employee_overview AS
SELECT 
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.status,
    d.department_name,
    d.building,
    r.role_name,
    r.base_salary,
    COUNT(DISTINCT es.shift_id) AS total_shifts,
    ROUND(AVG(et.grade), 2) AS avg_training_grade,
    COALESCE(SUM(DISTINCT p.net_salary), 0) AS total_net_paid
FROM public.employee e
LEFT JOIN public.department d ON e.department_id = d.department_id
LEFT JOIN public.role r ON e.role_id = r.role_id
LEFT JOIN public.employee_shift es ON e.employee_id = es.employee_id
LEFT JOIN public.employee_training et ON e.employee_id = et.employee_id
LEFT JOIN public.payroll p ON e.employee_id = p.employee_id
GROUP BY 
    e.employee_id, e.first_name, e.last_name, e.status,
    d.department_name, d.building, r.role_name, r.base_salary;

-- Query 2.1: Compare headcount, total shifts worked, and average training grade across departments and buildings
SELECT 
    department_name,
    building,
    COUNT(employee_id) AS employee_count,
    SUM(total_shifts) AS total_department_shifts,
    ROUND(AVG(avg_training_grade), 2) AS avg_dept_grade
FROM public.v_hr_employee_overview
WHERE department_name IS NOT NULL
GROUP BY department_name, building
ORDER BY total_department_shifts DESC;

-- Query 2.2: Identify high-performing active employees (at least 5 shifts and average training grade >= 85)
SELECT 
    employee_id,
    employee_name,
    role_name,
    total_shifts,
    avg_training_grade,
    total_net_paid
FROM public.v_hr_employee_overview
WHERE status = 'Active'
  AND total_shifts >= 5
  AND avg_training_grade >= 85
ORDER BY avg_training_grade DESC, total_shifts DESC;