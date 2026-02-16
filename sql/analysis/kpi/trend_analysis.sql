
-- ======================================================================================
-- KPI ANALYSIS ON TREND ORDERS AND SALES
-- =======================================================================================

-- =======================================================================================
-- DOMANDA DI BUSINESS: Come sta andando il business nel tempo?
-- 
-- Assunzioni:
-- 1) utilizzo la ready-view analytics.v_orders_curated filtrata per is_valid_for_sales_kpi=1
-- 2) per la tabella sugli ordr_items utilizzo la view analytics.v_order_items_curated che include solo tutti gli item validi (con price e freight_value non nulli e coerenti)

-- KPI 1A - Monthly trend (MoM)

WITH month AS (
SELECT 
    date_trunc('month',order_purchase_timestamp) AS year_month,
    COUNT(DISTINCT order_id) AS num_orders,
    SUM(item_revenue) AS total_revenue,
    ROUND(AVG(item_revenue),2) AS avg_item_revenue
FROM analytics.v_orders_curated
JOIN analytics.v_order_items_curated
USING(order_id)
WHERE is_valid_revenue_item = 1  AND is_valid_for_sales_kpi = 1 
GROUP BY year_month--,price,order_purchase_timestamp
)
SELECT
    year_month,
    num_orders,
    avg_item_revenue,
    total_revenue,
    ROUND(total_revenue / NULLIF(num_orders, 0), 2) AS "aov",
    ROUND(
        100.0 * (total_revenue-LAG(total_revenue) OVER(ORDER BY year_month))/
        NULLIF(LAG(total_revenue) OVER(ORDER BY year_month),0) ,1) as "pct_MoM"
FROM month
ORDER BY year_month;

    -- KPI 1 Quarter orders placed
WITH quarter AS (
SELECT 
    date_trunc('quarter',order_purchase_timestamp) AS year_quarter,
    COUNT(DISTINCT order_id) AS num_orders,
    SUM(item_revenue) AS total_revenue,
    ROUND(AVG(item_revenue),2) AS avg_item_revenue
FROM analytics.v_orders_curated
JOIN analytics.v_order_items_curated
USING(order_id)
WHERE is_valid_revenue_item = 1  AND is_valid_for_sales_kpi = 1 
GROUP BY year_quarter
)
SELECT
    year_quarter,
    num_orders,
    avg_item_revenue,
    total_revenue,
    ROUND(total_revenue / NULLIF(num_orders, 0), 2) AS "aov",
    ROUND(
        100.0*(total_revenue-LAG(total_revenue) OVER(ORDER BY year_quarter))
    /NULLIF(LAG(total_revenue) OVER(ORDER BY year_quarter),0),1) as "% pct_QoQ"
FROM quarter
ORDER BY year_quarter;


