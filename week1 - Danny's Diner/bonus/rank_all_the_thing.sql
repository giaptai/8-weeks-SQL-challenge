WITH cte_rank AS (SELECT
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
)

SELECT
	*,
    CASE
    	WHEN member = 'N' THEN NULL
        ELSE DENSE_RANK() OVER (PARTITION BY customer_id, member ORDER BY order_date) 
    END AS ranking
FROM cte_rank