CREATE DATABASE IF NOT EXISTS booking_db;
USE booking_db;

DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS hotels;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS room_types;
DROP TABLE IF EXISTS locations;
DROP TABLE IF EXISTS hotel_chains;
DROP TABLE IF EXISTS roles;

CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL
);

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role_id INT,
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

CREATE TABLE hotel_chains (
    chain_id INT AUTO_INCREMENT PRIMARY KEY,
    chain_name VARCHAR(100) NOT NULL,
    headquarters_country VARCHAR(50)
);

CREATE TABLE locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    country VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    address VARCHAR(255)
);

CREATE TABLE hotels (
    hotel_id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_name VARCHAR(100) NOT NULL,
    chain_id INT,
    location_id INT,
    stars INT,
    FOREIGN KEY (chain_id) REFERENCES hotel_chains(chain_id),
    FOREIGN KEY (location_id) REFERENCES locations(location_id)
);

CREATE TABLE room_types (
    type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL,
    description TEXT,
    base_price DECIMAL(10, 2) NOT NULL
);

CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_id INT,
    type_id INT,
    room_number VARCHAR(20) NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id),
    FOREIGN KEY (type_id) REFERENCES room_types(type_id)
);

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    room_id INT,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    status VARCHAR(30) DEFAULT 'Pending',
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT,
    amount DECIMAL(10, 2) NOT NULL,
    payment_status VARCHAR(30) DEFAULT 'Blocked',
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    hotel_id INT,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id)
);

CREATE INDEX idx_user_email ON users(email);
CREATE INDEX idx_hotel_name ON hotels(hotel_name);
CREATE INDEX idx_booking_dates ON bookings(check_in_date, check_out_date);
CREATE INDEX idx_room_available ON rooms(is_available);

INSERT INTO roles (role_name) VALUES 
('Admin'), ('Client'), ('Hotel Owner'), ('Manager'), ('Receptionist'),
('Cleaner'), ('Security'), ('Accountant'), ('Guide'), ('Support');

INSERT INTO users (first_name, last_name, email, password_hash, role_id) VALUES 
('Іван', 'Петренко', 'ivan@gmail.com', 'hash1', 2),
('Марія', 'Коваль', 'maria@gmail.com', 'hash2', 2),
('Олег', 'Сидоренко', 'oleg@gmail.com', 'hash3', 3),
('Анна', 'Мельник', 'anna@gmail.com', 'hash4', 2),
('Дмитро', 'Бондар', 'dmytro@gmail.com', 'hash5', 1),
('Олена', 'Бойко', 'olena@gmail.com', 'hash6', 2),
('Максим', 'Шевченко', 'max@gmail.com', 'hash7', 2),
('Вікторія', 'Ткачук', 'vika@gmail.com', 'hash8', 4),
('Сергій', 'Кравченко', 'serhii@gmail.com', 'hash9', 5),
('Юлія', 'Мороз', 'yulia@gmail.com', 'hash10', 2);

INSERT INTO hotel_chains (chain_name, headquarters_country) VALUES 
('Radisson', 'USA'),
('Marriott', 'USA'),
('Hyatt', 'USA'),
('Hilton', 'USA'),
('Ibis', 'France'),
('Four Seasons', 'Canada'),
('InterContinental', 'UK'),
('Accor', 'France'),
('Wyndham', 'USA'),
('Choice Hotels', 'USA');

INSERT INTO locations (country, city, address) VALUES 
('Україна', 'Київ', 'вул. Хрещатик, 1'),
('Україна', 'Львів', 'пл. Ринок, 5'),
('Франція', 'Париж', 'Єлисейські поля, 10'),
('Італія', 'Рим', 'вул. Корсо, 12'),
('Німеччина', 'Берлін', 'Унтер-ден-Лінден, 3'),
('Велика Британія', 'Лондон', 'Пікаділлі, 1'),
('Іспанія', 'Мадрид', 'Гран-Віа, 20'),
('Австрія', 'Відень', 'Рингштрасе, 5'),
('Польща', 'Варшава', 'Маршалковська, 15'),
('Чехія', 'Прага', 'Вацлавська площа, 8');

INSERT INTO hotels (hotel_name, chain_id, location_id, stars) VALUES 
('Radisson Blu Kyiv', 1, 1, 5),
('Marriott Lviv', 2, 2, 4),
('Hyatt Paris', 3, 3, 5),
('Radisson Rome', 1, 4, 4),
('Marriott Berlin', 2, 5, 5),
('Hilton London', 4, 6, 5),
('Ibis Madrid', 5, 7, 3),
('Four Seasons Vienna', 6, 8, 5),
('InterContinental Warsaw', 7, 9, 5),
('Accor Prague', 8, 10, 4);

INSERT INTO room_types (type_name, description, base_price) VALUES 
('Standard', 'Однокімнатний номер з двоспальним ліжком', 1500.00),
('Deluxe', 'Покращений номер з видом на місто', 2500.00),
('Suite', 'Просторий двокімнатний номер люкс', 4500.00),
('Single', 'Односпальний номер для однієї особи', 1000.00),
('Family', 'Сімейний номер на 4 осіб', 3500.00),
('Presidential', 'Президентський люкс', 15000.00),
('Studio', 'Номер-студія з міні-кухнею', 2000.00),
('Economy', 'Бюджетний номер', 800.00),
('Twin', 'Номер з двома окремими ліжками', 1600.00),
('Villa', 'Окрема вілла з басейном', 20000.00);

INSERT INTO rooms (hotel_id, type_id, room_number, is_available) VALUES 
(1, 1, '101', TRUE),
(1, 2, '102', FALSE),
(2, 1, '201', TRUE),
(2, 3, '202', TRUE),
(3, 1, '301', FALSE),
(3, 2, '302', TRUE),
(4, 1, '401', TRUE),
(5, 3, '501', TRUE),
(6, 6, '601', TRUE),
(7, 8, '701', FALSE);

INSERT INTO bookings (user_id, room_id, check_in_date, check_out_date, total_price, status) VALUES 
(1, 2, '2026-06-01', '2026-06-05', 10000.00, 'Confirmed'),
(2, 5, '2026-06-10', '2026-06-15', 22500.00, 'Confirmed'),
(4, 1, '2026-07-01', '2026-07-03', 3000.00, 'Pending'),
(6, 3, '2026-08-01', '2026-08-05', 6000.00, 'Confirmed'),
(7, 4, '2026-08-10', '2026-08-12', 9000.00, 'Cancelled'),
(10, 6, '2026-09-01', '2026-09-10', 25000.00, 'Confirmed'),
(1, 7, '2026-09-15', '2026-09-20', 7500.00, 'Pending'),
(2, 8, '2026-10-01', '2026-10-05', 22500.00, 'Confirmed'),
(4, 9, '2026-10-10', '2026-10-12', 30000.00, 'Confirmed'),
(6, 10, '2026-11-01', '2026-11-03', 1600.00, 'Pending');

INSERT INTO payments (booking_id, amount, payment_status) VALUES 
(1, 10000.00, 'Completed'),
(2, 22500.00, 'Blocked'),
(3, 3000.00, 'Pending'),
(4, 6000.00, 'Completed'),
(5, 9000.00, 'Refunded'),
(6, 25000.00, 'Completed'),
(7, 7500.00, 'Pending'),
(8, 22500.00, 'Completed'),
(9, 30000.00, 'Completed'),
(10, 1600.00, 'Pending');

INSERT INTO reviews (user_id, hotel_id, rating, comment) VALUES 
(1, 1, 5, 'Чудовий готель, все сподобалося!'),
(2, 3, 4, 'Гарне розташування, але ціни зависокі.'),
(4, 1, 5, 'Прекрасний сервіс та смачні сніданки.'),
(1, 2, 3, 'Номер був дещо меншим, ніж очікувалося.'),
(2, 5, 5, 'Ідеально чисто та комфортно.'),
(6, 4, 4, 'Привітний персонал.'),
(7, 6, 5, 'Найкращий досвід у моєму житті!'),
(10, 7, 2, 'Дуже шумно вночі.'),
(1, 8, 5, 'Розкішний готель, вартий своїх грошей.'),
(2, 9, 4, 'Сніданки могли б бути кращими.');