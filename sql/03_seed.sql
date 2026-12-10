-- sql/03_seed.sql
-- Скрипт наполнения базы данных демонстрационными данными

BEGIN; -- Начинаем транзакцию, чтобы при ошибке ничего не сохранилось

-- 1. Сотрудники (5 человек)
INSERT INTO service_center.employees (name, position, phone, email)
VALUES 
('Иванов Иван', 'Старший мастер', '+79001112233', 'ivanov@sc.ru'),
('Петров Петр', 'Мастер', '+79001112244', 'petrov@sc.ru'),
('Сидоров Сидор', 'Мастер', '+79001112255', 'sidorov@sc.ru'),
('Алексеева Анна', 'Менеджер', '+79001112266', 'alekseeva@sc.ru'),
('Смирнов Алексей', 'Стажер', '+79001112277', 'smirnov@sc.ru');

-- 2. Клиенты (20 человек)
INSERT INTO service_center.clients (name, phone, email, address)
SELECT 
    'Клиент ' || i, 
    '+7999' || LPAD(i::text, 7, '0'), 
    'client' || i || '@mail.ru',
    'г. Москва, ул. Тестовая, д. ' || i
FROM generate_series(1, 20) AS i;

-- 3. Устройства (30 штук). Привязываем к первым 20 клиентам (у кого-то будет 2 устройства)
INSERT INTO service_center.devices (client_id, name, device_type, brand, model, serial_number)
SELECT 
    (i % 20) + 1, -- распределяем по клиентам от 1 до 20
    'Устройство ' || i,
    CASE WHEN i % 3 = 0 THEN 'Ноутбук' WHEN i % 3 = 1 THEN 'Смартфон' ELSE 'Планшет' END,
    CASE WHEN i % 2 = 0 THEN 'Apple' ELSE 'Samsung' END,
    'Model-' || i,
    'SN-' || LPAD(i::text, 5, '0')
FROM generate_series(1, 30) AS i;

-- 4. Каталог услуг (10 штук)
INSERT INTO service_center.services (name, description, price)
VALUES 
('Диагностика', 'Выявление неисправности', 500.00),
('Замена экрана смартфона', 'Установка нового дисплея', 5000.00),
('Чистка от пыли', 'Профилактическая чистка ноутбука', 1500.00),
('Замена аккумулятора', 'Установка новой батареи', 2500.00),
('Переустановка ОС', 'Установка Windows/Linux', 1000.00),
('Восстановление данных', 'Извлечение данных с носителя', 3000.00),
('Замена разъема питания', 'Ремонт гнезда зарядки', 2000.00),
('Ремонт материнской платы', 'Пайка компонентов', 4500.00),
('Настройка Wi-Fi', 'Конфигурация сети', 800.00),
('Замена клавиатуры', 'Установка новой клавиатуры', 3500.00);

-- 5. Заказы (50 штук)
-- Даты: случайно от 1 до 30 дней назад. Статусы распределены.
INSERT INTO service_center.repair_orders (device_id, employee_id, name, received_at, planned_date, completion_date, status, description)
SELECT 
    (i % 30) + 1, -- привязка к устройству (1-30)
    (i % 5) + 1,  -- привязка к сотруднику (1-5)
    'Ремонт техники',
    CURRENT_DATE - (i % 30), -- дата приема
    CURRENT_DATE - (i % 30) + 3, -- плановая дата
    CASE WHEN i % 3 = 0 THEN CURRENT_DATE - (i % 30) + 2 ELSE NULL END, -- фактическая дата только для завершенных
    CASE 
        WHEN i % 3 = 0 THEN 'completed' 
        WHEN i % 4 = 0 THEN 'cancelled'
        WHEN i % 2 = 0 THEN 'in_progress'
        ELSE 'accepted' 
    END,
    'Описание поломки для заказа ' || i
FROM generate_series(1, 50) AS i;

-- 6. Позиции заказов (100 штук)
-- Каждый заказ (1-50) имеет 2 позиции (итого 100). Выбираем случайную услугу (1-10)
INSERT INTO service_center.order_services (order_id, service_id, quantity, unit_price)
SELECT 
    (i / 2) + 1, -- order_id от 1 до 50
    (i % 10) + 1, -- service_id от 1 до 10
    (i % 2) + 1,  -- quantity 1 или 2
    (SELECT price FROM service_center.services WHERE id = ((i % 10) + 1)) -- берем цену из каталога
FROM generate_series(1, 100) AS i;

COMMIT; -- Фиксируем транзакцию