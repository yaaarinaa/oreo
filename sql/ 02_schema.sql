CREATE SCHEMA IF NOT EXISTS service_center;

CREATE TABLE service_center.clients (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(30) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    address TEXT
);

CREATE TABLE service_center.employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    position VARCHAR(80) NOT NULL,
    phone VARCHAR(30),
    email VARCHAR(100) UNIQUE
);

CREATE TABLE service_center.devices (
    id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES service_center.clients(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    device_type VARCHAR(50),
    brand VARCHAR(50),
    model VARCHAR(100),
    serial_number VARCHAR(100) UNIQUE
);

CREATE TABLE service_center.services (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE service_center.repair_orders (
    id SERIAL PRIMARY KEY,
    device_id INT NOT NULL REFERENCES service_center.devices(id) ON DELETE CASCADE,
    employee_id INT REFERENCES service_center.employees(id) ON DELETE SET NULL,
    name VARCHAR(100), 
    received_at DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_date DATE,
    completion_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'accepted',
    description TEXT,
    
    CONSTRAINT chk_status CHECK (status IN ('accepted', 'in_progress', 'completed', 'cancelled')),
    
    CONSTRAINT chk_completion CHECK (status != 'completed' OR completion_date IS NOT NULL)
);

CREATE TABLE service_center.order_services (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES service_center.repair_orders(id) ON DELETE CASCADE, 
    service_id INT NOT NULL REFERENCES service_center.services(id) ON DELETE RESTRICT, 
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0) 
);
