-- Q2. What was the most commonly added extra?
WITH cte_extras AS (
SELECT
	UNNEST(STRING_TO_ARRAY(extras,','))::INT extras,
    STRING_TO_TABLE(extras, ',')::INT extras_new
FROM vw_clean_customer_orders
WHERE extras IS NOT NULL AND extras <> '')
, cte_extras_count AS (
SELECT
	extras,
	COUNT(*) added_count
FROM cte_extras
GROUP BY extras)

SELECT
	pt.topping_id,
    pt.topping_name,
    cte_ec.added_count
FROM cte_extras_count cte_ec
INNER JOIN pizza_toppings pt
	ON cte_ec.extras = pt.topping_id
GROUP BY pt.topping_id, pt.topping_name, cte_ec.added_count
HAVING cte_ec.added_count = (SELECT MAX(added_count) FROM cte_extras_count);


-- SOLUTION 2
WITH cte_extras AS (
SELECT
	UNNEST(STRING_TO_ARRAY(extras,','))::INT extras,
    STRING_TO_TABLE(extras, ',')::INT extras_new
FROM vw_clean_customer_orders
WHERE extras IS NOT NULL AND extras <> '')
, cte_extras_count AS (
SELECT
	extras,
	DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) extra_rank
FROM cte_extras
GROUP BY extras)

SELECT
	cte_ec.extras,
	cte_ec.extra_rank,
    pt.topping_name
FROM cte_extras_count cte_ec
INNER JOIN pizza_toppings pt
	ON pt.topping_id = cte_ec.extras
WHERE extra_rank = 1;