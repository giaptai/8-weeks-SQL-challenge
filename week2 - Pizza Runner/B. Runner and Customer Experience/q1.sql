--Q1. How many runners signed up for each 1 week period? (i.e. week starts 2021-01-01)
WITH cte_one_week AS (SELECT 
	runner_id,
    registration_date,
    (registration_date - DATE('2021-01-01')) / 7 AS one_week
FROM runners)

SELECT 
	one_week,
    COUNT(*) runner_signed_up
FROM cte_one_week
GROUP BY one_week;