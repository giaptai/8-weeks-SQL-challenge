-- Q7. For each customer, how many delivered pizzas had at least 1 change and how many had no changes?
SELECT
    vw_cus.customer_id,
    COUNT(*) FILTER (WHERE vw_cus.exclusions IS NULL AND vw_cus.extras IS NULL) no_change,
    COUNT(*) FILTER (WHERE vw_cus.exclusions IS NOT NULL OR vw_cus.extras IS NOT NULL) change
FROM vw_clean_customer_orders vw_cus
LEFT JOIN vw_clean_runner_orders vw_run
	ON vw_cus.order_id = vw_run.order_id
WHERE vw_run.cancellation IS NULL
GROUP BY vw_cus.customer_id
ORDER BY vw_cus.customer_id