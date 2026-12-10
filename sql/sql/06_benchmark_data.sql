-- sql/06_benchmark_data.sql
-- Скрипт генерации нагрузочных данных (до 10 000+ заказов)

BEGIN;

-- Сгенерируем еще 10 000 заказов
INSERT INTO service_center.repair_orders 
(device_id, employee_id, name, received_at, planned_date, completion_date, status, description)
SELECT 
    (i % 30) + 1, -- Привязка к нашим 30 устройствам
    (i % 5) + 1,  -- Привязка к 5 сотрудникам
    'Нагрузочный заказ ' || i,
    CURRENT_DATE - (i % 365), -- Разброс дат в течение года
    CURRENT_DATE - (i % 365) + 3,
    CASE WHEN i % 2 = 0 THEN CURRENT_DATE - (i % 365) + 2 ELSE NULL END,
    CASE 
        WHEN i % 3 = 0 THEN 'completed' 
        WHEN i % 4 = 0 THEN 'cancelled'
        WHEN i % 2 = 0 THEN 'in_progress'
        ELSE 'accepted' 
    END,
    'Тестовое описание для нагрузочного заказа ' || i
FROM generate_series(1, 10000) AS i;

-- Добавим позиции для этих новых заказов (допустим, по 2 позиции на заказ)
-- Сначала узнаем максимальный ID заказа
DO $$
DECLARE
    max_order_id INT;
BEGIN
    SELECT MAX(id) INTO max_order_id FROM service_center.repair_orders;
    
    INSERT INTO service_center.order_services (order_id, service_id, quantity, unit_price)
    SELECT 
        max_order_id - (i / 2), -- Берем ID из только что созданных заказов
        (i % 10) + 1,
        1,
        (SELECT price FROM service_center.services WHERE id = ((i % 10) + 1))
    FROM generate_series(1, 20000) AS i; -- 20000 позиций
END $$;

COMMIT;

-- Обновляем статистику после массовой вставки (ВАЖНО для планировщика!)
ANALYZE service_center.repair_orders;
ANALYZE service_center.order_services;