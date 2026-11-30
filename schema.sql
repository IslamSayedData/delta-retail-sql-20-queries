-- =============================================================
-- Delta Retail — SQL Analysis Project
-- Schema definition (SQLite dialect)
-- Dataset: synthetic, created for portfolio training purposes
-- =============================================================

DROP TABLE IF EXISTS customers;
CREATE TABLE customers (
    customer_id   TEXT PRIMARY KEY,
    customer_name TEXT NOT NULL,
    city          TEXT NOT NULL,
    governorate   TEXT NOT NULL,
    segment       TEXT NOT NULL,
    join_date     TEXT NOT NULL          -- ISO date, YYYY-MM-DD
);

DROP TABLE IF EXISTS products;
CREATE TABLE products (
    product_id   TEXT PRIMARY KEY,
    product_name TEXT NOT NULL,
    category     TEXT NOT NULL,
    sub_category TEXT NOT NULL,
    unit_cost    REAL NOT NULL,
    list_price   REAL NOT NULL
);

DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    order_id    TEXT PRIMARY KEY,
    order_date  TEXT NOT NULL,           -- ISO date, YYYY-MM-DD
    customer_id TEXT NOT NULL REFERENCES customers(customer_id),
    channel     TEXT NOT NULL
);

DROP TABLE IF EXISTS order_items;
CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id      TEXT NOT NULL REFERENCES orders(order_id),
    product_id    TEXT NOT NULL REFERENCES products(product_id),
    quantity      INTEGER NOT NULL,
    unit_price    REAL NOT NULL,
    discount      REAL NOT NULL,         -- 0.00 to 0.20
    sales         REAL NOT NULL,         -- quantity * unit_price * (1 - discount)
    cost          REAL NOT NULL,         -- quantity * unit_cost
    profit        REAL NOT NULL          -- sales - cost
);

CREATE INDEX idx_items_order   ON order_items(order_id);
CREATE INDEX idx_items_product ON order_items(product_id);
CREATE INDEX idx_orders_date   ON orders(order_date);
CREATE INDEX idx_orders_cust   ON orders(customer_id);
