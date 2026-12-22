CREATE VIEW vw_clean_customer_orders AS (
SELECT
  order_id,
  customer_id,
  pizza_id,
  NULLIF(NULLIF(exclusions, 'null'), '') AS exclusions,
CASE
  	WHEN extras = '' OR extras = 'NaN' OR extras = 'null' THEN NULL
  	ELSE extras
  END AS extras,
  order_time
  FROM customer_orders
);


CREATE VIEW vw_clean_runner_orders AS (
SELECT
  order_id,
  runner_id,
  pickup_time,
  CAST(NULLIF(REGEXP_REPLACE(distance, '[^0-9.]','', 'g'), '') AS FLOAT) AS distance,
  CAST(NULLIF(REGEXP_REPLACE(duration, '[^0-9]','', 'g'), '') AS INT) AS duration,
  CASE
  	WHEN cancellation = '' OR cancellation = 'null' THEN NULL
  	ELSE cancellation
  END AS cancellation
  FROM runner_orders
);