-- Q1. How many pizzas were ordered?
SELECT
	COUNT(pizza_id) AS total_ordered
FROM customer_orders;