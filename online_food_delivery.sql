DROP TABLE IF EXISTS payments, order_items, orders, menu_items, drivers, restaurants, customers CASCADE;

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE restaurants (
    restaurant_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    cuisine_type VARCHAR(50),
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    rating NUMERIC(2,1) CHECK (rating >= 0 AND rating <= 5)
);

CREATE TABLE menu_items (
    item_id SERIAL PRIMARY KEY,
    restaurant_id INT NOT NULL REFERENCES restaurants(restaurant_id) ON DELETE CASCADE,
    item_name VARCHAR(100) NOT NULL,
    description TEXT,
    price NUMERIC(8,2) NOT NULL CHECK (price > 0),
    is_available BOOLEAN DEFAULT TRUE
);

CREATE TABLE drivers (
    driver_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    vehicle_type VARCHAR(30) NOT NULL,
    is_available BOOLEAN DEFAULT TRUE
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    restaurant_id INT NOT NULL REFERENCES restaurants(restaurant_id),
    driver_id INT REFERENCES drivers(driver_id),
    delivery_address TEXT NOT NULL,
    total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
    order_status VARCHAR(20) DEFAULT 'Pending'
        CHECK (order_status IN ('Pending', 'Preparing', 'On the way', 'Delivered', 'Cancelled')),
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    item_id INT NOT NULL REFERENCES menu_items(item_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(8,2) NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INT UNIQUE NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    payment_method VARCHAR(20) NOT NULL CHECK (payment_method IN ('Cash', 'Card', 'Wallet')),
    payment_status VARCHAR(20) DEFAULT 'Pending' CHECK (payment_status IN ('Pending', 'Paid', 'Failed')),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO customers (full_name, email, phone, address) VALUES
    ('Ahmed Ali', 'ahmed@example.com', '0501234567', 'Downtown St, Apt 4'),
    ('Sara Mahmoud', 'sara@example.com', '0502345678', 'University Ave, Bldg 9'),
    ('Khaled Nasser', 'khaled@example.com', '0503456789', 'Marina Rd, Villa 12');

INSERT INTO restaurants (name, cuisine_type, phone, address, rating) VALUES
    ('Domino''s Pizza', 'Italian', '0509876543', 'Main Ave 12', 4.5),
    ('Tat More', 'Arabic', '0508765432', 'Center St 8', 4.8),
    ('King Burger', 'American', '0507654321', 'Park Rd 21', 4.2);

INSERT INTO menu_items (restaurant_id, item_name, description, price) VALUES
    (1, 'Margherita Pizza', 'Classic cheese and tomato', 12.50),
    (1, 'Pepperoni Pizza', 'Beef pepperoni with mozzarella', 15.00),
    (2, 'Chicken Shawarma Meal', 'Wrap with fries and garlic sauce', 8.00),
    (2, 'Meat Shawarma Plate', 'Grilled meat with rice and salad', 13.00),
    (3, 'Classic Beef Burger', 'Grilled beef patty with cheddar', 10.50),
    (3, 'Crispy Fries', 'Salted golden potato fries', 4.00);

INSERT INTO drivers (full_name, phone, vehicle_type) VALUES
    ('Omar Hassan', '0505554433', 'Motorcycle'),
    ('Youssef Salem', '0504443322', 'Car'),
    ('Tariq Adel', '0503332211', 'Bicycle');

INSERT INTO orders (customer_id, restaurant_id, driver_id, delivery_address, total_amount, order_status) VALUES
    (1, 1, 1, 'Downtown St, Apt 4', 40.00, 'Delivered'),
    (2, 2, 2, 'University Ave, Bldg 9', 29.00, 'On the way'),
    (3, 3, NULL, 'Marina Rd, Villa 12', 25.00, 'Pending');

INSERT INTO order_items (order_id, item_id, quantity, unit_price) VALUES
    (1, 1, 2, 12.50), (1, 2, 1, 15.00),
    (2, 3, 2, 8.00),  (2, 4, 1, 13.00),
    (3, 5, 2, 10.50), (3, 6, 1, 4.00);

INSERT INTO payments (order_id, payment_method, payment_status, amount) VALUES
    (1, 'Card', 'Paid', 40.00),
    (2, 'Wallet', 'Paid', 29.00),
    (3, 'Cash', 'Pending', 25.00);

INSERT INTO customers (full_name, email, phone, address) VALUES
    ('Lina Hasan', 'lina@gmail.com', '+90 533 456 7890', 'Kyrenia, North Cyprus'),
    ('Mohammed Fares', 'mfares@gmail.com', '+90 542 567 8901', 'Lefkosa, North Cyprus');

INSERT INTO menu_items (restaurant_id, item_name, description, price) VALUES
    (1, 'Garlic Bread', 'Toasted bread with garlic butter', 5.00);

INSERT INTO orders (customer_id, restaurant_id, driver_id, delivery_address, total_amount, order_status, order_date) VALUES
    (1, 2, 3, 'Kyrenia, North Cyprus', 21.00, 'Delivered', '2026-12-01 12:30:00'),
    (4, 1, 1, 'Kyrenia, North Cyprus', 30.00, 'Delivered', '2026-12-05 19:15:00'),
    (2, 3, NULL, 'Lefkosa, North Cyprus', 18.50, 'Cancelled', '2026-12-08 14:00:00'),
    (1, 1, 1, 'Kyrenia, North Cyprus', 37.50, 'Preparing', '2026-12-10 20:45:00');

INSERT INTO order_items (order_id, item_id, quantity, unit_price) VALUES
    (4, 3, 1, 8.00),  (4, 4, 1, 13.00), (5, 2, 2, 15.00),
    (6, 5, 1, 10.50), (6, 6, 2, 4.00),  (7, 1, 3, 12.50);

INSERT INTO payments (order_id, payment_method, payment_status, amount, paid_at) VALUES
    (4, 'Wallet', 'Paid', 21.00, '2026-12-01 12:35:00'),
    (5, 'Card', 'Paid', 30.00, '2026-12-05 19:20:00'),
    (6, 'Card', 'Failed', 18.50, NULL),
    (7, 'Cash', 'Pending', 37.50, NULL);

UPDATE restaurants SET rating = 4.6 WHERE name = 'King Burger';
UPDATE menu_items SET price = ROUND(price * 1.10, 2) WHERE restaurant_id = 3;
UPDATE menu_items SET is_available = FALSE WHERE item_name = 'Crispy Fries';
UPDATE drivers SET is_available = FALSE WHERE driver_id = 1;
DELETE FROM menu_items WHERE item_name = 'Garlic Bread';

SELECT * FROM customers ORDER BY customer_id;
SELECT * FROM restaurants ORDER BY restaurant_id;
SELECT * FROM menu_items ORDER BY item_id;
SELECT * FROM drivers ORDER BY driver_id;
SELECT * FROM orders ORDER BY order_id;
SELECT * FROM order_items ORDER BY order_item_id;
SELECT * FROM payments ORDER BY payment_id;

SELECT MIN(price) AS min_price, MAX(price) AS max_price,
       ROUND(AVG(price), 2) AS avg_price,
       CEIL(AVG(price)) AS ceil_avg_price, FLOOR(AVG(price)) AS floor_avg_price
FROM menu_items;

SELECT o.order_id, c.full_name AS customer, r.name AS restaurant,
       o.total_amount, o.order_status, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
ORDER BY o.order_date, o.order_id;

SELECT r.name AS restaurant, COUNT(o.order_id) AS number_of_orders,
       SUM(o.total_amount) AS total_revenue
FROM restaurants r
JOIN orders o ON r.restaurant_id = o.restaurant_id
WHERE o.order_status <> 'Cancelled'
GROUP BY r.name
ORDER BY total_revenue DESC;

SELECT c.full_name, COUNT(o.order_id) AS number_of_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.full_name
ORDER BY number_of_orders DESC;

SELECT m.item_name, r.name AS restaurant, SUM(oi.quantity) AS total_sold
FROM order_items oi
JOIN menu_items m ON oi.item_id = m.item_id
JOIN restaurants r ON m.restaurant_id = r.restaurant_id
GROUP BY m.item_name, r.name
ORDER BY total_sold DESC, m.item_name
LIMIT 3;

SELECT d.full_name AS driver, d.vehicle_type, COUNT(o.order_id) AS delivered_orders
FROM drivers d
JOIN orders o ON d.driver_id = o.driver_id
WHERE o.order_status = 'Delivered'
GROUP BY d.full_name, d.vehicle_type
HAVING COUNT(o.order_id) >= 1
ORDER BY delivered_orders DESC;

SELECT c.full_name, c.email
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id
);

SELECT name, cuisine_type, rating
FROM restaurants
WHERE rating > (SELECT AVG(rating) FROM restaurants);

SELECT UPPER(full_name) AS customer_name,
       SPLIT_PART(email, '@', 2) AS email_domain,
       LENGTH(full_name) AS name_length
FROM customers
ORDER BY name_length DESC;

SELECT order_id,
       TO_CHAR(order_date, 'DD Month YYYY') AS order_day,
       EXTRACT(DOW FROM order_date) AS day_of_week,
       EXTRACT(HOUR FROM order_date) AS order_hour
FROM orders
ORDER BY order_date, order_id;

SELECT order_id, total_amount,
       CASE
           WHEN total_amount < 20 THEN 'Small'
           WHEN total_amount < 35 THEN 'Medium'
           ELSE 'Large'
       END AS order_size
FROM orders
ORDER BY total_amount;

SELECT r.name AS restaurant, o.order_id, o.total_amount,
       RANK() OVER (PARTITION BY r.name ORDER BY o.total_amount DESC) AS rank_in_restaurant
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
ORDER BY r.name, rank_in_restaurant;

SELECT o.order_id, o.total_amount,
       SUM(oi.quantity * oi.unit_price) AS calculated_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.total_amount
ORDER BY o.order_id;

SELECT r.name AS restaurant,
       ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM restaurants r
JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.name
ORDER BY avg_order_value DESC;

SELECT order_status, COUNT(order_id) AS number_of_orders
FROM orders
GROUP BY order_status
ORDER BY number_of_orders DESC;

SELECT r.cuisine_type,
       COUNT(DISTINCT o.customer_id) AS distinct_customers,
       SUM(o.total_amount) AS delivered_revenue
FROM restaurants r
JOIN orders o ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'Delivered'
GROUP BY r.cuisine_type
ORDER BY delivered_revenue DESC;

SELECT order_id, total_amount
FROM orders
WHERE total_amount > (SELECT AVG(total_amount) FROM orders)
ORDER BY total_amount DESC;

SELECT customer_id, full_name,
       created_at::date AS registered_date,
       (CURRENT_DATE - created_at::date) AS days_since_registration
FROM customers
ORDER BY customer_id;

SELECT payment_method, payment_status,
       COUNT(payment_id) AS payment_count,
       SUM(amount) AS total_amount
FROM payments
GROUP BY payment_method, payment_status
ORDER BY payment_status, payment_method;

SELECT p.payment_id, p.order_id, c.full_name AS customer,
       p.payment_method, p.payment_status, p.amount, p.paid_at
FROM payments p
JOIN orders o ON p.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE p.payment_status IN ('Pending', 'Failed')
ORDER BY p.order_id;
