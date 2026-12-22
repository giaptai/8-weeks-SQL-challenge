-- Q6. What was the maximum number of pizzas delivered in a single order?

WITH cte_count_pizza_ordered AS (SELECT
	vw_cus.order_id,
    COUNT(vw_cus.pizza_id) total_pizzas
FROM vw_clean_customer_orders vw_cus
LEFT JOIN vw_clean_runner_orders vw_run
	ON vw_cus.order_id = vw_run.order_id
WHERE vw_run.cancellation IS NULL
GROUP BY vw_cus.order_id
)

SELECT
	MAX(total_pizzas)
FROM cte_count_pizza_ordered;