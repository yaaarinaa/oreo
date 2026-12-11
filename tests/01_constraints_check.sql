-- Тест 1: Ошибка при завершении без даты
UPDATE service_center.repair_orders SET status = 'completed', completion_date = NULL WHERE id = 1;
-- Тест 2: Ошибка при отрицательной цене
INSERT INTO service_center.services (name, price) VALUES ('Ошибка', -100);
