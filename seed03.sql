-- docker run -d --name cachedemo-pg -e POSTGRES_PASSWORD=demo -p 127.0.0.1:56544:5432 postgres:16
-- docker run -d --name cachedemo-redis -p 127.0.0.1:56380:6379 redis:7-alpine
-- psql postgres://postgres:demo@127.0.0.1:56544/postgres -f seed.sql

DROP TABLE IF EXISTS reviews; DROP TABLE IF EXISTS products; DROP TABLE IF EXISTS accounts;
CREATE TABLE products (id serial PRIMARY KEY, name text NOT NULL, price numeric(10,2) NOT NULL, version int NOT NULL DEFAULT 1);
INSERT INTO products (name, price) SELECT 'Product ' || g, 10 + (g % 90) FROM generate_series(1, 1000) g;
-- reviews: 2M rows, no index on product_id, so the product page aggregate is expensive (~40-60 ms)
CREATE TABLE reviews (id serial PRIMARY KEY, product_id int NOT NULL, rating int NOT NULL, body text NOT NULL);
INSERT INTO reviews (product_id, rating, body)
SELECT 1 + (g::bigint * 7919) % 1000, (ARRAY[3,4,4,5,5])[1 + (g / 1000) % 5], repeat('great product ', 4) FROM generate_series(1, 2000000) g;
CREATE TABLE accounts (id int PRIMARY KEY, name text NOT NULL, email text NOT NULL, balance numeric(10,2) NOT NULL);
INSERT INTO accounts VALUES (1, 'Alice', 'alice@example.com', 1250.00), (2, 'Bob', 'bob@example.com', 37.50);
UPDATE products SET name = 'Mechanical Keyboard', price = 29.00 WHERE id = 42;
ANALYZE;