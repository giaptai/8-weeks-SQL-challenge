-- If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?
SELECT
	s.customer_id,
    SUM(CASE
    		WHEN s.product_id = 1 AND me.product_name = 'sushi' THEN me.price * 20 ELSE me.price * 10
        END
    ) total_points
FROM sales s
LEFT JOIN menu me
	ON s.product_id = me.product_id
GROUP BY s.customer_id