-- Drop table if exists already

DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

-- Create categories table
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,  -- SERIAL is similar to GENERATED ALWAYS AS IDENTITY
    category_name VARCHAR(50) UNIQUE NOT NULL
);

-- Create products table (postgreSQL)

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    description VARCHAR(1000),
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INTEGER NOT NULL,
    created_at DATE,
    category_id INTEGER REFERENCES categories(category_id)
);

-- Insert categories
INSERT INTO categories (category_name) VALUES
('Laptops'),
('iPhones'),
('Digital Cameras'),
('Books'),
('Smart Watches'),
('Cycles'),
('Guitars'),
('Games'),
('Headphones'),
('Audio'),
('Monitors');

-- Insert products with category_id
INSERT INTO products (product_id, product_name, description, price, stock_quantity, created_at, category_id) VALUES
-- Laptops
(1, 'Laptop X100', '15.6" Intel i7, 16GB RAM, 512GB SSD', 1200.00, 50, '2023-10-26', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(2, 'Laptop Y200', '14" AMD Ryzen 5, 8GB RAM, 256GB SSD', 800.00, 75, '2023-10-27', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(3, 'Laptop Z300', '17" Intel i9, 32GB RAM, 1TB SSD', 2500.00, 30, '2023-10-28', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(4, 'Laptop A400', '13" Intel Core M, 8GB RAM, 256GB SSD', 900.00, 60, '2023-10-29', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(5, 'Laptop B500', '15.6" AMD Ryzen 7, 16GB RAM, 512GB SSD', 1100.00, 45, '2023-10-30', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(6, 'Laptop C600', '14" Intel i5, 8GB RAM, 256GB SSD', 750.00, 80, '2023-10-31', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(7, 'Laptop D700', '17" AMD Ryzen 9, 32GB RAM, 1TB SSD', 2800.00, 25, '2023-11-01', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(8, 'Laptop E800', '13" Intel Pentium, 4GB RAM, 128GB SSD', 600.00, 90, '2023-11-02', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(9, 'Laptop F900', '15.6" Intel i7, 32GB RAM, 1TB SSD', 1500.00, 35, '2023-11-03', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
(10, 'Laptop G1000', '14" AMD Ryzen 3, 8GB RAM, 256GB SSD', 700.00, 70, '2023-11-04', (SELECT category_id FROM categories WHERE category_name = 'Laptops')),
-- iPhones
(11, 'iPhone 12', '64GB, Black', 600.00, 100, '2023-11-05', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(12, 'iPhone 12 Pro', '128GB, Gold', 900.00, 80, '2023-11-06', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(13, 'iPhone 13', '128GB, Blue', 700.00, 90, '2023-11-07', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(14, 'iPhone 13 Pro Max', '256GB, Silver', 1100.00, 70, '2023-11-08', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(15, 'iPhone 14', '128GB, Purple', 800.00, 85, '2023-11-09', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(16, 'iPhone 14 Pro', '256GB, Space Black', 1200.00, 65, '2023-11-10', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(17, 'iPhone SE (2020)', '64GB, Red', 400.00, 120, '2023-11-11', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(18, 'iPhone 11', '64GB, Green', 550.00, 110, '2023-11-12', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(19, 'iPhone 12 Mini', '64GB, White', 580.00, 105, '2023-11-13', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
(20, 'iPhone 13 Mini', '128GB, Pink', 680.00, 95, '2023-11-14', (SELECT category_id FROM categories WHERE category_name = 'iPhones')),
-- Digital Cameras
(21, 'Canon EOS R6', 'Mirrorless, Full-Frame', 2500.00, 30, '2023-11-15', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(22, 'Sony Alpha a7 III', 'Mirrorless, Full-Frame', 2000.00, 40, '2023-11-16', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(23, 'Nikon Z7 II', 'Mirrorless, Full-Frame', 2800.00, 25, '2023-11-17', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(24, 'Fujifilm X-T4', 'Mirrorless, APS-C', 1700.00, 35, '2023-11-18', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(25, 'Panasonic GH5 II', 'Mirrorless, Micro Four Thirds', 1500.00, 45, '2023-11-19', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(26, 'Canon PowerShot G7 X Mark III', 'Compact, 4K Video', 800.00, 50, '2023-11-20', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(27, 'Sony ZV-1', 'Vlogging Camera, 4K', 750.00, 55, '2023-11-21', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(28, 'GoPro HERO10 Black', 'Action Camera, 5.3K', 500.00, 60, '2023-11-22', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(29, 'Insta360 ONE X2', '360 Camera, 5.7K', 450.00, 65, '2023-11-23', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
(30, 'Olympus OM-D E-M10 Mark IV', 'Mirrorless, Micro Four Thirds', 700.00, 70, '2023-11-24', (SELECT category_id FROM categories WHERE category_name = 'Digital Cameras')),
-- Books
(31, 'The Hitchhikers Guide to the Galaxy', 'Sci-fi comedy classic', 15.99, 150, '2023-11-25', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(32, 'Pride and Prejudice', 'Jane Austens romance', 12.50, 120, '2023-11-26', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(33, 'The Lord of the Rings', 'Epic fantasy trilogy', 40.00, 80, '2023-11-27', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(34, 'Programming in Python', 'Beginners guide', 25.00, 90, '2023-11-28', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(35, 'Data Science Handbook', 'Comprehensive reference', 35.00, 70, '2023-11-29', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(36, 'Sapiens', 'A Brief History of Humankind', 20.00, 100, '2023-11-30', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(37, '1984', 'Dystopian novel', 18.00, 110, '2023-12-01', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(38, 'The Alchemist', 'Inspirational fable', 14.99, 70, '2023-12-02', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(39, 'Atomic Habits', 'Tiny Changes, Remarkable Results', 22.00, 95, '2023-12-03', (SELECT category_id FROM categories WHERE category_name = 'Books')),
(40, 'The Silent Patient', 'Psychological thriller', 28.00, 85, '2023-12-04', (SELECT category_id FROM categories WHERE category_name = 'Books')),
-- Smart Watches
(41, 'Apple Watch Series 7', 'GPS, Cellular, 45mm', 400.00, 60, '2023-12-05', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(42, 'Samsung Galaxy Watch 4', 'Bluetooth, 44mm', 250.00, 70, '2023-12-06', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(43, 'Fitbit Sense', 'Health & Fitness Smartwatch', 300.00, 65, '2023-12-07', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(44, 'Garmin Venu 2', 'GPS Smartwatch', 450.00, 55, '2023-12-08', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(45, 'Fossil Gen 6', 'Touchscreen Smartwatch', 300.00, 60, '2023-12-09', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(46, 'Mobvoi TicWatch Pro 3', 'Wear OS Smartwatch', 350.00, 50, '2023-12-10', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(47, 'Amazfit GTR 3 Pro', 'Health & Fitness Tracker', 200.00, 75, '2023-12-11', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(48, 'Huawei Watch GT 3', 'Elegant Smartwatch', 280.00, 65, '2023-12-12', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(49, 'Xiaomi Mi Watch', 'Budget-friendly Smartwatch', 150.00, 80, '2023-12-13', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
(50, 'Polar Ignite 2', 'Fitness Watch with GPS', 220.00, 70, '2023-12-14', (SELECT category_id FROM categories WHERE category_name = 'Smart Watches')),
-- Cycles
(51, 'Mountain Bike - Trek Marlin 5', 'Hardtail, 29 wheels', 600.00, 20, '2023-12-15', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(52, 'Road Bike - Giant Contend 3', 'Aluminum frame, carbon fork', 1000.00, 15, '2023-12-16', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(53, 'Hybrid Bike - Cannondale Quick 4', 'Comfort and speed', 800.00, 25, '2023-12-17', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(54, 'City Bike - Electra Townie', 'Upright riding position', 500.00, 30, '2023-12-18', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(55, 'Folding Bike - Brompton M6L', 'Compact and portable', 1500.00, 10, '2023-12-19', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(56, 'BMX Bike - Mongoose Legion L100', 'Freestyle tricks', 300.00, 25, '2023-12-20', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(57, 'Kids Bike - Woom 3', 'Lightweight and easy to ride', 350.00, 40, '2023-12-21', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(58, 'Electric Bike - Rad Power RadCity 5 Plus', 'Commuter e-bike', 1800.00, 15, '2023-12-22', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(59, 'Gravel Bike - Marin Gestalt X10', 'All-road adventures', 2200.00, 10, '2023-12-23', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
(60, 'Fat Bike - Surly Ice Cream Truck', 'Snow and sand riding', 2500.00, 5, '2023-12-24', (SELECT category_id FROM categories WHERE category_name = 'Cycles')),
-- Guitars
(61, 'Fender Stratocaster', 'Electric guitar, iconic design', 700.00, 30, '2023-12-25', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(62, 'Gibson Les Paul', 'Electric guitar, classic rock sound', 1500.00, 20, '2023-12-26', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(63, 'Taylor 214ce', 'Acoustic-electric guitar, grand auditorium', 1200.00, 25, '2023-12-27', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(64, 'Martin LX1E Little Martin', 'Acoustic-electric guitar, travel size', 600.00, 35, '2023-12-28', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(65, 'Yamaha FG800', 'Acoustic guitar, dreadnought', 200.00, 40, '2023-12-29', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(66, 'Ibanez RG421', 'Electric guitar, metal style', 500.00, 30, '2023-12-30', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(67, 'ESP LTD EC-1000', 'Electric guitar, single-cutaway', 800.00, 25, '2023-12-31', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(68, 'PRS SE Custom 24', 'Electric guitar, versatile', 900.00, 20, '2024-01-01', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(69, 'Gretsch G5420T Electromatic', 'Hollow-body electric guitar', 750.00, 15, '2024-01-02', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
(70, 'Epiphone SG Standard', 'Electric guitar, affordable classic', 400.00, 40, '2024-01-03', (SELECT category_id FROM categories WHERE category_name = 'Guitars')),
-- Games
(71, 'The Legend of Zelda: Breath of the Wild', 'Open-world adventure', 60.00, 80, '2024-01-04', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(72, 'Elden Ring', 'Action RPG, challenging', 70.00, 70, '2024-01-05', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(73, 'Red Dead Redemption 2', 'Western epic', 60.00, 60, '2024-01-06', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(74, 'Grand Theft Auto V', 'Open-world crime', 40.00, 90, '2024-01-07', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(75, 'The Witcher 3: Wild Hunt', 'RPG, fantasy world', 50.00, 80, '2024-01-08', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(76, 'God of War (2018)', 'Action-adventure', 50.00, 70, '2024-01-09', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(77, 'Horizon Zero Dawn', 'Action RPG, post-apocalyptic', 40.00, 60, '2024-01-10', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(78, 'Ghost of Tsushima', 'Samurai action-adventure', 60.00, 50, '2024-01-11', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(79, 'Marvels Spider-Man', 'Superhero action', 40.00, 70, '2024-01-12', (SELECT category_id FROM categories WHERE category_name = 'Games')),
(80, 'Hades', 'Roguelike dungeon crawler', 25.00, 80, '2024-01-13', (SELECT category_id FROM categories WHERE category_name = 'Games')),
-- Continue with other categories (e.g., headphones, monitors, etc.)
(81, 'Wireless Headphones - Sony WH-1000XM4', 'Noise-cancelling, premium sound', 350.00, 40, '2024-01-14', (SELECT category_id FROM categories WHERE category_name = 'Headphones')),
(82, 'Gaming Headset - HyperX Cloud Stinger Core', 'Wired, comfortable', 40.00, 60, '2024-01-15', (SELECT category_id FROM categories WHERE category_name = 'Headphones')),
(83, 'Earbuds - Apple AirPods Pro', 'Wireless, noise-cancelling', 250.00, 70, '2024-01-16', (SELECT category_id FROM categories WHERE category_name = 'Headphones')),
(84, 'Studio Headphones - Beyerdynamic DT 770 Pro', 'Wired, accurate sound', 180.00, 30, '2024-01-17', (SELECT category_id FROM categories WHERE category_name = 'Headphones')),
(85, 'Bluetooth Speaker - JBL Flip 6', 'Portable, waterproof', 130.00, 50, '2024-01-18', (SELECT category_id FROM categories WHERE category_name = 'Audio')),
(86, 'Soundbar - Samsung HW-Q950A', 'Dolby Atmos, immersive sound', 1300.00, 20, '2024-01-19', (SELECT category_id FROM categories WHERE category_name = 'Audio')),
(87, 'Turntable - Audio-Technica AT-LP60XBT', 'Belt-drive, Bluetooth', 200.00, 40, '2024-01-20', (SELECT category_id FROM categories WHERE category_name = 'Audio')),
(88, 'Portable DAC/Amp - FiiO BTR5', 'Bluetooth, high-resolution audio', 100.00, 60, '2024-01-21', (SELECT category_id FROM categories WHERE category_name = 'Audio')),
(89, 'Microphone - Blue Yeti', 'USB, condenser', 130.00, 35, '2024-01-22', (SELECT category_id FROM categories WHERE category_name = 'Audio')),
(90, 'Studio Monitors - Yamaha HS5', 'Powered, nearfield', 200.00, 25, '2024-01-23', (SELECT category_id FROM categories WHERE category_name = 'Audio')),
-- Monitors
(91, 'Gaming Monitor - ASUS ROG Swift PG279QM', '27 inch, 240Hz, IPS', 800.00, 20, '2024-01-24', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(92, 'Ultrawide Monitor - LG 34WN80C-B', '34 inch, Curved, IPS', 600.00, 30, '2024-01-25', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(93, '4K Monitor - Dell UltraSharp U2720Q', '27 inch, IPS, USB-C', 700.00, 25, '2024-01-26', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(94, 'Budget Monitor - Acer SB220Q', '21.5 inch, IPS, 75Hz', 120.00, 50, '2024-01-27', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(95, 'Portable Monitor - ASUS ZenScreen MB16AC', '15.6", USB-C', 250.00, 40, '2024-01-28', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(96, 'Curved Gaming Monitor - Samsung Odyssey G7', '32", 240Hz, VA', 700.00, 30, '2024-01-29', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(97, 'Design Monitor - BenQ PD2700U', '27", 4K, IPS', 500.00, 25, '2024-01-30', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(98, 'Touchscreen Monitor - HP 24-f0030', '23.8", IPS, 1080p', 200.00, 40, '2024-01-31', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(99, 'Vertical Monitor - Dell P2419H', '24", IPS, Pivot', 220.00, 35, '2024-02-01', (SELECT category_id FROM categories WHERE category_name = 'Monitors')),
(100, 'Apple Pro Display XDR', '32", 6K, Retina', 5000.00, 10, '2024-02-02', (SELECT category_id FROM categories WHERE category_name = 'Monitors'));
