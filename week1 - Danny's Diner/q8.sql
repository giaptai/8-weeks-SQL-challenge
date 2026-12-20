-- Q8. What is the total items and amount spent for each member before they became a member?
WITH cte_purchased_not_joined AS (SELECT
	s.customer_id,
    me.product_name,
    me.price
FROM sales s
LEFT JOIN menu me
	ON s.product_id = me.product_id
LEFT JOIN members m
	ON s.customer_id = m.customer_id
WHERE s.order_date < m.join_date
)

SELECT
	customer_id,
    COUNT(product_name) total_items,
    SUM(price) total_amount
FROM cte_purchased_not_joined
GROUP BY customer_id
ORDER BY customer_id