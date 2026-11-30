-- Game Store DBMS schema and sample data
-- Microsoft SQL Server 2019+; run against a newly created database.
SET XACT_ABORT ON;
BEGIN TRANSACTION;

CREATE TABLE developers (
    developer_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(160) NOT NULL UNIQUE,
    country CHAR(2),
    website NVARCHAR(MAX),
    CONSTRAINT developers_country_iso2 CHECK (
        country IS NULL OR (
            country COLLATE Latin1_General_100_BIN2 NOT LIKE '%[^A-Z]%'
            AND LEN(country) = 2
        )
    )
);

CREATE TABLE publishers (
    publisher_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(160) NOT NULL UNIQUE,
    country CHAR(2),
    website NVARCHAR(MAX),
    CONSTRAINT publishers_country_iso2 CHECK (
        country IS NULL OR (
            country COLLATE Latin1_General_100_BIN2 NOT LIKE '%[^A-Z]%'
            AND LEN(country) = 2
        )
    )
);

CREATE TABLE games (
    game_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    title NVARCHAR(200) NOT NULL UNIQUE,
    release_date DATE,
    release_year SMALLINT,
    description NVARCHAR(MAX),
    CONSTRAINT games_release_year_range CHECK (release_year IS NULL OR release_year BETWEEN 1950 AND 2100)
);

CREATE TABLE game_developers (
    game_id BIGINT NOT NULL REFERENCES games(game_id) ON DELETE CASCADE,
    developer_id BIGINT NOT NULL REFERENCES developers(developer_id) ON DELETE NO ACTION,
    contribution NVARCHAR(80) NOT NULL DEFAULT N'Developer',
    PRIMARY KEY (game_id, developer_id)
);

CREATE TABLE game_publishers (
    game_id BIGINT NOT NULL REFERENCES games(game_id) ON DELETE CASCADE,
    publisher_id BIGINT NOT NULL REFERENCES publishers(publisher_id) ON DELETE NO ACTION,
    PRIMARY KEY (game_id, publisher_id)
);

CREATE TABLE platforms (
    platform_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL UNIQUE,
    manufacturer NVARCHAR(120),
    platform_type NVARCHAR(30) NOT NULL DEFAULT N'Console',
    CONSTRAINT platforms_type_check CHECK (platform_type IN (N'Console', N'PC', N'Handheld', N'Mobile', N'Other'))
);

CREATE TABLE genres (
    genre_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE game_genres (
    game_id BIGINT NOT NULL REFERENCES games(game_id) ON DELETE CASCADE,
    genre_id BIGINT NOT NULL REFERENCES genres(genre_id) ON DELETE NO ACTION,
    PRIMARY KEY (game_id, genre_id)
);

CREATE TABLE rating_systems (
    rating_system_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(80) NOT NULL UNIQUE,
    region NVARCHAR(80) NOT NULL,
    website NVARCHAR(MAX)
);

CREATE TABLE age_ratings (
    age_rating_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    rating_system_id BIGINT NOT NULL REFERENCES rating_systems(rating_system_id) ON DELETE NO ACTION,
    code NVARCHAR(30) NOT NULL,
    minimum_age SMALLINT NOT NULL,
    description NVARCHAR(MAX),
    UNIQUE (rating_system_id, code),
    CONSTRAINT age_ratings_minimum_age CHECK (minimum_age BETWEEN 0 AND 21)
);

CREATE TABLE game_age_ratings (
    game_id BIGINT NOT NULL REFERENCES games(game_id) ON DELETE CASCADE,
    age_rating_id BIGINT NOT NULL REFERENCES age_ratings(age_rating_id) ON DELETE NO ACTION,
    PRIMARY KEY (game_id, age_rating_id)
);

CREATE TABLE products (
    product_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    game_id BIGINT NOT NULL REFERENCES games(game_id) ON DELETE NO ACTION,
    platform_id BIGINT NOT NULL REFERENCES platforms(platform_id) ON DELETE NO ACTION,
    edition NVARCHAR(100) NOT NULL DEFAULT N'Standard',
    sku NVARCHAR(40) NOT NULL UNIQUE,
    unit_price NUMERIC(10,2) NOT NULL,
    stock_quantity INTEGER NOT NULL DEFAULT 0,
    is_digital BIT NOT NULL DEFAULT 0,
    CONSTRAINT products_game_platform_edition_unique UNIQUE (game_id, platform_id, edition),
    CONSTRAINT products_price_nonnegative CHECK (unit_price >= 0),
    CONSTRAINT products_stock_nonnegative CHECK (stock_quantity >= 0)
);

CREATE TABLE game_scores (
    game_score_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    game_id BIGINT NOT NULL REFERENCES games(game_id) ON DELETE CASCADE,
    source NVARCHAR(80) NOT NULL,
    score NUMERIC(5,2) NOT NULL,
    scored_on DATE,
    UNIQUE (game_id, source),
    CONSTRAINT game_scores_range CHECK (score BETWEEN 0 AND 100)
);

CREATE TABLE customers (
    customer_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    first_name NVARCHAR(100) NOT NULL,
    last_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(254) NOT NULL UNIQUE,
    phone NVARCHAR(30),
    created_at DATETIMEOFFSET(7) NOT NULL DEFAULT SYSDATETIMEOFFSET(),
    CONSTRAINT customers_email_nonblank CHECK (LEN(LTRIM(RTRIM(email))) > 3)
);

CREATE TABLE sales_orders (
    sales_order_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES customers(customer_id) ON DELETE NO ACTION,
    ordered_at DATETIMEOFFSET(7) NOT NULL DEFAULT SYSDATETIMEOFFSET(),
    status NVARCHAR(20) NOT NULL DEFAULT N'Pending',
    notes NVARCHAR(MAX),
    CONSTRAINT sales_orders_status_check CHECK (status IN ('Pending', 'Processing', 'Shipped', 'Completed', 'Cancelled'))
);

CREATE TABLE order_items (
    sales_order_id BIGINT NOT NULL REFERENCES sales_orders(sales_order_id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(product_id) ON DELETE NO ACTION,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    PRIMARY KEY (sales_order_id, product_id),
    CONSTRAINT order_items_quantity_positive CHECK (quantity > 0),
    CONSTRAINT order_items_price_nonnegative CHECK (unit_price >= 0)
);

-- Index foreign-key and common filtering/join columns.
CREATE INDEX idx_game_developers_developer ON game_developers(developer_id);
CREATE INDEX idx_game_publishers_publisher ON game_publishers(publisher_id);
CREATE INDEX idx_game_genres_genre ON game_genres(genre_id);
CREATE INDEX idx_game_age_ratings_rating ON game_age_ratings(age_rating_id);
CREATE INDEX idx_products_game ON products(game_id);
CREATE INDEX idx_products_platform ON products(platform_id);
CREATE INDEX idx_products_price ON products(unit_price);
CREATE INDEX idx_game_scores_game ON game_scores(game_id);
CREATE INDEX idx_sales_orders_customer_date ON sales_orders(customer_id, ordered_at DESC);
CREATE INDEX idx_sales_orders_status ON sales_orders(status);
CREATE INDEX idx_order_items_product ON order_items(product_id);

-- Sample inserts skip rows whose natural or composite key already exists.
INSERT INTO developers (name, country)
SELECT v.name, v.country
FROM (VALUES ('CD Projekt Red', 'PL'), ('FromSoftware', 'JP'), ('ConcernedApe', 'US'),
             ('Nintendo EPD', 'JP'), ('Larian Studios', 'BE')) AS v(name, country)
WHERE NOT EXISTS (SELECT 1 FROM developers d WHERE d.name = v.name);

INSERT INTO publishers (name, country)
SELECT v.name, v.country
FROM (VALUES ('CD Projekt', 'PL'), ('Bandai Namco Entertainment', 'JP'), ('ConcernedApe', 'US'),
             ('Nintendo', 'JP'), ('Larian Studios', 'BE')) AS v(name, country)
WHERE NOT EXISTS (SELECT 1 FROM publishers p WHERE p.name = v.name);

INSERT INTO games (title, release_date, release_year, description)
SELECT v.title, v.release_date, v.release_year, v.description
FROM (VALUES
    ('The Witcher 3: Wild Hunt', CONVERT(date, '2015-05-19', 23), 2015, 'Open-world role-playing game.'),
    ('Elden Ring', CONVERT(date, '2022-02-25', 23), 2022, 'Action role-playing game.'),
    ('Stardew Valley', CONVERT(date, '2016-02-26', 23), 2016, 'Farming and life simulation game.'),
    ('The Legend of Zelda: Breath of the Wild', CONVERT(date, '2017-03-03', 23), 2017, 'Open-world action-adventure game.'),
    ('Baldur''s Gate 3', CONVERT(date, '2023-08-03', 23), 2023, 'Party-based role-playing game.')
) AS v(title, release_date, release_year, description)
WHERE NOT EXISTS (SELECT 1 FROM games g WHERE g.title = v.title);

INSERT INTO game_developers (game_id, developer_id, contribution)
SELECT g.game_id, d.developer_id, 'Developer'
FROM (VALUES ('The Witcher 3: Wild Hunt', 'CD Projekt Red'),
             ('Elden Ring', 'FromSoftware'),
             ('Stardew Valley', 'ConcernedApe'),
             ('The Legend of Zelda: Breath of the Wild', 'Nintendo EPD'),
             ('Baldur''s Gate 3', 'Larian Studios')) AS v(title, developer)
JOIN games g ON g.title = v.title
JOIN developers d ON d.name = v.developer
WHERE NOT EXISTS (
    SELECT 1 FROM game_developers gd
    WHERE gd.game_id = g.game_id AND gd.developer_id = d.developer_id
);

INSERT INTO game_publishers (game_id, publisher_id)
SELECT g.game_id, p.publisher_id
FROM (VALUES ('The Witcher 3: Wild Hunt', 'CD Projekt'),
             ('Elden Ring', 'Bandai Namco Entertainment'),
             ('Stardew Valley', 'ConcernedApe'),
             ('The Legend of Zelda: Breath of the Wild', 'Nintendo'),
             ('Baldur''s Gate 3', 'Larian Studios')) AS v(title, publisher)
JOIN games g ON g.title = v.title
JOIN publishers p ON p.name = v.publisher
WHERE NOT EXISTS (
    SELECT 1 FROM game_publishers gp
    WHERE gp.game_id = g.game_id AND gp.publisher_id = p.publisher_id
);

INSERT INTO platforms (name, manufacturer, platform_type)
SELECT v.name, v.manufacturer, v.platform_type
FROM (VALUES ('PC', 'Various', 'PC'), ('PlayStation 5', 'Sony', 'Console'),
             ('Nintendo Switch', 'Nintendo', 'Handheld')) AS v(name, manufacturer, platform_type)
WHERE NOT EXISTS (SELECT 1 FROM platforms p WHERE p.name = v.name);

INSERT INTO genres (name)
SELECT v.name
FROM (VALUES ('Action RPG'), ('RPG'), ('Simulation'), ('Adventure')) AS v(name)
WHERE NOT EXISTS (SELECT 1 FROM genres ge WHERE ge.name = v.name);

INSERT INTO game_genres (game_id, genre_id)
SELECT g.game_id, ge.genre_id
FROM (VALUES ('The Witcher 3: Wild Hunt', 'RPG'), ('Elden Ring', 'Action RPG'),
             ('Stardew Valley', 'Simulation'), ('The Legend of Zelda: Breath of the Wild', 'Adventure'),
             ('Baldur''s Gate 3', 'RPG')) AS v(title, genre)
JOIN games g ON g.title = v.title
JOIN genres ge ON ge.name = v.genre
WHERE NOT EXISTS (
    SELECT 1 FROM game_genres gg
    WHERE gg.game_id = g.game_id AND gg.genre_id = ge.genre_id
);

INSERT INTO rating_systems (name, region)
SELECT v.name, v.region
FROM (VALUES ('PEGI', 'Europe'), ('ESRB', 'North America')) AS v(name, region)
WHERE NOT EXISTS (SELECT 1 FROM rating_systems rs WHERE rs.name = v.name);

INSERT INTO age_ratings (rating_system_id, code, minimum_age, description)
SELECT rs.rating_system_id, v.code, v.minimum_age, v.description
FROM (VALUES ('PEGI', 'PEGI 12', 12, 'Suitable for ages 12 and up.'),
             ('PEGI', 'PEGI 16', 16, 'Suitable for ages 16 and up.'),
             ('PEGI', 'PEGI 18', 18, 'Suitable for adults.'),
             ('ESRB', 'T', 13, 'Teen.'),
             ('ESRB', 'M', 17, 'Mature.')) AS v(system_name, code, minimum_age, description)
JOIN rating_systems rs ON rs.name = v.system_name
WHERE NOT EXISTS (
    SELECT 1 FROM age_ratings ar
    WHERE ar.rating_system_id = rs.rating_system_id AND ar.code = v.code
);

INSERT INTO game_age_ratings (game_id, age_rating_id)
SELECT g.game_id, ar.age_rating_id
FROM (VALUES ('The Witcher 3: Wild Hunt', 'PEGI 18'), ('Elden Ring', 'PEGI 16'),
             ('Stardew Valley', 'PEGI 12'), ('The Legend of Zelda: Breath of the Wild', 'PEGI 12'),
             ('Baldur''s Gate 3', 'PEGI 18')) AS v(title, code)
JOIN games g ON g.title = v.title
JOIN age_ratings ar ON ar.code = v.code
JOIN rating_systems rs ON rs.rating_system_id = ar.rating_system_id AND rs.name = 'PEGI'
WHERE NOT EXISTS (
    SELECT 1 FROM game_age_ratings gar
    WHERE gar.game_id = g.game_id AND gar.age_rating_id = ar.age_rating_id
);

INSERT INTO products (game_id, platform_id, edition, sku, unit_price, stock_quantity, is_digital)
SELECT g.game_id, p.platform_id, v.edition, v.sku, v.price, v.stock, v.digital
FROM (VALUES
    ('The Witcher 3: Wild Hunt', 'PC', 'Complete Edition', 'WITCHER3-PC-COMP', 39.99, 120, 1),
    ('Elden Ring', 'PlayStation 5', 'Standard', 'ELDEN-PS5-STD', 59.99, 35, 0),
    ('Stardew Valley', 'PC', 'Standard', 'STARDEW-PC-STD', 14.99, 200, 1),
    ('The Legend of Zelda: Breath of the Wild', 'Nintendo Switch', 'Standard', 'ZELDA-SW-STD', 59.99, 18, 0),
    ('Baldur''s Gate 3', 'PC', 'Standard', 'BG3-PC-STD', 59.99, 75, 1)
) AS v(title, platform, edition, sku, price, stock, digital)
JOIN games g ON g.title = v.title
JOIN platforms p ON p.name = v.platform
WHERE NOT EXISTS (SELECT 1 FROM products pr WHERE pr.sku = v.sku);

INSERT INTO game_scores (game_id, source, score, scored_on)
SELECT g.game_id, 'Metacritic', v.score, v.scored_on
FROM (VALUES
    ('The Witcher 3: Wild Hunt', 93.00, CONVERT(date, '2015-05-18', 23)),
    ('Elden Ring', 96.00, CONVERT(date, '2022-02-23', 23)),
    ('Stardew Valley', 89.00, CONVERT(date, '2016-02-25', 23)),
    ('The Legend of Zelda: Breath of the Wild', 97.00, CONVERT(date, '2017-03-02', 23)),
    ('Baldur''s Gate 3', 96.00, CONVERT(date, '2023-08-03', 23))
) AS v(title, score, scored_on)
JOIN games g ON g.title = v.title
WHERE NOT EXISTS (
    SELECT 1 FROM game_scores gs WHERE gs.game_id = g.game_id AND gs.source = 'Metacritic'
);

INSERT INTO customers (first_name, last_name, email)
SELECT v.first_name, v.last_name, v.email
FROM (VALUES (N'Ada', N'Yılmaz', N'ada@example.com'), (N'Deniz', N'Kaya', N'deniz@example.com')) AS v(first_name, last_name, email)
WHERE NOT EXISTS (SELECT 1 FROM customers c WHERE c.email = v.email);

INSERT INTO sales_orders (customer_id, status, notes)
SELECT c.customer_id, 'Completed', 'Sample order'
FROM customers c
WHERE c.email = 'ada@example.com'
AND NOT EXISTS (
    SELECT 1 FROM sales_orders so
    WHERE so.customer_id = c.customer_id AND so.notes = 'Sample order'
);

INSERT INTO order_items (sales_order_id, product_id, quantity, unit_price)
SELECT so.sales_order_id, p.product_id, 1, p.unit_price
FROM sales_orders so
JOIN customers c ON c.customer_id = so.customer_id
JOIN products p ON p.sku = 'WITCHER3-PC-COMP'
WHERE c.email = 'ada@example.com'
AND so.notes = 'Sample order'
AND NOT EXISTS (
    SELECT 1 FROM order_items oi
    WHERE oi.sales_order_id = so.sales_order_id AND oi.product_id = p.product_id
);

COMMIT TRANSACTION;
