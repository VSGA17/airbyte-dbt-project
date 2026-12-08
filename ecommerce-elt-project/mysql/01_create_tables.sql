
USE maven_fuzzy_factory;

CREATE TABLE IF NOT EXISTS products (
    product_id INT UNSIGNED PRIMARY KEY,
    created_at DATETIME NOT NULL,
    product_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS website_sessions (
    website_session_id INT UNSIGNED PRIMARY KEY,
    created_at DATETIME NOT NULL,
    user_id INT UNSIGNED NOT NULL,
    is_repeat_session TINYINT UNSIGNED NOT NULL,
    utm_source VARCHAR(50),
    utm_campaign VARCHAR(50),
    utm_content VARCHAR(50),
    device_type VARCHAR(20) NOT NULL,
    http_referer VARCHAR(255),
    INDEX idx_sessions_created_at (created_at),
    INDEX idx_sessions_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS website_pageviews (
    website_pageview_id INT UNSIGNED PRIMARY KEY,
    created_at DATETIME NOT NULL,
    website_session_id INT UNSIGNED NOT NULL,
    pageview_url VARCHAR(255) NOT NULL,
    INDEX idx_pageviews_session (website_session_id),
    INDEX idx_pageviews_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS orders (
    order_id INT UNSIGNED PRIMARY KEY,
    created_at DATETIME NOT NULL,
    website_session_id INT UNSIGNED NOT NULL,
    user_id INT UNSIGNED NOT NULL,
    primary_product_id INT UNSIGNED NOT NULL,
    items_purchased INT UNSIGNED NOT NULL,
    price_usd DECIMAL(12,2) NOT NULL,
    cogs_usd DECIMAL(12,2) NOT NULL,
    INDEX idx_orders_session (website_session_id),
    INDEX idx_orders_product (primary_product_id),
    INDEX idx_orders_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INT UNSIGNED PRIMARY KEY,
    created_at DATETIME NOT NULL,
    order_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    is_primary_item TINYINT UNSIGNED NOT NULL,
    price_usd DECIMAL(12,2) NOT NULL,
    cogs_usd DECIMAL(12,2) NOT NULL,
    INDEX idx_items_order (order_id),
    INDEX idx_items_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS order_item_refunds (
    order_item_refund_id INT UNSIGNED PRIMARY KEY,
    created_at DATETIME NOT NULL,
    order_item_id INT UNSIGNED NOT NULL,
    order_id INT UNSIGNED NOT NULL,
    refund_amount_usd DECIMAL(12,2) NOT NULL,
    INDEX idx_refunds_item (order_item_id),
    INDEX idx_refunds_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
