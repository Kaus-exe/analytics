-- 1. Таблица категорий
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- 2. Таблица товаров
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    category_id INTEGER REFERENCES categories(category_id) ON DELETE SET NULL,
    name VARCHAR(255) NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);

-- 3. Таблица продаж
CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    product_id INTEGER REFERENCES products(product_id) ON DELETE CASCADE,
    sale_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    total_amount NUMERIC(10, 2) NOT NULL
);

INSERT INTO categories (name) VALUES
('Электроника'), ('Одежда'), ('Дом и уют'), ('Книги');

INSERT INTO products (category_id, name, price) VALUES
(1, 'Ноутбук ThinkPad', 450000.00),
(1, 'Смартфон Galaxy', 320000.00),
(1, 'Наушники Sony', 85000.00),
(2, 'Футболка базовая', 5000.00),
(2, 'Джинсы классические', 18000.00),
(3, 'Кружка керамическая', 2500.00),
(3, 'Офисное кресло', 45000.00),
(4, 'Книга: Изучаем Python', 6000.00),
(4, 'Книга: Грокаем алгоритмы', 5500.00);

DO $$
DECLARE
    i INT;
    random_product_id INT;
    random_qty INT;
    product_price NUMERIC;
BEGIN
    FOR i IN 1..10000 LOOP
        random_product_id := floor(random() * 9 + 1)::int;
        random_qty := floor(random() * 5 + 1)::int;
        SELECT price INTO product_price FROM products WHERE product_id = random_product_id;
        
        INSERT INTO sales (product_id, sale_date, quantity, total_amount)
        VALUES (
            random_product_id,
            timestamp '2023-01-01' + random() * (timestamp '2024-04-01' - timestamp '2023-01-01'),
            random_qty,
            random_qty * product_price
        );
    END LOOP;
END $$;

-- 1. Вывести все товары
SELECT * FROM products;

-- 2. Вывести названия всех категорий
SELECT name FROM categories;

-- 3. Найти самый дорогой товар
SELECT * FROM products ORDER BY price DESC LIMIT 1;

-- 4. Найти самый дешевый товар
SELECT * FROM products ORDER BY price ASC LIMIT 1;

-- 5. Вывести товары стоимостью дороже 50 000
SELECT * FROM products WHERE price > 50000;

-- 6. Вывести первые 10 продаж (отсортировав по дате)
SELECT * FROM sales ORDER BY sale_date ASC LIMIT 10;

-- 7. Вывести продажи, в которых количество купленного товара больше 3
SELECT * FROM sales WHERE quantity > 3;

-- 8. Найти все чеки (total_amount), сумма которых превышает 100 000
SELECT * FROM sales WHERE total_amount > 100000;

-- 9. Вывести товары, в названии которых есть слово "Книга"
SELECT * FROM products WHERE name LIKE '%Книга%';

-- 10. Вывести продажи за определенный день (например, '2023-05-15')
SELECT * FROM sales WHERE sale_date::date = '2023-05-15';




-- 11. Подсчитать общее количество категорий
SELECT COUNT(*) AS total_categories FROM categories;

-- 12. Подсчитать общее количество товаров в базе
SELECT COUNT(*) AS total_products FROM products;

-- 13. Найти среднюю цену всех товаров
SELECT AVG(price) AS average_price FROM products;

-- 14. Рассчитать сумму общей выручки (total_amount) за все время
SELECT SUM(total_amount) AS total_revenue FROM sales;

-- 15. Найти максимальную сумму одного чека
SELECT MAX(total_amount) AS max_check FROM sales;

-- 16. Найти минимальную сумму одного чека
SELECT MIN(total_amount) AS min_check FROM sales;

-- 17. Подсчитать общее количество проданных товаров (quantity) за все время
SELECT SUM(quantity) AS total_items_sold FROM sales;





-- 18. Вывести ID товара и количество его продаж (в штуках)
SELECT product_id, SUM(quantity) AS total_qty 
FROM sales 
GROUP BY product_id;

-- 19. Вывести ID товара и сумму общей выручки по нему
SELECT product_id, SUM(total_amount) AS total_revenue 
FROM sales 
GROUP BY product_id;

-- 20. Вывести ID товаров, общая выручка по которым превысила 1 000 000
SELECT product_id, SUM(total_amount) AS total_revenue 
FROM sales 
GROUP BY product_id 
HAVING SUM(total_amount) > 1000000;

-- 21. Подсчитать количество продаж по дням
SELECT sale_date::date AS day, COUNT(*) AS sales_count 
FROM sales 
GROUP BY sale_date::date
ORDER BY day;

-- 22. Найти день с наибольшей суммой выручки
SELECT sale_date::date AS day, SUM(total_amount) AS daily_revenue 
FROM sales 
GROUP BY sale_date::date 
ORDER BY daily_revenue DESC 
LIMIT 1;




-- 23. Вывести название товара и название его категории
SELECT p.name AS product_name, c.name AS category_name 
FROM products p
JOIN categories c ON p.category_id = c.category_id;

-- 24. Вывести список продаж, показывая название товара вместо его ID
SELECT s.sale_id, p.name AS product_name, s.sale_date, s.quantity, s.total_amount 
FROM sales s
JOIN products p ON s.product_id = p.product_id;

-- 25. Вывести названия категорий и сумму общей выручки по каждой из них
SELECT c.name AS category_name, SUM(s.total_amount) AS total_revenue 
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.name;

-- 26. Вывести название категории с самым высоким средним чеком
SELECT c.name AS category_name, AVG(s.total_amount) AS avg_check 
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.name 
ORDER BY avg_check DESC 
LIMIT 1;

-- 27. Вывести полную информацию о продажах (Дата, Название товара, Категория, Сумма)
SELECT s.sale_date, p.name AS product_name, c.name AS category_name, s.total_amount 
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id;

-- 28. Найти названия товаров, которые никогда не продавались (используя LEFT JOIN)
SELECT p.name 
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
WHERE s.sale_id IS NULL;




-- 29. Вывести товары, цена которых выше средней цены всех товаров
SELECT * FROM products 
WHERE price > (SELECT AVG(price) FROM products);

-- 30. Найти топ-3 товара, принесших наибольшую выручку, указав их названия и названия их категорий
SELECT p.name AS product_name, c.name AS category_name, SUM(s.total_amount) AS total_revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY p.name, c.name
ORDER BY total_revenue DESC
LIMIT 3;