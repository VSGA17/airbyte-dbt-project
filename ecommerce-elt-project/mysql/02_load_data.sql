
USE maven_fuzzy_factory;

START TRANSACTION;

-- 1. Products

SELECT 'Cargando products' AS proceso;

LOAD DATA INFILE '/var/lib/mysql-files/products.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SHOW WARNINGS;


-- 2. Website sessions

SELECT 'Cargando website_sessions' AS proceso;

LOAD DATA INFILE '/var/lib/mysql-files/website_sessions.csv'
INTO TABLE website_sessions
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    website_session_id,
    created_at,
    user_id,
    is_repeat_session,
    @utm_source,
    @utm_campaign,
    @utm_content,
    device_type,
    @http_referer
)
SET
    utm_source = NULLIF(@utm_source, 'NULL'),
    utm_campaign = NULLIF(@utm_campaign, 'NULL'),
    utm_content = NULLIF(@utm_content, 'NULL'),
    http_referer = NULLIF(@http_referer, 'NULL');

SHOW WARNINGS;


-- 3. Website pageviews

SELECT 'Cargando website_pageviews' AS proceso;

LOAD DATA INFILE '/var/lib/mysql-files/website_pageviews.csv'
INTO TABLE website_pageviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SHOW WARNINGS;


-- 4. Orders

SELECT 'Cargando orders' AS proceso;

LOAD DATA INFILE '/var/lib/mysql-files/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SHOW WARNINGS;


-- 5. Order items

SELECT 'Cargando order_items' AS proceso;

LOAD DATA INFILE '/var/lib/mysql-files/order_items.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SHOW WARNINGS;


-- 6. Order item refunds

SELECT 'Cargando order_item_refunds' AS proceso;

LOAD DATA INFILE '/var/lib/mysql-files/order_item_refunds.csv'
INTO TABLE order_item_refunds
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SHOW WARNINGS;

COMMIT;

SELECT 'Importacion finalizada' AS resultado;
