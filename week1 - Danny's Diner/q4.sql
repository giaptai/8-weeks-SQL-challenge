--Q4. What is the most purchased item on the menu and how many times was it purchased by all customers?
SELECT
	m.product_name,
	COUNT(s.product_id) times
FROM menu m
LEFT JOIN sales s
	ON m.product_id = s.product_id
GROUP BY m.product_name
ORDER BY times DESC
FETCH FIRST 1 ROWS WITH TIES;