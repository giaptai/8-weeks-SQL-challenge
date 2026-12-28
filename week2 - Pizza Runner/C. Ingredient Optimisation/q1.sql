-- Q1. What are the standard ingredients for each pizza?
WITH cte_toppings AS (
SELECT
	pizza_id,
	UNNEST(STRING_TO_ARRAY(toppings, ',')) topp,
    STRING_TO_TABLE(toppings, ',')::INT topp_new
FROM pizza_recipes
)

SELECT
	pn.pizza_name,
    STRING_AGG(pt.topping_name, ', ') ingredients
FROM pizza_names pn
LEFT JOIN cte_toppings pr
	ON pn.pizza_id = pr.pizza_id
LEFT JOIN pizza_toppings pt
	ON pr.topp_new = pt.topping_id
GROUP BY pn.pizza_name;