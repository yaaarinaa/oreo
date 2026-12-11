CREATE ROLE operator_role WITH LOGIN PASSWORD 'password123';
GRANT USAGE ON SCHEMA service_center TO operator_role;
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO operator_role;
GRANT INSERT, UPDATE ON service_center.repair_orders TO operator_role;
GRANT INSERT, UPDATE ON service_center.order_services TO operator_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO operator_role;

CREATE ROLE observer_role WITH LOGIN PASSWORD 'password123';
GRANT USAGE ON SCHEMA service_center TO observer_role;
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO observer_role;

REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
