# Bakery order management schema

## The problem
A small bakery takes orders for bread and cakes. It needs to record who ordered,
what they ordered, when it is due, what price was agreed and what has been paid.

## ER diagram
![ER diagram](er_diagram.png)

## Run it
    sqlite3 bakery.db < schema.sql

Needs SQLite 3.37 or newer (for `STRICT` tables).

## Why it is in third normal form
- **1NF:** every column holds one value. The products in an order are rows in `order_items`, not a list.
- **2NF:** `order_items` has a two-column key, and `quantity` and `unit_price` depend on both columns.
- **3NF:** no non-key column depends on another non-key column. Customer details and category names are each stored once, in their own tables.
- `unit_price` is not a copy of `products.price`. It is the price agreed for that order, so old orders stay correct when prices change.
- Order totals are not stored. They are calculated from `order_items`.

## Constraints
- Primary keys on every table; `order_items` uses a composite key.
- Foreign keys: deleting an order removes its items. Customers, products and categories that are in use cannot be deleted, and neither can an order with payments.
- `UNIQUE` phone numbers, product names and category names.
- `CHECK` rules for 10-digit phone numbers, positive prices and quantities, valid dates, a due date not before the order date, and fixed lists for status and payment method.
