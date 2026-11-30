-- ============================================================================
-- Delta Retail — SQL Analysis Project
-- 20 queries, from fundamentals to advanced analytics.
-- Dialect: SQLite (runs as-is in DB Browser for SQLite).
-- Dataset: synthetic, created for portfolio training purposes.
-- Each query is numbered and answers a business question.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- SECTION 1 — FUNDAMENTALS: SELECT, WHERE, ORDER BY, LIMIT
-- ----------------------------------------------------------------------------

-- Q1. Explore the data: what does an order line look like?
SELECT *
FROM order_items
LIMIT 10;

-- Q2. Which orders were placed through the Online channel in November 2025?
SELECT o.order_id, o.order_date, c.customer_name, c.city
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.channel = 'Online'
  AND o.order_date BETWEEN '2025-11-01' AND '2025-11-30'
ORDER BY o.order_date
LIMIT 20;

-- Q3. Which products have a list price above 15,000 EGP?
SELECT product_name, category, list_price
FROM products
WHERE list_price > 15000
ORDER BY list_price DESC;


-- ----------------------------------------------------------------------------
-- SECTION 2 — AGGREGATION: GROUP BY, HAVING
-- ----------------------------------------------------------------------------

-- Q4. What are total sales, profit and margin by product category?
SELECT p.category,
       ROUND(SUM(i.sales), 0)             AS total_sales,
       ROUND(SUM(i.profit), 0)            AS total_profit,
       ROUND(SUM(i.profit) / SUM(i.sales) * 100, 1) AS margin_pct
FROM order_items i
JOIN products p ON p.product_id = i.product_id
GROUP BY p.category
ORDER BY total_sales DESC;

-- Q5. Which 10 governorates generate the most revenue?
SELECT c.governorate,
       COUNT(DISTINCT o.order_id)        AS orders,
       ROUND(SUM(i.sales), 0)            AS total_sales
FROM order_items i
JOIN orders o    ON o.order_id = i.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.governorate
ORDER BY total_sales DESC
LIMIT 10;

-- Q6. Which categories average more than 1.5 items per order? (HAVING)
SELECT p.category,
       ROUND(AVG(line_cnt), 2) AS avg_lines_per_order
FROM (
    SELECT oi.order_id, COUNT(*) AS line_cnt
    FROM order_items oi
    GROUP BY oi.order_id
) t
JOIN order_items i ON i.order_id = t.order_id
JOIN products p    ON p.product_id = i.product_id
GROUP BY p.category
HAVING AVG(line_cnt) > 1.5;

-- Q7. How do discount levels affect margin? (the discount-value trade-off)
SELECT CAST(ROUND(i.discount * 100) AS INTEGER) AS discount_pct,
       COUNT(*)                                 AS order_lines,
       ROUND(SUM(i.sales), 0)                   AS total_sales,
       ROUND(SUM(i.profit) / SUM(i.sales) * 100, 1) AS margin_pct
FROM order_items i
GROUP BY CAST(ROUND(i.discount * 100) AS INTEGER)
ORDER BY discount_pct;


-- ----------------------------------------------------------------------------
-- SECTION 3 — MULTI-TABLE JOINS & SUBQUERIES
-- ----------------------------------------------------------------------------

-- Q8. Who are the top 10 customers by lifetime value?
SELECT c.customer_name, c.city, c.segment,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(i.sales), 0)     AS lifetime_value
FROM customers c
JOIN orders o      ON o.customer_id = c.customer_id
JOIN order_items i ON i.order_id = o.order_id
GROUP BY c.customer_id
ORDER BY lifetime_value DESC
LIMIT 10;

-- Q9. Which products sell above the average product sales? (subquery)
SELECT product_name, category, ROUND(total_sales, 0) AS total_sales
FROM (
    SELECT p.product_name, p.category, SUM(i.sales) AS total_sales
    FROM order_items i
    JOIN products p ON p.product_id = i.product_id
    GROUP BY p.product_id
)
WHERE total_sales > (
    SELECT AVG(x) FROM (
        SELECT SUM(i2.sales) AS x
        FROM order_items i2
        GROUP BY i2.product_id
    )
)
ORDER BY total_sales DESC;

-- Q10. Which products are priced above the average within their own category?
--      (correlated subquery)
SELECT p.product_name, p.category, p.list_price,
       ROUND((
           SELECT AVG(p2.list_price)
           FROM products p2
           WHERE p2.category = p.category
       ), 0) AS category_avg_price
FROM products p
WHERE p.list_price > (
    SELECT AVG(p2.list_price)
    FROM products p2
    WHERE p2.category = p.category
)
ORDER BY p.category, p.list_price DESC;


-- ----------------------------------------------------------------------------
-- SECTION 4 — CTEs AND WINDOW FUNCTIONS
-- ----------------------------------------------------------------------------

-- Q11. Monthly sales trend with month-over-month growth (CTE + LAG)
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           ROUND(SUM(i.sales), 0)          AS sales
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY month
)
SELECT month, sales,
       ROUND((sales - LAG(sales) OVER (ORDER BY month))
             / LAG(sales) OVER (ORDER BY month) * 100, 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q12. Running total of sales over time (window SUM)
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           ROUND(SUM(i.sales), 0)          AS sales
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY month
)
SELECT month, sales,
       SUM(sales) OVER (ORDER BY month) AS running_total
FROM monthly
ORDER BY month;

-- Q13. Top 3 products per category by sales (ROW_NUMBER + PARTITION BY)
WITH product_sales AS (
    SELECT p.category, p.product_name, ROUND(SUM(i.sales), 0) AS sales
    FROM order_items i
    JOIN products p ON p.product_id = i.product_id
    GROUP BY p.product_id
),
ranked AS (
    SELECT category, product_name, sales,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY sales DESC) AS rn
    FROM product_sales
)
SELECT category, product_name, sales
FROM ranked
WHERE rn <= 3
ORDER BY category, rn;

-- Q14. Pareto analysis: which products make up ~80% of revenue?
WITH product_sales AS (
    SELECT p.product_name, SUM(i.sales) AS sales
    FROM order_items i
    JOIN products p ON p.product_id = i.product_id
    GROUP BY p.product_id
),
share AS (
    SELECT product_name, sales,
           ROUND(100.0 * SUM(sales) OVER (ORDER BY sales DESC)
                 / SUM(sales) OVER (), 1) AS cumulative_share
    FROM product_sales
)
SELECT product_name, ROUND(sales, 0) AS sales, cumulative_share
FROM share
WHERE cumulative_share <= 80
ORDER BY sales DESC;

-- Q15. Customer RFM-style segmentation (recency, frequency, monetary)
WITH rfm AS (
    SELECT o.customer_id,
           CAST(julianday('2025-11-15') - julianday(MAX(o.order_date)) AS INTEGER) AS recency_days,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(i.sales)               AS monetary
    FROM orders o
    JOIN order_items i ON i.order_id = o.order_id
    GROUP BY o.customer_id
),
scored AS (
    SELECT customer_id, recency_days, frequency, monetary,
           NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
           NTILE(4) OVER (ORDER BY frequency ASC)     AS f_score,
           NTILE(4) OVER (ORDER BY monetary ASC)      AS m_score
    FROM rfm
)
SELECT CASE
         WHEN r_score = 4 AND f_score >= 3 THEN 'Champions'
         WHEN r_score >= 3 AND m_score >= 3 THEN 'Loyal'
         WHEN r_score >= 3 THEN 'Promising'
         WHEN r_score = 2 THEN 'Needs attention'
         ELSE 'At risk'
       END AS segment,
       COUNT(*) AS customers,
       ROUND(AVG(monetary), 0) AS avg_lifetime_value
FROM scored
GROUP BY segment
ORDER BY avg_lifetime_value DESC;


-- ----------------------------------------------------------------------------
-- SECTION 5 — BUSINESS QUESTIONS (the kind asked in interviews)
-- ----------------------------------------------------------------------------

-- Q16. What is the average order value by channel, and which channel is growing?
WITH channel_year AS (
    SELECT o.channel,
           strftime('%Y', o.order_date) AS year,
           ROUND(SUM(i.sales), 0)       AS sales,
           COUNT(DISTINCT o.order_id)   AS orders
    FROM orders o
    JOIN order_items i ON i.order_id = o.order_id
    GROUP BY o.channel, year
)
SELECT channel, year, sales, orders,
       ROUND(1.0 * sales / orders, 0) AS avg_order_value
FROM channel_year
ORDER BY channel, year;

-- Q17. Which customer segments should marketing prioritize?
SELECT c.segment,
       COUNT(DISTINCT c.customer_id)  AS customers,
       COUNT(DISTINCT o.order_id)     AS orders,
       ROUND(SUM(i.sales), 0)         AS total_sales,
       ROUND(SUM(i.sales) / COUNT(DISTINCT c.customer_id), 0) AS sales_per_customer
FROM customers c
JOIN orders o      ON o.customer_id = c.customer_id
JOIN order_items i ON i.order_id = o.order_id
GROUP BY c.segment
ORDER BY sales_per_customer DESC;

-- Q18. Seasonality: which months peak for each category?
WITH cat_month AS (
    SELECT p.category,
           CAST(strftime('%m', o.order_date) AS INTEGER) AS month_num,
           ROUND(SUM(i.sales), 0) AS sales
    FROM order_items i
    JOIN orders o   ON o.order_id = i.order_id
    JOIN products p ON p.product_id = i.product_id
    GROUP BY p.category, month_num
),
ranked AS (
    SELECT category, month_num, sales,
           RANK() OVER (PARTITION BY category ORDER BY sales DESC) AS rnk
    FROM cat_month
)
SELECT category, month_num AS peak_month, sales AS peak_sales
FROM ranked
WHERE rnk = 1
ORDER BY category;

-- Q19. How effective are discounts at driving volume? (units at each discount level)
SELECT CAST(ROUND(i.discount * 100) AS INTEGER) AS discount_pct,
       SUM(i.quantity)                          AS units_sold,
       ROUND(AVG(i.quantity), 2)                AS avg_units_per_line
FROM order_items i
GROUP BY CAST(ROUND(i.discount * 100) AS INTEGER)
ORDER BY discount_pct;

-- Q20. Year-over-year comparison by month (self-join on month number)
WITH m AS (
    SELECT strftime('%Y', o.order_date) AS year,
           CAST(strftime('%m', o.order_date) AS INTEGER) AS month_num,
           ROUND(SUM(i.sales), 0) AS sales
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY year, month_num
)
SELECT cur.month_num,
       prev.sales AS sales_2024,
       cur.sales  AS sales_2025,
       ROUND(100.0 * (cur.sales - prev.sales) / prev.sales, 1) AS yoy_growth_pct
FROM m cur
JOIN m prev ON prev.month_num = cur.month_num AND prev.year = '2024'
WHERE cur.year = '2025'
ORDER BY cur.month_num;
