-- Q2. How many unique customer orders were made?
SELECT
	COUNT(DISTINCT order_id) AS orders
FROM customer_orders 