-- Bakery order management: schema in third normal form (SQLite 3.37+)
-- Run with:  sqlite3 bakery.db < schema.sql

PRAGMA foreign_keys = ON;   -- SQLite needs this on every connection

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    full_name   TEXT NOT NULL CHECK (length(trim(full_name)) > 0),
    phone       TEXT NOT NULL UNIQUE
                CHECK (length(phone) = 10 AND phone NOT GLOB '*[^0-9]*')
) STRICT;

CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    category_id  INTEGER NOT NULL
                 REFERENCES categories (category_id) ON DELETE RESTRICT,
    product_name TEXT NOT NULL UNIQUE,
    price        REAL NOT NULL CHECK (price > 0),     -- current price
    is_available INTEGER NOT NULL DEFAULT 1 CHECK (is_available IN (0, 1))
) STRICT;

CREATE TABLE orders (
    order_id    INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL
                REFERENCES customers (customer_id) ON DELETE RESTRICT,
    order_date  TEXT NOT NULL DEFAULT (date('now'))
                CHECK (order_date IS date(order_date)),
    due_date    TEXT NOT NULL CHECK (due_date IS date(due_date)),
    status      TEXT NOT NULL DEFAULT 'placed'
                CHECK (status IN ('placed', 'ready', 'delivered', 'cancelled')),
    CHECK (due_date >= order_date)
) STRICT;

CREATE TABLE order_items (
    order_id   INTEGER NOT NULL
               REFERENCES orders (order_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL
               REFERENCES products (product_id) ON DELETE RESTRICT,
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    unit_price REAL NOT NULL CHECK (unit_price > 0),  -- price when ordered
    PRIMARY KEY (order_id, product_id)
) STRICT;

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    order_id   INTEGER NOT NULL
               REFERENCES orders (order_id) ON DELETE RESTRICT,
    amount     REAL NOT NULL CHECK (amount > 0),
    method     TEXT NOT NULL CHECK (method IN ('cash', 'upi', 'card')),
    paid_on    TEXT NOT NULL DEFAULT (date('now'))
               CHECK (paid_on IS date(paid_on))
) STRICT;
