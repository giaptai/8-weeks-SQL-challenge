--Q5. What was the difference between the longest and shortest delivery times for all orders?
SELECT
	MAX(vw_run.duration) - MIN(vw_run.duration) delivery_time_difference
FROM vw_clean_runner_orders vw_run
WHERE vw_run.cancellation IS NULL;