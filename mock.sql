-- ÖRNEK VERİLER
-- setup.sql ile tablo şeması oluşturulduktan sonra çalıştırın.
USE oyundatabase;

-- Önce diğer tablolara bağlı olmayan kayıtları ekliyoruz.

INSERT INTO developers (name, country) VALUES
(N'CD Projekt Red', 'PL'),
(N'FromSoftware', 'JP'),
(N'ConcernedApe', 'US'),
(N'Nintendo EPD', 'JP'),
(N'Larian Studios', 'BE');

INSERT INTO publishers (name, country) VALUES
(N'CD Projekt', 'PL'),
(N'Bandai Namco Entertainment', 'JP'),
(N'ConcernedApe', 'US'),
(N'Nintendo', 'JP'),
(N'Larian Studios', 'BE');

INSERT INTO games (title, release_date, release_year, description) VALUES
(N'The Witcher 3: Wild Hunt', '2015-05-19', 2015, N'Açık dünya rol yapma oyunu.'),
(N'Elden Ring', '2022-02-25', 2022, N'Aksiyon rol yapma oyunu.'),
(N'Stardew Valley', '2016-02-26', 2016, N'Çiftçilik ve yaşam simülasyonu.'),
(N'The Legend of Zelda: Breath of the Wild', '2017-03-03', 2017, N'Açık dünya macera oyunu.'),
(N'Baldur''s Gate 3', '2023-08-03', 2023, N'Rol yapma oyunu.');

INSERT INTO platforms (name, manufacturer, platform_type) VALUES
(N'PC', N'Çeşitli', N'PC'),
(N'PlayStation 5', N'Sony', N'Console'),
(N'Nintendo Switch', N'Nintendo', N'Handheld');

INSERT INTO genres (name) VALUES
(N'Action RPG'),
(N'RPG'),
(N'Simulation'),
(N'Adventure');

INSERT INTO rating_systems (name, region) VALUES
(N'PEGI', N'Avrupa'),
(N'ESRB', N'Kuzey Amerika');

INSERT INTO customers (first_name, last_name, email) VALUES
(N'Ada', N'Yılmaz', N'ada@example.com'),
(N'Deniz', N'Kaya', N'deniz@example.com');

-- Oyunların geliştiricilerini ekliyoruz.
INSERT INTO game_developers (game_id, developer_id, contribution)
VALUES
((SELECT game_id FROM games WHERE title = N'The Witcher 3: Wild Hunt'), (SELECT developer_id FROM developers WHERE name = N'CD Projekt Red'), N'Developer'),
((SELECT game_id FROM games WHERE title = N'Elden Ring'), (SELECT developer_id FROM developers WHERE name = N'FromSoftware'), N'Developer'),
((SELECT game_id FROM games WHERE title = N'Stardew Valley'), (SELECT developer_id FROM developers WHERE name = N'ConcernedApe'), N'Developer'),
((SELECT game_id FROM games WHERE title = N'The Legend of Zelda: Breath of the Wild'), (SELECT developer_id FROM developers WHERE name = N'Nintendo EPD'), N'Developer'),
((SELECT game_id FROM games WHERE title = N'Baldur''s Gate 3'), (SELECT developer_id FROM developers WHERE name = N'Larian Studios'), N'Developer');

-- Oyunların yayıncılarını ekliyoruz.
INSERT INTO game_publishers (game_id, publisher_id)
VALUES
((SELECT game_id FROM games WHERE title = N'The Witcher 3: Wild Hunt'), (SELECT publisher_id FROM publishers WHERE name = N'CD Projekt')),
((SELECT game_id FROM games WHERE title = N'Elden Ring'), (SELECT publisher_id FROM publishers WHERE name = N'Bandai Namco Entertainment')),
((SELECT game_id FROM games WHERE title = N'Stardew Valley'), (SELECT publisher_id FROM publishers WHERE name = N'ConcernedApe')),
((SELECT game_id FROM games WHERE title = N'The Legend of Zelda: Breath of the Wild'), (SELECT publisher_id FROM publishers WHERE name = N'Nintendo')),
((SELECT game_id FROM games WHERE title = N'Baldur''s Gate 3'), (SELECT publisher_id FROM publishers WHERE name = N'Larian Studios'));

-- Oyunların türlerini ekliyoruz.
INSERT INTO game_genres (game_id, genre_id)
VALUES
((SELECT game_id FROM games WHERE title = N'The Witcher 3: Wild Hunt'), (SELECT genre_id FROM genres WHERE name = N'RPG')),
((SELECT game_id FROM games WHERE title = N'Elden Ring'), (SELECT genre_id FROM genres WHERE name = N'Action RPG')),
((SELECT game_id FROM games WHERE title = N'Stardew Valley'), (SELECT genre_id FROM genres WHERE name = N'Simulation')),
((SELECT game_id FROM games WHERE title = N'The Legend of Zelda: Breath of the Wild'), (SELECT genre_id FROM genres WHERE name = N'Adventure')),
((SELECT game_id FROM games WHERE title = N'Baldur''s Gate 3'), (SELECT genre_id FROM genres WHERE name = N'RPG'));

-- PEGI ve ESRB yaş sınırlarını ekliyoruz.
INSERT INTO age_ratings (rating_system_id, code, minimum_age, description)
VALUES
((SELECT rating_system_id FROM rating_systems WHERE name = N'PEGI'), N'PEGI 12', 12, N'12 yaş ve üzeri.'),
((SELECT rating_system_id FROM rating_systems WHERE name = N'PEGI'), N'PEGI 16', 16, N'16 yaş ve üzeri.'),
((SELECT rating_system_id FROM rating_systems WHERE name = N'PEGI'), N'PEGI 18', 18, N'Yetişkinler için.'),
((SELECT rating_system_id FROM rating_systems WHERE name = N'ESRB'), N'T', 13, N'Gençler için.'),
((SELECT rating_system_id FROM rating_systems WHERE name = N'ESRB'), N'M', 17, N'Yetişkinler için.');

-- Oyunların PEGI yaş sınırlarını ekliyoruz.
INSERT INTO game_age_ratings (game_id, age_rating_id)
VALUES
((SELECT game_id FROM games WHERE title = N'The Witcher 3: Wild Hunt'), (SELECT age_rating_id FROM age_ratings WHERE code = N'PEGI 18' AND rating_system_id = (SELECT rating_system_id FROM rating_systems WHERE name = N'PEGI'))),
((SELECT game_id FROM games WHERE title = N'Elden Ring'), (SELECT age_rating_id FROM age_ratings WHERE code = N'PEGI 16' AND rating_system_id = (SELECT rating_system_id FROM rating_systems WHERE name = N'PEGI'))),
((SELECT game_id FROM games WHERE title = N'Stardew Valley'), (SELECT age_rating_id FROM age_ratings WHERE code = N'PEGI 12' AND rating_system_id = (SELECT rating_system_id FROM rating_systems WHERE name = N'PEGI'))),
((SELECT game_id FROM games WHERE title = N'The Legend of Zelda: Breath of the Wild'), (SELECT age_rating_id FROM age_ratings WHERE code = N'PEGI 12' AND rating_system_id = (SELECT rating_system_id FROM rating_systems WHERE name = N'PEGI'))),
((SELECT game_id FROM games WHERE title = N'Baldur''s Gate 3'), (SELECT age_rating_id FROM age_ratings WHERE code = N'PEGI 18' AND rating_system_id = (SELECT rating_system_id FROM rating_systems WHERE name = N'PEGI')));

-- Oyunların platformlara göre ürün kayıtlarını ekliyoruz.
INSERT INTO products (game_id, platform_id, edition, sku, unit_price, stock_quantity, is_digital)
VALUES
((SELECT game_id FROM games WHERE title = N'The Witcher 3: Wild Hunt'), (SELECT platform_id FROM platforms WHERE name = N'PC'), N'Complete Edition', N'WITCHER3-PC-COMP', 39.99, 120, 1),
((SELECT game_id FROM games WHERE title = N'Elden Ring'), (SELECT platform_id FROM platforms WHERE name = N'PlayStation 5'), N'Standard', N'ELDEN-PS5-STD', 59.99, 35, 0),
((SELECT game_id FROM games WHERE title = N'Stardew Valley'), (SELECT platform_id FROM platforms WHERE name = N'PC'), N'Standard', N'STARDEW-PC-STD', 14.99, 200, 1),
((SELECT game_id FROM games WHERE title = N'The Legend of Zelda: Breath of the Wild'), (SELECT platform_id FROM platforms WHERE name = N'Nintendo Switch'), N'Standard', N'ZELDA-SW-STD', 59.99, 18, 0),
((SELECT game_id FROM games WHERE title = N'Baldur''s Gate 3'), (SELECT platform_id FROM platforms WHERE name = N'PC'), N'Standard', N'BG3-PC-STD', 59.99, 75, 1);

-- Oyun puanlarını ekliyoruz.
INSERT INTO game_scores (game_id, source, score, scored_on)
VALUES
((SELECT game_id FROM games WHERE title = N'The Witcher 3: Wild Hunt'), N'Metacritic', 93, '2015-05-18'),
((SELECT game_id FROM games WHERE title = N'Elden Ring'), N'Metacritic', 96, '2022-02-23'),
((SELECT game_id FROM games WHERE title = N'Stardew Valley'), N'Metacritic', 89, '2016-02-25'),
((SELECT game_id FROM games WHERE title = N'The Legend of Zelda: Breath of the Wild'), N'Metacritic', 97, '2017-03-02'),
((SELECT game_id FROM games WHERE title = N'Baldur''s Gate 3'), N'Metacritic', 96, '2023-08-03');

-- Ada'nın siparişini oluşturuyoruz.
INSERT INTO sales_orders (customer_id, status, notes)
VALUES
((SELECT customer_id FROM customers WHERE email = N'ada@example.com'), N'Completed', N'Örnek sipariş');

-- Siparişe The Witcher 3 ürününü ekliyoruz.
INSERT INTO order_items (sales_order_id, product_id, quantity, unit_price)
VALUES
(
    (SELECT sales_order_id FROM sales_orders WHERE notes = N'Örnek sipariş'
     AND customer_id = (SELECT customer_id FROM customers WHERE email = N'ada@example.com')),
    (SELECT product_id FROM products WHERE sku = N'WITCHER3-PC-COMP'),
    1,
    (SELECT unit_price FROM products WHERE sku = N'WITCHER3-PC-COMP')
);
