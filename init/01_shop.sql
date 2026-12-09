-- Dữ liệu mẫu cho lab: cửa hàng online (~100k đơn để luyện index/tối ưu)
SET NAMES utf8mb4;
CREATE DATABASE shop;
CREATE DATABASE lab; -- sân chơi tự do cho các lab DDL/thiết kế
USE shop;
SET SESSION cte_max_recursion_depth = 1000000;

CREATE TABLE seq (n INT PRIMARY KEY);
INSERT INTO seq
WITH RECURSIVE s(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM s WHERE n < 100000)
SELECT n FROM s;

CREATE TABLE categories (
  id INT PRIMARY KEY,
  name VARCHAR(50) NOT NULL
);
INSERT INTO categories VALUES
(1,'Điện thoại'),(2,'Laptop'),(3,'Phụ kiện'),(4,'Thời trang'),(5,'Giày dép'),
(6,'Mỹ phẩm'),(7,'Đồ gia dụng'),(8,'Sách'),(9,'Thể thao'),(10,'Đồ chơi');

CREATE TABLE products (
  id INT PRIMARY KEY,
  category_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,
  description TEXT,
  price DECIMAL(12,0) NOT NULL,
  stock INT NOT NULL,
  FOREIGN KEY (category_id) REFERENCES categories(id)
);
INSERT INTO products
SELECT s.n, 1 + s.n % 10,
       CONCAT(c.name, ' mẫu ', s.n),
       CONCAT(c.name, ' ', ELT(1 + s.n % 4, 'chính hãng', 'giá rẻ', 'cao cấp', 'quà Tết'), ' bảo hành ', 1 + s.n % 3, ' năm'),
       ROUND(RAND(s.n) * 990 + 10) * 1000,
       FLOOR(RAND(s.n * 3) * 500)
FROM seq s JOIN categories c ON c.id = 1 + s.n % 10
WHERE s.n <= 200;

CREATE TABLE employees (
  id INT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  title VARCHAR(50),
  manager_id INT NULL,
  salary DECIMAL(12,0),
  FOREIGN KEY (manager_id) REFERENCES employees(id)
);
INSERT INTO employees VALUES
(1,'Ngô Bảo Châu','CEO',NULL,90000000),
(2,'Lý Thu Hà','Sales Manager',1,45000000),
(3,'Đỗ Minh Khoa','Ops Manager',1,42000000),
(4,'Phan Văn Tài','Sales',2,15000000),
(5,'Bùi Thị Mai','Sales',2,16000000),
(6,'Tạ Quang Huy','Sales',2,14000000),
(7,'Lâm Ngọc Anh','Sales Lead',2,22000000),
(8,'Hồ Gia Bảo','Sales',7,13000000),
(9,'Mai Đức Long','Kho',3,12000000),
(10,'Cao Thị Yến','Kho',3,12500000);

CREATE TABLE customers (
  id INT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  phone VARCHAR(20) NULL,
  city VARCHAR(50) NOT NULL,
  created_at DATETIME NOT NULL
);
INSERT INTO customers
SELECT n,
  CONCAT(ELT(1 + n % 8,'Nguyễn','Trần','Lê','Phạm','Hoàng','Huỳnh','Vũ','Đặng'), ' ',
         ELT(1 + n % 6,'Văn','Thị','Minh','Ngọc','Đức','Thu'), ' ',
         ELT(1 + (n DIV 7) % 10,'An','Bình','Châu','Dũng','Hà','Khoa','Lan','Nam','Phúc','Trang')),
  CONCAT('user', n, '@', ELT(1 + n % 3,'gmail.com','yahoo.com','outlook.com')),
  IF(n % 7 = 0, NULL, CONCAT('09', LPAD(n, 8, '0'))),
  ELT(1 + n % 5,'Hồ Chí Minh','Hà Nội','Đà Nẵng','Cần Thơ','Hải Phòng'),
  '2024-06-01' + INTERVAL FLOOR(RAND(n) * 500) DAY
FROM seq WHERE n <= 1000;

-- Không index order_date/status: để dành cho lab tối ưu
CREATE TABLE orders (
  id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  employee_id INT NOT NULL,
  status VARCHAR(20) NOT NULL,
  order_date DATETIME NOT NULL,
  shipped_date DATETIME NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  FOREIGN KEY (employee_id) REFERENCES employees(id)
);
INSERT INTO orders
SELECT n,
  1 + FLOOR(RAND(n) * 950),               -- khách 951-1000 chưa từng mua
  ELT(1 + n % 5, 4, 5, 6, 7, 8),
  ELT(1 + FLOOR(RAND(n * 5) * 10), 'delivered','delivered','delivered','delivered','delivered','delivered','shipping','pending','cancelled','returned'),
  d,
  IF(RAND(n * 11) < 0.85, d + INTERVAL 1 + FLOOR(RAND(n * 13) * 6) DAY, NULL)
FROM (SELECT n, '2025-01-01' + INTERVAL FLOOR(RAND(n * 7) * 700) DAY + INTERVAL FLOOR(RAND(n * 9) * 86400) SECOND AS d FROM seq) x;

CREATE TABLE order_items (
  order_id INT NOT NULL,
  line_no INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(12,0) NOT NULL,
  PRIMARY KEY (order_id, line_no),
  FOREIGN KEY (order_id) REFERENCES orders(id),
  FOREIGN KEY (product_id) REFERENCES products(id)
);
INSERT INTO order_items
SELECT o.id, k.k, p.id, 1 + (o.id + k.k) % 4, p.price
FROM orders o
JOIN (SELECT 1 k UNION ALL SELECT 2 UNION ALL SELECT 3) k ON k.k <= 1 + o.id % 3
JOIN products p ON p.id = 1 + (o.id * 7 + k.k * 13) % 190;  -- SP 191-200 chưa bán

-- Cho lab transaction (ngày 44-46)
CREATE TABLE accounts (
  id INT PRIMARY KEY,
  owner VARCHAR(50) NOT NULL,
  balance DECIMAL(14,0) NOT NULL CHECK (balance >= 0)
);
INSERT INTO accounts VALUES (1,'Phúc',5000000),(2,'Lan',3000000),(3,'Nam',0);

-- Bảng "phẳng" chưa chuẩn hóa cho lab normalization (ngày 33)
CREATE TABLE raw_sales (
  invoice_no VARCHAR(10), invoice_date DATE,
  customer_name VARCHAR(100), customer_phone VARCHAR(20), customer_city VARCHAR(50),
  products VARCHAR(255),       -- "Áo:2:150000, Quần:1:300000"
  salesperson VARCHAR(100), salesperson_manager VARCHAR(100)
);
INSERT INTO raw_sales VALUES
('HD001','2026-12-01','Nguyễn Văn An','0901111111','Hà Nội','Áo:2:150000, Quần:1:300000','Phan Văn Tài','Lý Thu Hà'),
('HD002','2026-12-01','Trần Thị Bình','0902222222','Đà Nẵng','Giày:1:800000','Bùi Thị Mai','Lý Thu Hà'),
('HD003','2026-12-02','Nguyễn Văn An','0901111111','Hà Nội','Mũ:3:50000','Phan Văn Tài','Lý Thu Hà'),
('HD004','2026-12-03','Lê Minh Châu','0903333333','Cần Thơ','Áo:1:150000, Giày:1:800000, Mũ:1:50000','Hồ Gia Bảo','Lâm Ngọc Anh');
