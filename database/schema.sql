-- ============================================
-- Student Marketplace - MySQL Database Schema
-- ============================================

CREATE DATABASE IF NOT EXISTS student_marketplace
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE student_marketplace;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100)        NOT NULL,
    email        VARCHAR(150) UNIQUE NOT NULL,
    password     VARCHAR(255)        NOT NULL,
    university   VARCHAR(100),
    profile_image VARCHAR(500),
    verified     BOOLEAN             NOT NULL DEFAULT FALSE,
    rating       DECIMAL(3,2)        NOT NULL DEFAULT 0.00,
    total_sales  INT                 NOT NULL DEFAULT 0,
    role         ENUM('USER','ADMIN') NOT NULL DEFAULT 'USER',
    created_at   DATETIME             NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_email (email)
) ENGINE=InnoDB;

-- Items table
CREATE TABLE IF NOT EXISTS items (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    title          VARCHAR(200)   NOT NULL,
    description    TEXT,
    price          DECIMAL(10,2)  NOT NULL,
    category       VARCHAR(50)    NOT NULL,
    item_condition ENUM('LIKE_NEW','EXCELLENT','GOOD','FAIR','POOR') NOT NULL DEFAULT 'GOOD',
    location       VARCHAR(200),
    view_count     INT            NOT NULL DEFAULT 0,
    wishlist_count INT            NOT NULL DEFAULT 0,
    featured       BOOLEAN        NOT NULL DEFAULT FALSE,
    status         ENUM('ACTIVE','SOLD','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    seller_id      BIGINT         NOT NULL,
    created_at     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (seller_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_category (category),
    INDEX idx_status (status),
    INDEX idx_seller (seller_id),
    INDEX idx_created (created_at DESC),
    FULLTEXT INDEX ft_search (title, description)
) ENGINE=InnoDB;

-- Item images
CREATE TABLE IF NOT EXISTS item_images (
    item_id   BIGINT       NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Item tags
CREATE TABLE IF NOT EXISTS item_tags (
    item_id BIGINT      NOT NULL,
    tag     VARCHAR(50) NOT NULL,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Messages table
CREATE TABLE IF NOT EXISTS messages (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    content     TEXT    NOT NULL,
    sender_id   BIGINT  NOT NULL,
    receiver_id BIGINT  NOT NULL,
    item_id     BIGINT,
    is_read     BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id)   REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (item_id)     REFERENCES items(id) ON DELETE SET NULL,
    INDEX idx_sender   (sender_id),
    INDEX idx_receiver (receiver_id),
    INDEX idx_conv     (sender_id, receiver_id)
) ENGINE=InnoDB;

-- Wishlist table
CREATE TABLE IF NOT EXISTS wishlist (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id    BIGINT   NOT NULL,
    item_id    BIGINT   NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_wishlist (user_id, item_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Reviews table
CREATE TABLE IF NOT EXISTS reviews (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    rating      TINYINT  NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT,
    reviewer_id BIGINT   NOT NULL,
    seller_id   BIGINT   NOT NULL,
    item_id     BIGINT,
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (reviewer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (seller_id)   REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (item_id)     REFERENCES items(id) ON DELETE SET NULL,
    INDEX idx_seller_reviews (seller_id)
) ENGINE=InnoDB;

-- ============================================
-- Seed Data
-- ============================================

-- Admin user  (password = Admin@1234)
INSERT INTO users (name, email, password, university, verified, rating, role)
VALUES ('Admin User', 'admin@unimarket.com',
        '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.',
        'UniMarket HQ', TRUE, 5.00, 'ADMIN');

-- Sample students  (password = Student@1234)
INSERT INTO users (name, email, password, university, verified, rating, role) VALUES
('Alex Johnson',  'alex@mit.edu',        '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'MIT',        TRUE,  4.80, 'USER'),
('Sarah Chen',    'sarah@stanford.edu',  '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'Stanford',   TRUE,  4.90, 'USER'),
('Marcus Rivera', 'marcus@mit.edu',      '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'MIT',        FALSE, 4.70, 'USER'),
('Priya Patel',   'priya@harvard.edu',   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'Harvard',    TRUE,  4.80, 'USER'),
('James Wu',      'james@yale.edu',      '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'Yale',       FALSE, 4.50, 'USER'),
('Emma Davis',    'emma@princeton.edu',  '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'Princeton',  TRUE,  4.60, 'USER'),
('Liam Thompson', 'liam@berklee.edu',    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'Berklee',    TRUE,  4.90, 'USER'),
('Kevin Park',    'kevin@ucla.edu',      '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'UCLA',       FALSE, 4.40, 'USER'),
('Aisha Mohammed','aisha@columbia.edu',  '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVKRzFbzq.', 'Columbia',   TRUE,  5.00, 'USER');

-- Sample items
INSERT INTO items (title, description, price, category, item_condition, location, view_count, wishlist_count, featured, status, seller_id) VALUES
('MacBook Pro 14" M3 Pro',         'Barely used MacBook Pro with M3 Pro chip. Comes with original charger and box.', 1499.00, 'electronics', 'LIKE_NEW',  'Campus Library',    234, 45, TRUE,  'ACTIVE', 2),
('Calculus: Early Transcendentals', 'Some highlights and notes, all chapters intact. Great for MATH 101.',          45.00,   'books',       'GOOD',      'Engineering Building', 89, 12, FALSE, 'ACTIVE', 3),
('Sony WH-1000XM5 Headphones',     'Premium noise-cancelling headphones. Perfect for studying.',                    199.00,  'electronics', 'EXCELLENT', 'Student Union',     156, 28, TRUE,  'ACTIVE', 4),
('IKEA ALEX Desk - White',         'Solid study desk with 5 drawers. Moving out of dorms.',                         75.00,   'furniture',   'GOOD',      'Dorm Block C',       67,  8, FALSE, 'ACTIVE', 5),
('Nike Air Max 270 - Size 10',     'Worn only a few times. Original box included.',                                  85.00,   'clothing',    'GOOD',      'Gym Lobby',         112, 19, FALSE, 'ACTIVE', 6),
('Yamaha FG800 Acoustic Guitar',   'Perfect beginner guitar. Comes with case, picks and extra strings.',            150.00,  'music',       'LIKE_NEW',  'Music Building',    198, 33, TRUE,  'ACTIVE', 7),
('PS5 DualSense Controller',       'Works perfectly. Minor cosmetic wear only. Charging cable included.',            55.00,   'games',       'GOOD',      'West Dorms',        143, 22, FALSE, 'ACTIVE', 8),
('iPad Pro 11" with Apple Pencil', 'iPad Pro 11" M2 with Apple Pencil 2nd gen. Screen protector included.',        650.00,  'electronics', 'EXCELLENT', 'Art Department',    289, 67, TRUE,  'ACTIVE', 9);

-- Item images
INSERT INTO item_images (item_id, image_url) VALUES
(1, 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600&auto=format'),
(2, 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=600&auto=format'),
(3, 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600&auto=format'),
(4, 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=600&auto=format'),
(5, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600&auto=format'),
(6, 'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?w=600&auto=format'),
(7, 'https://images.unsplash.com/photo-1606144042614-b2417e99c4e3?w=600&auto=format'),
(8, 'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=600&auto=format');

-- Item tags
INSERT INTO item_tags (item_id, tag) VALUES
(1,'apple'),(1,'laptop'),(1,'macbook'),
(2,'math'),(2,'calculus'),(2,'textbook'),
(3,'sony'),(3,'headphones'),(3,'audio'),
(4,'ikea'),(4,'desk'),(4,'furniture'),
(5,'nike'),(5,'shoes'),(5,'sneakers'),
(6,'guitar'),(6,'yamaha'),(6,'music'),
(7,'ps5'),(7,'playstation'),(7,'controller'),
(8,'ipad'),(8,'apple'),(8,'tablet');

-- Sample reviews
INSERT INTO reviews (rating, comment, reviewer_id, seller_id, item_id) VALUES
(5, 'Excellent seller! Item was exactly as described, fast response.', 3, 2, 1),
(5, 'Very smooth transaction. Would definitely buy from again!',       6, 4, 3),
(4, 'Good seller, item was in the condition described.',               8, 7, 6);
