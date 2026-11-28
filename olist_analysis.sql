USE OlistSales;
GO

-- 1. Recent delivered orders: SELECT, JOIN, WHERE, ORDER BY
SELECT TOP 10
    o.order_id,
    o.order_status,
    c.customer_state,
    o.order_purchase_timestamp,
    oi.product_id,
    oi.price
FROM dbo.olist_orders_dataset AS o
JOIN dbo.[olist_customers_dataset - Copy] AS c
    ON o.customer_id = c.customer_id
JOIN dbo.olist_order_items_dataset AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
ORDER BY o.order_purchase_timestamp DESC;
GO

-- 2. Top product categories by item sales
SELECT TOP 10
    p.product_category_name,
    COUNT(DISTINCT oi.order_id) AS order_count,
    SUM(oi.price) AS item_sales
FROM dbo.olist_order_items_dataset AS oi
JOIN dbo.products_import AS p
    ON oi.product_id = p.product_id
WHERE p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
ORDER BY item_sales DESC;
GO

-- 3. Payments by payment type
SELECT
    payment_type,
    COUNT(*) AS payment_count,
    SUM(payment_value) AS total_payments,
    AVG(payment_value) AS average_payment
FROM dbo.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_payments DESC;
GO

-- 4. Delivery timing and review scores
SELECT
    CASE
        WHEN DATEDIFF(
            DAY,
            o.order_estimated_delivery_date,
            o.order_delivered_customer_date
        ) > 0 THEN 'Late'
        ELSE 'On time or early'
    END AS delivery_result,
    COUNT(*) AS order_count,
    AVG(CAST(r.review_score AS DECIMAL(5, 2))) AS average_review
FROM dbo.olist_orders_dataset AS o
JOIN dbo.olist_order_reviews_dataset AS r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY
    CASE
        WHEN DATEDIFF(
            DAY,
            o.order_estimated_delivery_date,
            o.order_delivered_customer_date
        ) > 0 THEN 'Late'
        ELSE 'On time or early'
    END
ORDER BY average_review DESC;
GO

-- 5. Seller performance by state
SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS seller_count,
    COUNT(DISTINCT oi.order_id) AS order_count,
    SUM(oi.price) AS item_sales
FROM dbo.sellers AS s
JOIN dbo.olist_order_items_dataset AS oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY item_sales DESC;
GO