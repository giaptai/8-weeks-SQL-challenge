-- Q8. How many pizzas were delivered that had both exclusions and extras
SELECT
    COUNT(*) FILTER (WHERE vw_cus.exclusions IS NOT NULL AND vw_cus.extras IS NOT NULL) change
FROM vw_clean_customer_orders vw_cus
LEFT JOIN vw_clean_runner_orders vw_run
	ON vw_cus.order_id = vw_run.order_id
WHERE vw_run.cancellation IS NULL
