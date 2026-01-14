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

