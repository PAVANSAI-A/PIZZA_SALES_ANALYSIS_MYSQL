# PIZZA_SALES_ANALYSIS_MYSQL
 This project contains a complete SQL-based analysis of pizza sales data using MySQL.   It focuses on revenue analysis, order patterns, product performance, and category-wise insights using multi-table joins, aggregations, CTEs, date/time functions, and window functions.

 # 🍕 Pizza Sales Analysis (MySQL)

---

## 🍽️ Dataset Description

This analysis uses four relational tables:

### **1. orders**
- order_id (PK)
- order_date
- order_time

### **2. orders_details**
- order_details_id (PK)
- order_id
- pizza_id
- quantity

### **3. pizzas**
- pizza_id
- pizza_type_id
- size
- price

### **4. pizza_types**
- pizza_type_id
- name
- category

---

# 🔍 Key SQL Analysis Performed

### **1️⃣ Total Orders Count**
```sql
select count(order_id) as total_orders from orders;
```
Counts total orders placed.

### **2️⃣ Total Revenue Calculation**
```sql
select 
round(sum(orders_details.quantity * pizzas.price),2)  as total_sales
from orders_details join pizzas
on pizzas.pizza_id = orders_details.pizza_id;
```

Calculates total revenue using quantity × price.

### **3️⃣ Highest Priced Pizza**
```sql
select 
	pizza_types.name, pizzas.price 
from 
	pizza_types 
    join 
    pizzas
	on pizza_types.pizza_type_id=pizzas.pizza_type_id 
order by pizzas.price desc 
limit 1;
```
Extracts the most expensive pizza using JOIN.

### **4️⃣ Most Common Pizza Size Ordered**
```sql
select
	pizzas.size, count(orders_details.order_details_id) as total_orders
    from pizzas join orders_details
    on pizzas.pizza_id=orders_details.pizza_id
    group by pizzas.size;
```
Identifies the most frequently ordered pizza size.

### **5️⃣ Top 5 Pizzas by Quantity**
```sql
select
pizza_types.name, sum(orders_details.quantity) as quant
from pizza_types join pizzas
on pizza_types.pizza_type_id=pizzas.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.name order by quant desc limit 5;
```
Lists best-selling pizzas based on total units sold.

### **6️⃣ Total Quantity per Pizza (Name + Size)**
```sql
select pizza_types.name,pizzas.size, sum(orders_details.quantity) as total_quantity
from pizza_types 
join pizzas on pizza_types.pizza_type_id=pizzas.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.name,  pizzas.size order by total_quantity desc;
```
Groups by pizza type + size for quantity insights.

### **7️⃣ Category-wise Quantity Distribution**
```sql
select pizza_types.category, pizzas.size,sum(orders_details.quantity) as total_quant
from pizza_types
join pizzas on pizzas.pizza_type_id=pizza_types.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.category, pizzas.size order by total_quant;
```
Analyzes product performance across categories.

### **8️⃣ Hourly Order Distribution**
```sql
select hour(orders.order_time) as hour, count(orders.order_id) from orders
group by hour;
```
Uses HOUR(order_time) to find peak ordering hours.

### **9️⃣ Category-wise Orders by Hour**
```sql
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
```
Studies which categories perform best at each hour.

### **🔟 Daily Average Pizzas Ordered**
```sql
select round(avg(quantity),0) as avg_per_day from
(select orders.order_date as ord_date,sum(orders_details.quantity) as quantity
from orders join orders_details
on orders.order_id=orders_details.order_id
group by ord_date) as ord_quantity;
```
Computes daily totals and average pizzas ordered.

### **1️⃣1️⃣ Top 3 Pizzas by Revenue**
```sql
select pizza_types.name as pizza_name, sum(pizzas.price * orders_details.quantity) as revenue
from pizza_types join pizzas
on pizza_types.pizza_type_id=pizzas.pizza_type_id
join orders_details on pizzas.pizza_id=orders_details.pizza_id
group by pizza_types.name order by revenue desc limit 3;
```
Lists highest revenue-generating pizzas.

### **1️⃣2️⃣ Revenue % Contribution (Using CTEs)**
```sql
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
```
Computes each pizza type’s revenue contribution to total sales.

### **1️⃣3️⃣ Cumulative Revenue Over Time (Window Function)**
```sql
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
```
Generates cumulative revenue trend by date.

### **1️⃣4️⃣ Top 3 Pizza Types per Category (Window Function)**
```sql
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
```
Ranks pizzas by revenue within each category.

---

## 🧠 SQL Concepts Demonstrated

- Multi-table JOINs  
- Aggregate Functions: SUM, COUNT, AVG  
- CTEs (`WITH` clause)  
- Window Functions: `RANK()`, `SUM() OVER`  
- Date & Time Functions: `HOUR()`  
- Revenue Calculations  
- Category & Size Analysis  
- Subqueries and Nested Queries  
- Business-Oriented SQL Reporting  

---






