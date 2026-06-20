# ----- Data Inconsistencies-----
-- counting how many zero rating_count rows are present
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN rating_count = 0 THEN 1 ELSE 0 END) AS zero_rating_count_rows,
    round((SUM(CASE WHEN rating_count = 0 THEN 1 ELSE 0 END)/COUNT(*))*100,2) as zero_rating_count_pct
FROM fact_swiggy_orders;
/*
Around 40% of records contain a Rating_Count of zero, highlighting a potential data-quality issue
that may affect popularity and customer-engagement analyses.
*/

-- checking duplicates present or not
select Dish_Name, length(Dish_Name) as `length`,trim(Dish_Name) as trimmed_name,
length(trim(Dish_Name)) as trimmed_length
from dim_dishes where length(Dish_Name) <> length(trim(Dish_Name));

-- Example Check : Dal Thadka
select dish_id,concat('[', dish_name, ']') as dish_name
from dim_dishes
where TRIM(dish_name) = 'Dal Tadka'
order by dish_id;
/*
Whitespace inconsistencies were observed across multiple dimension tables like dishes, categories, location,
which could potentially create duplicate-like entries. However, since the dataset is large
and involves multiple dimension tables, performing full-scale trimming, merging, and transformations
across all tables would be time-consuming and could impact relational integrity.
So minimal standardization like trim() is applied.
*/

# ----- Additional Questions -----
-- state wise restauarants count
select l.state, count(distinct r.restaurant_id) as total_restaurants
from dim_restaurant r
join fact_swiggy_orders s on r.Restaurant_id = s.Restaurant_id
join dim_location l on l.location_id = s.location_id
group by l.state;

-- revenue by month
select d.Month_Name, sum(s.Price_INR) AS total_revenue
from dim_date d
join fact_swiggy_orders s on d.Date_id = s.Date_id
group by d.Month_Name
order by total_revenue desc;

-- revenue by dish
select trim(d.Dish_Name) dish_name,sum(s.Price_INR) as total_revenue 
from dim_dishes d 
join fact_swiggy_orders s
on d.Dish_id = s.Date_id
group by trim(d.Dish_Name)
order by total_revenue desc
limit 10;

-- revenue by location 
select trim(dl.location)as location,sum(fs.Price_INR) as revenue from fact_swiggy_orders fs
join dim_location dl on fs.Location_id=dl.location_id
group by trim(dl.location)
order by revenue desc;

-- State-wise performance analysis by revenue
select dl.state,dl.city,count(fs.order_id)as tot_orders,
count(distinct trim(dl.location)) as tot_locations,
sum(fs.Price_INR) as revenue,
round(SUM(fs.Price_INR) /
        COUNT(fs.order_id),2
    ) AS avg_order_value,
round((sum(fs.Price_INR)/count(distinct trim(dl.location))),2) as revenue_per_loc
from fact_swiggy_orders fs
join dim_location dl on fs.location_id = dl.location_id
group by dl.state,dl.city
order by revenue ;
/* observation -
Bengaluru is the top-performing city with the highest revenue and almost double the 
number of orders compared to other cities. Mumbai and Lucknow generate strong revenue 
despite having fewer locations, showing that their locations perform more efficiently.
Lucknow also has the highest average order value, meaning customers spend more money per order. 
On the other hand, New Delhi has many locations but generates the lowest revenue per location
among the top cities, indicating lower location-level performance.
*/

-- State-wise performance analysis by revenue per location
select dl.state,dl.city,count(fs.order_id)as tot_orders,
count(distinct trim(dl.location)) as tot_locations,
sum(fs.Price_INR) as revenue,
round(SUM(fs.Price_INR) /
        COUNT(fs.order_id),2
    ) AS avg_order_value,
sum(fs.Price_INR)/count(distinct trim(dl.location)) as revenue_per_loc
from fact_swiggy_orders fs
join dim_location dl on fs.location_id = dl.location_id
group by dl.state,dl.city
order by revenue_per_loc desc;
/* observation -
Jaipur, Kolkata, and Ahmedabad generated strong revenue relative to their number of locations,
indicating efficient utilization of existing locations. Delhi, Hyderabad, and Chandigarh
generated high overall revenue but recorded lower revenue per location due to their larger
location footprint, resulting in lower average productivity per location. Shimla and Shillong
achieved the highest revenue per location despite operating with relatively few locations.
This suggests that their existing locations are performing exceptionally well and may indicate
potential opportunities for future expansion, subject to further market and demand analysis.
*/

-- month over month revenue
with cte1 as(
select dd.Year,dd.Month,count(fs.order_id) as tot_orders,
dd.Month_Name,sum(fs.Price_INR) as revenue from fact_swiggy_orders fs 
join dim_date dd on fs.Date_id = dd.Date_id
group by dd.Year,dd.Month,dd.Month_Name
)
select year,month_name,revenue,tot_orders,
round(revenue/
        tot_orders,2
    ) AS avg_order_value,
lag(revenue) over(order by year,month) as prev_mon_revenue,
round(((revenue-lag(revenue) over(order by year,month))/lag(revenue) over(order by year,month))*100,2) as MoM
from cte1;
/* observation - 
Monthly revenue changes are primarily driven by order volume, while Average Order Value remains
stable throughout the period, indicating consistent customer spending behavior. MoM analysis shows
moderate fluctuations with no clear upward or downward trend, reflecting overall stable business
performance. Overall, revenue movement is steady and depends more on demand (orders) rather than
changes in spending per order.*/



-- famous dishes by revenue
select trim(dd.Dish_Name) as Dish_Name, count(fs.order_id) as tot_orders,
round(sum(fs.Price_INR),2) as revenue from fact_swiggy_orders fs 
join dim_dishes dd on dd.Dish_id = fs.Dish_id
group by trim(dd.Dish_Name)
order by revenue desc
limit 10;
/*observation -
The top 5 revenue-generating dishes contribute less than 1% of total revenue.
Since the platform offers more than 56,000 dishes, revenue is distributed across
a large variety of menu items rather than being concentrated in a few popular dishes.
*/

-- relation btn price and rating
-- here we r deleting the records wuth 0 rtating count inorder to see the genuine ratings
SELECT
    CASE
WHEN price_inr < 100 THEN 'Below 100'
        WHEN price_inr between 101 and 200 THEN '101- 200'
        WHEN price_inr BETWEEN 201 AND 300 THEN '201-300'
        WHEN price_inr BETWEEN 301 AND 400 THEN '301-400'
		WHEN price_inr BETWEEN 401 AND 500 THEN '401-500'
        WHEN price_inr between 500 and 1000 THEN '500- 1000'
        WHEN price_inr BETWEEN 1001 AND 2000 THEN '1001-2000'
        WHEN price_inr BETWEEN 2001 AND 4000 THEN '2001-4000'
		WHEN price_inr BETWEEN 4001 AND 6000 THEN '4001-6000'
        ELSE 'Above 6000'
    END AS price_range,
    ROUND(AVG(rating),2) AS avg_rating,
    COUNT(*) AS total_orders
FROM fact_swiggy_orders
where Rating_Count<>0 
GROUP BY price_range
ORDER BY avg_rating DESC;
/*observation -
Among rated orders, average ratings increased with price, rising from 4.30
for dishes priced below ₹500 to 4.53 for dishes priced between ₹2000 and ₹4000,
suggesting that premium-priced dishes tend to receive better customer feedback.
Dishes priced above ₹4000 were excluded as they lacked valid review counts,
limiting rating-based analysis for those premium categories.
*/

-- Top 3 highest-rated locations within each city.
with cte1 as(
select dl.city,dl.location , round(avg(fs.Rating),2) as avg_rating,
round(sum(fs.Price_INR),2) as revenue,
rank() over(partition by dl.city order by round(avg(fs.Rating),2)desc) as rn
from fact_swiggy_orders fs 
join dim_location dl on dl.location_id=fs.Location_id
group by dl.city,dl.location)
select * from cte1
where rn <= 3;

-- states contribution to whole revenue
with cte1 as(
select dl.state,count(fs.order_id) as tot_orders,round(sum(fs.Price_INR),2) as revenue
from fact_swiggy_orders fs
join dim_location dl on dl.location_id=fs.Location_id
group by dl.state
)
select state,
ROUND(revenue * 100 /(SELECT SUM(Price_INR)FROM fact_swiggy_orders),2) AS revenue_contribution_pct
from cte1
order by revenue_contribution_pct desc;