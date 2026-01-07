create database k24_cntt1_project_ss08;
use k24_cntt1_project_ss08;

create table customers (
customer_id int primary key auto_increment,
customer_name varchar(100) not null,
email varchar(100) not null unique,
phone varchar(10) not null unique
);

create table categories (
category_id int primary key auto_increment,
category_name varchar(255) not null unique
);

create table products (
product_id int primary key auto_increment,
product_name varchar(255) not null unique,
price decimal(10,2) not null, check(price > 0),
category_id int not null,
constraint fk_products_categories
foreign key (category_id)
references categories(category_id)
);

create table orders (
order_id int primary key auto_increment,
customer_id int not null,
order_date datetime default current_timestamp,
status enum('Pending', 'Completed', 'Cancel') default 'Pending',
constraint fk_orders_customers
foreign key (customer_id)
references customers(customer_id)
);

create table order_items (
order_item_id int primary key auto_increment,
order_id int not null,
product_id int not null,
quantity int not null check (quantity > 0),
constraint fk_order_items_order
foreign key (order_id)
references orders(order_id),
constraint fk_order_items_product
foreign key (product_id)
references products(product_id)
);


-- TRUY VẤN DỮ LIỆU CƠ BẢN
select *from categories;

select * from orders
where status = 'Completed';

select product_id, product_name, price
from products
order by price desc;

select product_id, product_name, price
from products
order by price desc
limit 5 offset 2;

-- TRUY VẤN NÂNG CAO
select p.product_id, p.product_name, p.price, c.category_name
from products p
join categories c on p.category_id = c.category_id;

select o.order_id, o.order_date, c.customer_name, o.status
from orders o
join customers c on o.customer_id = c.customer_id;

select oi.order_id, sum(oi.quantity) as total_quantity
from order_items oi
group by oi.order_id;

select c.customer_id, c.customer_name, count(o.order_id) as total_orders
from customers c
left join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name;

select c.customer_id, c.customer_name, count(o.order_id) as total_orders
from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having count(o.order_id) >= 2;

select c.category_name,
       avg(p.price) as avg_price,
       min(p.price) as min_price,
       max(p.price) as max_price
from categories c
join products p on c.category_id = p.category_id
group by c.category_name;

-- TRUY VẤN LỒNG (SUBQUERY)
select * from products
where price > (
    select avg(price)
    from products
);

select * from customers
where customer_id in (
    select distinct customer_id
    from orders
);

select order_id, sum(quantity) as total_quantity
from order_items
group by order_id
having sum(quantity) = (
    select max(total_qty)
    from (
        select sum(quantity) as total_qty
        from order_items
        group by order_id
    ) t
);

select distinct c.customer_name
from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id
where p.category_id = (
    select category_id
    from products
    group by category_id
    order by avg(price) desc
    limit 1
);

select c.customer_name, sum(t.quantity) as total_products
from customers c
join (
    select o.customer_id, oi.quantity
    from orders o
    join order_items oi on o.order_id = oi.order_id
) t on c.customer_id = t.customer_id
group by c.customer_name;

select *
from products
where price = (
    select max(price)
    from products
);
