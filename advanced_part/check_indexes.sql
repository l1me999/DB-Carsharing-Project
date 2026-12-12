SET enable_seqscan = off;

-- Запрос 1.

EXPLAIN ANALYZE
SELECT 
    c.car_id,
    c.plate_number,
    cm.brand,
    cm.model_name,
    cc.class_name,
    c.fuel_level,
    c.latitude,
    c.longitude
FROM carsharing.car c
JOIN carsharing.car_model cm ON c.model_id = cm.model_id
JOIN carsharing.car_class cc ON cm.class_id = cc.class_id
WHERE c.status = 'free'
ORDER BY cc.class_name, c.fuel_level DESC;

-- Запрос 2.

EXPLAIN ANALYZE
SELECT
    c.client_id,
    c.first_name,
    c.last_name,
    c.birth_date,
    dl.expiry_date,
    dl.license_number
FROM carsharing.client c
JOIN carsharing.driver_license dl ON c.client_id = dl.client_id
WHERE dl.expiry_date <= CURRENT_DATE + INTERVAL '2 year'
ORDER BY dl.expiry_date;

-- Запрос 3.

EXPLAIN ANALYZE
SELECT
    c.client_id,
    c.first_name,
    c.last_name,
    c.phone,
    SUM(f.amount) AS unpaid_fine_amount
FROM carsharing.client c
JOIN carsharing.booking b ON c.client_id = b.client_id
JOIN carsharing.trip t ON b.booking_id = t.booking_id
JOIN carsharing.fine f ON t.trip_id = f.trip_id
WHERE f.status = 'unpaid'
GROUP BY c.client_id, c.first_name, c.last_name, c.phone
ORDER BY unpaid_fine_amount DESC;

-- Запрос 4.

EXPLAIN ANALYZE
SELECT
    cc.class_name,
    COUNT(t.trip_id) AS total_trips,
    SUM(t.total_cost) AS total_amount
FROM carsharing.car_class cc
JOIN carsharing.car_model cm ON cc.class_id = cm.class_id
JOIN carsharing.car c ON cm.model_id = c.model_id
JOIN carsharing.booking b ON c.car_id = b.car_id
JOIN carsharing.trip t ON b.booking_id = t.booking_id
WHERE t.end_time IS NOT NULL
GROUP BY cc.class_name
ORDER BY total_amount DESC;

-- Запрос 5.

EXPLAIN ANALYZE
SELECT
    c.car_id,
    cm.brand,
    cm.model_name,
    cc.class_name,
    m.end_date,
    m.cost
FROM carsharing.car c
JOIN carsharing.car_model cm ON c.model_id = cm.model_id
JOIN carsharing.car_class cc ON cm.class_id = cc.class_id
JOIN carsharing.maintenance m ON c.car_id = m.car_id
ORDER BY cc.class_name, m.cost DESC;

-- Запрос 6.

EXPLAIN ANALYZE
SELECT
    trip_id,
    total_cost
FROM carsharing.trip 
WHERE end_time IS NOT NULL AND total_cost > (SELECT AVG(total_cost) FROM carsharing.trip WHERE end_time IS NOT NULL)
ORDER BY total_cost DESC;

-- Запрос 7.

EXPLAIN ANALYZE
SELECT
    c.car_id,
    cm.model_name,
    c.mileage
FROM carsharing.car c
JOIN carsharing.car_model cm ON c.model_id = cm.model_id
WHERE c.mileage > (SELECT AVG(c2.mileage) FROM carsharing.car c2 WHERE c2.model_id = c.model_id)
ORDER BY cm.model_name, c.mileage DESC;

-- Запрос 8.

EXPLAIN ANALYZE
SELECT
    c.client_id,
    c.first_name,
    c.last_name
FROM carsharing.client c
WHERE EXISTS (
    SELECT 1
    FROM carsharing.booking b
    JOIN carsharing.trip t ON b.booking_id = t.booking_id
    JOIN carsharing.fine f ON t.trip_id = f.trip_id
    WHERE b.client_id = c.client_id
)
ORDER BY c.client_id;

-- Запрос 9.

EXPLAIN ANALYZE
SELECT
    cc.class_name,
    t.tariff_id,
    t.tariff_name,
    t.price_per_minute
FROM carsharing.tariff t
JOIN carsharing.car_class cc ON t.class_id = cc.class_id
WHERE t.is_active = 'true' AND t.price_per_minute = (
    SELECT MAX(t2.price_per_minute)
    FROM carsharing.tariff t2
    WHERE t2.class_id = t.class_id AND t2.is_active = 'true'
)
ORDER BY t.price_per_minute DESC;

-- Запрос 10.

EXPLAIN ANALYZE
SELECT
    t.trip_id,
    t.booking_id,
    t.start_time,
    t.end_time,
    t.total_cost,
    p.status
FROM carsharing.trip t
JOIN carsharing.payment p ON t.trip_id = p.trip_id
WHERE t.end_time IS NOT NULL AND NOT EXISTS (
    SELECT 1
    FROM carsharing.payment p2
    WHERE p2.trip_id = t.trip_id AND p2.status = 'paid'
)
ORDER BY t.end_time DESC;

-- Запрос 11.

EXPLAIN ANALYZE
SELECT
    c.client_id,
    c.first_name,
    c.last_name,
    t.trip_id,
    t.start_time,
    ROW_NUMBER() OVER (PARTITION BY c.client_id ORDER BY t.start_time, t.trip_id) AS trip_number
FROM carsharing.client c
JOIN carsharing.booking b ON c.client_id = b.client_id
JOIN carsharing.trip t ON b.booking_id = t.booking_id
ORDER BY c.client_id, trip_number;

-- Запрос 12.

EXPLAIN ANALYZE
SELECT
    fine_id,
    fine_type,
    amount,
    COUNT(*) OVER (PARTITION BY fine_type) AS count_fines_of_this_type,
    DENSE_RANK() OVER (PARTITION BY fine_type ORDER BY amount DESC) AS fine_rank
FROM carsharing.fine
ORDER BY fine_type, fine_rank, fine_id;

-- Запрос 13.

EXPLAIN ANALYZE
SELECT
    cc.class_name,
    t.tariff_id,
    t.tariff_name,
    t.price_per_minute,
    AVG(t.price_per_minute) OVER (PARTITION BY cc.class_id) AS avg_price_per_minute
FROM carsharing.tariff t
JOIN carsharing.car_class cc ON t.class_id = cc.class_id
WHERE t.is_active = 'true'
ORDER BY cc.class_name, t.price_per_minute;

-- Запрос 14.

EXPLAIN ANALYZE
SELECT
    c.car_id,
    c.plate_number,
    m.maintenance_type,
    SUM(m.cost) OVER (PARTITION BY m.car_id) AS total_maintenance_cost
FROM carsharing.maintenance m
JOIN carsharing.car c ON m.car_id = c.car_id
ORDER BY total_maintenance_cost DESC;

-- Запрос 15.

EXPLAIN ANALYZE
SELECT
    c.car_id,
    cm.model_name,
    c.mileage,
    MIN(c.mileage) OVER (PARTITION BY c.model_id) AS min_mileage,
    MAX(c.mileage) OVER (PARTITION BY c.model_id) AS max_mileage
FROM carsharing.car c
JOIN carsharing.car_model cm ON c.model_id = cm.model_id
ORDER BY cm.model_name, c.mileage;
