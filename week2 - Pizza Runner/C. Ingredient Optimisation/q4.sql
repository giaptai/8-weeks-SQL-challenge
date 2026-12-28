-- Generate an order item for each record in the customers_orders table in the format of one of the following:
-- Meat Lovers
-- Meat Lovers - Exclude Beef
-- Meat Lovers - Extra Bacon
-- Meat Lovers - Exclude Cheese, Bacon - Extra Mushroom, Peppers

WITH cte_orders AS (
SELECT
	ROW_NUMBER() OVER() record_id,
	*
FROM vw_clean_customer_orders
)
, cte_order_name AS ( SELECT
	record_id,
	order_id,
	CASE
    	WHEN pizza_id = 1 THEN 'Meat lovers' ELSE
        'Vegetarian'
    END AS name_pizza,
    pizza_id,
    exc.exclusion_item::INT AS exclusions,
    etr.extra_item::INT extras
FROM cte_orders
LEFT JOIN LATERAL UNNEST(STRING_TO_ARRAY(cte_orders.exclusions, ','))  AS exc(exclusion_item) ON TRUE
LEFT JOIN LATERAL STRING_TO_TABLE(cte_orders.extras, ', ') AS etr(extra_item) ON TRUE)

SELECT
	cte_on.order_id,
    CONCAT_WS(
      ' - ',
      cte_on.name_pizza,
      'Exclude ' || STRING_AGG(DISTINCT pt_exc.topping_name, ', '),
      'Extra ' || STRING_AGG(DISTINCT pt_etr.topping_name, ', ')
    ) order_item
FROM cte_order_name cte_on
LEFT JOIN pizza_toppings pt_exc
	ON cte_on.exclusions = pt_exc.topping_id
LEFT JOIN pizza_toppings pt_etr
	ON cte_on.extras = pt_etr.topping_id
GROUP BY cte_on.order_id, cte_on.record_id, cte_on.name_pizza
ORDER BY cte_on.order_id