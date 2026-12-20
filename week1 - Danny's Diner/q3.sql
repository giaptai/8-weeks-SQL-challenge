-- Q3. What was the first item from the menu purchased by each customer?
WITH cte_rank AS (SELECT
	s.customer_id,
    s.order_date,
    s.product_id,
    m.product_name,
    RANK() OVER (PARTITION BY s.customer_id ORDER BY s.order_date) AS first_item 
FROM sales s
LEFT JOIN menu m
	ON s.product_id = m.product_id
    ORDER BY s.customer_id, s.order_date
    )

SELECT 
	customer_id,
    order_date,
    STRING_AGG(DISTINCT(product_name), ', ') AS products
FROM cte_rank
WHERE first_item = 1
GROUP BY customer_id, order_date;
