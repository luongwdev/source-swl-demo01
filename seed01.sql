-- Latency Lab · Video 2 · "Why your API is slow"
-- Run on Postgres 16:  docker run -d --name apidemo-pg -e POSTGRES_PASSWORD=demo -p 127.0.0.1:56543:5432 postgres:16
-- then:                psql postgres://postgres:demo@127.0.0.1:56543/postgres -f seed.sql

DROP TABLE IF EXISTS orders; DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  id      serial PRIMARY KEY,
  name    text NOT NULL,
  email   text NOT NULL,
  country text NOT NULL
);
INSERT INTO customers (name, email, country)
SELECT 'Customer ' || g, 'customer' || g || '@example.com',
       (ARRAY['US','IN','DE','JP','VN'])[1 + (g - 1) % 5]
FROM generate_series(1, 20000) g;

CREATE TABLE orders (
  id          serial PRIMARY KEY,
  customer_id int NOT NULL,            -- deliberately NOT indexed (cause #2)
  total       numeric(10,2) NOT NULL,
  status      text NOT NULL,
  note        text NOT NULL,           -- padding so rows have realistic width
  created_at  timestamp NOT NULL
);
INSERT INTO orders (customer_id, total, status, note, created_at)
SELECT 1 + (g::bigint * 7919) % 20000,
       ((g::bigint * 137) % 136500) / 100.0,
       (ARRAY['paid','shipped','refunded'])[1 + g % 3],
       repeat('lorem ipsum ', 8),
       timestamp '2024-01-01' + ((g % 700) || ' days')::interval
FROM generate_series(1, 1000000) g;

ANALYZE;

-- Cause #2 fix (the benchmark creates it between runs):
-- CREATE INDEX idx_orders_customer ON orders (customer_id);