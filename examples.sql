
DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    email TEXT NOT NULL,
    status TEXT NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL
);

INSERT INTO orders (customer_id, email, status, total_amount, created_at)
SELECT
    (random() * 50000)::INT + 1,
    'user' || g || '@example.com',
    CASE WHEN g % 20 = 0 THEN 'pending' ELSE 'completed' END,
    round((random() * 500)::NUMERIC, 2),
    NOW() - (random() * INTERVAL '365 days')
FROM generate_series(1, 200000) AS g;

ANALYZE orders;

CREATE INDEX idx_orders_created_at ON orders (created_at);

EXPLAIN ANALYZE
SELECT id, total_amount
FROM orders
WHERE EXTRACT(YEAR FROM created_at) = 2026
  AND EXTRACT(MONTH FROM created_at) = 11;

EXPLAIN ANALYZE
SELECT id, total_amount
FROM orders
WHERE created_at >= '2026-11-01 00:00:00+00'
  AND created_at < '2026-12-01 00:00:00+00';
CREATE INDEX idx_orders_email ON orders (email);

EXPLAIN ANALYZE
SELECT id, status
FROM orders
WHERE LOWER(email) = 'user1000@example.com';

CREATE INDEX idx_orders_lower_email ON orders (LOWER(email));

EXPLAIN ANALYZE
SELECT id, status
FROM orders
WHERE LOWER(email) = 'user1000@example.com';

CREATE INDEX idx_orders_created_status ON orders (created_at, status);

EXPLAIN ANALYZE
SELECT id, total_amount
FROM orders
WHERE status = 'pending'
  AND created_at >= NOW() - INTERVAL '30 days';

DROP INDEX idx_orders_created_status;
CREATE INDEX idx_orders_status_created ON orders (status, created_at);

EXPLAIN ANALYZE
SELECT id, total_amount
FROM orders
WHERE status = 'pending'
  AND created_at >= NOW() - INTERVAL '30 days';

CREATE INDEX idx_orders_status_full ON orders (status);

DROP INDEX idx_orders_status_full;
CREATE INDEX idx_orders_pending_only ON orders (created_at)
WHERE status = 'pending';

EXPLAIN ANALYZE
SELECT id, customer_id
FROM orders
WHERE status = 'pending'
  AND created_at >= NOW() - INTERVAL '7 days';

CREATE INDEX idx_orders_customer ON orders (customer_id);

EXPLAIN ANALYZE
SELECT total_amount, status
FROM orders
WHERE customer_id = 4200;

DROP INDEX idx_orders_customer;
CREATE INDEX idx_orders_customer_cover
ON orders (customer_id)
INCLUDE (total_amount, status);

VACUUM ANALYZE orders;

EXPLAIN ANALYZE
SELECT total_amount, status
FROM orders
WHERE customer_id = 4200;
