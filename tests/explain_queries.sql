EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM service_center.repair_orders WHERE status = 'in_progress';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM service_center.repair_orders WHERE device_id = 15 AND received_at > CURRENT_DATE - 30;
