--Q7. Which item was purchased just before the customer became a member?
WITH cte_last_purchased AS (SELECT
	s.customer_id,
    me.product_id,
    me.product_name,
    s.order_date,
    DENSE_RANK() OVER (PARTITION BY s.customer_id ORDER BY s.order_date DESC) ord
FROM sales s
LEFT JOIN menu me
	ON s.product_id = me.product_id
LEFT JOIN members m
	ON s.customer_id = m.customer_id
WHERE s.order_date < m.join_date
ORDER BY s.customer_id
)

SELECT * 
FROM cte_last_purchased
WHERE ord = 1
