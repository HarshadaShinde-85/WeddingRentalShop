-- =========================
-- USERS
-- =========================
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    mobile VARCHAR(15),
    password VARCHAR(255),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- CATEGORY
-- =========================
CREATE TABLE category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL
);

-- =========================
-- SUBCATEGORY
-- =========================
CREATE TABLE subcategory (
    subcat_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    subcat_name VARCHAR(100),
    FOREIGN KEY (category_id) REFERENCES category(category_id)
);

-- =========================
-- TYPE
-- =========================
CREATE TABLE type (
    type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50)
);

-- =========================
-- PRODUCTS
-- =========================
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    subcat_id INT,
    type_id INT,

    product_name VARCHAR(200),
    description TEXT,
    size VARCHAR(50),
    price_per_day DECIMAL(10,2),
    max_rental_days INT,
    deposit_amount DECIMAL(10,2),

    stock_status ENUM('available','rented','damaged','repair') DEFAULT 'available',
    rating DECIMAL(3,2) DEFAULT 0.00,
    image VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (category_id) REFERENCES category(category_id),
    FOREIGN KEY (subcat_id) REFERENCES subcategory(subcat_id),
    FOREIGN KEY (type_id) REFERENCES type(type_id)
);

-- =========================
-- CART
-- =========================
CREATE TABLE cart (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    size VARCHAR(50),
    rental_days INT DEFAULT 1,
    quantity INT DEFAULT 1,
    start_date DATE,
    return_date DATE,
    item_rent_total DECIMAL(10,2) DEFAULT 0,
    item_deposit DECIMAL(10,2) DEFAULT 0,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =========================
-- ORDERS
-- =========================
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,

    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM('pending','confirmed','processing','delivered','returned','cancelled') DEFAULT 'pending',

    delivery_date DATE,
    return_due_date DATE,
    delivered_at DATETIME,
    returned_at DATETIME,

    cancellation_deadline TIMESTAMP,

    total_rent_amount DECIMAL(10,2),
    total_deposit DECIMAL(10,2),
    advance_amount DECIMAL(10,2),
    final_amount DECIMAL(10,2),

    late_fee DECIMAL(10,2) DEFAULT 0,
    damage_fee DECIMAL(10,2) DEFAULT 0,
    refund_amount DECIMAL(10,2) DEFAULT 0,

    total_amount_payable DECIMAL(10,2),

    payment_status ENUM('pending','paid') DEFAULT 'pending',
    final_payment_status ENUM('pending','paid') DEFAULT 'pending',
    payment_method VARCHAR(20),
    paid_amount DECIMAL(10,2),
    paid_at DATETIME,

    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- =========================
-- ORDER ITEMS
-- =========================
CREATE TABLE order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,

    size VARCHAR(50),
    rental_days INT,
    price_per_day DECIMAL(10,2),
    deposit_amount DECIMAL(10,2),
    total_deposit DECIMAL(10,2),
    total_price DECIMAL(10,2),

    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =========================
-- PAYMENTS
-- =========================
CREATE TABLE payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    user_id INT,

    amount DECIMAL(10,2),
    payment_type ENUM('advance','final','refund'),
    payment_method ENUM('upi','card','netbanking','cod'),
    payment_status ENUM('success','failed','pending') DEFAULT 'success',
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- =========================
-- RETURNS
-- =========================
CREATE TABLE returns (
    return_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,

    return_date DATE,
    returned_at DATETIME,

    late_days INT DEFAULT 0,
    late_fee DECIMAL(10,2) DEFAULT 0,

    damage_status ENUM('none','minor','major','repair') DEFAULT 'none',
    damage_fee DECIMAL(10,2) DEFAULT 0,

    remaining_amount_due DECIMAL(10,2),

    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =========================
-- FEEDBACK
-- =========================
CREATE TABLE feedback (
    feedback_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    product_id INT,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comments TEXT,
    feedback_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =========================
-- CONTACT MESSAGES
-- =========================
CREATE TABLE contact_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    subject VARCHAR(255),
    message TEXT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- REPORTS
-- =========================
CREATE TABLE reports (
    report_id INT AUTO_INCREMENT PRIMARY KEY,
    report_type VARCHAR(100),
    generated_by INT,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    file_path VARCHAR(200),
    FOREIGN KEY (generated_by) REFERENCES users(user_id)
);

-- =========================
-- PRODUCT VIEWS
-- =========================
CREATE TABLE product_views (
    view_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    product_id INT,
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- INDEXES
-- =========================
CREATE INDEX idx_feedback_user_rating ON feedback(user_id, rating);
CREATE INDEX idx_feedback_product ON feedback(product_id);
CREATE INDEX idx_order_user ON orders(user_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_products_category ON products(category_id);
