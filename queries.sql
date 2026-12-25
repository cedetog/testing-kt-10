-- 1. Клиенты с заказами в текущем месяце. Сумма учитывает цену на дату заказа.
SELECT c.id, c.name, SUM(i.quantity * i.unit_price) AS total
FROM customers c
JOIN orders o ON o.customer_id = c.id
LEFT JOIN order_items i ON i.order_id = o.id
WHERE o.ordered_on >= date_trunc('month', CURRENT_DATE)
  AND o.ordered_on < date_trunc('month', CURRENT_DATE) + interval '1 month'
GROUP BY c.id, c.name
ORDER BY total DESC NULLS LAST, c.id;

-- 2. Продукты дороже средней цены в своей категории.
WITH compared AS (
    SELECT p.*, AVG(price) OVER (PARTITION BY category_id) AS average_price
    FROM products p
)
SELECT p.name, c.name AS category, p.price, ROUND(p.average_price, 2) AS average_price
FROM compared p JOIN categories c ON c.id = p.category_id
WHERE p.price > p.average_price
ORDER BY p.price, p.name COLLATE "C";

-- 3. Заказы с электроникой, по одному результату на заказ.
SELECT o.id, c.name, o.ordered_on
FROM orders o JOIN customers c ON c.id = o.customer_id
WHERE EXISTS (
    SELECT 1
    FROM order_items i
    JOIN products p ON p.id = i.product_id
    JOIN categories cat ON cat.id = p.category_id
    WHERE i.order_id = o.id AND cat.name = 'Электроника'
)
ORDER BY o.ordered_on, o.id;

-- 4. Клиенты без заказов в предыдущем календарном году.
SELECT c.id, c.name FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.id
      AND o.ordered_on >= date_trunc('year', CURRENT_DATE) - interval '1 year'
      AND o.ordered_on < date_trunc('year', CURRENT_DATE)
)
ORDER BY c.name COLLATE "C", c.id;

-- 5. Продукты без единой строки заказа.
SELECT p.id, p.name FROM products p
WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.product_id = p.id)
ORDER BY p.name COLLATE "C", p.id;
