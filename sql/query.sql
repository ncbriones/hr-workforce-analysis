-- SQL Queries Used in Exploratory Data Analysis

-- Total Employees
SELECT COUNT(DISTINCT employee_id) AS total_employees
FROM `my-first-cloud-project-512602.hr.employee_clean`;


-- Active Headcount
SELECT SUM(CASE WHEN status = 'Active' THEN 1 ELSE 0 END) AS active_headcount
FROM `my-first-cloud-project-512602.hr.employee_clean`;


-- Resignation Rate (%)
SELECT ROUND(SUM(CASE WHEN status = 'Resigned' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS resignation_rate_pct
FROM `my-first-cloud-project-512602.hr.employee_clean`;


-- Turnover Rate (%)
SELECT ROUND(SUM(CASE WHEN status <> 'Active' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS turnover_rate_pct
FROM `my-first-cloud-project-512602.hr.employee_clean`;


-- Employee Headcount By Status
SELECT status, COUNT(DISTINCT employee_id) AS employee_count
FROM `my-first-cloud-project-512602.hr.employee_clean`
GROUP BY status
ORDER BY employee_count DESC;


-- Resignation Rate By Department
SELECT department, ROUND(SUM(CASE WHEN status = 'Resigned' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS resignation_rate_pct
FROM `my-first-cloud-project-512602.hr.employee_clean`
GROUP BY department
ORDER BY resignation_rate_pct DESC;


-- Active Headcount By Country
SELECT country, SUM(CASE WHEN status = 'Active' THEN 1 ELSE 0 END) AS active_headcount
FROM `my-first-cloud-project-512602.hr.employee_clean`
GROUP BY country
ORDER BY active_headcount DESC;


-- Resignation Rate By Work Setup
SELECT work_mode, ROUND(SUM(CASE WHEN status = 'Resigned' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS resignation_rate_pct
FROM `my-first-cloud-project-512602.hr.employee_clean`
GROUP BY work_mode
ORDER BY resignation_rate_pct DESC;


-- Active Annual Payroll (INR)
SELECT SUM(CASE WHEN status = 'Active' THEN annual_salary_inr ELSE 0 END) AS active_annual_payroll_inr
FROM `my-first-cloud-project-512602.hr.employee_clean`;


-- Median Annual Salary (INR)
SELECT DISTINCT PERCENTILE_CONT(annual_salary_inr, 0.5) OVER() AS median_annual_salary_inr
FROM `my-first-cloud-project-512602.hr.employee_clean`
WHERE status = 'Active';


-- Remote vs. On-Site Pay Gap (%)
WITH work_setup_medians AS (
  SELECT DISTINCT
    MAX(CASE WHEN work_mode = 'Remote' THEN median_salary END) AS remote_median,
    MAX(CASE WHEN work_mode = 'On-site' THEN median_salary END) AS onsite_median
  FROM (
    SELECT DISTINCT
      work_mode,
      PERCENTILE_CONT(annual_salary_inr, 0.5) OVER(PARTITION BY work_mode) AS median_salary
    FROM `my-first-cloud-project-512602.hr.employee_clean`
    WHERE status = 'Active'
  )
)
SELECT ROUND((remote_median - onsite_median) * 100.0 / onsite_median, 2) AS remote_vs_onsite_pay_gap_pct
FROM work_setup_medians;


-- Median Annual Salary By Performance Rating
SELECT DISTINCT performance_rating, PERCENTILE_CONT(annual_salary_inr, 0.5) OVER(PARTITION BY performance_rating) AS median_annual_salary_inr
FROM `my-first-cloud-project-512602.hr.employee_clean`
WHERE status = 'Active'
ORDER BY performance_rating;


-- Median Annual Salary By Experience Years
SELECT DISTINCT experience_years, PERCENTILE_CONT(annual_salary_inr, 0.5) OVER(PARTITION BY experience_years) AS median_annual_salary_inr
FROM `my-first-cloud-project-512602.hr.employee_clean`
WHERE status = 'Active'
ORDER BY experience_years;


-- Median Annual Salary By Country
SELECT DISTINCT country, PERCENTILE_CONT(annual_salary_inr, 0.5) OVER(PARTITION BY country) AS median_annual_salary_inr
FROM `my-first-cloud-project-512602.hr.employee_clean`
WHERE status = 'Active'
ORDER BY median_annual_salary_inr DESC;