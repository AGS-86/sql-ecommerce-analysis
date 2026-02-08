-- ============================================
-- SCHEMA: OLIST E-COMMERCE Analytical Model
-- ============================================

-- Drop tables (for development only)
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS category_translation CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS sellers CASCADE;

-- ============================================
-- CUSTOMERS TABLE 
-- This dataset has information about the customer and its location.
-- Use it to identify unique customers in the orders dataset and to find the orders delivery location.
-- ============================================
CREATE TABLE customers (
    customer_id TEXT PRIMARY KEY,
    customer_unique_id TEXT NOT NULL,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
);
-- ============================================
-- PRODUCTS TABLE 
-- This dataset includes data about the products sold by Olist.
-- ============================================
CREATE TABLE products (
    product_id TEXT PRIMARY KEY,
    product_category_name TEXT,
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g NUMERIC,
    product_length_cm NUMERIC,
    product_height_cm NUMERIC,
    product_width_cm numeric
);

-- ============================================
-- SELLERS TABLE 
-- This dataset includes data about the sellers that fulfilled orders made at Olist. 
-- Use it to find the seller location and to identify which seller fulfilled each product.
-- ============================================
CREATE TABLE sellers (
    seller_id TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT 
);

-- ============================================
-- ORDERS TABLE 
-- This is the core dataset. From each order you might find all other information
-- ============================================
CREATE TABLE orders (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT NOT NULL REFERENCES customers(customer_id), 
    order_status TEXT,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);
-- ============================================
-- ORDERS ITEM TABLE 
-- This dataset includes data about the items purchased within each order.
-- ============================================
CREATE TABLE order_items (
    order_id TEXT NOT NULL REFERENCES orders(order_id),
    order_item_id INT NOT NULL,
    product_id TEXT NOT NULL REFERENCES products(product_id),
    seller_id TEXT NOT NULL REFERENCES sellers(seller_id),
    shipping_limit_date TIMESTAMP,
    price NUMERIC,
    freight_value NUMERIC,
    PRIMARY KEY (order_id, order_item_id)
);

-- ============================================
-- PAYMENTS TABLE
-- This dataset includes data about the orders payment options.
-- ============================================
CREATE TABLE payments (
    order_id TEXT NOT NULL REFERENCES orders(order_id),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value NUMERIC,
    PRIMARY KEY (order_id, payment_sequential)
);

-- ============================================
-- REVIEWS TABLE 
--This dataset includes data about the reviews made by the customers.
-- ============================================
CREATE TABLE reviews (
    review_id TEXT,
    order_id TEXT NOT NULL REFERENCES orders(order_id),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATE,
    review_answer_timestamp TIMESTAMP,
    PRIMARY KEY (review_id,order_id)
); 

-- ============================================
-- CATEGORY TRANSLATION TABLE 
--Translates the product_category_name to english.
-- ============================================

CREATE TABLE category_translation (
    product_category_name TEXT PRIMARY KEY,
    product_category_name_english TEXT
);

-- ============================================
-- INDEXES (Performance for analytics)
-- ============================================
CREATE INDEX idx_order_purchase_timestamp ON orders(order_purchase_timestamp);
CREATE INDEX idx_order_customers_id ON orders(customer_id);
CREATE INDEX idx_order_item_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);
CREATE INDEX idx_order_items_seller_id ON order_items(seller_id);
CREATE INDEX idx_payments_order_id ON payments(order_id);
CREATE INDEX idx_reviews_order_id ON reviews(order_id);
CREATE INDEX idx_customers_unique_id ON customers(customer_unique_id);
