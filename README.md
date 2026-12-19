# Online Food Delivery Platform — Database Project

**University:** Cyprus International University (CIU)  
**Course:** CMPE343 — Database Management Systems and Programming I  
**Instructors:** Prof. Dr. Melike Şah Direkoğlu & Behnam Shahriari  
**Due Date:** December 20, 2026  
**Student:** Hasan Al Mashagri (`22204867`)  
**Platform:** Supabase (PostgreSQL)  
**SQL Script:** [`online_food_delivery.sql`](./online_food_delivery.sql)

---

## 1. Project Overview

This project designs and implements a normalized relational database for an **Online Food Delivery Platform** using **PostgreSQL** hosted on **Supabase**. The database manages customers, restaurants, menu items, delivery drivers, orders, order line items, and payments with full referential integrity, constraints, and default values.

### Key Features
- **7 Normalized Tables** connected via primary keys (`PK`) and foreign keys (`FK`).
- **Data Integrity Constraints:** `NOT NULL`, `UNIQUE`, `CHECK`, `DEFAULT`, and `ON DELETE CASCADE` where appropriate.
- **Historical Data Protection:** Stores `delivery_address` in `orders` and `unit_price` in `order_items` so past invoices remain accurate even if customer addresses or menu prices change later.
- **Complete DML Operations:** Includes `INSERT`, `UPDATE`, and `DELETE` statements to populate and modify records.

---

## 2. Entity-Relationship (ER) Diagram

> GitHub renders the Mermaid diagram below automatically.

```mermaid
erDiagram
    customers ||--o{ orders : places
    restaurants ||--o{ menu_items : offers
    restaurants ||--o{ orders : receives
    drivers |o--o{ orders : delivers
    orders ||--|{ order_items : contains
    menu_items ||--o{ order_items : included_in
    orders ||--o| payments : paid_by

    customers {
        serial customer_id PK
        varchar full_name
        varchar email UK
        varchar phone
        text address
        timestamp created_at
    }
    restaurants {
        serial restaurant_id PK
        varchar name
        varchar cuisine_type
        varchar phone
        text address
        numeric rating
    }
    menu_items {
        serial item_id PK
        int restaurant_id FK
        varchar item_name
        text description
        numeric price
        boolean is_available
    }
    drivers {
        serial driver_id PK
        varchar full_name
        varchar phone
        varchar vehicle_type
        boolean is_available
    }
    orders {
        serial order_id PK
        int customer_id FK
        int restaurant_id FK
        int driver_id FK
        text delivery_address
        numeric total_amount
        varchar order_status
        timestamp order_date
    }
    order_items {
        serial order_item_id PK
        int order_id FK
        int item_id FK
        int quantity
        numeric unit_price
    }
    payments {
        serial payment_id PK
        int order_id FK, UK
        varchar payment_method
        varchar payment_status
        numeric amount
        timestamp paid_at
    }
```

### Relationships Summary
- **`customers` → `orders` (1:N):** One customer can place multiple orders.
- **`restaurants` → `menu_items` (1:N):** One restaurant offers multiple menu items (`ON DELETE CASCADE`).
- **`restaurants` → `orders` (1:N):** One restaurant receives multiple orders.
- **`drivers` → `orders` (0..1:N):** One driver delivers multiple orders; `driver_id` is nullable because a new order may not yet have an assigned driver.
- **`orders` ↔ `menu_items` (M:N via `order_items`):** Resolved using the `order_items` junction table with `quantity` and historical `unit_price`.
- **`orders` → `payments` (1:0..1):** Each order has at most one payment record enforced by a `UNIQUE` constraint on `order_id`.

---

## 3. Relational Model (DDL Schema)

- **`customers`** (<u>`customer_id`</u> `SERIAL PRIMARY KEY`, `full_name` `VARCHAR(100) NOT NULL`, `email` `VARCHAR(100) UNIQUE NOT NULL`, `phone` `VARCHAR(20) NOT NULL`, `address` `TEXT NOT NULL`, `created_at` `TIMESTAMP DEFAULT CURRENT_TIMESTAMP`)
- **`restaurants`** (<u>`restaurant_id`</u> `SERIAL PRIMARY KEY`, `name` `VARCHAR(100) NOT NULL`, `cuisine_type` `VARCHAR(50)`, `phone` `VARCHAR(20) NOT NULL`, `address` `TEXT NOT NULL`, `rating` `NUMERIC(2,1) CHECK (rating >= 0 AND rating <= 5)`)
- **`menu_items`** (<u>`item_id`</u> `SERIAL PRIMARY KEY`, `restaurant_id` `INT NOT NULL FK → restaurants(restaurant_id) ON DELETE CASCADE`, `item_name` `VARCHAR(100) NOT NULL`, `description` `TEXT`, `price` `NUMERIC(8,2) NOT NULL CHECK (price > 0)`, `is_available` `BOOLEAN DEFAULT TRUE`)
- **`drivers`** (<u>`driver_id`</u> `SERIAL PRIMARY KEY`, `full_name` `VARCHAR(100) NOT NULL`, `phone` `VARCHAR(20) NOT NULL`, `vehicle_type` `VARCHAR(30) NOT NULL`, `is_available` `BOOLEAN DEFAULT TRUE`)
- **`orders`** (<u>`order_id`</u> `SERIAL PRIMARY KEY`, `customer_id` `INT NOT NULL FK → customers(customer_id)`, `restaurant_id` `INT NOT NULL FK → restaurants(restaurant_id)`, `driver_id` `INT NULL FK → drivers(driver_id)`, `delivery_address` `TEXT NOT NULL`, `total_amount` `NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0)`, `order_status` `VARCHAR(20) DEFAULT 'Pending' CHECK (order_status IN ('Pending', 'Preparing', 'On the way', 'Delivered', 'Cancelled'))`, `order_date` `TIMESTAMP DEFAULT CURRENT_TIMESTAMP`)
- **`order_items`** (<u>`order_item_id`</u> `SERIAL PRIMARY KEY`, `order_id` `INT NOT NULL FK → orders(order_id) ON DELETE CASCADE`, `item_id` `INT NOT NULL FK → menu_items(item_id)`, `quantity` `INT NOT NULL CHECK (quantity > 0)`, `unit_price` `NUMERIC(8,2) NOT NULL CHECK (unit_price > 0)`)
- **`payments`** (<u>`payment_id`</u> `SERIAL PRIMARY KEY`, `order_id` `INT UNIQUE NOT NULL FK → orders(order_id) ON DELETE CASCADE`, `payment_method` `VARCHAR(20) NOT NULL CHECK (payment_method IN ('Cash', 'Card', 'Wallet'))`, `payment_status` `VARCHAR(20) DEFAULT 'Pending' CHECK (payment_status IN ('Pending', 'Paid', 'Failed'))`, `amount` `NUMERIC(10,2) NOT NULL CHECK (amount >= 0)`, `paid_at` `TIMESTAMP DEFAULT CURRENT_TIMESTAMP`)

---

## 4. Data Population & DML Operations

After creating the tables, `online_food_delivery.sql` populates and updates realistic sample data (featuring restaurants in North Cyprus such as **Kyrenia Pizza**, **Lefkosa Shawarma**, and **King Burger**):

- **`INSERT`:** Adds 5 customers, 3 restaurants, 7 menu items (1 later deleted), 3 drivers, 7 orders, 12 order item records, and 7 payment records.
- **`UPDATE`:**
  - Updated `King Burger` rating to `4.6`.
  - Increased all menu item prices for restaurant `3` (`King Burger`) by `10%` using `ROUND(price * 1.10, 2)`.
  - Marked `Crispy Fries` as unavailable (`is_available = FALSE`).
  - Marked driver `1` as unavailable (`is_available = FALSE`).
- **`DELETE`:** Removed `Garlic Bread` from `menu_items`.

### Final Row Counts
| Table | Rows |
| :--- | :---: |
| `customers` | 5 |
| `restaurants` | 3 |
| `menu_items` | 6 |
| `drivers` | 3 |
| `orders` | 7 |
| `order_items` | 12 |
| `payments` | 7 |

---

## 5. How to Run

1. Open **Supabase** and go to the **SQL Editor**.
2. Paste and run [`online_food_delivery.sql`](./online_food_delivery.sql) once to drop any previous version of these tables, recreate the schema, insert sample data, and apply all `UPDATE`/`DELETE` operations.
