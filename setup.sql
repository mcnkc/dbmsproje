-- DBMS PROJE
-- MUSTAFA CAN KEÇE,EFE ÇÖRTOĞLU, KAAN ASLAN

CREATE DATABASE IF NOT EXISTS oyundatabase;  
USE oyundatabase;


-- 1. GELİŞTİRİCİLER
CREATE TABLE  developers (
    developer_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(160) NOT NULL UNIQUE,
    country CHAR(2),
    website NVARCHAR(300)
);

-- 2. YAYINCILAR
CREATE TABLE publishers (
    publisher_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(160) NOT NULL UNIQUE,
    country CHAR(2),
    website NVARCHAR(300)
);

-- 3. OYUNLAR
CREATE TABLE games (
    game_id INT IDENTITY(1,1) PRIMARY KEY,
    title NVARCHAR(200) NOT NULL UNIQUE,
    release_date DATE,
    release_year SMALLINT,
    description NVARCHAR(500),
    CHECK (release_year IS NULL OR release_year BETWEEN 1950 AND 2100)
);

-- 4. OYUN-GELİŞTİRİCİ İLİŞKİSİ
CREATE TABLE game_developers (
    game_id INT NOT NULL,
    developer_id INT NOT NULL,
    contribution NVARCHAR(80) NOT NULL DEFAULT N'Developer',
    PRIMARY KEY (game_id, developer_id),
    FOREIGN KEY (game_id) REFERENCES games(game_id),
    FOREIGN KEY (developer_id) REFERENCES developers(developer_id)
);

-- 5. OYUN-YAYINCI İLİŞKİSİ
CREATE TABLE game_publishers (
    game_id INT NOT NULL,
    publisher_id INT NOT NULL,
    PRIMARY KEY (game_id, publisher_id),
    FOREIGN KEY (game_id) REFERENCES games(game_id),
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
);

-- 6. PLATFORMLAR
CREATE TABLE platforms (
    platform_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL UNIQUE,
    manufacturer NVARCHAR(120),
    platform_type NVARCHAR(30) NOT NULL DEFAULT N'Console',
    CHECK (platform_type IN (N'Console', N'PC', N'Handheld', N'Mobile', N'Other'))
);

-- 7. TÜRLER
CREATE TABLE genres (
    genre_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(80) NOT NULL UNIQUE
);

-- 8. OYUN-TÜR İLİŞKİSİ
CREATE TABLE game_genres (
    game_id INT NOT NULL,
    genre_id INT NOT NULL,
    PRIMARY KEY (game_id, genre_id),
    FOREIGN KEY (game_id) REFERENCES games(game_id),
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
);

-- 9. YAŞ SINIFLANDIRMA SİSTEMLERİ
CREATE TABLE rating_systems (
    rating_system_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(80) NOT NULL UNIQUE,
    region NVARCHAR(80) NOT NULL,
    website NVARCHAR(300)
);

-- 10. YAŞ SINIFLANDIRMALARI
CREATE TABLE age_ratings (
    age_rating_id INT IDENTITY(1,1) PRIMARY KEY,
    rating_system_id INT NOT NULL,
    code NVARCHAR(30) NOT NULL,
    minimum_age SMALLINT NOT NULL,
    description NVARCHAR(300),
    UNIQUE (rating_system_id, code),
    CHECK (minimum_age BETWEEN 0 AND 21),
    FOREIGN KEY (rating_system_id) REFERENCES rating_systems(rating_system_id)
);

-- 11. OYUN-YAŞ SINIFLANDIRMASI İLİŞKİSİ
CREATE TABLE game_age_ratings (
    game_id INT NOT NULL,
    age_rating_id INT NOT NULL,
    PRIMARY KEY (game_id, age_rating_id),
    FOREIGN KEY (game_id) REFERENCES games(game_id),
    FOREIGN KEY (age_rating_id) REFERENCES age_ratings(age_rating_id)
);

-- 12. SATILAN ÜRÜNLER
CREATE TABLE products (
    product_id INT IDENTITY(1,1) PRIMARY KEY,
    game_id INT NOT NULL,
    platform_id INT NOT NULL,
    edition NVARCHAR(100) NOT NULL DEFAULT N'Standard',
    sku NVARCHAR(40) NOT NULL UNIQUE,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    is_digital BIT NOT NULL DEFAULT 0,
    UNIQUE (game_id, platform_id, edition),
    FOREIGN KEY (game_id) REFERENCES games(game_id),
    FOREIGN KEY (platform_id) REFERENCES platforms(platform_id)
);

-- 13. OYUN PUANLARI
CREATE TABLE game_scores (
    game_score_id INT IDENTITY(1,1) PRIMARY KEY,
    game_id INT NOT NULL,
    source NVARCHAR(80) NOT NULL,
    score DECIMAL(5,2) NOT NULL CHECK (score BETWEEN 0 AND 100),
    scored_on DATE,
    UNIQUE (game_id, source),
    FOREIGN KEY (game_id) REFERENCES games(game_id)
);

-- 14. MÜŞTERİLER
CREATE TABLE customers (
    customer_id INT IDENTITY(1,1) PRIMARY KEY,
    first_name NVARCHAR(100) NOT NULL,
    last_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(254) NOT NULL UNIQUE,
    phone NVARCHAR(30),
    created_at DATETIME DEFAULT GETDATE(),
    CHECK (LEN(LTRIM(RTRIM(email))) > 3)
);

-- 15. SİPARİŞLER
CREATE TABLE sales_orders (
    sales_order_id INT IDENTITY(1,1) PRIMARY KEY,
    customer_id INT NOT NULL,
    ordered_at DATETIME DEFAULT GETDATE(),
    status NVARCHAR(20) NOT NULL DEFAULT N'Pending',
    notes NVARCHAR(300),
    CHECK (status IN (N'Pending', N'Processing', N'Shipped', N'Completed', N'Cancelled')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 16. SİPARİŞTEKİ ÜRÜNLER
CREATE TABLE order_items (
    sales_order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (sales_order_id, product_id),
    FOREIGN KEY (sales_order_id) REFERENCES sales_orders(sales_order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
