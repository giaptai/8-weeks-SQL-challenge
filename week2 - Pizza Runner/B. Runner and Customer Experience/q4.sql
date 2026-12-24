--Q4. What was the average distance travelled for each customer?
WITH cte_order_by_id AS (SELECT
	vw_cus.order_id,
	vw_cus.customer_id,
	vw_run.distance
FROM vw_clean_runner_orders vw_run
LEFT JOIN vw_clean_customer_orders vw_cus
	ON vw_run.order_id = vw_cus.order_id
WHERE vw_run.cancellation IS NULL
GROUP BY vw_cus.order_id, vw_cus.customer_id,vw_run.distance
)

SELECT
	customer_id,
	AVG(distance)
FROM cte_order_by_id
GROUP BY customer_id
ORDER BY customer_id;