CREATE DATABASE la_mesa_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE la_mesa_db;
SHOW TABLES;

CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE -- 'Administrador', 'Cajero', 'Mozo'
);

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    dni CHAR(8) NOT NULL UNIQUE,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    username VARCHAR(30) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    shift VARCHAR(20) NOT NULL,
    role_id INT NOT NULL,
    status VARCHAR(15) NOT NULL DEFAULT 'Activo',
    CONSTRAINT fk_employees_role FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE dishes (
    dish_id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(15) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    image_url VARCHAR(150) DEFAULT 'default_dish.jpg',
    status VARCHAR(15) NOT NULL DEFAULT 'Disponible',
    CONSTRAINT fk_dishes_category FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE dining_tables (
    table_id INT AUTO_INCREMENT PRIMARY KEY,
    table_number VARCHAR(20) NOT NULL UNIQUE,
    capacity INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Libre'
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    table_id INT NOT NULL,
    employee_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    subtotal DECIMAL(10,2) NOT NULL,
    tax DECIMAL(10,2) NOT NULL,
    total DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'En Atención',
    CONSTRAINT fk_orders_table FOREIGN KEY (table_id) REFERENCES dining_tables(table_id),
    CONSTRAINT fk_orders_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE order_details (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    dish_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    line_total DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_order_details_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_details_dish FOREIGN KEY (dish_id) REFERENCES dishes(dish_id)
);

CREATE TABLE receipts (
    receipt_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    receipt_type VARCHAR(20) NOT NULL,
    receipt_number VARCHAR(20) NOT NULL UNIQUE,
    payment_method VARCHAR(30) NOT NULL,
    issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(15) NOT NULL DEFAULT 'Pagado',
    CONSTRAINT fk_receipts_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Roles
INSERT INTO roles (name) VALUES ('Administrador'), ('Cajero'), ('Mozo');

-- Employees
INSERT INTO employees (dni, first_name, last_name, username, password, shift, role_id, status) VALUES
('70123456', 'Erika', 'Vidal', 'evidal', '123456', 'Mañana', 1, 'Activo'),
('70234567', 'Carlos', 'Mendoza', 'cmendoza', '123456', 'Tarde', 2, 'Activo'),
('70345678', 'Lucía', 'Paredes', 'lparedes', '123456', 'Tarde', 3, 'Activo'),
('70456789', 'Jorge', 'Quispe', 'jquispe', '123456', 'Noche', 3, 'Activo');

-- Categories
INSERT INTO categories (name) VALUES 
('Entradas'), ('Platos de Fondo'), ('Bebidas'), ('Postres');

-- Dishes
INSERT INTO dishes (code, name, category_id, price, image_url, status) VALUES
('PLT-001', 'Lomo Saltado Clásico', 2, 38.00, 'lomo_saltado.jpg', 'Disponible'),
('PLT-002', 'Ají de Gallina', 2, 32.00, 'aji_gallina.jpg', 'Disponible'),
('PLT-003', 'Arroz con Pato', 2, 44.00, 'arroz_pato.jpg', 'Agotado'),
('ENT-001', 'Ceviche Clásico', 1, 32.00, 'ceviche.jpg', 'Disponible'),
('ENT-002', 'Causa Limeña de Pollo', 1, 24.00, 'causa_limena.jpg', 'Disponible'),
('ENT-003', 'Anticuchos de Corazón', 1, 28.00, 'anticuchos.jpg', 'Agotado'),
('BEB-001', 'Chicha Morada (Jarra 1L)', 3, 18.00, 'chicha_morada.jpg', 'Disponible'),
('POS-001', 'Suspiro a la Limeña', 4, 16.00, 'suspiro_limena.jpg', 'Disponible');

-- Dining Tables
INSERT INTO dining_tables (table_number, capacity, status) VALUES
('Mesa 01', 4, 'Ocupada'),
('Mesa 02', 4, 'Libre'),
('Mesa 03', 2, 'Libre'),
('Mesa 04', 4, 'Libre'),
('Mesa 05', 6, 'Libre'),
('Mesa 06', 4, 'Mantenimiento'),
('Mesa 07', 4, 'Libre'),
('Para Llevar', 0, 'Libre');

-- Orders (4 Paid for Reports + 1 In Progress for POS)
INSERT INTO orders (table_id, employee_id, order_date, subtotal, tax, total, status) VALUES
(4, 2, '2026-12-04 19:04:00', 106.78, 19.22, 126.00, 'Pagado'),
(2, 3, '2026-12-04 18:42:00', 181.36, 32.64, 214.00, 'Pagado'),
(7, 2, '2026-12-04 18:15:00', 74.58, 13.42, 88.00, 'Pagado'),
(8, 4, '2026-12-04 17:50:00', 45.76, 8.24, 54.00, 'Pagado'),
(1, 4, '2026-12-04 19:15:00', 54.24, 9.76, 64.00, 'En Atención');

-- Order Details
INSERT INTO order_details (order_id, dish_id, quantity, unit_price, line_total) VALUES
-- Order 1 (Total 126.00)
(1, 1, 2, 38.00, 76.00),
(1, 4, 1, 32.00, 32.00),
(1, 7, 1, 18.00, 18.00),
-- Order 2 (Total 214.00)
(2, 1, 3, 38.00, 114.00),
(2, 2, 2, 32.00, 64.00),
(2, 7, 2, 18.00, 36.00),
-- Order 3 (Total 88.00)
(3, 4, 2, 32.00, 64.00),
(3, 5, 1, 24.00, 24.00),
-- Order 4 (Total 54.00)
(4, 1, 1, 38.00, 38.00),
(4, 8, 1, 16.00, 16.00),
-- Order 5 (In Progress - Total 64.00)
(5, 2, 2, 32.00, 64.00);

-- Receipts (for the 4 paid orders)
INSERT INTO receipts (order_id, receipt_type, receipt_number, payment_method, issued_at, total_amount, status) VALUES
(1, 'Boleta', 'B001-0452', 'Yape / Plin', '2026-12-04 19:04:00', 126.00, 'Pagado'),
(2, 'Factura', 'F001-0118', 'Tarjeta Visa', '2026-12-04 18:42:00', 214.00, 'Pagado'),
(3, 'Boleta', 'B001-0451', 'Efectivo', '2026-12-04 18:15:00', 88.00, 'Pagado'),
(4, 'Boleta', 'B001-0450', 'Yape / Plin', '2026-12-04 17:50:00', 54.00, 'Pagado');

DELIMITER //

CREATE PROCEDURE sp_top_selling_dishes(IN p_start_date DATE, IN p_end_date DATE)
BEGIN
    SELECT 
        d.name AS dish_name,
        SUM(od.quantity) AS units_sold,
        SUM(od.line_total) AS total_revenue
    FROM order_details od
    INNER JOIN orders o ON od.order_id = o.order_id
    INNER JOIN dishes d ON od.dish_id = d.dish_id
    WHERE o.status = 'Pagado'
      AND DATE(o.order_date) BETWEEN p_start_date AND p_end_date
    GROUP BY d.dish_id, d.name
    ORDER BY units_sold DESC
    LIMIT 5;
END //

CREATE PROCEDURE sp_sales_by_date(IN p_start_date DATE, IN p_end_date DATE)
BEGIN
    SELECT 
        r.receipt_number,
        TIME_FORMAT(r.issued_at, '%H:%i') AS sale_time,
        dt.table_number,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        r.payment_method,
        r.total_amount,
        r.status
    FROM receipts r
    INNER JOIN orders o ON r.order_id = o.order_id
    INNER JOIN dining_tables dt ON o.table_id = dt.table_id
    INNER JOIN employees e ON o.employee_id = e.employee_id
    WHERE DATE(r.issued_at) BETWEEN p_start_date AND p_end_date
    ORDER BY r.issued_at DESC;
END //

DELIMITER ;
Select * from receipts;


-- REPORTES

DELIMITER //

CREATE PROCEDURE sp_top_selling_dishes(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN

    SELECT
        d.name AS dish_name,
        SUM(od.quantity) AS units_sold,
        SUM(od.line_total) AS total_revenue

    FROM order_details od

    INNER JOIN orders o
        ON od.order_id = o.order_id

    INNER JOIN dishes d
        ON od.dish_id = d.dish_id

    WHERE o.status = 'Pagado'
      AND DATE(o.order_date)
          BETWEEN p_start_date AND p_end_date

    GROUP BY d.dish_id, d.name

    ORDER BY units_sold DESC

    LIMIT 5;

END //

DELIMITER ;