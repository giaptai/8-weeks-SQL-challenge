-- Case Study #2 - Pizza Runner

-- A. Pizza Metrics

-- Data cleaning and standardization

--USing CTE
WITH cleaned_customer_orders AS (
    SELECT
        order_id,
        customer_id,
        pizza_id,
        CASE
            WHEN exclusions = 'null' OR exclusions = '' THEN NULL
            ELSE exclusions
        END AS exclusions,
        CASE
            WHEN extras = 'null' OR extras = '' THEN NULL
            ELSE extras
        END AS extras,
        order_time
    FROM customer_orders
),
cleaned_runner_orders AS (
    SELECT
        order_id,
        runner_id,
        CASE
            WHEN pickup_time = 'null' THEN NULL
            ELSE pickup_time
        END AS pickup_time,
        CAST(NULLIF(REPLACE(distance, 'km', ''),'null') AS DECIMAL(3,1)) AS distance,
        CAST(NULLIF(REGEXP_REPLACE(duration, '(minutes?|mins?)', ''), 'null') AS INT) AS duration,
        CASE
            WHEN cancellation = '' OR cancellation = 'null' THEN NULL
            ELSE cancellation
        END AS cancellation
    FROM runner_orders
)

-- using VIEW
CREATE VIEW vw_cleaned_customer_orders AS (
     SELECT
        order_id,
        customer_id,
        pizza_id,
        CASE
            WHEN exclusions = 'null' OR exclusions = '' THEN NULL
            ELSE exclusions
        END AS exclusions,
        CASE
            WHEN extras = 'null' OR extras = '' THEN NULL
            ELSE extras
        END AS extras,
        order_time
    FROM customer_orders
);

CREATE VIEW vw_cleaned_runner_orders AS (
     SELECT
        order_id,
        runner_id,
        CASE
            WHEN pickup_time = 'null' THEN NULL
            ELSE pickup_time
        END AS pickup_time,
        CAST(NULLIF(REPLACE(distance, 'km', ''),'null') AS DECIMAL(3,1)) AS distance,
        CAST(NULLIF(REGEXP_REPLACE(duration, '(minutes?|mins?)', ''), 'null') AS INT) AS duration,
        CASE
            WHEN cancellation = '' OR cancellation = 'null' THEN NULL
            ELSE cancellation
        END AS cancellation
    FROM runner_orders
);

-- 1. How many pizzas were ordered?
SELECT COUNT(*) FROM vw_cleaned_customer_orders;

-- 2. How many unique customer orders were made?
SELECT COUNT(DISTINCT order_id) FROM vw_cleaned_customer_orders;

-- 3. How many successful orders were delivered by each runner?
SELECT
    runner_id,
    COUNT(*) AS total_succ
FROM vw_cleaned_runner_orders
WHERE cancellation IS NULL
GROUP BY runner_id;

-- 4. How many of each type of pizza was delivered?
SELECT 
	pn.pizza_name,
    COUNT(vw_co.pizza_id)
FROM vw_cleaned_customer_orders AS vw_co
INNER JOIN vw_cleaned_runner_orders AS vw_ro
	ON vw_ro.order_id = vw_co.order_id
INNER JOIN pizza_names AS pn
	ON pn.pizza_id = vw_co.pizza_id
WHERE vw_ro.cancellation  IS NULL
GROUP BY pn.pizza_name;

-- 5. How many Vegetarian and Meatlovers were ordered by each customer?
-- sol 1
SELECT
	customer_id,
    SUM(CASE WHEN pizza_id = 1 THEN 1 ELSE 0 END) AS meat,
    SUM(CASE WHEN pizza_id = 2 THEN 1 ELSE 0 END) AS vegetable
FROM vw_cleaned_customer_orders
GROUP BY customer_id;

-- sol 2
SELECT
    customer_id,
    COUNT(*) FILTER (WHERE pizza_id = 1) AS meat,
    COUNT(*) FILTER (WHERE pizza_id = 2) AS vegetable
FROM vw_cleaned_customer_orders
GROUP BY customer_id;

-- sol 3
SELECT
	customer_id,
    COUNT(CASE WHEN pizza_id = 1 THEN 1 ELSE NULL END) AS meat,
    COUNT(CASE WHEN pizza_id = 2 THEN 1 ELSE NULL END) AS vegetable
FROM vw_cleaned_customer_orders
GROUP BY customer_id;

-- 6. What was the maximum number of pizzas delivered in a single order?

-- sol 1
WITH count_pizza AS (
    SELECT 
        vw_co.order_id,
        COUNT(vw_co.pizza_id) AS pizzed_de
    FROM vw_cleaned_customer_orders AS vw_co
    INNER JOIN vw_cleaned_runner_orders AS vw_ro
        ON vw_co.order_id = vw_ro.order_id
    WHERE vw_ro.cancellation IS NULL
    GROUP BY vw_co.order_id
)
SELECT MAX(pizzed_de) AS max_pizza_delivered FROM count_pizza;

-- sol 2
SELECT 
    COUNT(vw_co.pizza_id) AS max_pizza_delivered
FROM vw_cleaned_customer_orders AS vw_co
INNER JOIN vw_cleaned_runner_orders AS vw_ro
    ON vw_co.order_id = vw_ro.order_id
WHERE vw_ro.cancellation IS NULL
GROUP BY vw_co.order_id
ORDER BY max_pizza_delivered DESC LIMIT 1;

-- 7. For each customer, how many delivered pizzas had at least 1 change and how many had no changes?
SELECT 
    vw_co.customer_id,
    COUNT(CASE WHEN vw_co.exclusions IS NULL AND vw_co.extras IS NULL THEN 1 ELSE NULL END ) AS no_changes,
    SUM(CASE WHEN vw_co.exclusions IS NOT NULL OR vw_co.extras IS NOT NULL THEN 1 ELSE 0 END ) AS least_one_change
FROM vw_cleaned_customer_orders AS vw_co
INNER JOIN vw_cleaned_runner_orders AS vw_ro
	ON vw_co.order_id = vw_ro.order_id
WHERE vw_ro.cancellation IS NULL
GROUP BY vw_co.customer_id;

-- 8. How many pizzas were delivered that had both exclusions and extras?

-- sol 1
SELECT 
    SUM(CASE WHEN vw_co.exclusions IS NOT NULL AND vw_co.extras IS NOT NULL THEN 1 ELSE 0 END ) AS exc_ext
FROM vw_cleaned_customer_orders AS vw_co
INNER JOIN vw_cleaned_runner_orders AS vw_ro
	ON vw_co.order_id = vw_ro.order_id
WHERE vw_ro.cancellation IS NULL;

-- sol 2
SELECT 
    COUNT(*) AS exc_ext
FROM vw_cleaned_customer_orders AS vw_co
INNER JOIN vw_cleaned_runner_orders AS vw_ro
	ON vw_co.order_id = vw_ro.order_id
WHERE vw_ro.cancellation IS NULL
    AND vw_co.exclusions IS NOT NULL
    AND vw_co.extras IS NOT NULL;

-- 9. What was the total volume of pizzas ordered for each hour of the day?

-- sol 1
SELECT 
	EXTRACT(HOUR FROM vw_co.order_time) AS h,
    COUNT(*) AS total_pizzas
FROM vw_cleaned_customer_orders AS vw_co
GROUP BY h;

-- sol 2
SELECT
    DATE_PART('HOUR', vw_co.order_time) AS h,
    COUNT(*) AS total_pizzas
FROM vw_cleaned_customer_orders AS vw_co
GROUP BY h;

-- 10. What was the volume of orders for each day of the week?

-- sol 1 - full day of week  like 'Monday', 'Tuesday'
SELECT
    TRIM(TO_CHAR(vw_co.order_time, 'Day')) AS dow,
    COUNT(*) AS total_orders
FROM vw_cleaned_customer_orders AS vw_co
GROUP BY dow;

-- sol 2 - acronym day of week like 'Mon', 'Tue'
SELECT
    TRIM(TO_CHAR(vw_co.order_time, 'Dy')) AS dow,
    COUNT(*) AS total_orders
FROM vw_cleaned_customer_orders AS vw_co
GROUP BY dow;

-- sol 3 | 0 = Sunday
SELECT
    EXTRACT(DOW FROM vw_co.order_time) AS dow,
    COUNT(*) AS total_orders
FROM vw_cleaned_customer_orders AS vw_co
GROUP BY dow;

-- sol 4 | 1 = Monday (ISO standard)
SELECT
    EXTRACT(ISODOW FROM vw_co.order_time) AS dow,
    COUNT(*) AS total_orders
FROM vw_cleaned_customer_orders AS vw_co
GROUP BY dow;

-- B. Runner and Customer Experience

-- 1. How many runners signed up for each 1 week period? (i.e. week starts 2021-01-01)
SELECT
    FLOOR((registration_date - '2021-01-01'::DATE)/7) + 1 AS week_num,
    COUNT(*) AS total_runners
FROM runners
GROUP BY week_num

-- 2. What was the average time in minutes it took for each runner to arrive at the Pizza Runner HQ to pickup the order?
SELECT
	vw_ro.runner_id,
    ROUND(AVG(EXTRACT(EPOCH FROM (vw_ro.pickup_time::TIMESTAMP - vw_co.order_time)) / 60)::NUMERIC, 2) AS avg_mins
FROM vw_cleaned_runner_orders AS vw_ro
INNER JOIN vw_cleaned_customer_orders AS vw_co
	ON vw_ro.order_id = vw_co.order_id
WHERE vw_ro.cancellation IS NULL
GROUP BY vw_ro.runner_id

-- 3. Is there any relationship between the number of pizzas and how long the order takes to prepare?
WITH order_stats AS (
    SELECT
        COUNT(*) AS total_pizza,
        ROUND(AVG(EXTRACT(EPOCH FROM (vw_ro.pickup_time::TIMESTAMP - vw_co.order_time)) / 60)::NUMERIC, 2) AS avg_mins
    FROM vw_cleaned_runner_orders AS vw_ro
    INNER JOIN vw_cleaned_customer_orders AS vw_co
        ON vw_ro.order_id = vw_co.order_id
    WHERE vw_ro.cancellation IS NULL
    GROUP BY vw_co.order_id
)

SELECT
    total_pizza,
    ROUND(AVG(avg_mins), 2)
FROM order_stats
GROUP BY total_pizza;

-- 4. What was the average distance travelled for each customer?
SELECT
    vw_co.customer_id,
    ROUND(AVG(vw_ro.distance), 2) AS avg_distance
FROM vw_cleaned_runner_orders AS vw_ro
INNER JOIN vw_cleaned_customer_orders AS vw_co
    ON vw_co.order_id = vw_ro.order_id
WHERE vw_ro.cancellation IS NULL
GROUP BY vw_co.customer_id;

-- 5. What was the difference between the longest and shortest delivery times for all orders?
SELECT
    (MAX(duration) - MIN(duration)) AS diff
FROM vw_cleaned_runner_orders
WHERE cancellation IS NULL;

-- 6. What was the average speed for each runner for each delivery and do you notice any trend for these values?

-- speed of each delivery
SELECT
    vw_ro.order_id,
    vw_ro.runner_id,
    ROUND(vw_ro.distance / (vw_ro.duration::NUMERIC / 60), 2) AS avg_speed
FROM vw_cleaned_runner_orders AS vw_ro
WHERE cancellation IS NULL

-- AVG runner speed (trend)
SELECT
    vw_ro.runner_id,
    ROUND(AVG(vw_ro.distance / (vw_ro.duration::NUMERIC / 60)), 2) AS avg_speed
FROM vw_cleaned_runner_orders AS vw_ro
WHERE cancellation IS NULL
GROUP BY runner_id;

-- 7. What is the successful delivery percentage for each runner?

-- sol 1 - use FILTER
SELECT
    runner_id,
    ROUND(COUNT(*) FILTER (WHERE cancellation IS NULL) * 100.0 / COUNT(*), 2) AS succ_pct
FROM vw_cleaned_runner_orders
GROUP BY runner_id;

-- sol 2 - Using sum
SELECT
    runner_id,
    ROUND(SUM(CASE WHEN cancellation IS NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS succ_pct
FROM vw_cleaned_runner_orders
GROUP BY runner_id;

-- C. Ingredient Optimisation

-- 1. What are the standard ingredients for each pizza?
WITH cte_ingredient_id AS (
	SELECT
  		pizza_id,
  		UNNEST(STRING_TO_ARRAY(toppings, ', '))::INT AS topping_id
  	FROM pizza_recipes
)

SELECT
	pn.pizza_id,
	pn.pizza_name,
    STRING_AGG(cte_iid.topping_id::TEXT, ', ' ORDER BY cte_iid.topping_id) AS topping_ids,
    STRING_AGG(pt.topping_name::TEXT, ', ') AS topping_names
FROM pizza_names AS pn
LEFT JOIN cte_ingredient_id AS cte_iid
	ON pn.pizza_id = cte_iid.pizza_id
LEFT JOIN pizza_toppings AS pt
	ON pt.topping_id = cte_iid.topping_id
GROUP BY pn.pizza_id, pn.pizza_name;

-- 2. What was the most commonly added extra?
WITH cte_extras AS (
  SELECT 
  	UNNEST(STRING_TO_ARRAY(extras,  ', '))::INT AS tp_extras_id,
  	COUNT(*) AS freq_extras
  FROM vw_cleaned_customer_orders
  WHERE extras IS NOT NULL
  GROUP BY tp_extras_id
)
,cte_common_extra AS (
  SELECT 
	tp_extras_id,
	freq_extras 
  FROM cte_extras
  WHERE freq_extras = (SELECT MAX(freq_extras) FROM cte_extras)
)

-- sol 1
SELECT
	cte_ce.tp_extras_id,
    pt.topping_name
FROM cte_common_extra AS cte_ce
INNER JOIN pizza_toppings AS pt 
	ON cte_ce.tp_extras_id = pt.topping_id;

-- sol 2
SELECT
    cte_ex.tp_extras_id,
    pt.topping_name
FROM cte_extras AS cte_ex
INNER JOIN pizza_toppings AS pt
    ON cte_ex.tp_extras_id = pt.topping_id
GROUP BY cte_ex.tp_extras_id, pt.topping_name
ORDER BY COUNT(*) DESC LIMIT 1;

-- 3. What was the most common exclusion?
WITH cte_freq_exclusion AS (
    SELECT
        UNNEST(STRING_TO_ARRAY(exclusions, ', ')):: INT AS tp_exclu_id,
        COUNT(*) AS freq
    FROM vw_cleaned_customer_orders
    WHERE exclusions IS NOT NULL
    GROUP BY tp_exclu_id
    ORDER BY freq DESC LIMIT 1
)

SELECT
    cte_fe.tp_exclu_id,
    pt.topping_name
FROM cte_freq_exclusion AS cte_fe
INNER JOIN pizza_toppings AS pt
    ON cte_fe.tp_exclu_id = pt.topping_id;

-- 4 .Generate an order item for each record in the customers_orders table in the format of one of the following:
--      Meat Lovers
--      Meat Lovers - Exclude Beef
--      Meat Lovers - Extra Bacon
--      Meat Lovers - Exclude Cheese, Bacon - Extra Mushroom, Peppers

WITH cte_orders AS (
    SELECT
        *,
        ROW_NUMBER() OVER (ORDER BY order_id) AS row_num
    FROM vw_cleaned_customer_orders
    WHERE pizza_id = 1 
) 
, cte_exc AS (
  SELECT
  	  row_num,
      order_id,
      UNNEST(STRING_TO_ARRAY(exclusions, ', '))::INT AS topping_id
  FROM cte_orders
  WHERE exclusions IS NOT NULL
)
, cte_exc_name AS (
    SELECT
        cte_ex.order_id,
        cte_ex.row_num,
        ('Exclude ' || STRING_AGG(pt.topping_name, ', ')) AS topping_name
    FROM cte_exc AS cte_ex
    LEFT JOIN pizza_toppings AS pt
        ON cte_ex.topping_id = pt.topping_id
    GROUP BY cte_ex.row_num, cte_ex.order_id
)
, cte_ext AS (
    SELECT
        row_num,
        order_id,
    UNNEST(STRING_TO_ARRAY(extras, ', '))::INT AS topping_id
    FROM cte_orders
    WHERE extras IS NOT NULL
)
, cte_ext_name AS (
    SELECT
        cte_ext.order_id,
        cte_ext.row_num,
        ('Extra ' || STRING_AGG(pt.topping_name, ', ')) AS topping_name
    FROM cte_ext
    LEFT JOIN pizza_toppings AS pt
        ON cte_ext.topping_id = pt.topping_id
    GROUP BY cte_ext.row_num, cte_ext.order_id
)

SELECT
	cte_or.order_id,
    ('Meat Lovers ' || 
    	CASE WHEN exclusions IS NULL THEN '' ELSE ' - ' || cte_excn.topping_name END ||
        CASE WHEN extras IS NULL THEN '' ELSE ' - ' || cte_extn.topping_name END) AS order_items
FROM cte_orders AS cte_or
LEFT JOIN cte_exc_name AS cte_excn
	ON cte_or.row_num  = cte_excn.row_num 
LEFT JOIN cte_ext_name AS cte_extn
	ON cte_or.row_num  = cte_extn.row_num
ORDER BY cte_or.row_num;

-- 5. Generate an alphabetically ordered comma separated ingredient list for each pizza order from the customer_orders table 
-- and add a 2x in front of any relevant ingredients
WITH cte_si AS (
	SELECT
  		pizza_id,
  		UNNEST(STRING_TO_ARRAY(toppings, ', '))::INT AS topping_id
  	FROM pizza_recipes
)
, cte_co AS (
	SELECT
  		ROW_NUMBER() OVER (ORDER BY order_id) AS row_num,
  		*
  	FROM vw_cleaned_customer_orders
)
, cte_exc AS (
  SELECT
  	  row_num,
      order_id,
      UNNEST(STRING_TO_ARRAY(exclusions, ', '))::INT AS topping_id
  FROM cte_co
  WHERE exclusions IS NOT NULL
)
, cte_ext AS (
    SELECT
        row_num,
        order_id,
    UNNEST(STRING_TO_ARRAY(extras, ', '))::INT AS topping_id
    FROM cte_co
    WHERE extras IS NOT NULL
) 
, cte_combined AS (
  SELECT
      co.row_num, co.order_id, si.topping_id, co.pizza_id
  FROM cte_co co
  INNER JOIN cte_si si
      ON co.pizza_id = si.pizza_id
  UNION ALL
  SELECT
      co.row_num, co.order_id, ext.topping_id, co.pizza_id
  FROM cte_ext ext
  INNER JOIN cte_co co
  	ON co.row_num = ext.row_num
)
, cte_final AS (
    SELECT 
        c.row_num,
        c.order_id,
  		c.pizza_id,
        c.topping_id,
        pt.topping_name,
        COUNT(*) AS freq
    FROM cte_combined c
    JOIN pizza_toppings pt ON c.topping_id = pt.topping_id
    WHERE NOT EXISTS (
        SELECT 1 FROM cte_exc e 
        WHERE e.row_num = c.row_num AND e.topping_id = c.topping_id
    )
    GROUP BY c.row_num, c.order_id, c.pizza_id, c.topping_id, pt.topping_name
)

SELECT
	cte_final.row_num,
    cte_final.order_id,
    pn.pizza_name|| ': ' || STRING_AGG(
      CASE WHEN cte_final.freq > 1 THEN '2x' || cte_final.topping_name ELSE cte_final.topping_name END, ', ' ORDER BY cte_final.topping_name) AS topping_name
FROM cte_final
LEFT JOIN pizza_names pn 
	ON cte_final.pizza_id = pn.pizza_id
GROUP BY cte_final.row_num, cte_final.order_id, pn.pizza_name
ORDER BY order_id;

-- 6. What is the total quantity of each ingredient used in all delivered pizzas sorted by most frequent first?
WITH cte_si AS (
	SELECT
  		pizza_id,
  		UNNEST(STRING_TO_ARRAY(toppings, ', '))::INT AS topping_id
  	FROM pizza_recipes
)
, cte_co AS (
	SELECT
      ROW_NUMBER() OVER (ORDER BY vw_co.order_id) AS row_num,
      vw_co.order_id,
      vw_co.pizza_id,
      vw_co.exclusions,    
      vw_co.extras
    FROM vw_cleaned_runner_orders AS vw_ro
    INNER JOIN vw_cleaned_customer_orders AS vw_co
        ON vw_ro.order_id = vw_co.order_id
    WHERE vw_ro.cancellation IS NULL
)
, cte_exc AS (
  SELECT
  	  row_num,
      order_id,
      UNNEST(STRING_TO_ARRAY(exclusions, ', '))::INT AS topping_id
  FROM cte_co
  WHERE exclusions IS NOT NULL
)
, cte_ext AS (
  SELECT
  	  row_num,
      order_id,
      UNNEST(STRING_TO_ARRAY(extras, ', '))::INT AS topping_id
  FROM cte_co
  WHERE extras IS NOT NULL
)
, cte_combined AS (
  SELECT
      co.row_num,
      si.topping_id
  FROM cte_co co
  LEFT JOIN cte_si si
      ON co.pizza_id = si.pizza_id
  UNION ALL
  SELECT 
      row_num,
      topping_id
  FROM cte_ext
)

SELECT
	pt.topping_name,
    COUNT(*) AS total_quantity
FROM cte_combined AS cte_c
LEFT JOIN pizza_toppings AS pt
	ON cte_c.topping_id = pt.topping_id
WHERE NOT EXISTS (
	SELECT 'crushEMT'
  		FROM cte_exc e
  	WHERE e.row_num = cte_c.row_num AND e.topping_id = cte_c.topping_id
)
GROUP BY pt.topping_name
ORDER BY total_quantity DESC;

-- Thứ tự thực thi chi tiết:
-- 1. FROM cte_combined AS cte_c
--    → Lấy tất cả dòng từ cte_combined
-- 2. LEFT JOIN pizza_toppings AS pt ON ...
--    → Nối với bảng pizza_toppings để lấy topping_name
-- 3. WHERE NOT EXISTS (...)
--    → Với MỖI dòng trong kết quả JOIN:
--       - Chạy subquery: tìm trong cte_exc có dòng nào 
--         khớp row_num VÀ topping_id không?
--       - Nếu TÌM THẤY (EXISTS) → loại dòng đó
--       - Nếu KHÔNG TÌM THẤY (NOT EXISTS) → giữ dòng đó
-- 4. GROUP BY pt.topping_name
--    → Nhóm các dòng còn lại theo tên topping
-- 5. SELECT pt.topping_name, COUNT(*)
--    → Chọn cột và đếm số lượng mỗi nhóm
-- 6. ORDER BY total_quantity DESC
--    → Sắp xếp theo số lượng giảm dần

-- D. Pricing and Ratings

-- 1. If a Meat Lovers pizza costs $12 and Vegetarian costs $10 and there were no charges for changes 
-- - how much money has Pizza Runner made so far if there are no delivery fees?
SELECT 
	SUM(
    	CASE
      		WHEN vw_co.pizza_id = 1 THEN 12
      		WHEN vw_co.pizza_id = 2 THEN 10
      	END
    ) AS revenue
FROM vw_cleaned_customer_orders AS vw_co
INNER JOIN vw_cleaned_runner_orders AS vw_ro
	ON vw_co.order_id = vw_ro.order_id
WHERE vw_ro.cancellation IS NULL;

-- 2. What if there was an additional $1 charge for any pizza extras?
--      -Add cheese is $1 extra
WITH cte_extras AS (
  SELECT
  		order_id,
      	UNNEST(STRING_TO_ARRAY(extras, ', '))::INT AS topping_id
  FROM vw_cleaned_customer_orders
)
, cte_sum_extra AS (
  SELECT
    COUNT(cte_ext.topping_id) AS total_extras
  FROM cte_extras AS cte_ext
  INNER JOIN vw_cleaned_runner_orders AS vw_ro
      ON cte_ext.order_id = vw_ro.order_id
  WHERE vw_ro.cancellation IS NULL
)

SELECT 
    SUM(
        CASE
            WHEN vw_co.pizza_id = 1 THEN 12
            WHEN vw_co.pizza_id = 2 THEN 10
        END
    ) + (SELECT total_extras FROM cte_sum_extra) AS revenue
FROM vw_cleaned_customer_orders AS vw_co
INNER JOIN vw_cleaned_runner_orders AS vw_ro
    ON vw_co.order_id = vw_ro.order_id
WHERE vw_ro.cancellation IS NULL;

-- 3. The Pizza Runner team now wants to add an additional ratings system that allows customers to rate their runner, 
-- how would you design an additional table for this new dataset - generate a schema for this new table 
-- and insert your own data for ratings for each successful customer order between 1 to 5.
DROP TABLE IF EXISTS ratings;
CREATE TABLE ratings (
    order_id INTEGER,
    runner_id INTEGER,
    rating INTEGER CHECK (rating BETWEEN 1 AND 5)
);
INSERT INTO ratings (order_id, runner_id, rating) VALUES 
    (1, 1, 4),
    (2, 1, 5),
    (3, 1, 3),
    (4, 2, 4),
    (5, 3, 5),
    (7, 2, 3),
    (8, 2, 4),
    (10, 1, 5);

-- 4. Using your newly generated table - can you join all of the information together to form a table 
-- which has the following information for successful deliveries?
--  customer_id
--  order_id
--  runner_id
--  rating
--  order_time
--  pickup_time
--  Time between order and pickup
--  Delivery duration
--  Average speed
--  Total number of pizzas

SELECT 
	vw_co.customer_id,
    vw_co.order_id,
    vw_ro.runner_id,
    r.rating,
    vw_co.order_time,
    vw_ro.pickup_time,
    AGE(vw_ro.pickup_time::TIMESTAMP, vw_co.order_time) AS diff_time,
    vw_ro.duration,
    ROUND(AVG(vw_ro.distance / (vw_ro.duration::NUMERIC/60)), 2) AS avg_speed,
    COUNT(*) AS total_pizza
FROM vw_cleaned_runner_orders AS vw_ro
INNER JOIN vw_cleaned_customer_orders AS vw_co
	ON vw_ro.order_id = vw_co.order_id
INNER JOIN ratings AS r
	ON r.order_id = vw_ro.order_id
WHERE vw_ro.cancellation IS NULL
GROUP BY vw_co.customer_id, vw_co.order_id, vw_ro.runner_id,
r.rating, vw_co.order_time, vw_ro.pickup_time,vw_ro.duration;

-- 5. If a Meat Lovers pizza was $12 and Vegetarian $10 fixed prices with no cost for extras 
-- and each runner is paid $0.30 per kilometre traveled - how much money does Pizza Runner have left over after these deliveries?
WITH cte_runner_cost AS (
  SELECT
      SUM(0.3 * distance) AS runner_cost
  FROM vw_cleaned_runner_orders
  WHERE cancellation IS NULL
)
, cte_final_cost AS (
    SELECT
        SUM(CASE WHEN vw_co.pizza_id = 1 THEN 12 ELSE 10 END) AS revenue
    FROM vw_cleaned_customer_orders AS vw_co
    INNER JOIN vw_cleaned_runner_orders AS vw_ro   
    ON vw_co.order_id = vw_ro.order_id
    WHERE cancellation IS NULL
)

SELECT 
	(SELECT * FROM cte_final_cost)
    -(SELECT * FROM cte_runner_cost) AS profit;

-- E. Bonus Questions
-- If Danny wants to expand his range of pizzas - how would this impact the existing data design? 
-- Write an INSERT statement to demonstrate what would happen if a new Supreme pizza with all 
-- the toppings was added to the Pizza Runner menu?

INSERT INTO pizza_names (pizza_id, pizza_name) VALUES (3, 'Supreme');
INSERT INTO pizza_recipes (pizza_id, toppings) VALUES (3, '1,2,3,4,5,6,7,8,9,10,11,12');
