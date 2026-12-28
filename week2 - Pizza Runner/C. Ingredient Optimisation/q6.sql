--Q6. What is the total quantity of each ingredient used in all delivered pizzas sorted by most frequent first?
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
, cte_ingr_common AS (
    SELECT
        cte_ext.record_id,
        cte_ext.order_id,
        cte_ext.pizza_id,
        cte_ext.topp
    FROM cte_ext
    INNER JOIN vw_clean_runner_orders vw_ro
        ON cte_ext.order_id = vw_ro.order_id
    WHERE vw_ro.cancellation IS NULL
    ORDER BY record_id
)

SELECT
	pt.topping_name,
    COUNT(*)
FROM cte_ingr_common
LEFT JOIN pizza_toppings pt
	ON cte_ingr_common.topp::INT = pt.topping_id
GROUP BY pt.topping_name
ORDER BY COUNT(*) DESC;