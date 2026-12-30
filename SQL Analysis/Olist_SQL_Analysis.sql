-- PROJECT: Olist E-Commerce Analysis
-- Author: Koel Pandit
-- Tool: SQLite
-- SECTION 1: Data Validation
SELECT 'Customers' AS TableName,
       COUNT(*) AS TotalRows,
       COUNT(DISTINCT customer_id) AS UniqueIDs
FROM customers

UNION ALL

SELECT 'Products', COUNT(*),
       COUNT(DISTINCT product_id)
FROM products

UNION ALL

SELECT 'Sellers', COUNT(*),
       COUNT(DISTINCT seller_id)
FROM sellers

UNION ALL

SELECT 'Category Translation', COUNT(*),
       COUNT(DISTINCT product_category_name)
FROM category_translation;

SELECT COUNT(*) AS UnmatchedOrders
FROM order_items AS oi
LEFT JOIN orders AS o
ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


SELECT 'Order to Customer' AS Relationship,
       COUNT(*) AS UnmatchedRecords
FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT 'Item to Seller', COUNT(*)
FROM order_items oi
LEFT JOIN sellers s
ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT 'Payment to Order', COUNT(*)
FROM payments p
LEFT JOIN orders o
ON p.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 'Review to Order', COUNT(*)
FROM reviews r
LEFT JOIN orders o
ON r.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 'Product to Category Translation', COUNT(*)
FROM products p
LEFT JOIN category_translation ct
ON p.product_category_name = ct.product_category_name
WHERE ct.product_category_name IS NULL;

SELECT p.product_category_name,
       COUNT(*) AS TotalProducts
FROM products AS p
LEFT JOIN category_translation AS ct
ON p.product_category_name = ct.product_category_name
WHERE ct.product_category_name IS NULL
GROUP BY p.product_category_name
ORDER BY TotalProducts DESC;

SELECT COUNT(*) AS TotalItems,

SUM(CASE
    WHEN TYPEOF(price) NOT IN ('integer', 'real')
    THEN 1 ELSE 0
END) AS InvalidPrices,

SUM(CASE
    WHEN TYPEOF(freight_value) NOT IN ('integer', 'real')
    THEN 1 ELSE 0
END) AS InvalidFreight,

MIN(price) AS MinimumPrice,
MAX(price) AS MaximumPrice,
MIN(freight_value) AS MinimumFreight

FROM order_items;
-- SECTION 2: Sales Performance
SELECT ROUND(SUM(oi.price), 2) AS TotalSales
FROM order_items AS oi
INNER JOIN orders AS o
ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

SELECT COUNT(DISTINCT o.order_id) AS DeliveredOrders,
       COUNT(*) AS TotalItemsSold,
       ROUND(SUM(oi.freight_value), 2) AS TotalFreight,
       ROUND(SUM(oi.price) /
             COUNT(DISTINCT o.order_id), 2) AS AverageOrderValue
FROM order_items AS oi
INNER JOIN orders AS o
ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

SELECT STRFTIME('%Y-%m',
       o.order_purchase_timestamp) AS SalesMonth,
       COUNT(DISTINCT o.order_id) AS TotalOrders,
       ROUND(SUM(oi.price), 2) AS TotalSales
FROM order_items AS oi
INNER JOIN orders AS o
ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY SalesMonth
ORDER BY SalesMonth ASC;

SELECT STRFTIME('%Y', o.order_purchase_timestamp) AS Year,
       COUNT(DISTINCT o.order_id) AS TotalOrders,
       ROUND(SUM(oi.price), 2) AS TotalSales
FROM order_items AS oi
INNER JOIN orders AS o
ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND STRFTIME('%m', o.order_purchase_timestamp)
      BETWEEN '01' AND '07'
  AND STRFTIME('%Y', o.order_purchase_timestamp)
      IN ('2017', '2018')
GROUP BY Year
ORDER BY Year;
-- SECTION 3: Product and Customer Analysis
SELECT COALESCE(
           NULLIF(TRIM(ct.product_category_name_english), ''),
           NULLIF(TRIM(p.product_category_name), ''),
           'Unknown'
       ) AS Category,

       COUNT(*) AS ItemsSold,
       ROUND(SUM(oi.price), 2) AS TotalSales

FROM order_items AS oi

INNER JOIN orders AS o
ON oi.order_id = o.order_id

INNER JOIN products AS p
ON oi.product_id = p.product_id

LEFT JOIN category_translation AS ct
ON p.product_category_name = ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY Category
ORDER BY TotalSales DESC
LIMIT 10;

SELECT c.customer_state AS State,
       COUNT(DISTINCT o.order_id) AS TotalOrders,
       COUNT(DISTINCT c.customer_unique_id) AS UniqueCustomers,
       ROUND(SUM(oi.price), 2) AS TotalSales

FROM order_items AS oi

INNER JOIN orders AS o
ON oi.order_id = o.order_id

INNER JOIN customers AS c
ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'

GROUP BY State
ORDER BY TotalSales DESC
LIMIT 10;

WITH CustomerOrders AS (
    SELECT c.customer_unique_id,
           COUNT(DISTINCT o.order_id) AS OrdersPlaced
    FROM orders AS o
    INNER JOIN customers AS c
    ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
      AND c.customer_unique_id IS NOT NULL
      AND TRIM(c.customer_unique_id) <> ''
    GROUP BY c.customer_unique_id
)

SELECT COUNT(*) AS TotalUniqueCustomers,

       SUM(CASE WHEN OrdersPlaced = 1
           THEN 1 ELSE 0 END) AS OneTimeCustomers,

       SUM(CASE WHEN OrdersPlaced > 1
           THEN 1 ELSE 0 END) AS RepeatCustomers,

       ROUND(100.0 * SUM(CASE WHEN OrdersPlaced > 1
           THEN 1 ELSE 0 END) / COUNT(*), 2)
           AS RepeatPurchaseRate

FROM CustomerOrders;
-- SECTION 3: Product and Customer Analysis
WITH ValidDeliveries AS (
    SELECT
        JULIANDAY(order_delivered_customer_date)
        - JULIANDAY(order_purchase_timestamp)
        AS DeliveryDays,

        CASE WHEN DATE(order_delivered_customer_date)
                  > DATE(order_estimated_delivery_date)
             THEN 1 ELSE 0
        END AS LateDelivery

    FROM orders
    WHERE order_status = 'delivered'
      AND JULIANDAY(order_delivered_customer_date)
          >= JULIANDAY(order_purchase_timestamp)
      AND DATE(order_estimated_delivery_date) IS NOT NULL
)

SELECT COUNT(*) AS ValidDeliveredOrders,
       ROUND(AVG(DeliveryDays), 2) AS AverageDeliveryDays,
       SUM(LateDelivery) AS LateOrders,
       ROUND(100.0 * SUM(LateDelivery) /
             COUNT(*), 2) AS LateDeliveryRate,
       ROUND(100.0 - 100.0 * SUM(LateDelivery) /
             COUNT(*), 2) AS OnTimeDeliveryRate
FROM ValidDeliveries;

WITH OrderReviews AS (
    SELECT order_id,
           AVG(review_score) AS AvgOrderReview
    FROM reviews
    WHERE review_score IN (1, 2, 3, 4, 5)
    GROUP BY order_id
),

DeliveryStatus AS (
    SELECT order_id,
           CASE
               WHEN DATE(order_delivered_customer_date)
                    > DATE(order_estimated_delivery_date)
               THEN 'Late'
               ELSE 'On Time'
           END AS DeliveryPerformance
    FROM orders
    WHERE order_status = 'delivered'
      AND JULIANDAY(order_delivered_customer_date)
          >= JULIANDAY(order_purchase_timestamp)
      AND DATE(order_estimated_delivery_date) IS NOT NULL
)

SELECT d.DeliveryPerformance,
       COUNT(*) AS ReviewedOrders,
       ROUND(AVG(r.AvgOrderReview), 2) AS AverageRating
FROM DeliveryStatus AS d
INNER JOIN OrderReviews AS r
ON d.order_id = r.order_id
GROUP BY d.DeliveryPerformance;
-- SECTION 5: Payment and Seller Analysis
WITH PaymentSummary AS (
    SELECT p.payment_type AS PaymentMethod,
           COUNT(*) AS PaymentRecords,
           COUNT(DISTINCT p.order_id) AS OrdersUsingMethod,
           ROUND(SUM(p.payment_value), 2) AS TotalPaymentValue
    FROM payments AS p
    INNER JOIN orders AS o
    ON p.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY p.payment_type
)

SELECT *,
       ROUND(100.0 * PaymentRecords /
            (SELECT SUM(PaymentRecords) FROM PaymentSummary),
            2) AS PaymentShare
FROM PaymentSummary
ORDER BY PaymentRecords DESC;

SELECT s.seller_state AS SellerState,
       COUNT(DISTINCT s.seller_id) AS ActiveSellers,
       COUNT(DISTINCT o.order_id) AS OrdersServed,
       COUNT(*) AS ItemsSold,
       ROUND(SUM(oi.price), 2) AS TotalSales

FROM order_items AS oi

INNER JOIN orders AS o
ON oi.order_id = o.order_id

INNER JOIN sellers AS s
ON oi.seller_id = s.seller_id

WHERE o.order_status = 'delivered'

GROUP BY SellerState
ORDER BY TotalSales DESC
LIMIT 10;