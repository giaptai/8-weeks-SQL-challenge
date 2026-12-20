--Q.10 In the first week after a customer joins the program (including their join date) they earn 2x points on all items, not just sushi - how many points do customer A and B have at the end of January?
SELECT
	s.customer_id,
    SUM(CASE
    	WHEN s.order_date < m.join_date + 7 THEN me.price * 20
        WHEN me.product_name = 'sushi' THEN me.price * 20
        ELSE me.price * 10
    END) total_points
FROM sales s
LEFT JOIN menu me
	ON s.product_id = me.product_id
LEFT JOIN members m
	ON s.customer_id = m.customer_id
WHERE s.order_date >= m.join_date 
	AND s.order_date < DATE_TRUNC('YEAR', join_date) + INTERVAL '1 MONTH'
GROUP BY s.customer_id
ORDER BY s.customer_id