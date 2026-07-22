USE hr_analytics;
-- Query 1: Attrition rate by department
SELECT Department, 
  COUNT(*) AS total_employees,
  SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS left_company,
  ROUND(SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
FROM `wa_fn-usec_-hr-employee-attrition`
GROUP BY Department
ORDER BY attrition_rate_pct DESC;
-- Query 2: Average monthly income by job role, ranked
SELECT JobRole, ROUND(AVG(MonthlyIncome), 2) AS avg_income,
  RANK() OVER (ORDER BY AVG(MonthlyIncome) DESC) AS income_rank
FROM `wa_fn-usec_-hr-employee-attrition`
GROUP BY JobRole;
-- Query 3: Employees with low job satisfaction who left
SELECT JobRole, JobSatisfaction, YearsAtCompany, MonthlyIncome
FROM `wa_fn-usec_-hr-employee-attrition`
WHERE Attrition = 'Yes' AND JobSatisfaction <= 2
ORDER BY YearsAtCompany DESC;
-- Query 4: Departments with above-average attrition
SELECT Department, COUNT(*) AS employees,
  SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS attritions
FROM `wa_fn-usec_-hr-employee-attrition`
GROUP BY Department
HAVING SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) > (
  SELECT AVG(dept_attrition) FROM (
    SELECT COUNT(*) AS dept_attrition FROM `wa_fn-usec_-hr-employee-attrition`
    WHERE Attrition = 'Yes' GROUP BY Department
  ) AS sub
);