-- sql/07_indexes.sql
-- Создание индексов для оптимизации запросов

-- Индекс 1 (I01): Для быстрого поиска заказов по статусу
-- Поможет запросу WHERE status = 'in_progress'
CREATE INDEX idx_repair_orders_status 
ON service_center.repair_orders(status);

-- Индекс 2 (I02): Составной индекс для поиска по устройству и дате
-- Поможет запросу WHERE device_id = 15 AND received_at > ...
-- Порядок важен: сначала колонка с точным совпадением (device_id), потом с диапазоном (received_at)
CREATE INDEX idx_repair_orders_device_date 
ON service_center.repair_orders(device_id, received_at);

-- Индекс 3 (I03): Для поиска услуг по названию (часто используется в JOIN и поиске)
CREATE INDEX idx_services_name 
ON service_center.services(name);