use swiggy_sales_analysis;

select * from swiggy_data
limit 5;

-- data checking & validtaion

select
	sum(case when state is null then 1 else 0 end) as null_state,
	sum(case when city is null then 1 else 0 end) as null_city,
    sum(case when Order_Date is null then 1 else 0 end) as null_date,
    sum(case when `restaurant_Name` is null then 1 else 0 end) as null_restaurant,
    sum(case when Location is null then 1 else 0 end) as null_loc,
    sum(case when Category is null then 1 else 0 end) as null_category,
    sum(case when `Dish_Name` is null then 1 else 0 end) as null_dish,
    sum(case when Price_INR is null then 1 else 0 end) as null_price,
    sum(case when Rating is null then 1 else 0 end) as null_rating,
    sum(case when Rating_Count is null then 1 else 0 end) as null_rating_cnt
from swiggy_data;

-- blank or empty strings
select * from swiggy_data
where State = '' or city = '' or Restaurant_Name = '' or 
Location = '' or Category = '' or Dish_Name = '' or Price_INR is null or 
Rating  is null or Rating_Count is null;

-- detect duplicates
select
state,city,Order_Date,Restaurant_Name,Location,Category,Dish_Name,Price_INR,Rating,Rating_Count,count(*) as tot_count
from  swiggy_data
group by state,city,Order_Date,Restaurant_Name,Location,Category,Dish_Name,Price_INR,Rating,Rating_Count
having tot_count>1;

-- seeing duplicated records (all original data + duplicates... since duplicates are 27 annd cnt is 2.. total will be 54)
with cte2 as(select *,count(*) over(
partition by state,city,Order_Date,Restaurant_Name,Location,
Category,Dish_Name,Price_INR,Rating,Rating_Count
)as duplicate_cnt 
from swiggy_data)
select * from cte2 where duplicate_cnt>1;


-- delete duplicates
with cte1 as(
select *,row_number() over(
partition by state,city,Order_Date,Restaurant_Name,Location,
Category,Dish_Name,Price_INR,Rating,Rating_Count
order by (select null))as rn
-- here order by (select null) is used to tell no particular order is needed,Assign row numbers in any/random order
from swiggy_data)
delete from cte1
where rn>1; -- in mysql deleting from temp table like cte's are not allowed so we are creating a new table with distinct values

-- since there are 197430 rows and 27 duplicates, the total rows would be 197403 after creating distinct table

-- creating final table for analysis
CREATE TABLE swiggy_sales AS
SELECT DISTINCT *
FROM swiggy_data;

-- checking total records
select count(*) from swiggy_sales;

-- dimensional modelling:Designing fact and dimension tables for reporting/analytics
	
-- creating dim_date table
create table dim_date(
Date_id int auto_increment primary key,
`Date` date,
`Year` year,
`Month` tinyint,
`Month_Name` varchar(20),
`Quarter` int,
`Day` int,
`Week` int);

-- dim_location
create table dim_location(
`Location_id` int auto_increment primary key,
`State` varchar(150),
`City` varchar(150),
`Location` varchar(150));

-- dim_restaurant
create table dim_restaurant(
Restaurant_id int auto_increment primary key,
Restaurant_Name varchar(150));

-- dim_category
create table dim_category(
Category_id int auto_increment primary key,
Category varchar(150));

-- dim_dishes
create table dim_dishes(
Dish_id int auto_increment primary key,
Dish_Name varchar(200));

show tables;

-- fact_orders
create table fact_swiggy_orders (
order_id int auto_increment primary key,
Date_id int,
Location_id int,
Restaurant_id int,
Category_id int,
Dish_id int,
Price_INR decimal(10,2),
Rating decimal(4,2),
Rating_Count int,

foreign key (Date_id) references dim_date(date_id),
foreign key (Location_id) references dim_location(location_id),
foreign key (restaurant_id) references dim_restaurant(restaurant_id),
foreign key (Category_id) references dim_category(category_id),
foreign key (Dish_id) references dim_dishes(dish_id));

select * from fact_swiggy_orders;

-- inserting values
-- dim_date
insert into dim_date (`date`,`year`,`month`,`month_name`,quarter,day,week)
select distinct
Order_date,
year(order_date),
month(order_date),
monthname(order_date),
quarter(order_date),
day(order_date),
week(order_date)
from swiggy_sales
where Order_Date is not null;

-- dim_location
insert into dim_location(state,city,location)
select distinct 
state,city,location from swiggy_sales;

-- dim_restaurant
insert into dim_restaurant(restaurant_name)
select distinct restaurant_name from swiggy_sales;

-- dim_category
insert into dim_category(Category)
select distinct Category from swiggy_sales;

-- dim_dishes
insert into dim_dishes(Dish_Name)
select distinct dish_name from swiggy_sales;

-- fact_swiggy_orders
insert into fact_swiggy_orders
(Date_id, Location_id, Restaurant_id, Category_id, Dish_id, Price_INR, Rating, Rating_Count)
select 
dd.Date_id,
dl.location_id,
dr.Restaurant_id,
dc.Category_id,
ds.Dish_id,
s.Price_INR,
s.Rating,
s.Rating_Count
from swiggy_sales s 
join dim_date dd on dd.Date=s.Order_Date
join dim_location dl on dl.city=s.City and dl.location=s.Location and dl.state=s.State
join dim_restaurant dr on dr.Restaurant_Name=s.Restaurant_Name
join dim_category dc on dc.Category=s.Category
join dim_dishes ds on ds.Dish_Name=s.Dish_Name;

select * from fact_swiggy_orders limit 25; 
select count(*) from fact_swiggy_orders;
show tables;

-- mistakenly executed insert statement of dim_dishes and again the rows got inserted 
-- so, removing the duplicates 
DELETE d
FROM dim_dishes d
JOIN (
    SELECT dish_id
    FROM (
        SELECT dish_id,
               ROW_NUMBER() OVER (
                   PARTITION BY dish_name	-- here we dont use Dish_id bcz it keeps on incrementing
					ORDER BY dish_id		-- so for finding duplicates, Dish_Nameis the crt one
               ) rn
        FROM dim_dishes
    ) x
    WHERE rn > 1
) dup
ON d.dish_id = dup.dish_id;

-- checking dim_dishes
select count(*) from dim_dishes;

select min(dish_id),max(dish_id) from dim_dishes;

-- --------------------------------------------------------------------
-- business analysis --
-- --------------------------------------------------------------------
-- kpi's
-- total orders
select count(order_id) as total_orders from fact_swiggy_orders;

-- total revenue (in million)
select format(sum(Price_INR),2) as total_revenue,
concat(format(sum(Price_INR)/1000000,2),' M') as total_revenue_millions from fact_swiggy_orders;

-- avg dish_price
select round(avg(price_INR),2) as avg_dish_price from fact_swiggy_orders;

-- avg rating
select round(avg(Rating),1) as avg_rating from fact_swiggy_orders;

-- deep dive business analysis
-- date-based analysis
-- monthly order trends
select d.Month,d.month_name , format(count(f.order_id),0) total_orders from fact_swiggy_orders f
join dim_date d on d.Date_id = f.Date_id
group by d.Month,d.Month_Name
order by total_orders desc;

-- quarterly order trends
select d.Quarter , count(f.order_id) total_orders from fact_swiggy_orders f
join dim_date d on d.Date_id = f.Date_id
group by d.Quarter
order by total_orders desc;

-- year-wise growth
select d.year, count(f.order_id) total_orders from fact_swiggy_orders f
join dim_date d on d.Date_id = f.Date_id
group by d.Year
order by total_orders desc;

-- orders by day of week
select dayname(d.date) as `Day`, format(count(f.order_id),0) total_orders from fact_swiggy_orders f
join dim_date d on d.Date_id = f.Date_id
group by dayname(d.date)
order by total_orders desc;

-- location-based analysis
-- Top 10 cities by order volume
select  
l.city,count(order_id) as total_orders
from fact_swiggy_orders f 
join dim_location l
on l.location_id = f.Location_id
group by l.city
order by total_orders desc
limit 10;

-- Revenue contribution by states
select l.state, sum(f.price_INR) as revenue
from fact_swiggy_orders f 
join dim_location l 
on l.location_id = f.Location_id
group by l.state
order by revenue desc;

-- Food Performance
-- Top 10 restaurants by orders
select 
r.Restaurant_Name,sum(f.order_id) total_orders
from fact_swiggy_orders f 
join dim_restaurant r 
on r.Restaurant_id = f.Restaurant_id
group by r.Restaurant_Name
order by total_orders desc
limit 10;

-- Top categories (Indian, Chinese, etc.)
select 
trim(c.Category),count(f.order_id) total_orders
from fact_swiggy_orders f 
join dim_category c 
on c.Category_id = f.Category_id
group by trim(c.Category)
order by total_orders desc
limit 10;

-- Most ordered dishes
select 
trim(d.dish_name) as dish_name,count(f.order_id) total_orders
from fact_swiggy_orders f 
join dim_dishes d 
on d.Dish_id = f.Dish_id
group by trim(d.Dish_Name)
order by total_orders desc
limit 10;

-- Cuisine performance → Orders + Avg Rating
select 
trim(c.Category)as category,count(f.order_id) total_orders,round(avg(Rating),2) as average_rating
from fact_swiggy_orders f 
join dim_category c
on c.category_id = f.Category_id
where Rating_Count <> 0 -- taking this condition bcz some records have 0 rating count. 
group by trim(c.Category) -- so we r eliminating them for genuine reviews
order by total_orders desc
limit 10;

-- Customer Spending Insights
select
	case
		when Price_INR <100 then 'Under 100'
		when Price_INR between 100 and 199 then '100-199'
        when Price_INR between 200 and 299 then '200-299'
        when Price_INR between 300 and 499 then '300-499'
        else '500+'
	end as Price_Bucket,
    count(*) as total_orders
from fact_swiggy_orders
group by 
	case
		when Price_INR <100 then 'Under 100'
		when Price_INR between 100 and 199 then '100-199'
        when Price_INR between 200 and 299 then '200-299'
        when Price_INR between 300 and 499 then '300-499'
        else '500+'
        end 
order by total_orders desc;

-- Ratings Analysis
-- Distribution of dish ratings from 1–5.
select 
round(f.rating,1) as rating,count(*) as total_dishes
from 
fact_swiggy_orders f 
join dim_dishes d 
on d.Dish_id=f.Dish_id
where f.Rating_Count <> 0
group by round(f.rating,1)
order by total_dishes desc;

select 
round(f.rating,0) as rating,count(*) as total_dishes
from 
fact_swiggy_orders f 
join dim_dishes d 
on d.Dish_id=f.Dish_id
where f.Rating_Count <> 0
group by round(f.rating,0)
order by total_dishes desc;