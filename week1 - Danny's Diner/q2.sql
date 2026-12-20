-- Q2. How many days has each customer visited the restaurant?
SELECT
	customer_id,
    COUNT(DISTINCT(order_date)) AS visited
FROM sales s
GROUP BY customer_id
ORDER BY visited;
