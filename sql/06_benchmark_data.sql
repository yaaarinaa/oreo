-- sql/06_benchmark_data.sql
-- Генерация нагрузочных данных (10 000 заказов)

BEGIN;

INSERT INTO service_center.repair_orders 
(device_id, employee_id, name, received_at, planned_date, completion_date, status, description)
SELECT 
    (i % 30) + 1,
    (i % 5) + 1,
    'Нагрузочный заказ ' || i,
    received_at,
    received_at + 3,
    CASE WHEN status = 'completed' THEN received_at + 2 ELSE NULL END,
    status,
    'Тестовое описание для нагрузочного заказа ' || i
FROM (
    SELECT 
        i,
        CURRENT_DATE - (i % 365) AS received_at,
        CASE 
            WHEN i % 3 = 0 THEN 'completed' 
            WHEN i % 4 = 0 THEN 'cancelled'
            WHEN i % 2 = 0 THEN 'in_progress'
            ELSE 'accepted' 
        END AS status
    FROM generate_series(1, 10000) AS i
) AS src;

-- Позиции привязываем к реально созданным заказам
INSERT INTO service_center.order_services (order_id, service_id, quantity, unit_price)
SELECT 
    r.id,
    (row_number() OVER (ORDER BY r.id, g.n) % 10) + 1,
    1,
    s.price
FROM service_center.repair_orders r
CROSS JOIN generate_series(1, 2) AS g(n)
JOIN service_center.services s ON s.id = ((r.id + g.n) % 10) + 1
WHERE r.name LIKE 'Нагрузочный заказ %';

COMMIT;

ANALYZE service_center.repair_orders;
ANALYZE service_center.order_services;
