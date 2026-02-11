-- ============================================
-- DATA QUALITY – GENERAL CHECKS
-- ============================================

-- 1) conteggio tabelle dei fatti
SELECT
    (SELECT
        COUNT(*) AS num_row
    FROM orders) AS num_row_orders,
    (SELECT
        COUNT(*) 
    FROM order_items) AS num_row_order_items,
    (SELECT
        COUNT(DISTINCT order_id)
    FROM order_items) AS num_orders_per_items,
    (SELECT
        COUNT(*) 
    FROM reviews) AS num_row_reviews,
    (SELECT
        COUNT(DISTINCT order_id)
    FROM reviews) AS num_orders_per_review;
-- 2) distinzione tra i diversi status di ordine
SELECT 
    order_status,
    COUNT(*) AS num_orders,
    ROUND(COUNT(*)*100.0 / SUM(COUNT(*)) OVER(),2) AS percent_orders
FROM orders
GROUP BY 1;

-- 3) periodo di copertura temporale, totale conteggi + conteggi null e percentuale di null sul totale 
--    sulla tabella order e field date

SELECT 
    v.data_field,
    MIN(v.valore_data) AS min_date,
    MAX(v.valore_data) AS max_date,
    COUNT(*) FILTER (WHERE v.valore_data IS NULL) AS count_null,
    COUNT(v.valore_data) AS count_total,
    ROUND(100.0 * 
            COUNT(*) FILTER (WHERE v.valore_data IS NULL) / 
            COUNT(*)
            ,2) AS percent
FROM orders
CROSS JOIN LATERAL (
    VALUES 
        ('purchase_ts', order_purchase_timestamp),
        ('approveded_ts', order_approved_at),
        ('delivered_carrier_ts' , order_delivered_carrier_date),
        ('deliver_customer_ts', order_delivered_customer_date),
        ('estimated_delivery_ts', order_estimated_delivery_date)
) AS v(data_field, valore_data)
GROUP BY v.data_field 
ORDER BY v.data_field DESC;

-- controllo su order_items per i field di price e freight_value
SELECT 
    v.cost_field,
    MIN(v.valore_data) AS min,
    MAX(v.valore_data) AS max,
    ROUND(AVG(v.valore_data),2) AS avg,
    PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY v.valore_data) AS "Q(0.1)",
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY v.valore_data) AS Q1,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY v.valore_data) AS Q2,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY v.valore_data) AS Q3,
    PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY v.valore_data) AS "Q(0.9)",
    COUNT(*) FILTER (WHERE v.valore_data IS NULL) AS count_null,
    COUNT(*) FILTER (WHERE v.valore_data < 0) AS count_minor,
    COUNT(*) FILTER (WHERE v.valore_data = 0) AS count_zero_value,    
    COUNT(v.valore_data) AS count_total,
    ROUND(100.0 * 
            COUNT(*) FILTER (WHERE v.valore_data IS NULL) / 
            COUNT(*)
            ,2) AS percent
FROM order_items
CROSS JOIN LATERAL (
    VALUES 
        ('price', price),
        ('freight_value', freight_value)
) AS v(cost_field, valore_data)
GROUP BY v.cost_field 
ORDER BY v.cost_field DESC;
-- stesso controllo per le review
SELECT 
    v.review_field,
    MIN(v.valore_data) AS min,
    MAX(v.valore_data) AS max,
    ROUND(AVG(v.valore_data),2) AS avg,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY v.valore_data) AS median,
    COUNT(*) FILTER (WHERE v.valore_data IS NULL) AS count_null,
    COUNT(v.valore_data) AS count_total,
    ROUND(100.0 * 
            COUNT(*) FILTER (WHERE v.valore_data IS NULL) / 
            COUNT(*) 
            ,2) AS percent
FROM reviews
CROSS JOIN LATERAL (
    VALUES 
        ('review_score', review_score)
) AS v(review_field, valore_data)
GROUP BY v.review_field 
ORDER BY v.review_field DESC;


-- 4) Unicità e chiavi
-- controllo per sicurezza ma non possono esserci valori di chiavi nulle per impostazione logica del db
SELECT
    COUNT(*)
FROM orders
WHERE order_id IS NULL;
-- controllo che non ci siano chiavi order_id ripetute
SELECT 
    order_id,
    COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*)>1;

-- 5) verifica cardinalità per order_id
WITH cont_items AS (
SELECT
    order_id,
    COUNT(*) AS num_items
FROM order_items
GROUP BY 1
)
SELECT
    COUNT(order_id) AS num_orders,
    MIN(num_items) AS min_items,
    MAX(num_items) AS max_items,
    AVG(num_items) AS avg_items,
    PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY num_items) AS median_items
FROM cont_items;

-- quante recensioni per order_id
WITH num_reviews AS (
SELECT 
    o.order_id,
    COUNT(review_score) AS count_reviews
FROM orders AS o
LEFT JOIN reviews AS r
USING(order_id)
GROUP BY 1
)
SELECT
    CASE 
        WHEN count_reviews = 0 THEN '0 reviews'
        WHEN count_reviews = 1 THEN '1 reviews'
        ELSE '1+ reviews'
    END AS reviews_bucket,
    COUNT(*) AS num_order
FROM num_reviews
GROUP BY 1;

-- 6)  Coerenza temporale

SELECT
    (SELECT
        COUNT(*)    
    FROM orders
    WHERE order_approved_at < order_purchase_timestamp) AS "approved_at < order_purchase_ts",
    (SELECT
        COUNT(*)    
    FROM orders
    WHERE order_delivered_carrier_date < order_approved_at) AS "delivered_carrier_date < order_approved_at",
    (SELECT
        COUNT(*)    
    FROM orders
    WHERE order_delivered_customer_date < order_purchase_timestamp) AS "delivered_customer_date < order_purchase_ts",
    (SELECT
        COUNT(*)    
    FROM orders
    WHERE order_estimated_delivery_date < order_purchase_timestamp) AS "estimated_delivery_date < order_purchase_ts",
    (SELECT
        COUNT(*)    
    FROM orders
    WHERE order_status='delivered' AND order_delivered_customer_date IS NULL ) AS "order delivered with null data delivered";


-- 7) Distribuzioni delle metriche derivate (prima degli outlier)
SELECT 
    v.date_metrics,
    MIN(v.valore_data) AS min,
    MAX(v.valore_data) AS max,
    AVG(v.valore_data) AS avg,
    PERCENTILE_CONT(0.01) WITHIN GROUP (ORDER BY v.valore_data) AS "Q(0.01)",
    PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY v.valore_data) AS "Q(0.1)",
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY v.valore_data) AS Q1,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY v.valore_data) AS Q2,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY v.valore_data) AS Q3,
    PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY v.valore_data) AS "Q(0.9)",
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY v.valore_data) AS "Q(0.99)"
FROM orders
CROSS JOIN LATERAL (
    VALUES 
        ('delivery_time', order_delivered_customer_date - order_approved_at),
        ('handling_time', order_delivered_carrier_date - order_approved_at),
        ('delivery_delay' ,  order_delivered_customer_date - order_estimated_delivery_date)
) AS v(date_metrics, valore_data)
WHERE valore_data IS NOT NULL
GROUP BY v.date_metrics 
ORDER BY v.date_metrics DESC;


-- ============================================
-- DATA QUALITY – DELIVERY KPI CHECKS
-- ============================================

-- ==========================================================
-- LOSS REPORT – DELIVERY KPI
-- ==========================================================
-- Obiettivo:
-- Misurare l'impatto delle regole di data quality sugli ordini
-- utilizzati nell'analisi logistica (delivery_delay).
--
-- Le regole sono applicate in modo sequenziale (funnel).
-- ==========================================================

WITH base AS (
    -- STEP 0: popolazione iniziale
    SELECT
        order_id,
        order_status,
        order_approved_at,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        (order_delivered_customer_date - order_approved_at) AS delivery_time
    FROM orders
),

step_1 AS (
    -- STEP 1: solo ordini delivered
    SELECT *
    FROM base
    WHERE order_status = 'delivered'
),

step_2 AS (
    -- STEP 2: date di consegna presenti
    SELECT *
    FROM step_1
    WHERE order_delivered_customer_date IS NOT NULL
),

step_3 AS (
    -- STEP 3: coerenza temporale (no date negative)
    SELECT *
    FROM step_2
    WHERE order_delivered_customer_date > order_approved_at
),

step_4 AS (
    -- STEP 4: data stimata disponibile
    SELECT *
    FROM step_3
    WHERE order_estimated_delivery_date IS NOT NULL
),

thresholds AS (
    -- STEP 5: soglie outlier su delivery_time
    SELECT
        PERCENTILE_CONT(0.10) WITHIN GROUP (ORDER BY delivery_time) AS p10,
        PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY delivery_time) AS p90
    FROM step_4
),

step_5 AS (
    -- STEP 5: rimozione outlier
    SELECT s.*
    FROM step_4 s
    CROSS JOIN thresholds t
    WHERE s.delivery_time BETWEEN t.p10 AND t.p90
)

-- ==========================================================
-- FUNNEL SUMMARY
-- ==========================================================
SELECT
    step_name,
    n_orders,
    ROUND(100.0 * n_orders / LAG(n_orders) OVER (ORDER BY step_order), 2) AS pct_vs_prev_step,
    ROUND(100.0 * n_orders / FIRST_VALUE(n_orders) OVER (ORDER BY step_order), 2) AS pct_vs_start
FROM (
    SELECT 0 AS step_order, '0 - all orders'                   AS step_name, COUNT(*) AS n_orders FROM base
    UNION ALL
    SELECT 1, '1 - delivered orders',            COUNT(*) FROM step_1
    UNION ALL
    SELECT 2, '2 - delivered with delivery date',COUNT(*) FROM step_2
    UNION ALL
    SELECT 3, '3 - valid delivery dates',        COUNT(*) FROM step_3
    UNION ALL
    SELECT 4, '4 - with estimated date',         COUNT(*) FROM step_4
    UNION ALL
    SELECT 5, '5 - after outlier removal',       COUNT(*) FROM step_5
) t
ORDER BY step_order;

