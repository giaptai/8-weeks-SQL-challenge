SELECT
	s.customer_id,
    s.order_date,
    me.product_name,
    me.price,
    CASE
    	WHEN s.order_date >= m.join_date THEN 'Y'
        ELSE 'N'
    END AS member
FROM sales s
LEFT JOIN menu me
	ON s.product_id = me.product_id
LEFT JOIN members m
	ON s.customer_id = m.customer_id
ORDER BY s.customer_id, s.order_date, me.product_name