--Q5. Which item was the most popular for each customer?
WITH cte_popular AS (SELECT
	s.customer_id,
	m.product_name,
    COUNT(s.product_id) AS times,
    RANK() OVER (PARTITION BY s.customer_id ORDER BY COUNT(s.product_id) DESC) freq
FROM sales s
LEFT JOIN menu m
	ON s.product_id = m.product_id
GROUP BY s.customer_id, m.product_name
ORDER BY s.customer_id, times DESC)

SELECT
    customer_id,
    product_name, 
    times
FROM cte_popular
WHERE freq = 1
GROUP BY customer_id, product_name, times;