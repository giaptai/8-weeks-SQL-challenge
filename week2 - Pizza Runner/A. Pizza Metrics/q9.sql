-- Q9. What was the total volume of pizzas ordered for each hour of the day?
SELECT
    EXTRACT('HOUR' FROM order_time) hour_of_day,
    COUNT(pizza_id)
FROM vw_clean_customer_orders
GROUP BY EXTRACT('HOUR' FROM order_time)
ORDER BY hour_of_day