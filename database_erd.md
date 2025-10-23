# ERD HOÀN CHỈNH - Entity Relationship Diagram cho ShopCuaThuy

## Sơ đồ ERD hoàn chỉnh với tất cả bảng và mối quan hệ

```mermaid
erDiagram
    %% =============================================
    %% CORE USER MANAGEMENT
    %% =============================================
    users {
        varchar_50 id PK "Primary Key"
        varchar_255 email UK "Unique Email"
        varchar_255 password_hash "Hashed Password"
        varchar_255 name "Full Name"
        varchar_20 phone "Phone Number"
        varchar_500 avatar "Avatar URL"
        text address "Default Address"
        enum role "customer/seller/admin"
        enum status "active/inactive/banned"
        boolean email_verified "Email Verified"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
        timestamp last_login "Last Login"
    }

    sellers {
        varchar_50 id PK "Primary Key"
        varchar_50 user_id FK "User Reference"
        varchar_255 shop_name "Shop Name"
        varchar_255 shop_slug UK "Shop URL Slug"
        text description "Shop Description"
        varchar_100 business_license "Business License"
        varchar_50 tax_code "Tax Code"
        varchar_50 bank_account "Bank Account"
        varchar_100 bank_name "Bank Name"
        decimal_3_2 rating "Average Rating"
        int followers_count "Total Followers"
        int products_count "Total Products"
        boolean verified "Verified Seller"
        boolean featured "Featured Shop"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    user_addresses {
        varchar_50 id PK "Primary Key"
        varchar_50 user_id FK "User Reference"
        varchar_255 name "Contact Name"
        varchar_20 phone "Contact Phone"
        text address "Full Address"
        varchar_100 city "City"
        varchar_100 district "District"
        varchar_100 ward "Ward"
        varchar_20 postal_code "Postal Code"
        boolean is_default "Default Address"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    user_settings {
        varchar_50 id PK "Primary Key"
        varchar_50 user_id FK "User Reference"
        varchar_100 setting_key "Setting Key"
        text setting_value "Setting Value"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    %% =============================================
    %% PRODUCT MANAGEMENT
    %% =============================================
    categories {
        varchar_50 id PK "Primary Key"
        varchar_255 name "Category Name"
        varchar_255 slug UK "URL Slug"
        varchar_100 icon "Icon Name"
        varchar_500 image "Category Image"
        text description "Category Description"
        varchar_50 parent_id FK "Parent Category"
        int sort_order "Display Order"
        boolean is_active "Active Status"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    products {
        varchar_50 id PK "Primary Key"
        varchar_50 seller_id FK "Seller Reference"
        varchar_50 category_id FK "Category Reference"
        varchar_500 name "Product Name"
        varchar_500 slug UK "URL Slug"
        text description "Full Description"
        text short_description "Short Description"
        decimal_15_2 price "Current Price"
        decimal_15_2 original_price "Original Price"
        decimal_5_2 discount_percent "Discount %"
        varchar_100 sku "Product SKU"
        int stock_quantity "Stock Quantity"
        int min_stock_alert "Min Stock Alert"
        decimal_8_2 weight "Product Weight"
        varchar_100 dimensions "Dimensions"
        varchar_100 brand "Brand Name"
        varchar_100 model "Model Number"
        int warranty_period "Warranty Period"
        enum warranty_type "months/years"
        enum status "active/inactive/draft/out_of_stock"
        boolean featured "Featured Product"
        boolean free_shipping "Free Shipping"
        decimal_3_2 rating "Average Rating"
        int review_count "Total Reviews"
        int sold_count "Total Sold"
        int view_count "Total Views"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    product_images {
        varchar_50 id PK "Primary Key"
        varchar_50 product_id FK "Product Reference"
        varchar_500 image_url "Image URL"
        varchar_255 alt_text "Alt Text"
        int sort_order "Display Order"
        boolean is_primary "Primary Image"
        timestamp created_at "Created Date"
    }

    product_attributes {
        varchar_50 id PK "Primary Key"
        varchar_50 product_id FK "Product Reference"
        varchar_255 attribute_name "Attribute Name"
        varchar_500 attribute_value "Attribute Value"
        timestamp created_at "Created Date"
    }

    product_variants {
        varchar_50 id PK "Primary Key"
        varchar_50 product_id FK "Product Reference"
        varchar_255 variant_name "Variant Name"
        varchar_255 variant_value "Variant Value"
        decimal_15_2 price_adjustment "Price Adjustment"
        int stock_quantity "Stock Quantity"
        varchar_100 sku "Variant SKU"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    product_views {
        varchar_50 id PK "Primary Key"
        varchar_50 product_id FK "Product Reference"
        varchar_50 user_id FK "User Reference"
        varchar_45 ip_address "IP Address"
        text user_agent "User Agent"
        timestamp created_at "View Date"
    }

    %% =============================================
    %% ORDER MANAGEMENT
    %% =============================================
    orders {
        varchar_50 id PK "Primary Key"
        varchar_50 order_number UK "Order Number"
        varchar_50 user_id FK "Customer Reference"
        varchar_50 seller_id FK "Seller Reference"
        enum status "pending/confirmed/processing/shipped/delivered/cancelled/returned"
        enum payment_status "pending/paid/failed/refunded"
        enum payment_method "credit_card/debit_card/bank_transfer/momo/zalopay/cod"
        varchar_100 payment_id "Payment ID"
        decimal_15_2 subtotal "Subtotal Amount"
        decimal_15_2 shipping_fee "Shipping Fee"
        decimal_15_2 discount_amount "Discount Amount"
        decimal_15_2 tax_amount "Tax Amount"
        decimal_15_2 total_amount "Total Amount"
        varchar_3 currency "Currency Code"
        text shipping_address "Shipping Address"
        text billing_address "Billing Address"
        text notes "Order Notes"
        varchar_100 tracking_number "Tracking Number"
        timestamp shipped_at "Shipped Date"
        timestamp delivered_at "Delivered Date"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    order_items {
        varchar_50 id PK "Primary Key"
        varchar_50 order_id FK "Order Reference"
        varchar_50 product_id FK "Product Reference"
        varchar_50 variant_id FK "Variant Reference"
        varchar_500 product_name "Product Name"
        varchar_500 product_image "Product Image"
        int quantity "Quantity"
        decimal_15_2 unit_price "Unit Price"
        decimal_15_2 total_price "Total Price"
        timestamp created_at "Created Date"
    }

    cart_items {
        varchar_50 id PK "Primary Key"
        varchar_50 user_id FK "User Reference"
        varchar_50 product_id FK "Product Reference"
        varchar_50 variant_id FK "Variant Reference"
        int quantity "Quantity"
        decimal_15_2 price "Price"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    %% =============================================
    %% REVIEWS & FEEDBACK
    %% =============================================
    product_reviews {
        varchar_50 id PK "Primary Key"
        varchar_50 product_id FK "Product Reference"
        varchar_50 user_id FK "User Reference"
        varchar_50 order_id FK "Order Reference"
        int rating "Rating 1-5"
        varchar_255 title "Review Title"
        text content "Review Content"
        json images "Review Images"
        int helpful_count "Helpful Count"
        boolean verified_purchase "Verified Purchase"
        enum status "pending/approved/rejected"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    review_responses {
        varchar_50 id PK "Primary Key"
        varchar_50 review_id FK "Review Reference"
        varchar_50 seller_id FK "Seller Reference"
        text content "Response Content"
        timestamp created_at "Created Date"
    }

    %% =============================================
    %% PROMOTIONS & DISCOUNTS
    %% =============================================
    discount_codes {
        varchar_50 id PK "Primary Key"
        varchar_50 code UK "Discount Code"
        varchar_255 name "Code Name"
        text description "Code Description"
        enum type "percentage/fixed_amount"
        decimal_15_2 value "Discount Value"
        decimal_15_2 min_order_amount "Min Order Amount"
        decimal_15_2 max_discount_amount "Max Discount"
        int usage_limit "Usage Limit"
        int used_count "Used Count"
        timestamp start_date "Start Date"
        timestamp end_date "End Date"
        boolean is_active "Active Status"
        varchar_50 created_by FK "Created By"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    discount_code_usage {
        varchar_50 id PK "Primary Key"
        varchar_50 code_id FK "Code Reference"
        varchar_50 user_id FK "User Reference"
        varchar_50 order_id FK "Order Reference"
        decimal_15_2 discount_amount "Discount Amount"
        timestamp used_at "Used Date"
    }

    %% =============================================
    %% SHIPPING & LOGISTICS
    %% =============================================
    shipping_methods {
        varchar_50 id PK "Primary Key"
        varchar_255 name "Method Name"
        text description "Method Description"
        decimal_15_2 base_fee "Base Fee"
        decimal_15_2 free_shipping_threshold "Free Shipping Threshold"
        int estimated_days_min "Min Days"
        int estimated_days_max "Max Days"
        boolean is_active "Active Status"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    %% =============================================
    %% NOTIFICATIONS & MESSAGING
    %% =============================================
    notifications {
        varchar_50 id PK "Primary Key"
        varchar_50 user_id FK "User Reference"
        varchar_255 title "Notification Title"
        text content "Notification Content"
        enum type "order/promotion/system/message"
        varchar_50 related_id "Related Entity ID"
        boolean is_read "Read Status"
        timestamp created_at "Created Date"
    }

    messages {
        varchar_50 id PK "Primary Key"
        varchar_50 sender_id FK "Sender Reference"
        varchar_50 receiver_id FK "Receiver Reference"
        varchar_255 subject "Message Subject"
        text content "Message Content"
        boolean is_read "Read Status"
        timestamp created_at "Created Date"
    }

    %% =============================================
    %% ANALYTICS & REPORTING
    %% =============================================
    sales_analytics {
        varchar_50 id PK "Primary Key"
        varchar_50 seller_id FK "Seller Reference"
        date date "Analytics Date"
        int total_orders "Total Orders"
        decimal_15_2 total_revenue "Total Revenue"
        int total_products_sold "Products Sold"
        int new_customers "New Customers"
        timestamp created_at "Created Date"
    }

    %% =============================================
    %% WISHLIST & FOLLOWING
    %% =============================================
    wishlist {
        varchar_50 id PK "Primary Key"
        varchar_50 user_id FK "User Reference"
        varchar_50 product_id FK "Product Reference"
        timestamp created_at "Added Date"
    }

    shop_followers {
        varchar_50 id PK "Primary Key"
        varchar_50 user_id FK "User Reference"
        varchar_50 seller_id FK "Seller Reference"
        timestamp created_at "Follow Date"
    }

    %% =============================================
    %% SYSTEM CONFIGURATION
    %% =============================================
    system_settings {
        varchar_50 id PK "Primary Key"
        varchar_100 setting_key UK "Setting Key"
        text setting_value "Setting Value"
        text description "Setting Description"
        timestamp created_at "Created Date"
        timestamp updated_at "Last Updated"
    }

    %% =============================================
    %% COMPLETE RELATIONSHIPS
    %% =============================================
    
    %% User Core Relationships
    users ||--o{ sellers : "becomes"
    users ||--o{ user_addresses : "has_addresses"
    users ||--o{ user_settings : "has_settings"
    
    %% User Shopping Relationships
    users ||--o{ orders : "places_orders"
    users ||--o{ cart_items : "has_cart"
    users ||--o{ wishlist : "has_wishlist"
    users ||--o{ product_reviews : "writes_reviews"
    users ||--o{ product_views : "views_products"
    users ||--o{ discount_code_usage : "uses_codes"
    
    %% User Social Relationships
    users ||--o{ shop_followers : "follows_shops"
    users ||--o{ notifications : "receives_notifications"
    users ||--o{ messages : "sends_messages"
    users ||--o{ messages : "receives_messages"
    
    %% Seller Business Relationships
    sellers ||--o{ products : "sells_products"
    sellers ||--o{ orders : "receives_orders"
    sellers ||--o{ sales_analytics : "has_analytics"
    sellers ||--o{ review_responses : "responds_to_reviews"
    sellers ||--o{ shop_followers : "has_followers"
    
    %% Category Hierarchy
    categories ||--o{ categories : "has_subcategories"
    categories ||--o{ products : "contains_products"
    
    %% Product Details
    products ||--o{ product_images : "has_images"
    products ||--o{ product_attributes : "has_attributes"
    products ||--o{ product_variants : "has_variants"
    products ||--o{ product_reviews : "receives_reviews"
    products ||--o{ product_views : "tracked_views"
    
    %% Product Shopping
    products ||--o{ order_items : "included_in_orders"
    products ||--o{ cart_items : "added_to_cart"
    products ||--o{ wishlist : "favorited_by_users"
    
    %% Order Processing
    orders ||--o{ order_items : "contains_items"
    orders ||--o{ discount_code_usage : "uses_discounts"
    orders ||--o{ product_reviews : "generates_reviews"
    
    %% Review System
    product_reviews ||--o{ review_responses : "has_responses"
    
    %% Discount System
    discount_codes ||--o{ discount_code_usage : "used_in_orders"
    users ||--o{ discount_codes : "creates_codes"
    
    %% Variant Relationships
    product_variants ||--o{ order_items : "ordered_as_variant"
    product_variants ||--o{ cart_items : "cart_as_variant"
```

## Mô tả các mối quan hệ chính

### 1. **Quan hệ User - Seller**
- Một user có thể có một seller account
- Seller kế thừa thông tin từ user

### 2. **Quan hệ Product - Category**
- Một sản phẩm thuộc một danh mục
- Danh mục có thể có danh mục con (parent-child)

### 3. **Quan hệ Order - Product**
- Một đơn hàng chứa nhiều sản phẩm (order_items)
- Một sản phẩm có thể trong nhiều đơn hàng

### 4. **Quan hệ Review - Product**
- Một sản phẩm có nhiều đánh giá
- Một user có thể đánh giá nhiều sản phẩm

### 5. **Quan hệ Wishlist - User**
- Một user có thể yêu thích nhiều sản phẩm
- Một sản phẩm có thể được nhiều user yêu thích

## Các ràng buộc quan trọng

### 1. **Foreign Key Constraints**
- Đảm bảo tính toàn vẹn dữ liệu
- CASCADE DELETE cho các bảng phụ thuộc
- RESTRICT DELETE cho các bảng quan trọng

### 2. **Unique Constraints**
- Email, slug, order_number phải unique
- Composite unique cho wishlist, cart_items

### 3. **Check Constraints**
- Rating từ 1-5
- Quantity, price phải >= 0
- Status values phải hợp lệ

## Performance Optimization

### 1. **Indexes**
- Primary keys tự động có index
- Foreign keys có index
- Composite indexes cho queries phức tạp
- Full-text search cho products

### 2. **Views**
- `seller_dashboard`: Tổng quan bán hàng
- `top_selling_products`: Sản phẩm bán chạy

### 3. **Triggers**
- Auto-update product rating
- Auto-update seller product count
- Auto-update sold count
