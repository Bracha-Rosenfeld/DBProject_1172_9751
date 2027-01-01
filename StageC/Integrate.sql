-- ============================================================================
-- Integrate.sql
-- שלב ג': אינטגרציה של סכמת משאבי אנוש (stage3) אל תוך סכמת בנק הדם (public)
-- אסטרטגיה: שיטה א' - שדרוג במקום (In-place upgrade) בעזרת ALTER TABLE ו-INSERT
-- ============================================================================

BEGIN;

-- ============================================================================
-- 1. יצירת הטבלאות החדשות שמגיעות רק מ-stage3 (ללא חפיפה עם public)
--    והעתקת הנתונים אליהן תוך התאמת מזהים (Offsets) לעקביות עם המיזוג
-- ============================================================================

-- 1.1 טבלת role (תפקידים)
CREATE TABLE public.role (
    role_id     INTEGER PRIMARY KEY,
    role_name   VARCHAR(100) NOT NULL,
    base_salary DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    description TEXT
);

INSERT INTO public.role (role_id, role_name, base_salary, description)
SELECT "RoleID", "RoleName", "BaseSalary", "Description"
FROM stage3.role;


-- 1.2 טבלת training_course (קורסי הכשרה)
CREATE TABLE public.training_course (
    course_id      INTEGER PRIMARY KEY,
    course_name    VARCHAR(100) NOT NULL,
    provider       VARCHAR(100) NOT NULL,
    duration_hours INTEGER NOT NULL
);

INSERT INTO public.training_course (course_id, course_name, provider, duration_hours)
SELECT "CourseID", "CourseName", "Provider", "DurationHours"
FROM stage3.trainingcourse;

-- 1.3 טבלת shift (משמרות) - ללא FK עדיין, יתווסף אחרי שדרוג department
--     DepartmentID מועבר עם Offset של +1000 למניעת התנגשות עם public.wards
CREATE TABLE public.shift (
    shift_id      INTEGER PRIMARY KEY,
    shift_date    DATE NOT NULL,
    shift_type    VARCHAR(30) NOT NULL,
    department_id INTEGER NOT NULL
);

INSERT INTO public.shift (shift_id, shift_date, shift_type, department_id)
SELECT "ShiftID", "ShiftDate", "ShiftType", "DepartmentID" + 1000
FROM stage3.shift;

-- 1.4 טבלת payroll (שכר) - employee_id מומר ל-VARCHAR עם קידומת 'EMP-'
CREATE TABLE public.payroll (
    payroll_id       INTEGER PRIMARY KEY,
    employee_id      VARCHAR(50) NOT NULL,
    pay_period_start DATE NOT NULL,
    pay_period_end   DATE NOT NULL,
    gross_salary     DECIMAL(10, 2) NOT NULL,
    net_salary       DECIMAL(10, 2) NOT NULL,
    bonus            DECIMAL(10, 2) NOT NULL DEFAULT 0.00
);

INSERT INTO public.payroll (payroll_id, employee_id, pay_period_start, pay_period_end, gross_salary, net_salary, bonus)
SELECT "PayrollID", 'EMP-' || "EmployeeID", "PayPeriodStart", "PayPeriodEnd", "GrossSalary", "NetSalary", "Bonus"
FROM stage3.payroll;

-- 1.5 טבלת קישור M:N: employee_shift (שיבוץ עובדים למשמרות)
CREATE TABLE public.employee_shift (
    shift_id          INTEGER NOT NULL,
    employee_id       VARCHAR(50) NOT NULL,
    attendance_status VARCHAR(20) NOT NULL,
    PRIMARY KEY (shift_id, employee_id)
);

INSERT INTO public.employee_shift (shift_id, employee_id, attendance_status)
SELECT "ShiftID", 'EMP-' || "EmployeeID", "AttendanceStatus"
FROM stage3.employeeshift;

-- 1.6 טבלת קישור M:N: employee_training (הכשרות עובדים)
CREATE TABLE public.employee_training (
    course_id       INTEGER NOT NULL,
    employee_id     VARCHAR(50) NOT NULL,
    completion_date DATE NOT NULL,
    grade           DECIMAL(5, 2) NOT NULL,
    PRIMARY KEY (course_id, employee_id)
);

INSERT INTO public.employee_training (course_id, employee_id, completion_date, grade)
SELECT "CourseID", 'EMP-' || "EmployeeID", "CompletionDate", "Grade"
FROM stage3.employeetraining;


-- ============================================================================
-- 2. שדרוג טבלת public.wards והפיכתה לטבלת מחלקות מאוחדת: public.department
-- ============================================================================

-- שינוי שם הטבלה
ALTER TABLE public.wards RENAME TO department;

-- שינוי שמות עמודות לאחידות (snake_case)
ALTER TABLE public.department RENAME COLUMN ward_id TO department_id;
ALTER TABLE public.department RENAME COLUMN ward_name TO department_name;
ALTER TABLE public.department RENAME COLUMN contact_phone TO phone;

-- הוספת עמודת building (קיימת רק ב-stage3, לכן NULL עבור מחלקות בנק הדם)
ALTER TABLE public.department ADD COLUMN building VARCHAR(50);

-- הכנסת המחלקות מ-stage3 עם Offset של +1000 למניעת התנגשות מפתחות (PK)
INSERT INTO public.department (department_id, department_name, building, phone)
SELECT "DepartmentID" + 1000, "DepartmentName", "Building", "Phone"
FROM stage3.department;


-- ============================================================================
-- 3. שדרוג טבלת public.staff והפיכתה לטבלת עובדים מאוחדת: public.employee
-- ============================================================================

-- שינוי שם הטבלה
ALTER TABLE public.staff RENAME TO employee;

-- שינוי שם עמודת המפתח הראשי
ALTER TABLE public.employee RENAME COLUMN staff_id TO employee_id;

-- הוספת העמודות החדשות מ-stage3
ALTER TABLE public.employee
    ADD COLUMN birth_date    DATE,
    ADD COLUMN hire_date     DATE,
    ADD COLUMN status        VARCHAR(20) DEFAULT 'Active',
    ADD COLUMN department_id INTEGER,
    ADD COLUMN role_id       INTEGER;

-- נרמול עמודת role_title מבנק הדם אל תוך טבלת public.role:
-- הכנסת תפקידים ייחודיים מ-employee שלא קיימים עדיין ב-public.role
INSERT INTO public.role (role_id, role_name, base_salary, description)
SELECT 
    (SELECT COALESCE(MAX(role_id), 0) FROM public.role) + ROW_NUMBER() OVER (ORDER BY distinct_roles.role_title),
    distinct_roles.role_title,
    0.00,
    'Imported from Blood Bank staff'
FROM (
    SELECT DISTINCT role_title
    FROM public.employee
    WHERE role_title IS NOT NULL
      AND LOWER(role_title) NOT IN (SELECT LOWER(role_name) FROM public.role)
) distinct_roles;

-- עדכון ה-role_id לעובדי בנק הדם המקוריים לפי התאמת שם התפקיד
UPDATE public.employee e
SET role_id = r.role_id
FROM public.role r
WHERE LOWER(e.role_title) = LOWER(r.role_name);

-- מחיקת עמודת הטקסט החופשי role_title לאחר שהועברה לנרמול ב-public.role
ALTER TABLE public.employee DROP COLUMN role_title;

-- הכנסת העובדים מ-stage3 (מפתח ראשי עם קידומת 'EMP-', ו-department_id עם Offset +1000)
INSERT INTO public.employee (
    employee_id, first_name, last_name, birth_date, hire_date, status, department_id, role_id
)
SELECT 
    'EMP-' || "EmployeeID",
    "FirstName",
    "LastName",
    "BirthDate",
    "HireDate",
    "Status",
    "DepartmentID" + 1000,
    "RoleID"
FROM stage3.employee;


-- ============================================================================
-- 4. הגדרת/עדכון מפתחות זרים (Foreign Keys) עבור כל הטבלאות המשולבות
-- ============================================================================

-- קשרים יוצאים מ-public.employee
ALTER TABLE public.employee
    ADD CONSTRAINT fk_employee_department
    FOREIGN KEY (department_id) REFERENCES public.department (department_id);

ALTER TABLE public.employee
    ADD CONSTRAINT fk_employee_role
    FOREIGN KEY (role_id) REFERENCES public.role (role_id);

-- קשר מ-public.shift אל public.department
ALTER TABLE public.shift
    ADD CONSTRAINT fk_shift_department
    FOREIGN KEY (department_id) REFERENCES public.department (department_id);

-- קשר מ-public.payroll אל public.employee
ALTER TABLE public.payroll
    ADD CONSTRAINT fk_payroll_employee
    FOREIGN KEY (employee_id) REFERENCES public.employee (employee_id);

-- קשרים מטבלת הקישור public.employee_shift
ALTER TABLE public.employee_shift
    ADD CONSTRAINT fk_emp_shift_shift
    FOREIGN KEY (shift_id) REFERENCES public.shift (shift_id);

ALTER TABLE public.employee_shift
    ADD CONSTRAINT fk_emp_shift_employee
    FOREIGN KEY (employee_id) REFERENCES public.employee (employee_id);

-- קשרים מטבלת הקישור public.employee_training
ALTER TABLE public.employee_training
    ADD CONSTRAINT fk_emp_training_course
    FOREIGN KEY (course_id) REFERENCES public.training_course (course_id);

ALTER TABLE public.employee_training
    ADD CONSTRAINT fk_emp_training_employee
    FOREIGN KEY (employee_id) REFERENCES public.employee (employee_id);

-- (הערה: ב-PostgreSQL, המפתחות הזרים הקיימים מ-blood_requests ל-department
--  ומ-dispense_log ל-employee מתעדכנים אוטומטית עם ביצוע RENAME TABLE/COLUMN)

COMMIT;


-- בדיקת department: כמה מחלקות מקוריות (<= 1000) וכמה מ-stage3 (> 1000)
SELECT 
    CASE WHEN department_id > 1000 THEN 'stage3 (HR)' ELSE 'public (Blood Bank)' END AS source_system,
    COUNT(*) AS total
FROM public.department
GROUP BY source_system;

-- בדיקת employee: כמה עובדי בנק הדם וכמה עובדי HR ('EMP-%')
SELECT 
    CASE WHEN employee_id LIKE 'EMP-%' THEN 'stage3 (HR)' ELSE 'public (Blood Bank)' END AS source_system,
    COUNT(*) AS total
FROM public.employee
GROUP BY source_system;

SELECT 
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    r.role_name,
    COUNT(dl.dispense_id) AS total_dispenses
FROM public.employee e
JOIN public.role r ON e.role_id = r.role_id
LEFT JOIN public.dispense_log dl ON e.employee_id = dl.staff_id
GROUP BY e.employee_id, e.first_name, e.last_name, r.role_name
ORDER BY total_dispenses DESC
LIMIT 10;