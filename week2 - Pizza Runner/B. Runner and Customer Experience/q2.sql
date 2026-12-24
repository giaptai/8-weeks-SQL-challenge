-- Q2. What was the average time in minutes it took for each runner to arrive at the Pizza Runner HQ to pickup the order?
WITH cte_pickup_time AS (SELECT DISTINCT
	vw_run.runner_id,
    vw_run.order_id,
    EXTRACT(EPOCH FROM (vw_run.pickup_time - vw_cus.order_time)) / 60.0 AS pickup_minutes
FROM vw_clean_runner_orders vw_run
LEFT JOIN vw_clean_customer_orders vw_cus
	ON vw_run.order_id = vw_cus.order_id
WHERE vw_run.cancellation IS NULL
)

SELECT 
	runner_id,
    ROUND(AVG(pickup_minutes), 2) avg_time
FROM cte_pickup_time
GROUP BY runner_id
ORDER BY runner_id