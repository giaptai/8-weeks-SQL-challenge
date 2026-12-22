-- Q4. How many of each type of pizza was delivered?
SELECT
	vw_cus.pizza_id,
	COUNT(vw_cus.*)
FROM vw_clean_customer_orders vw_cus
LEFT JOIN vw_clean_runner_orders vw_run
	ON vw_cus.order_id = vw_run.order_id
WHERE vw_run.cancellation IS NULL
GROUP BY vw_cus.pizza_id
