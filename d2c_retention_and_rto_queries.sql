CREATE DATABASE IF NOT EXISTS d2c_analytics;
USE d2c_analytics;

WITH ranked_orders AS (
    SELECT 
        customer_id,
        order_id,
        DATE(order_date) AS order_date,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS order_num,
        LAG(DATE(order_date)) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date
    FROM ready_retail_sales
    WHERE order_status != 'Cancelled'
)
SELECT 
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT CASE WHEN order_num >= 2 THEN customer_id END) AS repeat_customers,
    ROUND(
        COUNT(DISTINCT CASE WHEN order_num >= 2 THEN customer_id END) * 100.0 / COUNT(DISTINCT customer_id), 
        2
    ) AS repeat_purchase_rate_pct,
    ROUND(AVG(CASE WHEN order_num = 2 THEN DATEDIFF(order_date, prev_order_date) END), 1) AS avg_days_to_second_order
FROM ranked_orders;

SELECT 
    customer_id,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(sales_amount), 2) AS customer_ltv,
    ROUND(AVG(sales_amount), 2) AS avg_order_value,
    RANK() OVER (ORDER BY SUM(sales_amount) DESC) AS ltv_rank
FROM ready_retail_sales 
WHERE order_status = 'Delivered'
GROUP BY customer_id
ORDER BY total_orders DESC, customer_ltv DESC
LIMIT 20;

WITH city_tiered AS (
    SELECT 
        order_id,
        payment_method,
        order_status,
        return_flag,
        sales_amount,
        CASE 
            WHEN city IN ('Mumbai', 'Delhi', 'Bengaluru', 'Bangalore', 'Hyderabad', 'Chennai', 'Kolkata', 'Pune') THEN 'Tier-1'
            WHEN city IN ('Jaipur', 'Lucknow', 'Ahmedabad', 'Surat', 'Chandigarh', 'Indore', 'Kochi', 'Nagpur') THEN 'Tier-2'
            ELSE 'Tier-3'
        END AS city_tier
    FROM ready_retail_sales 
)
SELECT 
    city_tier,
    payment_method,
    COUNT(order_id) AS total_orders,
    SUM(CASE WHEN order_status IN ('Returned', 'Cancelled') OR return_flag = 'True' THEN 1 ELSE 0 END) AS rto_orders,
    ROUND(
        SUM(CASE WHEN order_status IN ('Returned', 'Cancelled') OR return_flag = 'True' THEN 1 ELSE 0 END) * 100.0 / COUNT(order_id), 
        2
    ) AS rto_rate_pct,
    ROUND(SUM(CASE WHEN order_status IN ('Returned', 'Cancelled') OR return_flag = 'True' THEN sales_amount ELSE 0 END), 2) AS lost_revenue
FROM city_tiered
GROUP BY city_tier, payment_method
ORDER BY city_tier, rto_rate_pct DESC;

SELECT COUNT(*) AS total_rows FROM ready_retail_sales;

