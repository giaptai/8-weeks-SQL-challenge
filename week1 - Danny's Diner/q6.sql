-- Q6. Which item was purchased first by the customer after they became a member?
WITH cte_first_item_when_member AS (SELECT
	s.customer_id,
    me.product_id,
    me.product_name,
    s.order_date,
    ROW_NUMBER() OVER (PARTITION BY s.customer_id ORDER BY s.order_date) 
FROM sales s
LEFT JOIN menu me
	ON s.product_id = me.product_id
LEFT JOIN members AS m
	ON s.customer_id = m.customer_id
WHERE s.order_date >= m.join_date
ORDER BY s.customer_id, s.order_date)

SELECT
	*
FROM cte_first_item_when_member
WHERE row_number = 1