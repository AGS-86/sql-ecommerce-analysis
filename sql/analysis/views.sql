-- ============================================
-- Views for analytics (semantic layer)
-- ============================================
-- NB:
-- - Le view vengono costruite con dei flag di controllo utili per i successivi calcoli di KPI

CREATE SCHEMA IF NOT EXISTS analytics;

-- ------------------------------------------------------------
-- 1) Views Orders arricchita con flag di controllo per KPI di delivery
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW analytics.v_orders_curated AS
WITH base AS (
    SELECT
        o.*,

        -- metriche
        (o.order_delivered_customer_date - o.order_estimated_delivery_date) AS delivery_delay,
        (o.order_delivered_carrier_date  - o.order_approved_at)            AS handling_time,
        (o.order_delivered_customer_date - o.order_approved_at)            AS delivery_time,

        -- status
        CASE WHEN (o.order_status = 'delivered') THEN 1 ELSE 0 END AS is_delivered,
        CASE WHEN (o.order_status IN ('delivered','shipped','invoiced')) THEN 1 ELSE 0 END AS is_valid_for_sales_kpi,

        -- completezza date
        CASE WHEN (o.order_purchase_timestamp IS NOT NULL) THEN 1 ELSE 0 END AS has_purchase_ts,
        CASE WHEN (o.order_approved_at IS NOT NULL) THEN 1 ELSE 0 END AS has_approved_ts,
        CASE WHEN (o.order_delivered_customer_date IS NOT NULL) THEN 1 ELSE 0 END AS has_delivered_customer_ts,
        CASE WHEN (o.order_delivered_carrier_date IS NOT NULL) THEN 1 ELSE 0 END AS has_delivered_carrier_ts,
        CASE WHEN (o.order_estimated_delivery_date IS NOT NULL) THEN 1 ELSE 0 END AS has_estimated_delivery_ts,

        -- coerenza temporale
        CASE WHEN (o.order_approved_at >= o.order_purchase_timestamp) THEN 1 ELSE 0 END AS valid_purchase_approved,
        CASE WHEN (o.order_delivered_customer_date > o.order_approved_at) THEN 1 ELSE 0 END AS valid_delivery_vs_approved,
        CASE WHEN (o.order_estimated_delivery_date >= o.order_purchase_timestamp) THEN 1 ELSE 0 END AS valid_estimated_vs_purchase
    FROM orders o
)
SELECT
    b.*,

    -- flag complessivo per KPI delivery (coerente con funnel: delivered + date valide + estimated presente)
    CASE
        WHEN b.is_delivered = 1
         AND b.has_approved_ts = 1
         AND b.has_delivered_customer_ts = 1
         AND b.valid_delivery_vs_approved = 1
         AND b.has_estimated_delivery_ts = 1
        THEN 1 ELSE 0
    END AS is_valid_for_delivery_kpi
FROM base b;

-- ------------------------------------------------------------
-- 2) Views Orders ottimizzata per KPI di delivery
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW analytics.v_orders_delivery_kpi AS
    WITH thresholds AS (
        -- soglie outlier su delivery_time
        SELECT
            PERCENTILE_CONT(0.10) WITHIN GROUP (ORDER BY delivery_time) AS p10,
            PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY delivery_time) AS p90
        FROM analytics.v_orders_curated
        WHERE is_valid_for_delivery_kpi = 1 
    )
    SELECT  
        o.order_id,
        o.order_status,
        o.delivery_time,
        o.delivery_delay,
        o.handling_time

    FROM analytics.v_orders_curated o CROSS JOIN thresholds t
        -- Outlier su delivery_time
    WHERE is_valid_for_delivery_kpi = 1 
        AND o.delivery_time >= t.p10 AND o.delivery_time <= t.p90;


-- =============================================================
-- 3) View a livello di order item: base per KPI (evita join ripetuti)
-- =============================================================

CREATE OR REPLACE VIEW analytics.v_order_items_curated AS
WITH base AS (
    SELECT
        *,
        price + freight_value AS item_revenue,
        --Qualità numerica
        CASE WHEN price IS NOT NULL THEN 1 ELSE 0 END AS has_price,
        CASE WHEN freight_value IS NOT NULL THEN 1 ELSE 0 END AS has_freight_value,
        CASE WHEN price >= 0 THEN 1 ELSE 0 END AS valid_price,
        CASE WHEN freight_value >= 0 THEN 1 ELSE 0 END AS valid_freight_value

    FROM order_items
)
SELECT
    *,
    -- flag complessivo per revenue (price e freight validi)
    CASE WHEN has_price = 1 
            AND has_freight_value = 1
            AND valid_price = 1
            AND valid_freight_value = 1 
        THEN 1 ELSE 0 END AS is_valid_revenue_item
FROM base;


-- ==========================================================
-- 4) View a livello di review curated con flag di controllo
-- ==========================================================

CREATE OR REPLACE VIEW analytics.v_reviews_curated AS
WITH base AS (
    SELECT
        *,
        CASE WHEN review_score IS NOT NULL THEN 1 ELSE 0 END AS has_review_score,
        CASE WHEN review_score BETWEEN 1 AND 5 THEN 1 ELSE 0 END AS valid_review_score,
        CASE WHEN COUNT(*) OVER (PARTITION BY order_id) > 1 THEN 1 ELSE 0 END AS is_multi_review_order
    FROM reviews
)
SELECT
    *,
    CASE WHEN has_review_score = 1 AND valid_review_score = 1 THEN 1 ELSE 0 END AS is_valid_review
FROM base;

-- ==========================================================
-- 5) View a livello di review ottimizzata per kpi con aggregazione di doppia review
-- ==========================================================
CREATE OR REPLACE VIEW analytics.v_reviews_kpi AS
SELECT
    order_id,
    review_score,
    review_creation_date AS review_creation_date
FROM (
    SELECT
        order_id,
        review_score,
        review_creation_date,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC) AS rn
    FROM analytics.v_reviews_curated
    WHERE is_valid_review = 1
) x
WHERE rn = 1;
