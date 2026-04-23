CREATE DATABASE btminiproject;
USE btminiproject;

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender TINYINT,
    birthday DATE
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Category (category_name) VALUES ('Điện tử'), ('Gia dụng'), ('Thời trang'), ('Sách'), ('Đồ chơi');

INSERT INTO Customer (full_name, email, gender, birthday) VALUES 
('Nguyễn Văn A', 'a@gmail.com', 1, '1995-05-10'),
('Trần Thị B', 'b@gmail.com', 0, '2002-08-20'),
('Lê Văn C', 'c@gmail.com', 1, '1990-12-01'),
('Phạm Minh D', 'd@gmail.com', 1, '2005-03-15'),
('Hoàng Anh E', 'e@gmail.com', 0, '1998-11-30');

INSERT INTO Product (product_name, price, category_id) VALUES 
('iPhone 15', 25000000, 1),
('Tủ lạnh Samsung', 15000000, 2),
('Áo sơ mi nam', 500000, 3),
('Sách Đắc Nhân Tâm', 120000, 4),
('Lego Star Wars', 2000000, 5),
('Laptop Dell', 20000000, 1);

INSERT INTO Orders (customer_id, order_date) VALUES 
(1, '2023-10-01'), (2, '2023-10-05'), (3, '2023-10-10'), (1, '2023-10-15'), (4, '2023-10-20');

INSERT INTO Order_Detail (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 1, 25000000), (1, 3, 2, 500000),
(2, 2, 1, 15000000),
(3, 4, 3, 120000),
(4, 6, 1, 20000000),
(5, 5, 1, 2000000);

UPDATE Product SET price = 24500000 WHERE product_name = 'iPhone 15';
UPDATE Customer SET email = 'anguyen_updated@gmail.com' WHERE full_name = 'Nguyễn Văn A';
DELETE FROM Order_Detail WHERE order_id = 5;

SELECT full_name, email, 
       CASE WHEN gender = 1 THEN 'Nam' ELSE 'Nữ' END AS Gioi_Tinh
FROM Customer;

SELECT full_name, (YEAR(NOW()) - YEAR(birthday)) AS tuoi
FROM Customer
ORDER BY birthday DESC
LIMIT 3;

SELECT O.order_id, C.full_name, O.order_date
FROM Orders O
INNER JOIN Customer C ON O.customer_id = C.customer_id;

SELECT C.category_name, COUNT(P.product_id) AS So_luong
FROM Category C
JOIN Product P ON C.category_id = P.category_id
GROUP BY C.category_name
HAVING So_luong >= 2;

SELECT * FROM Product 
WHERE price > (SELECT AVG(price) FROM Product);

SELECT * FROM Customer
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders);

SELECT C.category_name, SUM(OD.quantity * OD.unit_price) AS Doanh_thu
FROM Category C
JOIN Product P ON C.category_id = P.category_id
JOIN Order_Detail OD ON P.product_id = OD.product_id
GROUP BY C.category_name
HAVING Doanh_thu > (
    SELECT AVG(sub.total) * 1.2 FROM (
        SELECT SUM(quantity * unit_price) AS total FROM Order_Detail OD 
        JOIN Product P ON OD.product_id = P.product_id 
        GROUP BY P.category_id
    ) AS sub
);

SELECT p1.product_name, p1.price, p1.category_id
FROM Product p1
WHERE p1.price = (
    SELECT MAX(p2.price) FROM Product p2 WHERE p2.category_id = p1.category_id
);

SELECT full_name FROM Customer WHERE customer_id IN (
    SELECT customer_id FROM Orders WHERE order_id IN (
        SELECT order_id FROM Order_Detail WHERE product_id IN (
            SELECT product_id FROM Product WHERE category_id = (
                SELECT category_id FROM Category WHERE category_name = 'Điện tử'
            )
        )
    )
);