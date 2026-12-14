BEGIN;

WITH new_client AS (
    INSERT INTO service_center.clients (name, phone)
    VALUES ('Новый Клиент', '+79998887766')
    RETURNING id
), new_device AS (
    INSERT INTO service_center.devices (client_id, name, device_type)
    SELECT id, 'Новый Ноутбук', 'Ноутбук' FROM new_client
    RETURNING id
), new_order AS (
    INSERT INTO service_center.repair_orders (device_id, employee_id, name, status)
    SELECT id, 1, 'Срочный ремонт', 'accepted' FROM new_device
    RETURNING id
)
INSERT INTO service_center.order_services (order_id, service_id, quantity, unit_price)
SELECT o.id, s.id, 1, s.price
FROM new_order o
JOIN service_center.services s ON s.name = 'Диагностика';

COMMIT;
-- D02: Изменение тестовой записи (UPDATE)
-- Сценарий: Мастер завершил ремонт.

BEGIN;

UPDATE service_center.repair_orders 
SET status = 'completed', 
    completion_date = CURRENT_DATE 
WHERE id = 51;

COMMIT;


-- D03: Удаление тестовой записи и отмена изменения (ROLLBACK)
-- Сценарий: Ошибочно создали заказ, хотим удалить, но понимаем, что он нужен.

BEGIN;

-- Удаляем созданный ранее заказ (каскадно удалятся его позиции)
DELETE FROM service_center.repair_orders WHERE id = 51;

-- Проверяем, что он удален (должно вернуть 0 строк)
SELECT * FROM service_center.repair_orders WHERE id = 51;

-- Ой, мы передумали! Откатываем транзакцию.
ROLLBACK;

-- Проверяем снова (заказ снова на месте)
SELECT * FROM service_center.repair_orders WHERE id = 51;


-- D04: Попытка нарушения бизнес-правила (Транзакция с ошибкой)
-- Сценарий: Пытаемся завершить заказ, но забываем указать дату.

BEGIN;

-- Этот запрос вызовет ОШИБКУ из-за нашего CHECK ограничения (chk_completion)
UPDATE service_center.repair_orders 
SET status = 'completed', 
    completion_date = NULL 
WHERE id = 1;

-- В PostgreSQL после ошибки транзакция переходит в состояние "aborted".
-- Чтобы продолжить работу, нужно сделать ROLLBACK.
ROLLBACK; 
