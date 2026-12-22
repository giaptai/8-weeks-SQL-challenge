-- Q10. What was the volume of orders for each day of the week?
SELECT
	TO_CHAR(order_time, 'DY') day_of_week1,
	TO_CHAR(order_time, 'dy') day_of_week2,
	TO_CHAR(order_time, 'Dy') day_of_week3,
    TO_CHAR(order_time, 'DAY') day_of_week4,
    TO_CHAR(order_time, 'day') day_of_week5,
    TO_CHAR(order_time, 'Day') day_of_week6,
    EXTRACT(DOW FROM order_time::TIMESTAMP) day_of_week7,
    COUNT(order_id)
FROM vw_clean_customer_orders
GROUP BY 
TO_CHAR(order_time, 'DY'),
TO_CHAR(order_time, 'dy'),
TO_CHAR(order_time, 'Dy'),
TO_CHAR(order_time, 'DAY'),
TO_CHAR(order_time, 'day'),
TO_CHAR(order_time, 'Day'),
EXTRACT(DOW FROM order_time::TIMESTAMP)
ORDER BY day_of_week1