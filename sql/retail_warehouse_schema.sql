
-- Retail Analytics Data Warehouse
-- PostgreSQL 18 | Star schema
CREATE SCHEMA IF NOT EXISTS retail_dw;
SET search_path TO retail_dw;

DROP TABLE IF EXISTS fact_sales CASCADE;
DROP TABLE IF EXISTS fact_inventory_snapshot CASCADE;
DROP TABLE IF EXISTS dim_customer CASCADE;
DROP TABLE IF EXISTS dim_product CASCADE;
DROP TABLE IF EXISTS dim_store CASCADE;
DROP TABLE IF EXISTS dim_date CASCADE;
DROP TABLE IF EXISTS dim_supplier CASCADE;

CREATE TABLE dim_date (
    date_key INTEGER PRIMARY KEY,          -- YYYYMMDD
    full_date DATE NOT NULL UNIQUE,
    day_of_week VARCHAR(12),
    month_number SMALLINT,
    month_name VARCHAR(12),
    quarter_number SMALLINT,
    year_number SMALLINT
);

CREATE TABLE dim_store (
    store_key SERIAL PRIMARY KEY,
    store_id VARCHAR(20) NOT NULL UNIQUE,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(80),
    province VARCHAR(40),
    region VARCHAR(40) NOT NULL
);

CREATE TABLE dim_customer (
    customer_key SERIAL PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL UNIQUE,
    customer_name VARCHAR(120),
    age_group VARCHAR(20),
    loyalty_tier VARCHAR(20),
    signup_date DATE,
    customer_segment VARCHAR(30)
);

CREATE TABLE dim_supplier (
    supplier_key SERIAL PRIMARY KEY,
    supplier_id VARCHAR(20) NOT NULL UNIQUE,
    supplier_name VARCHAR(100),
    supplier_region VARCHAR(40)
);

CREATE TABLE dim_product (
    product_key SERIAL PRIMARY KEY,
    product_id VARCHAR(20) NOT NULL UNIQUE,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    brand VARCHAR(50),
    unit_cost NUMERIC(10,2),
    supplier_key INTEGER REFERENCES dim_supplier(supplier_key)
);

CREATE TABLE fact_sales (
    sales_key BIGSERIAL PRIMARY KEY,
    transaction_id VARCHAR(30) NOT NULL,
    date_key INTEGER NOT NULL REFERENCES dim_date(date_key),
    store_key INTEGER NOT NULL REFERENCES dim_store(store_key),
    customer_key INTEGER NOT NULL REFERENCES dim_customer(customer_key),
    product_key INTEGER NOT NULL REFERENCES dim_product(product_key),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL,
    discount_amount NUMERIC(10,2) DEFAULT 0,
    total_sales NUMERIC(12,2) NOT NULL,
    total_cost NUMERIC(12,2) NOT NULL,
    profit NUMERIC(12,2) NOT NULL
);

CREATE TABLE fact_inventory_snapshot (
    inventory_key BIGSERIAL PRIMARY KEY,
    date_key INTEGER NOT NULL REFERENCES dim_date(date_key),
    store_key INTEGER NOT NULL REFERENCES dim_store(store_key),
    product_key INTEGER NOT NULL REFERENCES dim_product(product_key),
    supplier_key INTEGER REFERENCES dim_supplier(supplier_key),
    quantity_on_hand INTEGER NOT NULL CHECK (quantity_on_hand >= 0),
    reorder_level INTEGER NOT NULL,
    units_restocked INTEGER DEFAULT 0,
    inventory_value NUMERIC(12,2) NOT NULL,
    UNIQUE(date_key, store_key, product_key)
);

CREATE INDEX idx_sales_date ON fact_sales(date_key);
CREATE INDEX idx_sales_store ON fact_sales(store_key);
CREATE INDEX idx_sales_product ON fact_sales(product_key);
CREATE INDEX idx_inventory_date ON fact_inventory_snapshot(date_key);
CREATE INDEX idx_inventory_product ON fact_inventory_snapshot(product_key);
