create database employee_attrition;
use employee_attrition;
SELECT * FROM `hr-employee-attrition`;
alter table `hr-employee-attrition`rename to hr_employee_attrition;
select * from hr_employee_attrition;


-- 1.	Display the first 10 rows from the table. 
SELECT * FROM hr_employee_attrition LIMIT 10;

-- 2.	Find the total number of employees in the company. 
SELECT COUNT(*) AS total_employees FROM hr_employee_attrition;

-- 3.	List all unique departments. 
SELECT DISTINCT Department FROM hr_employee_attrition;

-- 4.	Show how many employees have left the company and how many are still working. 
SELECT 
    Attrition,
    COUNT(*) AS Employee_Count
FROM hr_employee_attrition
GROUP BY Attrition;

-- 5.	Retrieve the list of employees who work overtime.
 SELECT *
FROM hr_employee_attrition
WHERE OverTime = 'Yes';

-- 6.	Find the average monthly income of all employees. 
SELECT 
    AVG(MonthlyIncome) AS Avg_Monthly_Income
FROM hr_employee_attrition;

-- 7.	Identify employees whose number of companies worked is missing (NULL). 

SELECT *
FROM hr_employee_attrition
WHERE NumCompaniesWorked = 0;

-- 8.	Find the employee(s) with the maximum monthly income. 
SELECT *
FROM hr_employee_attrition
WHERE MonthlyIncome = (
    SELECT MAX(MonthlyIncome)
    FROM hr_employee_attrition
);


-- 9.	Count the number of employees by gender. 
SELECT 
    Gender,
    COUNT(*) AS Employee_Count
FROM hr_employee_attrition
GROUP BY Gender;

-- 10.	List all employees who have just joined (YearsAtCompany = 0). 
SELECT *
FROM hr_employee_attrition
WHERE YearsAtCompany = 0;



-- 11.	Calculate the attrition rate (%) by department.
SELECT 
    Department,
    COUNT(CASE WHEN Attrition = 'Yes' THEN 1 END) * 100.0 / COUNT(*) AS Attrition_Rate_Percentage
FROM hr_employee_attrition
GROUP BY Department;


SELECT 
    Department,
    ROUND(
        COUNT(CASE WHEN Attrition = 'Yes' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS Attrition_Rate_Percentage
FROM hr_employee_attrition
GROUP BY Department;


-- 12.	List the top 10 employees with the highest total working years. 
SELECT *
FROM hr_employee_attrition
ORDER BY TotalWorkingYears DESC
LIMIT 10;

-- 13.	Group employees into tenure categories (<1yr, 1–3yr, 4–6yr, 7+yr) and count employees in each.  
SELECT 
    CASE 
        WHEN YearsAtCompany < 1 THEN '<1 yr'
        WHEN YearsAtCompany BETWEEN 1 AND 3 THEN '1-3 yrs'
        WHEN YearsAtCompany BETWEEN 4 AND 6 THEN '4-6 yrs'
        ELSE '7+ yrs'
    END AS Tenure_Category,
    COUNT(*) AS Employee_Count
FROM hr_employee_attrition
GROUP BY CASE 
        WHEN YearsAtCompany < 1 THEN '<1 yr'
        WHEN YearsAtCompany BETWEEN 1 AND 3 THEN '1-3 yrs'
        WHEN YearsAtCompany BETWEEN 4 AND 6 THEN '4-6 yrs'
        ELSE '7+ yrs'
    END
ORDER BY Employee_Count DESC;



-- 14.	Find the average monthly income by job level and attrition status. 
SELECT 
    JobLevel,
    Attrition,
    AVG(MonthlyIncome) AS Avg_Monthly_Income
FROM hr_employee_attrition
GROUP BY JobLevel, Attrition
ORDER BY JobLevel, Attrition;

SELECT 
    JobLevel,
    Attrition,
    ROUND(AVG(MonthlyIncome), 2) AS Avg_Monthly_Income
FROM hr_employee_attrition
GROUP BY JobLevel, Attrition
ORDER BY JobLevel, Attrition;

-- 15.	Identify the top 5 job roles with the highest number of employees who left. 
SELECT 
    JobRole,
    COUNT(*) AS Employees_Left
FROM hr_employee_attrition
WHERE Attrition = 'Yes'
GROUP BY JobRole
ORDER BY Employees_Left DESC
LIMIT 5;

-- 16.	List employees who left the company within their first year. 
SELECT *
FROM hr_employee_attrition
WHERE Attrition = 'Yes'
  AND YearsAtCompany < 1;
  
 --  17.	Determine the median monthly income of all employees. 
 SELECT AVG(MonthlyIncome) AS Median_Monthly_Income
FROM (
    SELECT 
        MonthlyIncome,
        ROW_NUMBER() OVER (ORDER BY MonthlyIncome) AS rn,
        COUNT(*) OVER () AS total_count
    FROM hr_employee_attrition
) t
WHERE rn IN (FLOOR((total_count + 1) / 2), FLOOR((total_count + 2) / 2));


-- 18.	Calculate each employee’s approximate new monthly compensation after applying their salary hike percentage. 
SELECT 
    EmployeeNumber,
    MonthlyIncome,
    PercentSalaryHike,
    ROUND(MonthlyIncome + (MonthlyIncome * PercentSalaryHike / 100.0), 2) 
        AS New_Monthly_Compensation
FROM hr_employee_attrition;

-- 19.	Count employees grouped by overtime status and attrition. 
SELECT 
    OverTime,
    Attrition,
    COUNT(*) AS Employee_Count
FROM hr_employee_attrition
GROUP BY OverTime, Attrition
ORDER BY OverTime, Attrition;


-- 20.	Display the top 10 employees who attended the most training sessions last year. 
SELECT *
FROM hr_employee_attrition
ORDER BY TrainingTimesLastYear DESC
LIMIT 10;

-- 21.	Rank employees by total working years (most experienced = rank 1). 
SELECT 
    EmployeeNumber,
    JobRole,
    Department,
    TotalWorkingYears,
    RANK() OVER (ORDER BY TotalWorkingYears DESC) AS Experience_Rank
FROM hr_employee_attrition;


SELECT 
    EmployeeNumber,
    JobRole,
    Department,
    TotalWorkingYears,
    DENSE_RANK() OVER (ORDER BY TotalWorkingYears DESC) AS Experience_Rank
FROM hr_employee_attrition;



-- 22.	For each department, find employees whose monthly income is in the top 25% of that department. 
SELECT *
FROM (
    SELECT 
        EmployeeNumber,
        JobRole,
        Department,
        MonthlyIncome,
        NTILE(4) OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) AS Salary_Quartile
    FROM hr_employee_attrition
) t
WHERE Salary_Quartile = 1;


-- 23.	Divide employees into 10 income deciles and find attrition rate for each decile. 
SELECT 
    Income_Decile,
    COUNT(*) AS Total_Employees,
    COUNT(CASE WHEN Attrition = 'Yes' THEN 1 END) AS Employees_Left,
    COUNT(CASE WHEN Attrition = 'Yes' THEN 1 END) * 100.0 / COUNT(*) 
        AS Attrition_Rate_Percentage
FROM (
    SELECT 
        Attrition,
        NTILE(10) OVER (ORDER BY MonthlyIncome) AS Income_Decile
    FROM hr_employee_attrition
) t
GROUP BY Income_Decile
ORDER BY Income_Decile;


-- 24.	Create a simple risk score based on tenure, performance, overtime, and work-life balance — and list the top 50 high-risk employees. 
SELECT *
FROM (
    SELECT 
        EmployeeNumber,
        JobRole,
        Department,
        YearsAtCompany,
        PerformanceRating,
        OverTime,
        WorkLifeBalance,

        -- Risk Score Calculation
        (
            CASE 
                WHEN YearsAtCompany < 2 THEN 3
                WHEN YearsAtCompany BETWEEN 2 AND 5 THEN 2
                ELSE 1
            END
            +
            CASE 
                WHEN PerformanceRating <= 2 THEN 3
                WHEN PerformanceRating = 3 THEN 2
                ELSE 1
            END
            +
            CASE 
                WHEN OverTime = 'Yes' THEN 3
                ELSE 1
            END
            +
            CASE 
                WHEN WorkLifeBalance <= 2 THEN 3
                WHEN WorkLifeBalance = 3 THEN 2
                ELSE 1
            END
        ) AS Risk_Score

    FROM hr_employee_attrition
) t
ORDER BY Risk_Score DESC
LIMIT 50;


-- 25.	Create a summary view showing, for each department and job level: total employees, number of leavers, attrition rate, and average monthly income. 
SELECT 
    Department,
    JobLevel,
    COUNT(*) AS Total_Employees,
    COUNT(CASE WHEN Attrition = 'Yes' THEN 1 END) AS Number_of_Leavers,
    COUNT(CASE WHEN Attrition = 'Yes' THEN 1 END) * 100.0 / COUNT(*) 
        AS Attrition_Rate_Percentage,
    AVG(MonthlyIncome) AS Avg_Monthly_Income
FROM hr_employee_attrition
GROUP BY Department, JobLevel
ORDER BY Department, JobLevel;