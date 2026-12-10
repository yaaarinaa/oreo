-- sql/05_dml_transactions.sql

-- ==========================================
-- D01: Создание заказа с позициями в транзакции (COMMIT)
-- Сценарий: Принимаем новое устройство в ремонт и сразу добавляем услугу.
-- ==========================================
BEGIN;

-- 1. Создаем нового клиента
INSERT INTO service_center.clients (name, phone) 
VALUES ('Новый Клиент', '+79998887766') RETURNING id; 
-- (Допустим, он получил id = 21)

-- 2. Создаем ему устройство
INSERT INTO service_center.devices (client_id, name, device_type) 
VALUES (21, 'Новый Ноутбук', 'Ноутбук') RETURNING id;
-- (Допустим, устройство получило id = 31)

-- 3. Создаем заказ
INSERT INTO service_center.repair_orders (device_id, employee_id, name, status) 
VALUES (31, 1, 'Срочный ремонт', 'accepted') RETURNING id;
-- (Допустим, заказ получил id = 51)

-- 4. Добавляем услугу в заказ
INSERT INTO service_center.order_services (order_id, service_id, quantity, unit_price) 
VALUES (51, 1, 1, 500.00);

COMMIT; -- Сохраняем все 4 шага навсегда

-- ==========================================
-- D02: Изменение тестовой записи (UPDATE)
-- Сценарий: Мастер завершил ремонт.
-- ==========================================
BEGIN;

UPDATE service_center.repair_orders 
SET status = 'completed', 
    completion_date = CURRENT_DATE 
WHERE id = 51;

COMMIT;

-- ==========================================
-- D03: Удаление тестовой записи и отмена изменения (ROLLBACK)
-- Сценарий: Ошибочно создали заказ, хотим удалить, но понимаем, что он нужен.
-- ==========================================
BEGIN;

-- Удаляем созданный ранее заказ (каскадно удалятся его позиции)
DELETE FROM service_center.repair_orders WHERE id = 51;

-- Проверяем, что он удален (должно вернуть 0 строк)
SELECT * FROM service_center.repair_orders WHERE id = 51;

-- Ой, мы передумали! Откатываем транзакцию.
ROLLBACK;

-- Проверяем снова (заказ снова на месте)
SELECT * FROM service_center.repair_orders WHERE id = 51;

-- ==========================================
-- D04: Попытка нарушения бизнес-правила (Транзакция с ошибкой)
-- Сценарий: Пытаемся завершить заказ, но забываем указать дату.
-- ==========================================
BEGIN;

-- Этот запрос вызовет ОШИБКУ из-за нашего CHECK ограничения (chk_completion)
UPDATE service_center.repair_orders 
SET status = 'completed', 
    completion_date = NULL 
WHERE id = 1;

-- В PostgreSQL после ошибки транзакция переходит в состояние "aborted".
-- Чтобы продолжить работу, нужно сделать ROLLBACK.
ROLLBACK; 