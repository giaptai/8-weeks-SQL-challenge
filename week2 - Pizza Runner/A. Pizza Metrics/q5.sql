-- Q5. How many Vegetarian and Meatlovers were ordered by each customer?
SELECT
	customer_id,
    SUM(
    	CASE
      		WHEN pizza_id = 1 THEN 1 ELSE 0
      	END
    ) meat_lovers,
    COUNT(*) FILTER (WHERE pizza_id = 2) vegetarian 
FROM vw_clean_customer_orders
GROUP BY customer_id
ORDER BY customer_id


-- Mệnh đề FILTER (WHERE ...) là một tính năng cực kỳ hay trong PostgreSQL 
-- (và SQLite, DuckDB) dùng để lọc dữ liệu ngay bên trong các hàm tổng hợp 
-- (COUNT, SUM, AVG, MIN, MAX, STRING_AGG).

-- FILTER sẽ lọc lấy các dòng thỏa mãn điều kiện trước, 
-- sau đó hàm tổng hợp (COUNT, SUM, AVG...) 
-- mới bắt đầu tính toán trên tập dữ liệu đã lọc đó.

Cú pháp:

HÀM_TỔNG_HỢP(cột) FILTER (WHERE điều_kiện_lọc)

