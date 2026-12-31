-- Create a dedicated database for the Amazon Sales Analytics project
CREATE DATABASE amazon_sales_db;

-- Select the database for subsequent SQL operations
USE amazon_sales_db;

-- Create the Amazon sales table with appropriate data types
CREATE TABLE amazon_sales (

    row_id INT,
    order_id VARCHAR(30),
    date DATE,
    status VARCHAR(100),
    fulfilment VARCHAR(50),
    sales_channel VARCHAR(100),
    ship_service_level VARCHAR(50),
    style VARCHAR(50),
    sku VARCHAR(50),
    category VARCHAR(50),
    size VARCHAR(20),
    asin VARCHAR(20),
    courier_status VARCHAR(50),
    qty INT,
    currency VARCHAR(10),
    amount DECIMAL(12,2),
    ship_city VARCHAR(100),
    ship_state VARCHAR(100),
    ship_postal_code VARCHAR(15),
    ship_country VARCHAR(10),
    promotion_ids TEXT,
    b2b TINYINT,
    fulfilled_by VARCHAR(50),
    status_group VARCHAR(50),
    week_start DATE,
    size_order INT,
    customer_type VARCHAR(10),
    amount_zero_flag TINYINT,
    month INT,
    month_name VARCHAR(15),
    qty_zero_flag TINYINT

);

-- Confirm that the table was created successfully
DESCRIBE amazon_sales;
-- BRD Q1a: Calculate overall net revenue
SELECT 
	SUM(amount) AS net_sales
FROM amazon_sales
WHERE status_group <> 'Cancelled';

-- Q1b: Weekly trend with week-over-week change
WITH weekly AS (
    SELECT
        week_start,
        ROUND(SUM(amount), 2) AS net_sales
    FROM amazon_sales
    WHERE status_group <> 'Cancelled'
      AND week_start BETWEEN '2022-04-04' AND '2022-06-20'   -- full weeks only
    GROUP BY week_start
)
SELECT
    week_start,
    net_sales,
    LAG(net_sales) OVER (ORDER BY week_start) AS prev_week_sales,
    ROUND(
        100 * (net_sales - LAG(net_sales) OVER (ORDER BY week_start))
        / LAG(net_sales) OVER (ORDER BY week_start), 1
    ) AS wow_change_pct
FROM weekly
ORDER BY week_start;


-- Question 2: which categories, SKUs, sizes and states contribute the most net sales?
-- 2a. By category
SELECT 
	category,
	SUM(amount) AS net_sales,
    ROUND (100 * SUM(amount)/SUM(SUM(amount)) OVER(), 2) AS share_pct
FROM amazon_sales
WHERE status_group <> 'Cancelled'
GROUP BY category
ORDER BY net_sales DESC;

-- 2b. Top 10 SKUs
SELECT sku,
ROUND(SUM(amount), 2) AS net_sales,
ROUND(100*SUM(amount)/SUM(SUM(amount)) OVER(), 2) AS share_pct
FROM amazon_sales
WHERE status_group <> 'Cancelled'
GROUP BY sku
ORDER BY net_sales DESC
LIMIT 10;

-- 2c. By size, in size order
SELECT
	size,
    ROUND(SUM(amount), 2) AS net_sales,
    ROUND(100*SUM(amount)/SUM(SUM(amount)) OVER(), 2) AS share_pct
FROM amazon_sales
WHERE status_group <> 'Cancelled'
GROUP BY size
ORDER BY net_sales DESC;

-- 2d. Top 10 states
SELECT
	ship_state,
    ROUND(SUM(amount), 2) AS net_sales,
    ROUND(100*SUM(amount)/SUM(SUM(amount)) OVER(), 2) AS share_pct
FROM amazon_sales
WHERE status_group <> 'Cancelled'
GROUP BY ship_state
ORDER BY net_sales DESC
LIMIT 10;

-- Q3: How is net sales split between Amazon-fulfilled and Merchant-fulfilled orders?
SELECT
	fulfilment,
    ROUND(SUM(amount), 2) AS net_sales,
    ROUND(100*SUM(amount)/SUM(SUM(amount)) OVER(), 2) AS share_pct
    FROM amazon_sales
    WHERE status_group <> 'Cancelled'
    GROUP BY fulfilment
    ORDER BY net_sales DESC;
    

-- Q4: What share of orders is cancelled or returned, and how much revenue is lost to cancellations?
SELECT
    COUNT(DISTINCT order_id) AS gross_orders,
    COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END) AS cancelled_orders,
    COUNT(DISTINCT CASE WHEN status_group = 'Return' THEN order_id END)    AS returned_orders,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
          / COUNT(DISTINCT order_id), 2) AS cancellation_rate,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Return' THEN order_id END)
          / COUNT(DISTINCT order_id), 2) AS return_rate,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group IN ('Cancelled', 'Return') THEN order_id END)
          / COUNT(DISTINCT order_id), 2) AS cancelled_or_returned_rate,
    ROUND(SUM(CASE WHEN status_group = 'Cancelled' THEN amount END), 2) AS revenue_lost_cancelled,
    ROUND(SUM(CASE WHEN status_group = 'Return' THEN amount END), 2)    AS returned_order_value
FROM amazon_sales;


-- Q5: Is the cancellation rate stable over time or changing week to week?
WITH weekly AS (
    SELECT
        week_start,
        COUNT(DISTINCT order_id) AS total_orders,

        COUNT(DISTINCT CASE
            WHEN status_group = 'Cancelled' THEN order_id
        END) AS cancelled_orders

    FROM amazon_sales
    WHERE week_start BETWEEN '2022-04-04' AND '2022-06-20'
    GROUP BY week_start
),

weekly_rate AS (
    SELECT
        week_start,
        total_orders,
        cancelled_orders,
        ROUND(
            100.0 * cancelled_orders / NULLIF(total_orders, 0),
            2
        ) AS cancellation_rate
    FROM weekly
)

SELECT
    week_start,
    total_orders,
    cancelled_orders,
    cancellation_rate,

    LAG(cancellation_rate) OVER (
        ORDER BY week_start
    ) AS prev_week_rate,

ROUND(
    cancellation_rate
    - LAG(cancellation_rate) OVER (ORDER BY week_start),
    2
) AS rate_difference_pp

FROM weekly_rate
ORDER BY week_start;

-- Question 6: where is cancellation concentrated?
-- 6a. By category
SELECT
	category,
    COUNT(DISTINCT order_id) AS gross_order,
    COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END) AS cancelled_orders,
    ROUND(100.0*COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
			/COUNT(DISTINCT order_id), 2) AS cancellation_rate
FROM amazon_sales
GROUP BY category
ORDER BY cancellation_rate DESC;

-- 6b. By fulfilment:
SELECT 
	fulfilment,
    COUNT(DISTINCT order_id) AS gross_order,
    COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END) AS cancelled_orders,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
			/COUNT(DISTINCT order_id), 2) AS cancellation_rate
FROM amazon_sales
GROUP BY fulfilment
ORDER BY cancellation_rate DESC;

-- 6c. By customer type:
SELECT 
	customer_type,
    COUNT(DISTINCT order_id) AS gross_order,
    COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END) AS cancelled_orders,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
			/COUNT(DISTINCT order_id), 2) AS cancellation_rate
FROM amazon_sales
GROUP BY customer_type
ORDER BY cancellation_rate DESC;

-- 6d. By size, in size order:
SELECT 
	size,
    COUNT(DISTINCT order_id) AS gross_order,
    COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END) AS cancelled_orders,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
			/COUNT(DISTINCT order_id), 2) AS cancellation_rate
FROM amazon_sales
GROUP BY size, size_order
ORDER BY cancellation_rate DESC;

-- 6e. Top 10 states, with a minimum volume of 1000:
SELECT
	ship_state,
    COUNT(DISTINCT order_id) AS gross_order,
    COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END) AS cancelled_orders,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
			/COUNT(DISTINCT order_id), 2) AS cancellation_rate
FROM amazon_sales
WHERE ship_state <> 'Unknown'
GROUP BY ship_state
HAVING COUNT(DISTINCT order_id) >= 1000
ORDER BY cancellation_rate DESC
LIMIT 10;


-- Q7: What specific, concrete actions should the business take for each area where cancellation is high?
-- Supporting query: which categories, fulfilment channels, customer types, sizes and states
-- cancel more than the overall rate (14.28%), with at least 1,000 orders?
WITH overall AS (
    SELECT 100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
           / COUNT(DISTINCT order_id) AS overall_rate
    FROM amazon_sales
),
areas AS (
    SELECT 'category' AS dimension, category AS area, order_id, status_group, amount
    FROM amazon_sales
    UNION ALL
    SELECT 'fulfilment', fulfilment, order_id, status_group, amount
    FROM amazon_sales
    UNION ALL
    SELECT 'customer_type', customer_type, order_id, status_group, amount
    FROM amazon_sales
    UNION ALL
    SELECT 'size', size, order_id, status_group, amount
    FROM amazon_sales
    UNION ALL
    SELECT 'state', ship_state, order_id, status_group, amount
    FROM amazon_sales
    WHERE ship_state <> 'Unknown'
)
SELECT
    dimension,
    area,
    COUNT(DISTINCT order_id) AS gross_orders,
    COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END) AS cancelled_orders,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
          / COUNT(DISTINCT order_id), 2) AS cancellation_rate,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN status_group = 'Cancelled' THEN order_id END)
          / COUNT(DISTINCT order_id) - o.overall_rate, 2) AS gap_vs_overall_pp,
    ROUND(SUM(CASE WHEN status_group = 'Cancelled' THEN amount END), 0) AS recorded_revenue_lost
FROM areas
CROSS JOIN overall o
GROUP BY dimension, area, o.overall_rate
HAVING COUNT(DISTINCT order_id) >= 1000
   AND gap_vs_overall_pp > 0
ORDER BY gap_vs_overall_pp DESC;
