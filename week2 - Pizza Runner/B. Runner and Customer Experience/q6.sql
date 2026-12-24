SELECT
	runner_id,
    order_id,
    ROUND(AVG(distance / duration * 60)::NUMERIC,2) AS avg_speed
FROM vw_clean_runner_orders
WHERE cancellation IS NULL
GROUP BY runner_id,order_id;

1. Tốc độ của Runner 1 và Runner 2 tăng dần theo thời gian (theo thứ tự order_id): Runner 1 tăng từ 37.5 km/h lên 60 km/h; Runner 2 tăng vọt từ 35.1 km/h lên 60 km/h và đạt đỉnh 93.6 km/h. Có thể họ ngày càng thông thuộc đường sá hơn, hoặc chạy vội hơn.
2. Điểm bất thường (Outlier) đáng báo động ở Runner 2 (order_id = 8): Tốc độ lên tới 93.6 km/h trong khu vực giao đồ ăn nội thành là cực kỳ nguy hiểm (vượt quá tốc độ an toàn) hoặc có thể là lỗi nhập liệu thời gian (15 phút cho 23.4 km).
3. Tốc độ không tỷ lệ thuận với quãng đường: Ví dụ cùng là quãng đường 23.4 km, Runner 2 đi mất 40 phút (35.1 km/h) ở đơn #4 nhưng lại chỉ mất 15 phút (93.6 km/h) ở đơn #8 — cho thấy yếu tố ngoại cảnh (giờ cao điểm, kẹt xe, thời tiết) ảnh hưởng rất lớn đến tốc độ giao hàng.
