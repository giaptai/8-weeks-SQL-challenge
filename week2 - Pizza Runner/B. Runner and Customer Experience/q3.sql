-- Q3. Is there any relationship between the number of pizzas and how long the order takes to prepare?
WITH cte_prep_pizza AS (SELECT 
	vw_run.order_id,
    COUNT(vw_cus.pizza_id) pizza_count,
    EXTRACT(EPOCH FROM (vw_run.pickup_time - vw_cus.order_time)) / 60 AS prep_time
FROM vw_clean_runner_orders vw_run
LEFT JOIN vw_clean_customer_orders vw_cus
	ON vw_run.order_id = vw_cus.order_id
WHERE vw_run.cancellation IS NULL
GROUP BY vw_run.order_id, vw_run.pickup_time, vw_cus.order_time 
ORDER BY vw_run.order_id)

SELECT
	pizza_count,
    ROUND(AVG(prep_time), 2) avg_prep_time 
FROM cte_prep_pizza
GROUP BY pizza_count
ORDER BY pizza_count;