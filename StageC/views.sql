-- View שמדמה את טבלת wards הישנה מתוך department החדשה
CREATE OR REPLACE VIEW public.wards AS
SELECT 
    department_id AS ward_id,
    department_name AS ward_name,
    phone AS contact_phone
FROM public.department;

-- View שמדמה את טבלת staff הישנה מתוך employee + role החדשות
CREATE OR REPLACE VIEW public.staff AS
SELECT 
    e.employee_id AS staff_id,
    e.first_name,
    e.last_name,
    r.role_name AS role_title
FROM public.employee e
LEFT JOIN public.role r ON e.role_id = r.role_id;