/*
Cấu trúc các bảng:
customers (customer_id, customer_name, city)
orders (order_id, customer_id, order_date, total_amount)
order_items (item_id, order_id, product_name, quantity, price)
*/

-- =================================================================
-- 1. ALIAS: Hiển thị danh sách tất cả các đơn hàng
-- =================================================================
SELECT
    c.customer_name AS "Tên khách",
    o.order_date AS "Ngày đặt hàng",
    o.total_amount AS "Tổng tiền"
FROM
    customers c
INNER JOIN
    orders o ON c.customer_id = o.customer_id;


-- =================================================================
-- 2. Aggregate Functions: Tính các thông tin tổng hợp
-- (Tính toán trên tất cả các đơn hàng)
-- =================================================================
SELECT
    SUM(total_amount) AS "Tổng doanh thu",
    AVG(total_amount) AS "Trung bình giá trị đơn hàng",
    MAX(total_amount) AS "Đơn hàng lớn nhất",
    MIN(total_amount) AS "Đơn hàng nhỏ nhất",
    COUNT(order_id) AS "Số lượng đơn hàng"
FROM
    orders;


-- =================================================================
-- 3. GROUP BY / HAVING: Tổng doanh thu theo thành phố > 10.000
-- =================================================================
SELECT
    c.city,
    SUM(o.total_amount) AS total_revenue
FROM
    customers c
INNER JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY
    c.city
HAVING
    SUM(o.total_amount) > 10000;


-- =================================================================
-- 4. JOIN: Chi tiết sản phẩm đã bán (JOIN 3 bảng)
-- (Hiển thị Tên khách hàng, Ngày đặt hàng, Số lượng và Giá)
-- =================================================================
SELECT
    c.customer_name AS "Tên khách hàng",
    o.order_date AS "Ngày đặt hàng",
    oi.product_name AS "Tên sản phẩm",
    oi.quantity AS "Số lượng",
    oi.price AS "Giá mỗi sản phẩm",
    (oi.quantity * oi.price) AS "Tổng tiền mục hàng"
FROM
    customers c
INNER JOIN
    orders o ON c.customer_id = o.customer_id
INNER JOIN
    order_items oi ON o.order_id = oi.order_id
ORDER BY
    c.customer_name, o.order_date;


-- =================================================================
-- 5. Subquery: Khách hàng có tổng doanh thu cao nhất
-- =================================================================
SELECT
    c.customer_name
FROM
    customers c
INNER JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_name
HAVING
    SUM(o.total_amount) = (
        -- Subquery: Tìm tổng doanh thu lớn nhất của một khách hàng
        SELECT
            MAX(total_customer_revenue)
        FROM
            (
                -- Truy vấn con bên trong: Tính tổng doanh thu cho mỗi khách hàng
                SELECT
                    SUM(total_amount) AS total_customer_revenue
                FROM
                    orders
                GROUP BY
                    customer_id
            ) AS CustomerRevenue
    );


-- =================================================================
-- 6. UNION và INTERSECT
-- =================================================================

-- a. UNION: Hiển thị danh sách TẤT CẢ thành phố có khách hàng HOẶC có đơn hàng
-- (Trong hệ thống chuẩn, điều này tương đương với danh sách tất cả thành phố trong bảng customers)
SELECT city FROM customers
UNION
SELECT c.city FROM customers c INNER JOIN orders o ON c.customer_id = o.customer_id;

-- b. INTERSECT: Hiển thị các thành phố VỪA có khách hàng VỪA có đơn hàng
-- (Tương đương với danh sách thành phố có khách hàng đã từng đặt hàng)
SELECT
    city
FROM
    customers
INTERSECT
SELECT
    c.city
FROM
    customers c
INNER JOIN
    orders o ON c.customer_id = o.customer_id;