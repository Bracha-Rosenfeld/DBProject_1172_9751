# DBProject_1172_9751
# מיני פרויקט בבסיסי נתונים: מחלקת בנק הדם
**מגישות: מירי מרמורשטיין וברכה רוזנפלד**

## 1. מבוא ומטרת המערכת
מערכת HemaCore לניהול בנק דם בבית חולים נועדה לנהל ולעקוב אחר מחזור החיים השלם של מנות דם, החל משלב קליטת התורם ועד לניפוק המנה למחלקה הדורשת. מטרתה המרכזית של המערכת היא להבטיח ניהול מלאי קפדני וזמינות של רכיבי דם מצילי חיים, תוך הקפדה על נהלי בטיחות, מעקב תפוגה והתאמת סוגי דם.

הנתונים העיקריים הנשמרים במערכת כוללים: 
מידע דמוגרפי וקליני של תורמים, מלאי פיזי של מנות הדם (תאריכי איסוף, תפוגה, מדדים כמו המוגלובין ומשקל), רשימת מחלקות דורשות, מעקב אחר בקשות דם ממחלקות (כולל רמת דחיפות ופרטי המטופל), וניהול צוות העובדים. 

הפונקציונליות העיקרית במערכת מבוססת על טבלת טרנזקציות (יומן ניפוקים) המתעדת בזמן אמת כל שיוך של מנת דם לבקשה רפואית על ידי הצוות המוסמך, תוך בקרה על סטטוס המנות.

---

## 2. אפיון מסכים (UI/UX)
אפיון המערכת בוצע בגישת Top-Down תוך שימוש ב-Google AI Studio ליצירת ממשק המשתמש (HTML/Tailwind), המציג את תזרים העבודה המרכזי במערכת.

🔗 **[לצפייה באפיון המערכת האינטראקטיבי לחצו כאן](https://bracha-rosenfeld.github.io/DBProject_1172_9751/StageA/index.html)**

**מסכי המערכת:**
1.  **Inventory Dashboard:** תצוגת מחוונים למעקב אחר מלאי לפי קבוצות דם, רכיבים והתראות תפוגה דחופות.
2.  **Donor & Donation Intake:** טופס לרישום תורמים וקליטת מנות דם, כולל הזנת מדדים קליניים.
3.  **Ward Blood Requests:** ממשק להזנת דרישות דם ממחלקות, כולל פרטי המטופל ורמת דחיפות.
4.  **Dispense Management:** מסך לניהול ואישור בקשות פתוחות, ושיוך מנות דם מתוך המלאי.

---

## 3. מילון נתונים וטבלאות

### טבלת תורמים (`DONOR`)
טבלה זו מרכזת את המידע הדמוגרפי והרפואי הבסיסי של כל תורם דם. היא משמשת לזיהוי התורמים, מעקב אחר התרומות שלהם וקביעת זכאותם לתרום דם בעתיד. טבלה זו מנהלת קשר 1:N עם טבלת `BLOOD_INVENTORY` (מלאי מנות הדם), כך שתורם אחד יכול לתרום מספר מנות דם לאורך זמן.

| מפתח | שם שדה | סוג נתון | תיאור |
| :--- | :--- | :--- | :--- |
| **PK** 🔑 | `donor_id` | `VARCHAR` | תעודת זהות של התורם (מפתח ייחודי) |
| | `first_name` | `VARCHAR` | שם פרטי של התורם |
| | `last_name` | `VARCHAR` | שם משפחה של התורם |
| | `date_of_birth` | `DATE` | תאריך לידה |
| | `blood_type` | `VARCHAR` | קבוצת דם (A, B, AB, O) |
| | `rh_factor` | `VARCHAR` | סוג Rh (+ או -) |
| | `phone` | `VARCHAR` | מספר טלפון ליצירת קשר |
| | `last_donation_date` | `DATE` | תאריך תרומת הדם האחרונה |
| | `gender` | `VARCHAR` | מגדר התורם |

### טבלת מלאי מנות דם (`BLOOD_INVENTORY`)
טבלה זו משמשת למעקב וניהול של כל מנת דם פיזית הנמצאת במלאי בנק הדם. היא מכילה מידע על סוג המנה, תאריכי איסוף ותפוגה, מדדים רפואיים של התורם בעת התרומה, וסטטוס המנה הנוכחי. טבלה זו מקושרת לטבלת התורמים (`DONOR`) ומהווה מקור לאספקת מנות לבקשות דם.

| מפתח | שם שדה | סוג נתון | תיאור |
| :--- | :--- | :--- | :--- |
| **PK** 🔑 | `unit_id` | `VARCHAR` | מק"ט/ברקוד ייחודי של מנת הדם |
| | `component_type` | `VARCHAR` | סוג רכיב הדם (למשל: כדוריות דם אדומות, פלזמה) |
| | `collection_date` | `DATE` | תאריך איסוף מנת הדם |
| | `expiration_date` | `DATE` | תאריך תפוגה של מנת הדם |
| | `volume_ml` | `INTEGER` | נפח המנה |
| | `status` | `VARCHAR` | סטטוס נוכחי של המנה (למשל: זמינה, בפסילה, נופקה) |
| | `hemoglobin` | `NUMERIC` | רמת המוגלובין של התורם בעת התרומה |
| | `weight` | `NUMERIC` | משקל התורם בעת התרומה |
| | `blood_pressure` | `VARCHAR` | לחץ דם של התורם בעת התרומה |
| | `pulse` | `INTEGER` | דופק של התורם בעת התרומה |
| **FK** | `donor_id` | `VARCHAR` | תעודת זהות של התורם ממנו נלקחה המנה |

### טבלת מחלקות (`WARDS`)
טבלה זו מכילה את רשימת המחלקות בבית החולים שצורכות מנות דם. היא משמשת לזיהוי המחלקה המבקשת ולניתוב מנות הדם בהתאם. טבלה זו מנהלת קשר 1:N עם טבלת `BLOOD_REQUESTS` (בקשות דם), כך שמחלקה אחת יכולה להגיש מספר רב של בקשות.

| מפתח | שם שדה | סוג נתון | תיאור |
| :--- | :--- | :--- | :--- |
| **PK** 🔑 | `ward_id` | `INTEGER` | מזהה ייחודי למחלקה |
| | `ward_name` | `VARCHAR` | שם המחלקה |
| | `contact_phone` | `VARCHAR` | מספר טלפון ליצירת קשר עם המחלקה |

### טבלת בקשות דם (`BLOOD_REQUESTS`)
טבלה זו מתעדת את כל בקשות הדם המתקבלות מהמחלקות השונות. היא מכילה מידע על סוג וכמות הדם הנדרשת, רמת הדחיפות, פרטי המטופל לו מיועדת המנה ושם הרופא המזמין. טבלה זו מקושרת לטבלת המחלקות (`WARDS`) ומהווה את הבסיס לניפוק מנות דם.

| מפתח | שם שדה | סוג נתון | תיאור |
| :--- | :--- | :--- | :--- |
| **PK** 🔑 | `request_id` | `INTEGER` | מספר סידורי ייחודי של בקשת הדם |
| | `requested_blood_type`| `VARCHAR` | קבוצת דם נדרשת (A, B, AB, O) |
| | `quantity` | `INTEGER` | כמות מנות הדם המבוקשת |
| | `urgency_level` | `VARCHAR` | רמת דחיפות של הבקשה (למשל: דחוף, רגיל) |
| | `requested_date` | `DATE` | תאריך הבקשה |
| | `requested_rh` | `VARCHAR` | סוג Rh נדרש (+ או -) |
| | `patient_name` | `VARCHAR` | שם המטופל לו מיועדת מנת הדם |
| | `patient_mrn` | `VARCHAR` | מספר תיק רפואי של המטופל (MRN) |
| | `ordering_physician` | `VARCHAR` | הרופא המזמין את מנת הדם |
| **FK** | `ward_id` | `INTEGER` | מזהה המחלקה המבקשת |

### טבלת צוות רפואי (`STAFF`)
טבלה זו מנהלת את פרטי עובדי בנק הדם המוסמכים לאשר ולנפק מנות דם. היא משמשת לתיעוד זהות איש הצוות שביצע את הניפוק. טבלה זו מקושרת לטבלת יומן ניפוקים (`DISPENSE_LOG`).

| מפתח | שם שדה | סוג נתון | תיאור |
| :--- | :--- | :--- | :--- |
| **PK** 🔑 | `staff_id` | `VARCHAR` | מזהה ייחודי של איש הצוות (ת.ז. או מספר רישיון) |
| | `first_name` | `VARCHAR` | שם פרטי של איש הצוות |
| | `last_name` | `VARCHAR` | שם משפחה של איש הצוות |
| | `role_title` | `VARCHAR` | תפקיד / תואר (למשל: אח, טכנאי דם) |

### טבלת יומן ניפוקים (`DISPENSE_LOG`)
זוהי טבלת טרנזקציות (ישות מקשרת M:N) המרכזת את כל הפעולות של ניפוק מנות דם ממלאי בנק הדם אל המחלקות המבקשות. היא מקשרת בין בקשת דם ספציפית (`BLOOD_REQUESTS`), מנת הדם שנופקה (`BLOOD_INVENTORY`), ואיש הצוות שביצע את הפעולה (`STAFF`).

| מפתח | שם שדה | סוג נתון | תיאור |
| :--- | :--- | :--- | :--- |
| **PK** 🔑 | `dispense_id` | `INTEGER` | מזהה טרנזקציה ייחודי |
| | `dispense_date` | `DATE` | תאריך ביצוע הניפוק |
| **FK** | `request_id` | `INTEGER` | מזהה בקשת הדם שאושרה ומומשה |
| **FK** | `unit_id` | `VARCHAR` | מק"ט מנת הדם שנופקה בפועל |
| **FK** | `staff_id` | `VARCHAR` | מזהה איש הצוות שביצע ואישר את הניפוק |

---

## 4. עיצוב בסיס הנתונים (ERD & DSD)

![תרשים ERD](/StageA/ERD.png)
![תרשים DSD](/StageA/DSD.png)

## 5. שאילתות

### א. שאילתות SELECT כפולות (כולל השוואת יעילות)

#### שאילתה 1: פירוט ניפוקי דם דחופים (`Stat`) לפי שנה וחודש
השאילתה מציגה פירוט מלא של כל מנות הדם שנופקו עבור בקשות דחופות (`Stat`) – כולל שנת וחודש הניפוק, שם המחלקה, שם המטופל, מזהה המנה, סוג הרכיב ושם איש הצוות שאישר את הניפוק.

**צורה א' – שימוש ב-`JOIN` ישיר:**
```sql
SELECT 
    EXTRACT(YEAR FROM dl.dispense_date) AS dispense_year,
    EXTRACT(MONTH FROM dl.dispense_date) AS dispense_month,
    w.ward_name,
    br.patient_name,
    bi.unit_id,
    bi.component_type,
    s.first_name || ' ' || s.last_name AS staff_name
FROM dispense_log dl
JOIN blood_requests br ON dl.request_id = br.request_id
JOIN wards w ON br.ward_id = w.ward_id
JOIN blood_inventory bi ON dl.unit_id = bi.unit_id
JOIN staff s ON dl.staff_id = s.staff_id
WHERE br.urgency_level = 'Stat'
ORDER BY dispense_year DESC, dispense_month DESC;
```
![הרצה ותוצאה שאילתה 1א](/StageB/screenshots/q1_a.png)

**צורה ב' – שימוש בתת-שאילתה עם `IN`:**
```sql
SELECT 
    EXTRACT(YEAR FROM dl.dispense_date) AS dispense_year,
    EXTRACT(MONTH FROM dl.dispense_date) AS dispense_month,
    w.ward_name,
    br.patient_name,
    bi.unit_id,
    bi.component_type,
    s.first_name || ' ' || s.last_name AS staff_name
FROM dispense_log dl
JOIN blood_requests br ON dl.request_id = br.request_id
JOIN wards w ON br.ward_id = w.ward_id
JOIN blood_inventory bi ON dl.unit_id = bi.unit_id
JOIN staff s ON dl.staff_id = s.staff_id
WHERE dl.request_id IN (
    SELECT request_id 
    FROM blood_requests 
    WHERE urgency_level = 'Stat'
)
ORDER BY dispense_year DESC, dispense_month DESC;
```
![הרצה ותוצאה שאילתה 1ב](/StageB/screenshots/q1_b.png)

**השוואת יעילות:**
צורה א' (`JOIN` ישיר) יעילה וקריאה יותר, שכן טבלת `blood_requests` כבר מחוברת לשאילתה והסינון מתבצע ישירות עליה. בצורה ב' מתבצעת גישה נוספת (תת-שאילתה) לאותה טבלה (`blood_requests`) לצורך סינון ה-`IN`, מה שמוסיף תקורה מיותרת לתוכנית הביצוע.

---

#### שאילתה 2: תורמים שתרמו מנות שכבר נופקו בפועל למחלקות
השאילתה מאתרת את כל התורמים שתרמו מנות דם שכבר נופקו למחלקות (מופיעות ביומן הניפוקים), כולל סוג הדם המלא שלהם ופירוק תאריך התרומה האחרונה לשנה וחודש.

**צורה א' – שימוש ב-`EXISTS`:**
```sql
SELECT 
    d.donor_id,
    d.first_name || ' ' || d.last_name AS donor_name,
    d.blood_type || d.rh_factor AS full_blood_type,
    EXTRACT(YEAR FROM d.last_donation_date) AS last_year,
    EXTRACT(MONTH FROM d.last_donation_date) AS last_month
FROM donor d
WHERE EXISTS (
    SELECT 1
    FROM blood_inventory bi
    JOIN dispense_log dl ON bi.unit_id = dl.unit_id
    WHERE bi.donor_id = d.donor_id
)
ORDER BY last_year DESC, last_month DESC;
```
![הרצה ותוצאה שאילתה 2א](/StageB/screenshots/q2_a.png)

**צורה ב' – שימוש ב-`DISTINCT` ו-`JOIN`:**
```sql
SELECT DISTINCT
    d.donor_id,
    d.first_name || ' ' || d.last_name AS donor_name,
    d.blood_type || d.rh_factor AS full_blood_type,
    EXTRACT(YEAR FROM d.last_donation_date) AS last_year,
    EXTRACT(MONTH FROM d.last_donation_date) AS last_month
FROM donor d
JOIN blood_inventory bi ON d.donor_id = bi.donor_id
JOIN dispense_log dl ON bi.unit_id = dl.unit_id
ORDER BY last_year DESC, last_month DESC;
```
![הרצה ותוצאה שאילתה 2ב](/StageB/screenshots/q2_b.png)

**השוואת יעילות:**
צורה א' (`EXISTS`) יעילה יותר מכיוון שהיא פועלת בשיטת *Semi-Join* ועוצרת מיד ברגע שנמצאת מנה אחת שנופקה עבור התורם. לעומת זאת, צורה ב' (`JOIN` + `DISTINCT`) מכפילה תחילה את כל שורות התורם כמספר המנות שתרם ונופקו, ורק לאחר מכן מבצעת פעולת `HashAggregate` / `Sort` יקרה כדי להסיר את הכפילויות.

---

#### שאילתה 3: בקשות דם פתוחות שטרם נופקה עבורן מנה
השאילתה מאתרת בקשות דם שממתינות לטיפול בתור העבודה של מסך הניפוק (אין להן עדיין רשומה ב-`dispense_log`), וממיינת אותן מהישנה לחדשה.

**צורה א' – שימוש ב-`LEFT JOIN` ו-`IS NULL`:**
```sql
SELECT 
    br.request_id,
    w.ward_name,
    br.patient_name,
    br.requested_blood_type || br.requested_rh AS needed_type,
    br.urgency_level,
    EXTRACT(DAY FROM br.requested_date) AS req_day,
    EXTRACT(MONTH FROM br.requested_date) AS req_month
FROM blood_requests br
JOIN wards w ON br.ward_id = w.ward_id
LEFT JOIN dispense_log dl ON br.request_id = dl.request_id
WHERE dl.dispense_id IS NULL
ORDER BY br.requested_date ASC;
```
![הרצה ותוצאה שאילתה 3א](/StageB/screenshots/q3_a.png)

**צורה ב' – שימוש ב-`NOT EXISTS`:**
```sql
SELECT 
    br.request_id,
    w.ward_name,
    br.patient_name,
    br.requested_blood_type || br.requested_rh AS needed_type,
    br.urgency_level,
    EXTRACT(DAY FROM br.requested_date) AS req_day,
    EXTRACT(MONTH FROM br.requested_date) AS req_month
FROM blood_requests br
JOIN wards w ON br.ward_id = w.ward_id
WHERE NOT EXISTS (
    SELECT 1 
    FROM dispense_log dl 
    WHERE dl.request_id = br.request_id
)
ORDER BY br.requested_date ASC;
```
![הרצה ותוצאה שאילתה 3ב](/StageB/screenshots/q3_b.png)

**השוואת יעילות:**
צורה ב' (`NOT EXISTS`) נחשבת יעילה ומדויקת יותר למציאת חוסר התאמה (*Anti-Join*), מכיוון שהמנוע מפסיק לסרוק עבור בקשה מסוימת ברגע שנמצא ניפוק אחד עבורה. בצורה א' (`LEFT JOIN`), המנוע נדרש לצרף את השורות ורק בשלב ה-`WHERE` לסנן את ערכי ה-`NULL` (אף שבאופטימייזר של PostgreSQL שתי הצורות עשויות לקבל תוכנית דומה).

---

#### שאילתה 4: מנות זמינות עם רמת המוגלובין גבוהה מהממוצע של אותו רכיב
השאילתה מאתרת מנות דם זמינות במלאי שרמת ההמוגלובין שלהן גבוהה מממוצע ההמוגלובין של כלל המנות מאותו סוג רכיב (`component_type`).

**צורה א' – תת-שאילתה מתואמת ב-`WHERE`:**
```sql
SELECT 
    bi.unit_id,
    bi.component_type,
    d.blood_type || d.rh_factor AS blood_group,
    bi.hemoglobin,
    bi.expiration_date
FROM blood_inventory bi
JOIN donor d ON bi.donor_id = d.donor_id
WHERE bi.status = 'Available'
  AND bi.hemoglobin > (
      SELECT AVG(bi2.hemoglobin)
      FROM blood_inventory bi2
      WHERE bi2.component_type = bi.component_type
  )
ORDER BY bi.hemoglobin DESC;
```
![הרצה ותוצאה שאילתה 4א](/StageB/screenshots/q4_a.png)

**צורה ב' – `JOIN` לטבלה נגזרת עם `GROUP BY`:**
```sql
SELECT 
    bi.unit_id,
    bi.component_type,
    d.blood_type || d.rh_factor AS blood_group,
    bi.hemoglobin,
    bi.expiration_date
FROM blood_inventory bi
JOIN donor d ON bi.donor_id = d.donor_id
JOIN (
    SELECT component_type, AVG(hemoglobin) AS avg_hb
    FROM blood_inventory
    GROUP BY component_type
) avg_tbl ON bi.component_type = avg_tbl.component_type
WHERE bi.status = 'Available'
  AND bi.hemoglobin > avg_tbl.avg_hb
ORDER BY bi.hemoglobin DESC;
```
![הרצה ותוצאה שאילתה 4ב](/StageB/screenshots/q4_b.png)

**השוואת יעילות:**
צורה ב' (`JOIN` עם `GROUP BY`) יעילה משמעותית, מכיוון שהיא מחשבת את ממוצע ההמוגלובין לכל סוג רכיב **פעם אחת בלבד** ולאחר מכן מצרפת את התוצאה לטבלת המלאי. בצורה א' (תת-שאילתה מתואמת), חישוב הממוצע עלול להתבצע מחדש עבור כל שורה בטבלת המלאי, מה שמאט מאוד את הריצה בטבלאות גדולות.

---

### ב. 4 שאילתות SELECT נוספות

#### שאילתה 5: סיכום מלאי זמין לפי קבוצת דם ורכיב (לדאשבורד)
השאילתה מסכמת את כמות המנות הזמינות במלאי, ממוצע ההמוגלובין ותאריך התפוגה הקרוב ביותר עבור כל קבוצת דם וסוג רכיב, ממוינות מהמלאי הנמוך ביותר לזיהוי מהיר של מחסורים.
```sql
SELECT 
    d.blood_type || d.rh_factor AS blood_group,
    bi.component_type,
    COUNT(bi.unit_id) AS available_units,
    ROUND(AVG(bi.hemoglobin), 2) AS avg_hemoglobin,
    MIN(bi.expiration_date) AS earliest_expiry
FROM blood_inventory bi
JOIN donor d ON bi.donor_id = d.donor_id
WHERE bi.status = 'Available'
GROUP BY d.blood_type, d.rh_factor, bi.component_type
ORDER BY available_units ASC;
```
![הרצה ותוצאה שאילתה 5](/StageB/screenshots/q5.png)

#### שאילתה 6: התראות תפוגה – מנות זמינות שפגות תוקף בתוך 7 ימים
השאילתה מציגה את כלל המנות הזמינות שתוקפן יפוג בשבוע הקרוב ומחשבת כמה ימים נותרו לכל מנה, כדי לתעדף אותן לניפוק לפני השמדה.
```sql
SELECT 
    bi.unit_id,
    d.blood_type || d.rh_factor AS blood_group,
    bi.component_type,
    bi.collection_date,
    bi.expiration_date,
    (bi.expiration_date - CURRENT_DATE) AS days_left
FROM blood_inventory bi
JOIN donor d ON bi.donor_id = d.donor_id
WHERE bi.status = 'Available'
  AND bi.expiration_date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '7 days'
ORDER BY days_left ASC;
```
![הרצה ותוצאה שאילתה 6](/StageB/screenshots/q6.png)

#### שאילתה 7: עומס עבודה חודשי של צוות בנק הדם
השאילתה מחשבת את כמות הניפוקים שביצע כל איש צוות בכל חודש ושנה, ומציגה רק עובדים שביצעו 5 ניפוקים ומעלה באותו חודש.
```sql
SELECT 
    s.staff_id,
    s.first_name || ' ' || s.last_name AS staff_name,
    s.role_title,
    EXTRACT(YEAR FROM dl.dispense_date) AS year,
    EXTRACT(MONTH FROM dl.dispense_date) AS month,
    COUNT(dl.dispense_id) AS total_dispenses
FROM staff s
JOIN dispense_log dl ON s.staff_id = dl.staff_id
GROUP BY s.staff_id, s.first_name, s.last_name, s.role_title, year, month
HAVING COUNT(dl.dispense_id) >= 5
ORDER BY year DESC, month DESC, total_dispenses DESC;
```
![הרצה ותוצאה שאילתה 7](/StageB/screenshots/q7.png)

#### שאילתה 8: דירוג מחלקות לפי צריכת דם וכמות בקשות דחופות
השאילתה מדרגת את מחלקות בית החולים לפי סך מנות הדם שהזמינו, כולל ספירת סך הבקשות וכמות הבקשות הדחופות (`Stat`) של כל מחלקה.
```sql
SELECT 
    w.ward_id,
    w.ward_name,
    COUNT(br.request_id) AS total_requests,
    SUM(br.quantity) AS total_units_requested,
    SUM(CASE WHEN br.urgency_level = 'Stat' THEN 1 ELSE 0 END) AS Stat_requests
FROM wards w
JOIN blood_requests br ON w.ward_id = br.ward_id
GROUP BY w.ward_id, w.ward_name
ORDER BY total_units_requested DESC;
```
![הרצה ותוצאה שאילתה 8](/StageB/screenshots/q8.png)

---

### ג. שאילתות UPDATE

#### עדכון 1: סימון אוטומטי של מנות שפג תוקפן כ-`Expired`
השאילתה מעדכנת לסטטוס `Expired` את כל המנות שנותרו בסטטוס `Available` למרות שתאריך התפוגה שלהן עבר והן לא נופקו למטופל.
```sql
UPDATE blood_inventory
SET status = 'Expired'
WHERE status = 'Available'
  AND expiration_date < CURRENT_DATE
  AND NOT EXISTS (
      SELECT 1
      FROM dispense_log dl
      WHERE dl.unit_id = blood_inventory.unit_id
  );
```
**לפני העדכון:**
![לפני עדכון 1](/StageB/screenshots/u1_before.png)
**הרצה ואחרי העדכון:**
![אחרי עדכון 1](/StageB/screenshots/u1_after.png)

#### עדכון 2: סנכרון תאריך התרומה האחרונה של תורמים (`last_donation_date`)
השאילתה מעדכנת בטבלת התורמים את תאריך התרומה האחרונה לפי התאריך העדכני ביותר של אותו תורם בטבלת `blood_inventory`, לצורך בקרת זכאות לתרומה הבאה.
```sql
UPDATE donor d
SET last_donation_date = sub.max_date
FROM (
    SELECT donor_id, MAX(collection_date) AS max_date
    FROM blood_inventory
    GROUP BY donor_id
) sub
WHERE d.donor_id = sub.donor_id
  AND (d.last_donation_date IS NULL OR d.last_donation_date < sub.max_date);
```
**לפני העדכון:**
![לפני עדכון 2](/StageB/screenshots/u2_before.png)
**הרצה ואחרי העדכון:**
![אחרי עדכון 2](/StageB/screenshots/u2_after.png)

#### עדכון 3: העלאת דחיפות בקשות `Urgent` שמתעכבות ל-`Stat`
השאילתה מעלה לדרגת `Stat` בקשות בדרגת `Urgent` שממתינות לניפוק יותר מ-3 ימים ועדיין לא טופלו (אינן מופיעות ב-`dispense_log`).
```sql
UPDATE blood_requests
SET urgency_level = 'Stat'
WHERE urgency_level = 'Urgent'
  AND requested_date < CURRENT_DATE - INTERVAL '3 days'
  AND NOT EXISTS (
      SELECT 1
      FROM dispense_log dl
      WHERE dl.request_id = blood_requests.request_id
  );
```
**לפני העדכון:**
![לפני עדכון 3](/StageB/screenshots/u3_before.png)
**הרצה ואחרי העדכון:**
![אחרי עדכון 3](/StageB/screenshots/u3_after.png)

---

### ד. שאילתות DELETE

#### מחיקה 1: ניקוי בקשות שגרתיות (`Routine`) ישנות שלא מומשו מעל שנה
השאילתה מוחקת מתור העבודה בקשות שגרתיות שנפתחו לפני יותר משנה ומעולם לא נופקה להן מנת דם.
```sql
DELETE FROM blood_requests
WHERE urgency_level = 'Routine'
  AND requested_date < CURRENT_DATE - INTERVAL '1 year'
  AND NOT EXISTS (
      SELECT 1
      FROM dispense_log dl
      WHERE dl.request_id = blood_requests.request_id
  );
```
**לפני המחיקה:**
![לפני מחיקה 1](/StageB/screenshots/d1_before.png)
**הרצה ואחרי המחיקה:**
![אחרי מחיקה 1](/StageB/screenshots/d1_after.png)

#### מחיקה 2: פינוי מנות פגות תוקף (`Expired`) ישנות מהמלאי הפעיל
השאילתה מוחקת מטבלת המלאי מנות בסטטוס `Expired` שתאריך התפוגה שלהן עבר לפני יותר מחצי שנה ולא נופקו מעולם.
```sql
DELETE FROM blood_inventory
WHERE status = 'Expired'
  AND expiration_date < CURRENT_DATE - INTERVAL '6 months'
  AND NOT EXISTS (
      SELECT 1
      FROM dispense_log dl
      WHERE dl.unit_id = blood_inventory.unit_id
  );
```
**לפני המחיקה:**
![לפני מחיקה 2](/StageB/screenshots/d2_before.png)
**הרצה ואחרי המחיקה:**
![אחרי מחיקה 2](/StageB/screenshots/d2_after.png)

#### מחיקה 3: ניקוי בקשות חירום (`Stat` / `Emergency`) ישנות שנתקעו בתור
השאילתה מוחקת בקשות חירום שלא טופלו מעל 3 ימים (ולכן אינן רלוונטיות עוד או בוטלו), כדי לשמור על תור התראות נקי ומדויק במסך הניפוק.
```sql
DELETE FROM blood_requests br
WHERE br.urgency_level IN ('Stat', 'Emergency')
  AND br.requested_date < CURRENT_DATE - INTERVAL '3 days'
  AND NOT EXISTS (
      SELECT 1 FROM dispense_log dl WHERE dl.request_id = br.request_id
  );
```
**לפני המחיקה:**
![לפני מחיקה 3](/StageB/screenshots/d3_before.png)
**הרצה ואחרי המחיקה:**
![אחרי מחיקה 3](/StageB/screenshots/d3_after.png)

---

## 6. אינדקסים ושיפור ביצועים (Indexes)

לצורך אופטימיזציה של ביצועי המערכת על טבלאות הטרנזקציות והמלאי הגדולות (המכילות מעל 20,000 רשומות), הוספנו 3 אינדקסים על עמודות המשתתפות בתדירות גבוהה בתנאי סינון (`WHERE`) ומיון (`ORDER BY`). בדקנו את תוכנית הביצוע (`EXPLAIN ANALYZE`) לפני ואחרי יצירת כל אינדקס:

### אינדקס 1: אינדקס על מזהה בקשה (`request_id`) בטבלת `dispense_log`
* **מוטיבציה ותועלת:** יומן הניפוקים מקשר בין מנות דם לבקשות. חיפוש מהיר לפי `request_id` חיוני כדי לבדוק בזמן אמת כמה מנות כבר נופקו עבור בקשה מסוימת מבלי לסרוק את כל הטבלה.
* **ניתוח תוצאות:** לפני האינדקס המנוע ביצע סריקה סדרתית מלאה (`Seq Scan`), קרא 167 בלוקים מהזיכרון וסינן החוצה 19,968 שורות (זמן ריצה: `1.627 ms`)[cite: 16]. לאחר יצירת האינדקס, המנוע עבר ל-`Index Only Scan` (ללא גישה לטבלה עצמה - `Heap Fetches: 0`), קרא בלוק בודד (`shared hit=1`) וזמן הריצה צנח ל-**`0.528 ms`** (שיפור של פי 3)[cite: 20].

```sql
CREATE INDEX idx_dispense_request_id ON dispense_log (request_id);
```
**לפני הוספת האינדקס:**
<img src="/StageB/screenshots/idx1_before.png" width="600" />

**אחרי הוספת האינדקס:**
<img src="/StageB/screenshots/idx1_after.png" width="600" />

---

### אינדקס 2: אינדקס על מק"ט מנת דם (`unit_id`) בטבלת `dispense_log`
* **מוטיבציה ותועלת:** בדיקה מיידית האם מנת דם פיזית (`unit_id`) כבר נופקה בעבר (למניעת כפילויות ניפוק ולווידוא סטטוס המנה).
* **ניתוח תוצאות:** לפני הוספת האינדקס התבצעה סריקה מלאה (`Seq Scan`) על כל טבלת הניפוקים בזמן ריצה של **`117.997 ms`**[cite: 18]. לאחר הוספת האינדקס, המנוע השתמש ב-`Index Only Scan` עם גישה לבלוק זיכרון בודד, וזמן הריצה ירד ל-**`2.597 ms`** בלבד (שיפור של מעל 97%!)[cite: 21].

```sql
CREATE INDEX idx_dispense_unit_id ON dispense_log (unit_id);
```
**לפני הוספת האינדקס:**
<img src="/StageB/screenshots/idx2_before.png" width="600" />

**אחרי הוספת האינדקס:**
<img src="/StageB/screenshots/idx2_after.png" width="600" />

---

### אינדקס 3: אינדקס על תאריך תפוגה (`expiration_date`) בטבלת `blood_inventory`
* **מוטיבציה ותועלת:** מסך הדאשבורד מריץ באופן שוטף שאילתות לאיתור מנות דם זמינות שפגות תוקף בימים הקרובים וממיין אותן לפי דחיפות.
* **ניתוח תוצאות:** לפני האינדקס התבצעה סריקה מלאה של טבלת המלאי (`Seq Scan`, קריאת 282 בלוקים וסינון 19,945 שורות) ולאחריה מיון בזיכרון (`Sort Method: quicksort`), בזמן ריצה של **`7.812 ms`**[cite: 17]. לאחר יצירת האינדקס, המנוע ביצע `Index Scan` ישירות על טווח התאריכים הממוין (חסך לחלוטין את שלב ה-Sort!), וזמן הריצה ירד ל-**`2.920 ms`**[cite: 22].

```sql
CREATE INDEX idx_blood_inventory_expiry ON blood_inventory (expiration_date);
```
**לפני הוספת האינדקס:**
<img src="/StageB/screenshots/idx3_before.png" width="600" />

**אחרי הוספת האינדקס:**
<img src="/StageB/screenshots/idx3_after.png" width="600" />

---

## 7. טרנזקציות (ROLLBACK & COMMIT)

### א. הדגמת ביטול שינויים (ROLLBACK)
ביצוע עדכון למספר הטלפון של מחלקה בתוך טרנזקציה (`BEGIN`), בדיקת השינוי הזמני, ולאחר מכן ביטולו באמצעות `ROLLBACK` והחזרת מסד הנתונים למצבו המקורי.
```sql
BEGIN;
SELECT ward_id, ward_name, contact_phone FROM wards WHERE ward_id = 1;
UPDATE wards SET contact_phone = '000-0000000' WHERE ward_id = 1;
SELECT ward_id, ward_name, contact_phone FROM wards WHERE ward_id = 1;
ROLLBACK;
SELECT ward_id, ward_name, contact_phone FROM wards WHERE ward_id = 1;
```
**1. לפני העדכון:**
<img src="/StageB/screenshots/rb_1_before.png" width="500" />

**2. לאחר העדכון (לפני ROLLBACK):**
<img src="/StageB/screenshots/rb_2_updated.png" width="500" />

**3. לאחר פקודת ROLLBACK (הנתונים חזרו לקדמותם):**
<img src="/StageB/screenshots/rb_3_after.png" width="500" />

---

### ב. הדגמת שמירת שינויים (COMMIT)
ביצוע עדכון בתוך טרנזקציה ושמירתו הקבועה במסד הנתונים באמצעות פקודת `COMMIT`.
```sql
BEGIN;
SELECT ward_id, ward_name, contact_phone FROM wards WHERE ward_id = 1;
UPDATE wards SET contact_phone = '04-8889999' WHERE ward_id = 1;
SELECT ward_id, ward_name, contact_phone FROM wards WHERE ward_id = 1;
COMMIT;
SELECT ward_id, ward_name, contact_phone FROM wards WHERE ward_id = 1;
```
**1. לפני העדכון:**
<img src="/StageB/screenshots/cm_1_before.png" width="500" />

**2. לאחר העדכון (לפני COMMIT):**
<img src="/StageB/screenshots/cm_2_updated.png" width="500" />

**3. לאחר פקודת COMMIT (השינוי נשמר קבוע):**
<img src="/StageB/screenshots/cm_3_after.png" width="500" />

---

## 8. אילוצים (Constraints)

לצורך שמירה על שלמות הנתונים ואכיפת חוקים עסקיים ברמת מסד הנתונים, הוספנו 3 אילוצי בדיקה (`CHECK`) חדשים ובדקנו כל אחד מהם באמצעות ניסיון הכנסת רשומה שגויה (`INSERT`):

### אילוץ 1: תאריך תפוגה מאוחר מתאריך האיסוף (`blood_inventory`)
* **מוטיבציה ותועלת:** מניעת הזנת מנות דם שתוקפן פג עוד לפני שנאספו, ושמירה על אמינות לוגית של חיי המדף במלאי.
```sql
ALTER TABLE blood_inventory
ADD CONSTRAINT chk_expiry_after_collection
CHECK (expiration_date > collection_date);
```
**ניסיון הכנסת נתון שגוי והודעת השגיאה שהתקבלה:**
<img src="/StageB/screenshots/chk1_err.png" width="600" />

---

### אילוץ 2: כמות מנות חיובית בבקשת דם (`blood_requests`)
* **מוטיבציה ותועלת:** מניעת פתיחת בקשות דם עם כמות 0 או כמות שלילית שתשבש את חישובי המלאי והביקוש במחלקות.
```sql
ALTER TABLE blood_requests
ADD CONSTRAINT chk_positive_quantity
CHECK (quantity > 0);
```
**ניסיון הכנסת נתון שגוי והודעת השגיאה שהתקבלה:**
<img src="/StageB/screenshots/chk2_err.png" width="600" />

---

### אילוץ 3: תקינות ערך גורם Rh (`donor`)
* **מוטיבציה ותועלת:** הבטחת שלמות הנתונים הרפואיים של התורמים כך שניתן יהיה להזין רק `+` או `-` ללא תווים שגויים.
```sql
ALTER TABLE donor
ADD CONSTRAINT chk_valid_rh_factor
CHECK (rh_factor IN ('+', '-'));
```
**ניסיון הכנסת נתון שגוי והודעת השגיאה שהתקבלה:**
<img src="/StageB/screenshots/chk3_err.png" width="600" />

---

## 9. שלב ג': אינטגרציה והינדוס לאחור (Reverse Engineering)

### א. תרשים DSD של המערכת השנייה (`stage3`)
בשלב הראשון של האינטגרציה יובא קובץ הגיבוי של המערכת השנייה (מערכת משאבי אנוש – HR) לתוך סכמה נפרדת בשם `stage3` לאחר התאמת התחביר מ-MySQL ל-PostgreSQL. מתוך סקריפט ה-SQL והסכמה שנוצרה הופק תרשים ה-DSD המלא של 8 הטבלאות:

![תרשים DSD של המערכת השנייה](/StageC/stage3_dsd.png)

---

### ב. אלגוריתם ההינדוס לאחור (DSD → ERD)
להלן האלגוריתם שבו השתמשנו כדי להמיר את הסכמה הרלציונית (DSD) של המערכת השנייה לתרשים ישויות-קשרים קונספטואלי (ERD):

1. **זיהוי ישויות חזקות (Strong Entities):**
   * סורקים את כל הטבלאות בסכמה.
   * כל טבלה בעלת מפתח ראשי (PK) **פשוט** (עמודה בודדת שאינה משמשת גם כמפתח זר) הופכת ל**ישות חזקה** (מלבן).
   * כל העמודות הרגילות של הטבלה (שאינן PK ואינן FK) ממופות כ**תכונות (Attributes)** של הישות, וה-PK מוגדר כ**תכונת המפתח**.

2. **זיהוי קשרי רבים-לרבים (M:N Relationships):**
   * מאתרים טבלאות שבהן המפתח הראשי (PK) הוא **מפתח מורכב** משני מפתחות זרים (או יותר) המצביעים לטבלאות שונות, ואין ישויות אחרות המצביעות אליהן.
   * טבלאות קישור אלו **אינן** הופכות לישויות ב-ERD, אלא מומרות ל**קשר מסוג M:N** (מעוין) בין הישויות שאליהן המפתחות הזרים מצביעים.
   * עמודות נוספות בטבלת הקישור (שאינן חלק מה-PK/FK) הופכות ל**תכונות על גבי הקשר (Relationship Attributes)**.

3. **זיהוי ישויות חלשות (Weak Entities):**
   * בודקים האם קיימת טבלה בעלת מפתח מורכב המורכב ממפתח זר (FK) המצביע לישות אב וממזהה חלקי (Partial Key). אם קיימת – היא מוגדרת כישות חלשה המחוברת בקשר מזהה לישות האב.

4. **זיהוי קשרי יחיד-לרבים (1:N Relationships) והסרת מפתחות זרים:**
   * עבור כל ישות שנוצרה בשלב 1, בודקים אילו עמודות מוגדרות כ**מפתח זר (FK)** המצביע לישות אחרת.
   * כל FK כזה מתורגם ל**קשר מסוג 1:N** (הישות המצביעה נמצאת בצד **N**, והישות אליה מצביעים נמצאת בצד **1**).
   * מסירים את עמודות ה-FK מרשימת התכונות של הישות ב-ERD, מכיוון שקשרים מיוצגים באמצעות קווים ומעוינים ולא באמצעות מפתחות זרים.

5. **קביעת אילוצי השתתפות (Participation) וקרדינליות:**
   * אם עמודת ה-FK מוגדרת כ-`NOT NULL`, ההשתתפות של הישות בצד ה-N היא **מלאה (Total Participation / Mandatory)**. אם היא מאפשרת `NULL`, ההשתתפות היא **חלקית (Partial)**.
   * אם על עמודת ה-FK מוגדר גם אילוץ `UNIQUE`, הקשר הופך מקשר **1:N** לקשר **1:1**.

---

### ג. יישום אלגוריתם ההינדוס לאחור על סכמת `stage3`

#### 1. ישויות חזקות שזוהו (6 ישויות):
| שם הטבלה ב-DSD | שם הישות ב-ERD | מפתח ראשי (PK) | תכונות שנותרו (לאחר הסרת FKs) |
| :--- | :--- | :--- | :--- |
| `department` | `Department` | `DepartmentID` | `DepartmentName`, `Building`, `Phone` |
| `role` | `Role` | `RoleID` | `RoleName`, `BaseSalary`, `Description` |
| `trainingcourse` | `TrainingCourse` | `CourseID` | `CourseName`, `Provider`, `DurationHours` |
| `employee` | `Employee` | `EmployeeID` | `FirstName`, `LastName`, `BirthDate`, `HireDate`, `Status` |
| `shift` | `Shift` | `ShiftID` | `ShiftDate`, `ShiftType` |
| `payroll` | `Payroll` | `PayrollID` | `PayPeriodStart`, `PayPeriodEnd`, `GrossSalary`, `NetSalary`, `Bonus` |

#### 2. קשרי רבים-לרבים שזוהו (2 טבלאות קישור):
* **`employeeshift` → קשר M:N `Works_In_Shift`** בין `Employee` ל-`Shift`.
  * תכונת הקשר: `AttendanceStatus`.
* **`employeetraining` → קשר M:N `Completes`** בין `Employee` ל-`TrainingCourse`.
  * תכונות הקשר: `CompletionDate`, `Grade`.

#### 3. ישויות חלשות:
* לא זוהו ישויות חלשות בסכמת `stage3`.

#### 4. קשרי יחיד-לרבים (1:N) שזוהו (4 קשרים):
* **`Department` (1) — `Has` — (N) `Employee`** (מבוסס על `DepartmentID` בטבלת `employee`, השתתפות מלאה בצד `Employee`).
* **`Role` (1) — `Assigned_To` — (N) `Employee`** (מבוסס על `RoleID` בטבלת `employee`, השתתפות מלאה בצד `Employee`).
* **`Department` (1) — `Schedules` — (N) `Shift`** (מבוסס על `DepartmentID` בטבלת `shift`, השתתפות מלאה בצד `Shift`).
* **`Employee` (1) — `Receives` — (N) `Payroll`** (מבוסס על `EmployeeID` בטבלת `payroll`, השתתפות מלאה בצד `Payroll`).

![תרשים ERD של המערכת השנייה](/StageC/stage3_erd.png)

---

### ד. תכנון האינטגרציה והחלטות עיצוב (ERD משולב)

לאחר הפקת תרשים ה-ERD של מערכת משאבי האנוש (`stage3`) באמצעות הינדוס לאחור, עיצבנו ב-ERDPlus תרשים **ERD משולב** המאחד את שתי המערכות. בהתאם לדרישות המטלה, האינטגרציה בוצעה ב**שיטה א' (שדרוג במקום / In-place upgrade)** תוך שימוש ב-`ALTER TABLE` ו-`INSERT ... SELECT`, מבלי למחוק וליצור מחדש את הטבלאות הקיימות.

#### החלטות המיזוג המרכזיות:
1. **איחוד `WARDS` (בנק הדם) ו-`DEPARTMENT` (משאבי אנוש) ← `department`:**
   * שתי הישויות מייצגות מחלקות בבית החולים ולכן אוחדו לישות אחת (`department`).
   * **איחוד עמודות:** `ward_id` שונה ל-`department_id`, `ward_name` שונה ל-`department_name`, `contact_phone` שונה ל-`phone`, והתווספה העמודה `building` (המאפשרת `NULL` עבור מחלקות שהגיעו מבנק הדם).
   * **מניעת התנגשות מפתחות (PK Collision):** למזהי `DepartmentID` המגיעים מ-`stage3` נוסף **Offset של `+1000`**, כך שהמחלקות הקיימות של בנק הדם שומרות על המזהים שלהן וקשרי ה-`blood_requests` נותרים תקינים.

2. **איחוד `STAFF` (בנק הדם) ו-`EMPLOYEE` (משאבי אנוש) ← `employee`:**
   * שתי הישויות מייצגות עובדים בבית החולים ולכן אוחדו לישות אחת (`employee`).
   * **איחוד מפתח ראשי:** העמודה `staff_id` שונתה ל-`employee_id` ונשמרה כטיפוס `VARCHAR` כדי לתמוך במזהי בנק הדם. למזהי `EmployeeID` המספריים של `stage3` נוספה הקידומת `'EMP-'` (למשל `'EMP-1'`) כדי למנוע התנגשויות PK.
   * **נרמול תפקיד (`role_title`):** עמודת הטקסט החופשי `role_title` מבנק הדם הוצאה מהטבלה והוחלפה בקשר 1:N לטבלת `role`. התפקידים הייחודיים הוכנסו לטבלת `public.role`, העובדים קושרו ל-`role_id` המתאים, ולאחר מכן עמודת `role_title` נמחקה.
   * **עמודות חדשות וערכי ברירת מחדל:** התווספו `birth_date`, `hire_date`, `status` (עם ברירת מחדל `'Active'`), `department_id` ו-`role_id`. עבור עובדי בנק הדם המקוריים השדות החסרים הוגדרו כ-`NULL` (השתתפות חלקית).

3. **ישויות עצמאיות וקונבנציות שמות:**
   * הישויות `donor`, `blood_inventory`, `blood_requests` ו-`dispense_log` (מבנק הדם) וכן `role`, `shift`, `payroll`, `training_course`, `employee_shift` ו-`employee_training` (ממשאבי אנוש) נשמרו במלואן וקושרו לישויות המאוחדות (`department` ו-`employee`).
   * כל שמות הטבלאות והעמודות ב-`public` אוחדו למוסכמת **`snake_case`**.

![תרשים ERD משולב](/StageC/integrated_erd.png)

---

### ה. ביצוע האינטגרציה בפועל (`Integrate.sql`)
* הקובץ `Integrate.sql` יצר ב-`public` את 6 הטבלאות החדשות מ-`stage3`, שדרג במקום את `wards` → `department` ואת `staff` → `employee` באמצעות פקודות `ALTER TABLE`, העביר את כלל הנתונים תוך שמירה על מפתחות ייחודיים (Offsets), וחיבר מחדש את כלל המפתחות הזרים (`FOREIGN KEY`).
* כל התהליך עטוף בטרנזקציה (`BEGIN; ... COMMIT;`) כדי להבטיח שלמות נתונים ואפשרות שחזור מלאה במקרה של שגיאה.

---

### ו. אימות שלמות הנתונים והאינטגרציה
לאחר הרצת `Integrate.sql` הרצנו 3 בדיקות לאימות המיזוג:
1. **בדיקת יתומים (Foreign Keys Integrity):** וידאנו כי כל הקשרים (`blood_requests → department`, `dispense_log → employee`, `shift → department`, `payroll → employee`) מחזירים **`0`** רשומות יתומות.
2. **בדיקת מקורות הנתונים בטבלאות המאוחדות:** וידאנו כי ב-`department` (סה"כ 1,000 רשומות) וב-`employee` (סה"כ 1,305 רשומות) מופיעים יחד נתוני שתי המערכות (`public` ו-`stage3`).
3. **שאילתת אינטגרציה חוצת-מערכות:** הרצנו `JOIN` המחבר בין `public.dispense_log` (בנק הדם) לבין `public.role` (משאבי אנוש) דרך טבלת `public.employee` המאוחדת.

---

### ז. בדיקות רגרסיה (שלב ב' על בסיס הנתונים המשולב)
בהתאם להנחיות, הרצנו מחדש את כלל שאילתות ה-`SELECT` משלב ב' על סכמת `public` המשולבת ווידאנו כי כולן ממשיכות לרוץ בהצלחה ולהחזיר תוצאות תקינות.

כדי לשמור על **תאימות לאחור (Backward Compatibility)** ולמנוע שכתוב מיותר של שאילתות קיימות בעקבות שינוי השמות במיזוג (`wards` → `department`, `staff` → `employee` ונרמול `role_title` לטבלת `role`), הגדרנו שני **מבטים (Views)** בסכמת `public` המדמים את המבנה הישן ומפנים מאחורי הקלעים אל הטבלאות המאוחדות החדשות:

```sql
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
```

---

### ח. מבטים (Views) ושאילתות אנליטיות

בקובץ `Views.sql` הגדרנו שני מבטי תאימות לאחור (עבור הרצת שאילתות שלב ב' ללא שינוי קוד) ושני מבטים אנליטיים חוצי-מערכות — אחד מנקודת המבט של **אגף בנק הדם** ואחד מנקודת המבט של **אגף משאבי אנוש (HR)** — לצד שתי שאילתות משמעותיות לכל מבט.

#### 1. מבט תפעולי לאגף בנק הדם: `v_blood_bank_dispense_summary`
* **תיאור:** מרכז תמונה מלאה של כל ניפוקי מנות הדם, תוך שילוב טבלאות בנק הדם (`dispense_log`, `blood_requests`, `blood_inventory`, `donor`) עם הישויות המאוחדות (`department`, `employee`) וטבלת התפקידים מאגף משאבי אנוש (`role`).
* **נתונים עיקריים:** מזהה ותאריך ניפוק, שם המחלקה המבקשת, שם המטופל ורמת הדחיפות, פרטי המנה והרכיב, קבוצת הדם (סוג + Rh), ושם איש הצוות ותפקידו.

##### שאילתה 1.1: ניפוקים דחופים (`Stat`) לפי מחלקה וקבוצת דם
מסננת רק ניפוקים ברמת דחיפות `Stat`, מקבצת לפי מחלקה וקבוצת דם, וממיינת בסדר יורד כדי לזהות עומסים וביקוש קריטי.

![תוצאת שאילתה 1.1](StageC/screenshots/view1_q1.png)

##### שאילתה 1.2: דירוג אנשי צוות ותפקידים לפי כמות ניפוקים
סופרת את כמות הניפוקים שאישר כל איש צוות ומציגה את 10 המובילים יחד עם הגדרת תפקידם (`role_name`).

![תוצאת שאילתה 1.2](StageC/screenshots/view1_q2.png)

---

#### 2. מבט ניהולי לאגף משאבי אנוש (HR): `v_hr_employee_overview`
* **תיאור:** מספק תמונת מצב מרוכזת של כוח האדם בבית החולים, באמצעות איחוד טבלת העובדים (`employee`) עם המחלקה (`department`), התפקיד ושכר הבסיס (`role`), ואגרגציות של משמרות (`employee_shift`), הכשרות (`employee_training`) ותלושי שכר (`payroll`).
* **נתונים עיקריים:** מזהה ושם העובד, סטטוס, מחלקה ובניין, תפקיד ושכר בסיס, סך משמרות ייחודיות, ממוצע ציוני הכשרה וסך שכר נטו מצטבר.

##### שאילתה 2.1: השוואת עומס והכשרות לפי מחלקה
מסכמת עבור כל מחלקה ובניין את כמות העובדים, סך המשמרות שבוצעו וממוצע ציוני ההכשרה — לזיהוי מחלקות עמוסות או כאלה הזקוקות לחיזוק מקצועי.

![תוצאת שאילתה 2.1](StageC/screenshots/view2_q1.png)

##### שאילתה 2.2: איתור עובדים מצטיינים
מסננת עובדים פעילים (`Active`) שביצעו לפחות 5 משמרות ושממוצע הציונים שלהם בהכשרות הוא 85 ומעלה, וממיינת לפי ממוצע הציונים וכמות המשמרות.

![תוצאת שאילתה 2.2](StageC/screenshots/view2_q2.png)