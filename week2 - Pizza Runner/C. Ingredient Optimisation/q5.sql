-- Generate an alphabetically ordered comma separated ingredient list for each pizza order from the customer_orders table and add a 2x in front of any relevant ingredients
-- For example: "Meat Lovers: 2xBacon, Beef, ... , Salami"

WITH cte_orders AS (
    SELECT
        ROW_NUMBER() OVER() record_id,
        *
    FROM vw_clean_customer_orders
)
, cte_pizza_topp AS (
    SELECT
        pizza_id,
        TRIM(UNNEST(STRING_TO_ARRAY(toppings, ','))) AS topp,
        STRING_TO_TABLE(toppings, ',') AS topp_table
    FROM pizza_recipes
  )
, cte_base_ingr AS (
    SELECT
        cte_ord.*,
        cte_pt.topp
    FROM cte_orders cte_ord
    LEFT JOIN cte_pizza_topp cte_pt
        ON cte_ord.pizza_id = cte_pt.pizza_id
)

, cte_exc AS (
    SELECT
        *
    FROM cte_base_ingr
    EXCEPT
    SELECT  
        cte_ord.*,
    TRIM(STRING_TO_TABLE(cte_ord.exclusions, ','))
    FROM cte_orders cte_ord
    WHERE cte_ord.exclusions IS NOT NULL
)
, cte_ext AS (
    SELECT
        record_id,
        order_id,
        pizza_id,
        topp,
        exclusions,
        extras
    FROM cte_exc
    UNION ALL
    SELECT
        record_id,
        order_id,
        pizza_id,
        TRIM(STRING_TO_TABLE(extras, ',')),
        exclusions,
        extras
    FROM cte_orders
    WHERE extras IS NOT NULL
)
, cte_label_ingr AS (
    SELECT 
        cte_ext.record_id,
        cte_ext.order_id,
        cte_ext.pizza_id,
        CASE
            WHEN COUNT(*) < 2 THEN pt.topping_name ELSE COUNT(*) || 'x' || pt.topping_name
        END topp_name
    FROM cte_ext
    LEFT JOIN pizza_toppings pt
	    ON cte_ext.topp::INT = pt.topping_id
    GROUP BY cte_ext.record_id, cte_ext.order_id, cte_ext.pizza_id, pt.topping_name
)
SELECT
	cte_li.order_id,
    CONCAT_WS(
      ': ',
    CASE
      WHEN cte_li.pizza_id = 1 THEN 'Meat Lovers' ELSE 'Vegetarian'
    END,
	STRING_AGG(cte_li.topp_name, ', ' ORDER BY REGEXP_REPLACE(cte_li.topp_name, '^[0-9]+x', ''))) ingrt_list
FROM cte_label_ingr cte_li
LEFT JOIN pizza_names pn
	ON cte_li.pizza_id = pn.pizza_id
GROUP BY cte_li.record_id, cte_li.order_id, cte_li.pizza_id
ORDER BY cte_li.record_id;