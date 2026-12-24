--Q7. What is the successful delivery percentage for each runner?
WITH cte_delivered AS (SELECT
	runner_id,
    COUNT(order_id) total_orders,
    SUM(CASE
    	WHEN cancellation IS NULL THEN 1 ELSE 0
    END) delivered1,
    COUNT(*) FILTER (WHERE cancellation IS NULL) delivered2
FROM vw_clean_runner_orders
GROUP BY runner_id)

SELECT
	runner_id,
    delivered1 / total_orders::FLOAT * 100 rate_succ1,
    delivered2 / total_orders::FLOAT * 100 rate_succ2
FROM cte_delivered