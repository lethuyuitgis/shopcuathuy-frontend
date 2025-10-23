-- =============================================
-- SHOPCUATHUY E-COMMERCE DATABASE SCHEMA
-- =============================================

-- Tạo database
CREATE DATABASE IF NOT EXISTS shopcuathuy 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE shopcuathuy;

-- =============================================
-- 1. BẢNG NGƯỜI DÙNG VÀ XÁC THỰC
-- =============================================

-- Bảng người dùng chính
CREATE TABLE users (
    id VARCHAR(50) PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    avatar VARCHAR(500),
    address TEXT,
    role ENUM('customer', 'seller', 'admin') DEFAULT 'customer',
    status ENUM('active', 'inactive', 'banned') DEFAULT 'active',
    email_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL,
    
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
);

-- Bảng thông tin người bán
CREATE TABLE sellers (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    shop_name VARCHAR(255) NOT NULL,
    shop_slug VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    business_license VARCHAR(100),
    tax_code VARCHAR(50),
    bank_account VARCHAR(50),
    bank_name VARCHAR(100),
    rating DECIMAL(3,2) DEFAULT 0.00,
    followers_count INT DEFAULT 0,
    products_count INT DEFAULT 0,
    verified BOOLEAN DEFAULT FALSE,
    featured BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_shop_slug (shop_slug),
    INDEX idx_verified (verified),
    INDEX idx_featured (featured),
    INDEX idx_rating (rating)
);

-- =============================================
-- 2. BẢNG DANH MỤC VÀ SẢN PHẨM
-- =============================================

-- Bảng danh mục sản phẩm
CREATE TABLE categories (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    icon VARCHAR(100),
    image VARCHAR(500),
    description TEXT,
    parent_id VARCHAR(50) NULL,
    sort_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL,
    INDEX idx_slug (slug),
    INDEX idx_parent_id (parent_id),
    INDEX idx_is_active (is_active),
    INDEX idx_sort_order (sort_order)
);

-- Bảng sản phẩm
CREATE TABLE products (
    id VARCHAR(50) PRIMARY KEY,
    seller_id VARCHAR(50) NOT NULL,
    category_id VARCHAR(50) NOT NULL,
    name VARCHAR(500) NOT NULL,
    slug VARCHAR(500) UNIQUE NOT NULL,
    description TEXT,
    short_description TEXT,
    price DECIMAL(15,2) NOT NULL,
    original_price DECIMAL(15,2),
    discount_percent DECIMAL(5,2) DEFAULT 0,
    sku VARCHAR(100),
    stock_quantity INT DEFAULT 0,
    min_stock_alert INT DEFAULT 5,
    weight DECIMAL(8,2),
    dimensions VARCHAR(100),
    brand VARCHAR(100),
    model VARCHAR(100),
    warranty_period INT,
    warranty_type ENUM('months', 'years') DEFAULT 'months',
    status ENUM('active', 'inactive', 'draft', 'out_of_stock') DEFAULT 'draft',
    featured BOOLEAN DEFAULT FALSE,
    free_shipping BOOLEAN DEFAULT FALSE,
    rating DECIMAL(3,2) DEFAULT 0.00,
    review_count INT DEFAULT 0,
    sold_count INT DEFAULT 0,
    view_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT,
    INDEX idx_seller_id (seller_id),
    INDEX idx_category_id (category_id),
    INDEX idx_slug (slug),
    INDEX idx_status (status),
    INDEX idx_featured (featured),
    INDEX idx_price (price),
    INDEX idx_rating (rating),
    INDEX idx_created_at (created_at),
    FULLTEXT idx_search (name, description, short_description)
);

-- Bảng hình ảnh sản phẩm
CREATE TABLE product_images (
    id VARCHAR(50) PRIMARY KEY,
    product_id VARCHAR(50) NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255),
    sort_order INT DEFAULT 0,
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_product_id (product_id),
    INDEX idx_sort_order (sort_order),
    INDEX idx_is_primary (is_primary)
);

-- Bảng thuộc tính sản phẩm
CREATE TABLE product_attributes (
    id VARCHAR(50) PRIMARY KEY,
    product_id VARCHAR(50) NOT NULL,
    attribute_name VARCHAR(255) NOT NULL,
    attribute_value VARCHAR(500) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_product_id (product_id),
    INDEX idx_attribute_name (attribute_name)
);

-- Bảng biến thể sản phẩm (màu sắc, kích thước, v.v.)
CREATE TABLE product_variants (
    id VARCHAR(50) PRIMARY KEY,
    product_id VARCHAR(50) NOT NULL,
    variant_name VARCHAR(255) NOT NULL,
    variant_value VARCHAR(255) NOT NULL,
    price_adjustment DECIMAL(15,2) DEFAULT 0,
    stock_quantity INT DEFAULT 0,
    sku VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_product_id (product_id),
    INDEX idx_sku (sku)
);

-- =============================================
-- 3. BẢNG GIỎ HÀNG VÀ ĐƠN HÀNG
-- =============================================

-- Bảng giỏ hàng
CREATE TABLE cart_items (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    variant_id VARCHAR(50) NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(15,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(id) ON DELETE SET NULL,
    UNIQUE KEY unique_user_product_variant (user_id, product_id, variant_id),
    INDEX idx_user_id (user_id),
    INDEX idx_product_id (product_id)
);

-- Bảng đơn hàng
CREATE TABLE orders (
    id VARCHAR(50) PRIMARY KEY,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    user_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    status ENUM('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled', 'returned') DEFAULT 'pending',
    payment_status ENUM('pending', 'paid', 'failed', 'refunded') DEFAULT 'pending',
    payment_method ENUM('credit_card', 'debit_card', 'bank_transfer', 'momo', 'zalopay', 'cod') NOT NULL,
    payment_id VARCHAR(100),
    subtotal DECIMAL(15,2) NOT NULL,
    shipping_fee DECIMAL(15,2) DEFAULT 0,
    discount_amount DECIMAL(15,2) DEFAULT 0,
    tax_amount DECIMAL(15,2) DEFAULT 0,
    total_amount DECIMAL(15,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'VND',
    shipping_address TEXT NOT NULL,
    billing_address TEXT,
    notes TEXT,
    tracking_number VARCHAR(100),
    shipped_at TIMESTAMP NULL,
    delivered_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT,
    FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE RESTRICT,
    INDEX idx_user_id (user_id),
    INDEX idx_seller_id (seller_id),
    INDEX idx_order_number (order_number),
    INDEX idx_status (status),
    INDEX idx_payment_status (payment_status),
    INDEX idx_created_at (created_at)
);

-- Bảng chi tiết đơn hàng
CREATE TABLE order_items (
    id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    variant_id VARCHAR(50) NULL,
    product_name VARCHAR(500) NOT NULL,
    product_image VARCHAR(500),
    quantity INT NOT NULL,
    unit_price DECIMAL(15,2) NOT NULL,
    total_price DECIMAL(15,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT,
    FOREIGN KEY (variant_id) REFERENCES product_variants(id) ON DELETE SET NULL,
    INDEX idx_order_id (order_id),
    INDEX idx_product_id (product_id)
);

-- =============================================
-- 4. BẢNG ĐÁNH GIÁ VÀ PHẢN HỒI
-- =============================================

-- Bảng đánh giá sản phẩm
CREATE TABLE product_reviews (
    id VARCHAR(50) PRIMARY KEY,
    product_id VARCHAR(50) NOT NULL,
    user_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title VARCHAR(255),
    content TEXT,
    images JSON,
    helpful_count INT DEFAULT 0,
    verified_purchase BOOLEAN DEFAULT FALSE,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL,
    UNIQUE KEY unique_user_product_order (user_id, product_id, order_id),
    INDEX idx_product_id (product_id),
    INDEX idx_user_id (user_id),
    INDEX idx_rating (rating),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
);

-- Bảng phản hồi đánh giá
CREATE TABLE review_responses (
    id VARCHAR(50) PRIMARY KEY,
    review_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (review_id) REFERENCES product_reviews(id) ON DELETE CASCADE,
    FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
    INDEX idx_review_id (review_id),
    INDEX idx_seller_id (seller_id)
);

-- =============================================
-- 5. BẢNG KHUYẾN MÃI VÀ GIẢM GIÁ
-- =============================================

-- Bảng mã giảm giá
CREATE TABLE discount_codes (
    id VARCHAR(50) PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    type ENUM('percentage', 'fixed_amount') NOT NULL,
    value DECIMAL(15,2) NOT NULL,
    min_order_amount DECIMAL(15,2) DEFAULT 0,
    max_discount_amount DECIMAL(15,2),
    usage_limit INT,
    used_count INT DEFAULT 0,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_by VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE RESTRICT,
    INDEX idx_code (code),
    INDEX idx_is_active (is_active),
    INDEX idx_start_date (start_date),
    INDEX idx_end_date (end_date)
);

-- Bảng sử dụng mã giảm giá
CREATE TABLE discount_code_usage (
    id VARCHAR(50) PRIMARY KEY,
    code_id VARCHAR(50) NOT NULL,
    user_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    discount_amount DECIMAL(15,2) NOT NULL,
    used_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (code_id) REFERENCES discount_codes(id) ON DELETE RESTRICT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    UNIQUE KEY unique_code_user_order (code_id, user_id, order_id),
    INDEX idx_code_id (code_id),
    INDEX idx_user_id (user_id),
    INDEX idx_order_id (order_id)
);

-- =============================================
-- 6. BẢNG VẬN CHUYỂN VÀ ĐỊA CHỈ
-- =============================================

-- Bảng địa chỉ người dùng
CREATE TABLE user_addresses (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    city VARCHAR(100) NOT NULL,
    district VARCHAR(100) NOT NULL,
    ward VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20),
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_is_default (is_default)
);

-- Bảng phương thức vận chuyển
CREATE TABLE shipping_methods (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    base_fee DECIMAL(15,2) NOT NULL,
    free_shipping_threshold DECIMAL(15,2),
    estimated_days_min INT NOT NULL,
    estimated_days_max INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_is_active (is_active)
);

-- =============================================
-- 7. BẢNG THÔNG BÁO VÀ TIN NHẮN
-- =============================================

-- Bảng thông báo
CREATE TABLE notifications (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    type ENUM('order', 'promotion', 'system', 'message') NOT NULL,
    related_id VARCHAR(50),
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_is_read (is_read),
    INDEX idx_type (type),
    INDEX idx_created_at (created_at)
);

-- Bảng tin nhắn
CREATE TABLE messages (
    id VARCHAR(50) PRIMARY KEY,
    sender_id VARCHAR(50) NOT NULL,
    receiver_id VARCHAR(50) NOT NULL,
    subject VARCHAR(255),
    content TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_sender_id (sender_id),
    INDEX idx_receiver_id (receiver_id),
    INDEX idx_is_read (is_read),
    INDEX idx_created_at (created_at)
);

-- =============================================
-- 8. BẢNG THỐNG KÊ VÀ PHÂN TÍCH
-- =============================================

-- Bảng thống kê bán hàng
CREATE TABLE sales_analytics (
    id VARCHAR(50) PRIMARY KEY,
    seller_id VARCHAR(50) NOT NULL,
    date DATE NOT NULL,
    total_orders INT DEFAULT 0,
    total_revenue DECIMAL(15,2) DEFAULT 0,
    total_products_sold INT DEFAULT 0,
    new_customers INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
    UNIQUE KEY unique_seller_date (seller_id, date),
    INDEX idx_seller_id (seller_id),
    INDEX idx_date (date)
);

-- Bảng theo dõi lượt xem sản phẩm
CREATE TABLE product_views (
    id VARCHAR(50) PRIMARY KEY,
    product_id VARCHAR(50) NOT NULL,
    user_id VARCHAR(50),
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_product_id (product_id),
    INDEX idx_user_id (user_id),
    INDEX idx_created_at (created_at)
);

-- =============================================
-- 9. BẢNG YÊU THÍCH VÀ THEO DÕI
-- =============================================

-- Bảng sản phẩm yêu thích
CREATE TABLE wishlist (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_product (user_id, product_id),
    INDEX idx_user_id (user_id),
    INDEX idx_product_id (product_id)
);

-- Bảng theo dõi shop
CREATE TABLE shop_followers (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_seller (user_id, seller_id),
    INDEX idx_user_id (user_id),
    INDEX idx_seller_id (seller_id)
);

-- =============================================
-- 10. BẢNG CẤU HÌNH VÀ SETTINGS
-- =============================================

-- Bảng cài đặt hệ thống
CREATE TABLE system_settings (
    id VARCHAR(50) PRIMARY KEY,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_setting_key (setting_key)
);

-- Bảng cài đặt người dùng
CREATE TABLE user_settings (
    id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50) NOT NULL,
    setting_key VARCHAR(100) NOT NULL,
    setting_value TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_setting (user_id, setting_key),
    INDEX idx_user_id (user_id),
    INDEX idx_setting_key (setting_key)
);

-- =============================================
-- 11. TRIGGERS VÀ STORED PROCEDURES
-- =============================================

-- Trigger cập nhật số lượng sản phẩm của seller
DELIMITER //
CREATE TRIGGER update_seller_products_count 
AFTER INSERT ON products
FOR EACH ROW
BEGIN
    UPDATE sellers 
    SET products_count = products_count + 1 
    WHERE id = NEW.seller_id;
END//

CREATE TRIGGER update_seller_products_count_delete 
AFTER DELETE ON products
FOR EACH ROW
BEGIN
    UPDATE sellers 
    SET products_count = products_count - 1 
    WHERE id = OLD.seller_id;
END//

-- Trigger cập nhật rating sản phẩm
CREATE TRIGGER update_product_rating 
AFTER INSERT ON product_reviews
FOR EACH ROW
BEGIN
    UPDATE products 
    SET rating = (
        SELECT AVG(rating) 
        FROM product_reviews 
        WHERE product_id = NEW.product_id 
        AND status = 'approved'
    ),
    review_count = (
        SELECT COUNT(*) 
        FROM product_reviews 
        WHERE product_id = NEW.product_id 
        AND status = 'approved'
    )
    WHERE id = NEW.product_id;
END//

-- Trigger cập nhật số lượng đã bán
CREATE TRIGGER update_product_sold_count 
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products 
    SET sold_count = sold_count + NEW.quantity 
    WHERE id = NEW.product_id;
END//

DELIMITER ;

-- =============================================
-- 12. VIEWS CHO BÁO CÁO
-- =============================================

-- View tổng quan bán hàng
CREATE VIEW seller_dashboard AS
SELECT 
    s.id as seller_id,
    s.shop_name,
    s.rating,
    s.followers_count,
    s.products_count,
    COUNT(DISTINCT o.id) as total_orders,
    COALESCE(SUM(o.total_amount), 0) as total_revenue,
    COALESCE(AVG(o.total_amount), 0) as avg_order_value
FROM sellers s
LEFT JOIN orders o ON s.id = o.seller_id 
    AND o.status IN ('delivered', 'shipped', 'processing')
GROUP BY s.id, s.shop_name, s.rating, s.followers_count, s.products_count;

-- View sản phẩm bán chạy
CREATE VIEW top_selling_products AS
SELECT 
    p.id,
    p.name,
    p.price,
    p.rating,
    p.sold_count,
    s.shop_name,
    c.name as category_name
FROM products p
JOIN sellers s ON p.seller_id = s.id
JOIN categories c ON p.category_id = c.id
WHERE p.status = 'active'
ORDER BY p.sold_count DESC;

-- =============================================
-- 13. INSERT DỮ LIỆU MẪU
-- =============================================

-- Insert categories
INSERT INTO categories (id, name, slug, icon, image, description) VALUES
('1', 'Điện thoại & Phụ kiện', 'dien-thoai-phu-kien', 'Smartphone', '/category-phone.jpg', 'Điện thoại, tai nghe, sạc và các phụ kiện công nghệ'),
('2', 'Thời trang', 'thoi-trang', 'Shirt', '/category-women-fashion.jpg', 'Quần áo, giày dép, phụ kiện thời trang'),
('3', 'Làm đẹp', 'lam-dep', 'Sparkles', '/category-beauty.jpg', 'Mỹ phẩm, skincare, nước hoa'),
('4', 'Đồ gia dụng', 'do-gia-dung', 'Home', '/category-home.jpg', 'Đồ dùng nhà bếp, nội thất, trang trí'),
('5', 'Thực phẩm', 'thuc-pham', 'Apple', '/category-food.jpg', 'Thực phẩm tươi, đồ uống, đặc sản'),
('6', 'Sách & Văn phòng phẩm', 'sach-van-phong-pham', 'BookOpen', '/category-books.jpg', 'Sách, tập, bút, dụng cụ học tập'),
('7', 'Thể thao', 'the-thao', 'Activity', '/category-sports.jpg', 'Quần áo thể thao, giày, dụng cụ tập luyện'),
('8', 'Đồ chơi', 'do-choi', 'Gamepad2', '/category-toys.jpg', 'Đồ chơi trẻ em, board game, mô hình'),
('9', 'Điện tử', 'dien-tu', 'Zap', '/category-electronics.jpg', 'Laptop, máy tính, thiết bị điện tử');

-- Insert system settings
INSERT INTO system_settings (id, setting_key, setting_value, description) VALUES
('1', 'site_name', 'ShopCuaThuy', 'Tên website'),
('2', 'currency', 'VND', 'Đơn vị tiền tệ'),
('3', 'free_shipping_threshold', '500000', 'Ngưỡng miễn phí vận chuyển'),
('4', 'max_upload_size', '10485760', 'Kích thước tối đa upload (bytes)'),
('5', 'allowed_image_types', 'jpg,jpeg,png,gif,webp', 'Các loại file ảnh được phép');

-- =============================================
-- 14. INDEXES BỔ SUNG CHO PERFORMANCE
-- =============================================

-- Composite indexes cho queries phức tạp
CREATE INDEX idx_products_seller_category ON products(seller_id, category_id);
CREATE INDEX idx_orders_user_status ON orders(user_id, status);
CREATE INDEX idx_orders_seller_status ON orders(seller_id, status);
CREATE INDEX idx_reviews_product_rating ON product_reviews(product_id, rating);
CREATE INDEX idx_cart_user_product ON cart_items(user_id, product_id);

-- =============================================
-- KẾT THÚC SCHEMA
-- =============================================
