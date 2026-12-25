BEGIN;
CREATE TABLE customers (
    id int PRIMARY KEY,
    name text NOT NULL
);
CREATE TABLE categories (
    id int PRIMARY KEY,
    name text UNIQUE NOT NULL
);
CREATE TABLE products (
    id int PRIMARY KEY,
    name text NOT NULL,
    category_id int NOT NULL REFERENCES categories(id),
    price numeric(12,2) NOT NULL CHECK (price >= 0)
);
CREATE TABLE orders (
    id int PRIMARY KEY,
    customer_id int NOT NULL REFERENCES customers(id),
    ordered_on date NOT NULL
);
CREATE TABLE order_items (
    order_id int REFERENCES orders(id),
    product_id int REFERENCES products(id),
    quantity int NOT NULL CHECK (quantity > 0),
    unit_price numeric(12,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id)
);
INSERT INTO customers VALUES
(1,'Анна Волкова'), (2,'Борис Орлов'), (3,'Вера Миронова'),
(4,'Глеб Лисин'), (5,'Диана Соколова'), (6,'Елена Крылова');
INSERT INTO categories VALUES (1,'Электроника'), (2,'Дом'), (3,'Книги');
INSERT INTO products VALUES
(1,'Ноутбук',1,70000),(2,'Наушники',1,6000),(3,'Монитор',1,22000),
(4,'Торшер',2,8000),(5,'Кружка',2,900),(6,'Чайник',2,3000),
(7,'Атлас',3,1500),(8,'Роман',3,1000);
INSERT INTO orders VALUES
(101,1,date_trunc('month', CURRENT_DATE)::date),
(102,1,CURRENT_DATE),
(103,2,CURRENT_DATE),
(104,3,(date_trunc('month', CURRENT_DATE)-interval '1 day')::date),
(105,2,(date_trunc('year', CURRENT_DATE)-interval '1 day')::date),
(106,4,(date_trunc('year', CURRENT_DATE)-interval '1 year')::date),
(107,5,(date_trunc('year', CURRENT_DATE)-interval '1 year'-interval '1 day')::date);
INSERT INTO order_items VALUES
(101,1,1,65000),(101,2,2,5000),(102,5,3,750),(103,3,1,21000),
(104,2,1,5300),(105,4,1,8000),(106,5,2,800),(107,6,1,2900);
CREATE INDEX orders_customer_date_idx ON orders (customer_id, ordered_on);
CREATE INDEX orders_date_idx ON orders (ordered_on);
CREATE INDEX order_items_product_idx ON order_items (product_id);
CREATE INDEX products_category_idx ON products (category_id);
COMMIT;
