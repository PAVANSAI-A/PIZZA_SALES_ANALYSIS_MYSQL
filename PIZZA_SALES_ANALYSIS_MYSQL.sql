create database pizzahut;

create table orders(
	order_id int not null,
    order_date date not null,
    order_time time not null,
    primary key(order_id) 
    );
    
create table orders_details(
	order_details_id int not null,
	order_id int not null,
    pizza_id text not null,
    quantity int not null,
    primary key(order_details_id) 
    );
    
-- Retrieve the total number of orders placed
select count(order_id) as total_orders from orders;

-- calculate the total revenue generated from pizza sales

select 
round(sum(orders_details.quantity * pizzas.price),2)  as total_sales
from orders_details join pizzas
on pizzas.pizza_id = orders_details.pizza_id;

-- Identify the highest priced pizza.

select 
	pizza_types.name, pizzas.price 
from 
	pizza_types 
    join 
    pizzas
	on pizza_types.pizza_type_id=pizzas.pizza_type_id 
order by pizzas.price desc 
limit 1;

-- Identify the most common pizza size orderd.

select
	pizzas.size, count(orders_details.order_details_id) as total_orders
    from pizzas join orders_details
    on pizzas.pizza_id=orders_details.pizza_id
    group by pizzas.size;
    
    
-- List the top 5 most ordered pizzas along with their quantities

select
pizza_types.name, sum(orders_details.quantity) as quant
from pizza_types join pizzas
on pizza_types.pizza_type_id=pizzas.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.name order by quant desc limit 5;


-- Join the necessary tables to find the total quantity of each pizza ordered

select pizza_types.name,pizzas.size, sum(orders_details.quantity) as total_quantity
from pizza_types 
join pizzas on pizza_types.pizza_type_id=pizzas.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.name,  pizzas.size order by total_quantity desc;

select pizza_types.category, pizzas.size,sum(orders_details.quantity) as total_quant
from pizza_types
join pizzas on pizzas.pizza_type_id=pizza_types.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.category, pizzas.size order by total_quant;


-- determine the ditribution of the orders by hour of the day

select hour(orders.order_time) as hour, count(orders.order_id) from orders
group by hour;

-- Join the relevent tables to find the category wise distribution of pizzas

SELECT 
    HOUR(orders.order_time) AS hour,
    pizza_types.category,
    COUNT(orders.order_id) AS cat_orders
FROM orders
JOIN orders_details 
    ON orders.order_id = orders_details.order_id
JOIN pizzas 
    ON orders_details.pizza_id = pizzas.pizza_id
JOIN pizza_types 
    ON pizzas.pizza_type_id = pizza_types.pizza_type_id
GROUP BY hour, pizza_types.category
ORDER BY cat_orders DESC;

-- Group the orders by date and calculate avg number of pizzas ordered per day
select round(avg(quantity),0) as avg_per_day from
(select orders.order_date as ord_date,sum(orders_details.quantity) as quantity
from orders join orders_details
on orders.order_id=orders_details.order_id
group by ord_date) as ord_quantity;

-- determine the top 3 most ordered pizza by revenue


select pizza_types.name as pizza_name, sum(pizzas.price * orders_details.quantity) as revenue
from pizza_types join pizzas
on pizza_types.pizza_type_id=pizzas.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.name order by revenue desc limit 3;


-- Calculate the percentage contribution of each pizza type to total revenue.alter
select pizza_types.name, round((revenue-sum(revenue)/sum(revenue)),2) from
(select pizza_types.name as pizza_name, sum(pizzas.price * orders_details.quantity) as revenue 
from pizza_types join pizzas
on pizza_types.pizza_type_id=pizzas.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.name order by revenue desc) total_rev;

with type_rev as(
select pizza_types.name as pizza_name, sum(pizzas.price * orders_details.quantity) as revenue
from pizza_types join pizzas 
on pizzas.pizza_type_id=pizza_types.pizza_type_id
join orders_details on orders_details.pizza_id=pizzas.pizza_id
group by pizza_types.name
),
total_rev as(
select sum(revenue) as total 
from type_rev
)
select pizza_name, revenue, round((revenue/total)*100,2) as percent_contribution
from type_rev, total_rev 
order by percent_contribution desc;

-- Analyze the cummulative revenue generated over time

with daily_rev as
(
	select 
	orders.order_date as ord_date, 
	sum(pizzas.price * orders_details.quantity) as revenue 
	from orders 
    join orders_details
	on orders.order_id=orders_details.order_id
	join pizzas 
    on orders_details.pizza_id=pizzas.pizza_id
group by ord_date
)
select ord_date, revenue , sum(revenue) over(order by ord_date) as cummulative_rev
from daily_rev order by ord_date;

-- DETERMINE THE TOP 3 MOST ORDERED PIZZAS TYPES BASED ON REVENUE FOR EACH PIZZA CATEGORY

select * from(
select category, name, revenue, 
rank() over(partition by category order by revenue desc) as ranks
from(
SELECT 
	pizza_types.category, 
    pizza_types.name, 
    SUM((orders_details.quantity) * pizzas.price) as revenue
	from pizza_types join pizzas
    on pizza_types.pizza_type_id=pizzas.pizza_type_id
    join orders_details on pizzas.pizza_id= orders_details.pizza_id
    group by pizza_types.category, pizza_types.name) as t1)t2
    where ranks<=3;
    






 
