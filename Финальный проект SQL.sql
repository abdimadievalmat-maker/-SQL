#Задание 1
SELECT ID_client
FROM (
    SELECT ID_client, COUNT(DISTINCT DATE_FORMAT(Date_new, '%Y-%m')) AS months_count
    FROM transactions
    WHERE Date_new >= '2015-06-01' AND Date_new < '2016-06-01'
    GROUP BY ID_client
) AS monthly_activity
WHERE months_count = 12;

#Задание 2
SELECT 
    t.ID_client,
    AVG(t.Sum_payment) AS avg_check,
    SUM(t.Sum_payment) AS total_sum,
    COUNT(t.Id_check) AS total_transactions,
    SUM(t.Sum_payment)/12 AS avg_monthly_sum
FROM transactions t
JOIN (
    SELECT ID_client
    FROM (
        SELECT ID_client, COUNT(DISTINCT DATE_FORMAT(Date_new, '%Y-%m')) AS months_count
        FROM transactions
        WHERE Date_new >= '2015-06-01' AND Date_new < '2016-06-01'
        GROUP BY ID_client
    ) AS monthly_activity
    WHERE months_count = 12
) AS continuous_clients
ON t.ID_client = continuous_clients.ID_client
WHERE t.Date_new >= '2015-06-01' AND t.Date_new < '2016-06-01'
GROUP BY t.ID_client;

SELECT 
    DATE_FORMAT(Date_new, '%Y-%m') AS month,
    AVG(Sum_payment) AS avg_check_per_month,
    COUNT(Id_check)/COUNT(DISTINCT ID_client) AS avg_operations_per_client,
    COUNT(DISTINCT ID_client) AS active_clients,
    SUM(Sum_payment) AS total_sum_month,
    COUNT(Id_check) AS total_operations_month,
    SUM(SUM_PAYMENT)/SUM(SUM(SUM_PAYMENT)) OVER () * 100 AS pct_sum_year,
    COUNT(Id_check)/SUM(COUNT(Id_check)) OVER () * 100 AS pct_operations_year
FROM transactions
WHERE Date_new >= '2015-06-01' AND Date_new < '2016-06-01'
GROUP BY month
ORDER BY month;

SELECT 
    DATE_FORMAT(t.Date_new, '%Y-%m') AS month,
    c.Gender,
    COUNT(DISTINCT t.ID_client) AS clients_count,
    SUM(t.Sum_payment) AS total_sum,
    SUM(t.Sum_payment)/SUM(SUM(t.Sum_payment)) OVER(PARTITION BY DATE_FORMAT(t.Date_new, '%Y-%m'))*100 AS pct_sum_in_month
FROM transactions t
LEFT JOIN customers c ON t.ID_client = c.ID_client
WHERE t.Date_new >= '2015-06-01' AND t.Date_new < '2016-06-01'
GROUP BY month, c.Gender
ORDER BY month, c.Gender;

#Задание 3

CREATE TABLE customer_age_group (
    Id_client INT PRIMARY KEY,
    Total_amount DECIMAL(10,2),
    Gender VARCHAR(10),
    Age INT,
    Count_city INT,
    Response_communcation VARCHAR(50),
    Communication_3month VARCHAR(50),
    Tenure INT,
    age_group VARCHAR(10)
);

INSERT INTO customer_age_group
SELECT 
    Id_client,
    Total_amount,
    Gender,
    Age,
    Count_city,
    Response_communcation,
    Communication_3month,
    Tenure,
    CASE 
        WHEN Age IS NULL THEN 'NA'
        ELSE CONCAT(FLOOR(Age/10)*10, '-', FLOOR(Age/10)*10 + 9)
    END AS age_group
FROM customers;

#Годовые показатели
SELECT 
    c.age_group,
    COUNT(DISTINCT t.ID_client) AS clients_count,
    SUM(t.Sum_payment) AS total_sum,
    COUNT(t.Id_check) AS total_transactions
FROM transactions t
LEFT JOIN customer_age_group c ON t.ID_client = c.ID_client
WHERE t.Date_new >= '2015-06-01' AND t.Date_new < '2016-06-01'
GROUP BY c.age_group
ORDER BY c.age_group;

#Поквартально
SELECT 
    CONCAT(YEAR(Date_new), '-Q', QUARTER(Date_new)) AS quarter,
    c.age_group,
    AVG(t.Sum_payment) AS avg_sum,
    COUNT(t.Id_check) AS avg_transactions
FROM transactions t
LEFT JOIN customer_age_group c ON t.ID_client = c.ID_client
WHERE t.Date_new >= '2015-06-01' AND t.Date_new < '2016-06-01'
GROUP BY quarter, c.age_group
ORDER BY quarter, c.age_group;

