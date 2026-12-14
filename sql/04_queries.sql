-- sql/04_queries.sql

-- Q01: Вывести список всех клиентов с их телефонами (простая выборка)
SELECT id, name, phone FROM service_center.clients;

-- Q02: Вывести все устройства марки 'Apple' (фильтрация WHERE)
SELECT name, device_type, model, serial_number 
FROM service_center.devices 
WHERE brand = 'Apple';

-- Q03: Вывести список всех заказов со статусом 'completed' (фильтрация по статусу из ТЗ)
SELECT id, name, received_at, completion_date 
FROM service_center.repair_orders 
WHERE status = 'completed';

-- Q04: Вывести все заказы и имена клиентов, которым они принадлежат (JOIN 3 таблиц)
SELECT r.id AS order_id, c.name AS client_name, d.name AS device_name, r.status
FROM service_center.repair_orders r
JOIN service_center.devices d ON r.device_id = d.id
JOIN service_center.clients c ON d.client_id = c.id;

-- Q05: Вывести имя сотрудника и количество заказов, которые он ведет (GROUP BY + COUNT)
SELECT e.name AS employee_name, COUNT(r.id) AS total_orders
FROM service_center.employees e
LEFT JOIN service_center.repair_orders r ON e.id = r.employee_id
GROUP BY e.id, e.name
ORDER BY total_orders DESC;

-- Q06: Вывести общую выручку по каждому заказу (JOIN + SUM)
SELECT r.id AS order_id, SUM(os.quantity * os.unit_price) AS total_revenue
FROM service_center.repair_orders r
JOIN service_center.order_services os ON r.id = os.order_id
GROUP BY r.id
ORDER BY total_revenue DESC;

-- Q07: Вывести названия самых популярных услуг (по количеству раз, когда их заказывали)
SELECT s.name AS service_name, SUM(os.quantity) AS times_ordered
FROM service_center.services s
JOIN service_center.order_services os ON s.id = os.service_id
GROUP BY s.id, s.name
ORDER BY times_ordered DESC
LIMIT 3;

-- Q08: Вывести средний чек по завершенным заказам (подзапрос или JOIN + AVG)
SELECT AVG(order_total) AS average_completed_order_cost
FROM (
    SELECT r.id, SUM(os.quantity * os.unit_price) AS order_total
    FROM service_center.repair_orders r
    JOIN service_center.order_services os ON r.id = os.order_id
    WHERE r.status = 'completed'
    GROUP BY r.id
) AS subquery;

-- Q09: Найти клиентов, у которых больше 1 устройства (HAVING)
SELECT c.name AS client_name, COUNT(d.id) AS device_count
FROM service_center.clients c
JOIN service_center.devices d ON c.id = d.client_id
GROUP BY c.id, c.name
HAVING COUNT(d.id) > 1;

-- Q10: Вывести список заказов, в которых есть услуга 'Диагностика' (ID=1)
SELECT r.id AS order_id, r.status, s.name AS service_name
FROM service_center.repair_orders r
JOIN service_center.order_services os ON r.id = os.order_id
JOIN service_center.services s ON os.service_id = s.id
WHERE s.name = 'Диагностика';

-- Q11: поиск клиентов по части имени (ILIKE)
SELECT id, name, phone
FROM service_center.clients
WHERE name ILIKE '%Клиент 1%';

-- Q12: клиенты без заказов
SELECT c.id, c.name
FROM service_center.clients c
LEFT JOIN service_center.devices d ON d.client_id = c.id
LEFT JOIN service_center.repair_orders r ON r.device_id = d.id
WHERE r.id IS NULL;

-- Q13: средняя стоимость заказов, у которых есть позиции
SELECT AVG(order_total) AS avg_order_cost
FROM (
    SELECT r.id, SUM(os.quantity * os.unit_price) AS order_total
    FROM service_center.repair_orders r
    JOIN service_center.order_services os ON os.order_id = r.id
    GROUP BY r.id
) AS sub;

-- Q14: месячная сводка (кол-во заказов и выручка по месяцам)
SELECT 
    DATE_TRUNC('month', r.received_at)::date AS month,
    COUNT(DISTINCT r.id) AS orders_count,
    COALESCE(SUM(os.quantity * os.unit_price), 0) AS revenue
FROM service_center.repair_orders r
LEFT JOIN service_center.order_services os ON os.order_id = r.id
GROUP BY DATE_TRUNC('month', r.received_at)
ORDER BY month;
