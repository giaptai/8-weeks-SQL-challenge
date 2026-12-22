-- How many successful orders were delivered by each runner?
SELECT
	runner_id,
    SUM(
    	CASE
      		WHEN cancellation IS NULL THEN 1 ELSE 0 
      	END
    ) order_successful
FROM vw_clean_runner_orders
GROUP BY runner_id
ORDER BY runner_id;
