-- Q1. Placement rate by department (LEFT JOIN, aggregation)
SELECT d.dept_name,
       COUNT(DISTINCT s.student_id) AS students,
       COUNT(DISTINCT o.student_id) AS placed,
       ROUND(100.0 * COUNT(DISTINCT o.student_id) / COUNT(DISTINCT s.student_id), 1) AS placement_pct
FROM departments d
JOIN students s ON s.dept_id = d.dept_id
LEFT JOIN v_offers o ON o.student_id = s.student_id
GROUP BY d.dept_name
ORDER BY placement_pct DESC;

-- Q2. Highest package holders in each department (CTE, window function)
WITH best AS (
  SELECT student_id, name, dept_name, MAX(ctc_lpa) AS best_ctc
  FROM v_offers GROUP BY student_id, name, dept_name
), ranked AS (
  SELECT *, DENSE_RANK() OVER (PARTITION BY dept_name ORDER BY best_ctc DESC) AS rnk FROM best
)
SELECT dept_name, COUNT(*) AS students_at_top, best_ctc
FROM ranked WHERE rnk = 1 GROUP BY dept_name, best_ctc;

-- Q3. Hiring funnel per company (conditional aggregation)
SELECT c.company_name,
       COUNT(*) AS applied,
       SUM(a.status IN ('Shortlisted','Interviewed','Selected')) AS in_or_past_shortlist,
       SUM(a.status = 'Selected') AS selected,
       ROUND(100.0 * SUM(a.status = 'Selected') / COUNT(*), 1) AS selection_pct
FROM applications a
JOIN drives dr ON dr.drive_id = a.drive_id
JOIN companies c ON c.company_id = dr.company_id
GROUP BY c.company_name
ORDER BY selection_pct DESC;

-- Q4. Students with 7.5+ CGPA and no offer (NOT EXISTS)
SELECT s.name, s.cgpa
FROM students s
WHERE s.cgpa >= 7.5
  AND NOT EXISTS (SELECT 1 FROM v_offers o WHERE o.student_id = s.student_id)
ORDER BY s.cgpa DESC
LIMIT 10;

-- Q5. Running total of offers by month (CTE, running SUM)
WITH monthly AS (
  SELECT substr(drive_date, 1, 7) AS month, COUNT(*) AS offers
  FROM v_offers GROUP BY month
)
SELECT month, offers, SUM(offers) OVER (ORDER BY month) AS total_offers
FROM monthly;

-- Q6. Placement rate by CGPA band (CASE)
SELECT CASE WHEN cgpa >= 8.5 THEN '8.5+'
            WHEN cgpa >= 7.5 THEN '7.5-8.49'
            WHEN cgpa >= 6.5 THEN '6.5-7.49'
            ELSE 'Below 6.5' END AS cgpa_band,
       COUNT(*) AS students,
       ROUND(100.0 * AVG(EXISTS (SELECT 1 FROM v_offers o WHERE o.student_id = s.student_id)), 1) AS placement_pct
FROM students s
GROUP BY cgpa_band
ORDER BY MIN(cgpa) DESC;
