-- Case Study #1 - Danny's Diner

-- 1. What is the total amount each customer spent at the restaurant?
SELECT
    DISTINCT s.customer_id,
    SUM(m.price)
FROM sales AS s
LEFT JOIN menu AS m
    ON s.product_id = m.product_id
GROUP BY s.customer_id;

-- 2. How many days has each customer visited the restaurant?
SELECT
    DISTINCT s.customer_id,
    COUNT(DISTINCT s.order_date)
FROM sales AS s
GROUP BY s.customer_id;

-- 3. What was the first item from the menu purchased by each customer?
-- sol 1
SELECT
    sub.customer_id,
    sub.product_name
FROM(
    SELECT
        s.customer_id,
        ROW_NUMBER() OVER (PARTITION BY s.customer_id ORDER BY s.order_date ASC) AS row_num,
        m.product_name
    FROM sales AS s
    INNER JOIN menu AS m
        ON s.product_id = m.product_id
) AS sub
WHERE sub.row_num = 1;

-- sol 2
SELECT
    sub.customer_id,
    sub.product_name
FROM(
    SELECT
        s.customer_id,
        DENSE_RANK() OVER (PARTITION BY s.customer_id ORDER BY s.order_date ASC) AS row_num,
        m.product_name
    FROM sales AS s
    INNER JOIN menu AS m
        ON s.product_id = m.product_id
) AS sub
WHERE sub.row_num = 1;

-- sol 3
SELECT
	s.customer_id,
    m.product_name
FROM sales AS s
INNER JOIN menu AS m ON s.product_id = m.product_id
WHERE (s.customer_id, s.order_date) IN (
  SELECT
      customer_id,
      MIN(order_date)
  FROM sales
  GROUP BY customer_id
);

-- 4. What is the most purchased item on the menu and how many times was it purchased by all customers?

-- sol 1
SELECT
	m.product_name,
    COUNT(s.product_id) AS ct
FROM sales AS s
INNER JOIN menu AS m
	ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY ct DESC LIMIT 1;

-- sol 2
SELECT
    m.product_name,
    COUNT(*)
FROM sales AS s 
INNER JOIN menu AS m
    ON s.product_id = m.product_id
GROUP BY m.product_name
HAVING COUNT(*) = 
(SELECT
    MAX(sub.ct) 
FROM (
    SELECT
        product_id,
        COUNT(*) AS ct
    FROM sales
    GROUP BY product_id
) AS sub );

-- 5. Which item was the most popular for each customer?
SELECT
	sub.customer_id,
    sub.product_name
FROM (
  SELECT
      sales.customer_id,
      sales.product_id,
      menu.product_name,
      DENSE_RANK() OVER (PARTITION BY sales.customer_id ORDER BY COUNT(sales.product_id) DESC) AS rnk
  FROM sales
  INNER JOIN menu
      ON sales.product_id = menu.product_id
  GROUP BY sales.customer_id, sales.product_id, menu.product_name
) AS sub
WHERE sub.rnk = 1;

-- 6. Which item was purchased first by the customer after they became a member?
SELECT
	sub.customer_id,
    m.product_name
FROM 
  (SELECT
      s.customer_id,
      s.product_id,
      DENSE_RANK() OVER (PARTITION BY s.customer_id ORDER BY s.order_date ASC) AS row_num
  FROM sales AS s
  INNER JOIN members AS mem
      ON s.customer_id = mem.customer_id
      AND s.order_date >= mem.join_date
  )
AS sub
INNER JOIN menu AS m
	ON sub.product_id = m.product_id
WHERE sub.row_num = 1;

-- 7. Which item was purchased just before the customer became a member?
SELECT
    sub.customer_id,
    m.product_name
FROM (
    SELECT
        s.customer_id,
        s.product_id,
        DENSE_RANK() OVER (PARTITION BY s.customer_id ORDER BY s.order_date DESC) AS row_num
    FROM sales AS s
    INNER JOIN members AS mem
        ON s.customer_id = mem.customer_id
        AND s.order_date < mem.join_date
) AS sub
INNER JOIN menu AS m
    ON sub.product_id = m.product_id
WHERE sub.row_num = 1;

-- 8. What is the total items and amount spent for each member before they became a member?
SELECT
    s.customer_id,
    COUNT(*) AS total_ord,
    SUM(m.price) AS total_spent
FROM sales AS s
INNER JOIN members AS mem
    ON s.customer_id = mem.customer_id
    AND s.order_date < mem.join_date
INNER JOIN menu AS m
    ON s.product_id = m.product_id
GROUP BY s.customer_id;

-- 9. If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?

-- sol 1
SELECT
    s.customer_id,
    SUM(
        CASE
            WHEN m.product_name = 'sushi' THEN m.price * 20
            ELSE m.price * 10
        END
    ) AS total_point
FROM sales AS s
INNER JOIN menu AS m
    ON s.product_id = m.product_id
GROUP BY s.customer_id

-- sol 2
SELECT
    sub.customer_id,
    SUM(
        CASE 
            WHEN sub.product_id = 1 THEN sub.price * 20
            ELSE sub.price * 10
        END
    ) AS total_point
FROM (
    SELECT
        s.customer_id,
        s.product_id,
        SUM(m.price) AS price
    FROM sales AS s
    INNER JOIN menu AS m
        ON s.product_id = m.product_id
    GROUP BY s.customer_id,s.product_id
) AS sub
GROUP BY sub.customer_id;

-- 10. In the first week after a customer joins the program (including their join date) they earn 2x points on all items, 
-- not just sushi - how many points do customer A and B have at the end of January?
SELECT
    s.customer_id,
    SUM(
        CASE
            WHEN s.order_date <= mem.join_date + INTERVAL '6 DAYS' THEN m.price * 20
            WHEN s.order_date > mem.join_date + INTERVAL '6 DAYS' AND s.product_id = 1 THEN m.price * 20
            ELSE m.price * 10
        END
    ) AS total_point
FROM sales AS s
INNER JOIN menu AS m
    ON s.product_id = m.product_id
INNER JOIN members AS mem
    ON s.customer_id = mem.customer_id
    AND s.order_date >= mem.join_date
WHERE s.order_date <= '2021-01-31'::date
GROUP BY s.customer_id

-- bonuses: Join All The Things & Rank All The Things
SELECT
    s.customer_id,
    s.order_date,
    m.product_name,
    m.price,
    (CASE
        WHEN s.order_date < mem.join_date THEN 'N'
        ELSE 'Y'
    END) AS member,
    (
        CASE
            WHEN s.order_date >= mem.join_date THEN RANK() OVER 
                (PARTITION BY s.customer_id, (CASE WHEN s.order_date >= mem.join_date THEN 4 ELSE 3 END) ORDER BY s.order_date)
            ELSE NULL
        END
    ) AS ranking
FROM sales AS s
INNER JOIN menu AS m
    ON s.product_id = m.product_id
LEFT JOIN members AS mem
    ON s.customer_id = mem.customer_id
