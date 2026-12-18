SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS daw_tienda CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE daw_tienda;

CREATE TABLE IF NOT EXISTS productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL
) CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;

INSERT INTO productos (nombre, precio, stock) VALUES
('Portátil Lenovo ThinkPad', 899.99, 15),
('Monitor Dell 27" 4K', 349.50, 20),
('Teclado Mecánico RGB', 79.90, 45);
