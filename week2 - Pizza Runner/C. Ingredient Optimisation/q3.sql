-- Q3. What was the most common exclusion?
WITH cte_exclusions AS (
SELECT
	UNNEST(STRING_TO_ARRAY(exclusions,','))::INT exclusions,
    STRING_TO_TABLE(exclusions, ',')::INT exclusions_new
FROM vw_clean_customer_orders
WHERE exclusions IS NOT NULL AND exclusions <> '')
, cte_exclusions_count AS (
SELECT
	exclusions,
	DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) exclusion_rank
FROM cte_exclusions
GROUP BY exclusions)

SELECT
	cte_exc.exclusions,
    pt.topping_name
FROM cte_exclusions_count cte_exc
INNER JOIN pizza_toppings pt
	ON pt.topping_id = cte_exc.exclusions
WHERE cte_exc.exclusion_rank = 1