# Swiggy Business Performance Analysis

## Project Overview

This project analyzes Swiggy order data using SQL to uncover revenue trends, customer behavior, restaurant performance, and geographical insights. The project follows an end-to-end analytics workflow including data ingestion, validation, transformation, dimensional modeling, data quality assessment, and business analysis.

**Tools Used:**
- MySQL Workbench
- Python

---

## Data Model Information

The original dataset was provided as a single denormalized table containing order, location, restaurant, category, and dish information. To support scalable reporting and analytical queries, the data was transformed into a **Star Schema dimensional model** consisting of one fact table and multiple dimension tables.

### Fact Table

- **fact_swiggy_orders** – Stores transactional order-level information and business metrics.

### Dimension Tables

- **dim_date** – Date attributes including year, month, quarter, weekday, and week number.
- **dim_location** – State, city, and location details.
- **dim_restaurant** – Restaurant information.
- **dim_category** – Food category information.
- **dim_dishes** – Dish-level information.

This dimensional model improves query performance, reduces data redundancy, and enables efficient business analysis across multiple dimensions.

### Data Model (Star Schema)

<img width="744" height="487" alt="ERD" src="https://github.com/user-attachments/assets/d4bc7296-5817-4190-bc17-5f952ecf02ac" />
---

## Project Workflow

| Stage | Description |
|------|-------------|
| Data Ingestion | Imported the raw dataset into MySQL using a Python-based loading process. |
| Data Validation | Verified consistency of date, rating, and text fields. |
| Data Transformation | Converted raw text columns into appropriate SQL data types. |
| Dimensional Modeling | Built a star schema with fact and dimension tables. |
| Data Quality Assessment | Identified duplicate values caused by inconsistent text formatting. |
| Exploratory Analysis | Performed revenue, order, rating, location, and product analysis. |
| Business Insights | Generated actionable insights and recommendations. |

---

## Data Quality Checks

- Verified date column consistency and formatting.
- Checked rating fields for invalid or non-numeric values.
- Detected duplicate entity values caused by inconsistent text formatting.
- Validated data type suitability before transformation.
- Identified leading and trailing spaces in text fields.
- Assessed review availability using `Rating_Count`.
- Similar dish names existed under different naming conventions.
- Premium-priced dishes had limited review activity.

#### Key data anomalies identified during validation are presented below
1. The image below highlights data inconsistencies due to whitespace issues, and the table summarizes their occurrence in the dataset.

<img width="641" height="249" alt="whitespaces" src="https://github.com/user-attachments/assets/f8692547-8f07-4a96-a0b1-9dc453521526" />

| Metric | Before Cleaning | After TRIM() |
|--------|----------------|--------------|
| Unique Dishes | 56,588 | 53,988 |
| Unique Categories | 4,774 | 4,730 |
| Unique Locations | 944 | 941 |

2. The image below highlights data quality issues related to missing or zero rating counts.
<img width="613" height="67" alt="rating_cnt" src="https://github.com/user-attachments/assets/c7324346-58f1-4a7c-8b75-71858b54fce5" />



---

## Business Questions

The analysis focused on the following areas:

1. Executive KPI evaluation (orders, revenue, pricing, ratings)
2. Time-based performance analysis (month, quarter, weekday trends)
3. Geographic performance (state, city, location level)
4. Customer spending behavior and order value segmentation
5. Rating distribution and customer feedback analysis
6. Revenue contribution and regional benchmarking
7. Price vs rating relationship analysis
8. Month-over-Month performance trends

---

## Key Insights

✓ Bengaluru emerged as the largest market, generating the highest revenue and order volume, while Mumbai and Lucknow achieved strong revenue despite operating with fewer locations, indicating efficient market performance.   
✓ Lucknow stood out as one of the strongest-performing markets, combining high revenue, the highest Average Order Value (AOV), strong customer ratings, and high revenue per location.   
✓ Jaipur, Kolkata, Ahmedabad, Shimla, and Shillong demonstrated strong revenue generation relative to their location footprint, highlighting effective location-level performance.   
✓ Revenue fluctuations throughout the period were driven primarily by changes in order volume, while Average Order Value remained relatively stable, indicating consistent customer spending behavior.   
✓ Customer demand was strongest on weekends, with Saturday and Sunday consistently recording the highest order volumes across the dataset.   
✓ Revenue and orders were widely distributed across the menu portfolio, with the top-performing dishes contributing only a small share of overall revenue and orders.   
✓ Higher-priced dishes generally received better customer ratings, suggesting a positive relationship between premium pricing and perceived customer satisfaction.   


---

## Recommendations

→ Strengthen market presence in high-performing cities such as Bengaluru, Mumbai, and Lucknow through strategic partnerships and targeted growth initiatives.   
→ Leverage weekend demand by optimizing operations and implementing targeted promotional campaigns during peak periods.   
→ Study top-performing markets such as Lucknow and Bengaluru to identify successful practices that can be replicated across other locations to enhance customer satisfaction and performance.   
→ Improve data quality and analytical reliability by enhancing review collection processes and standardizing dish, category, and location information.   


---

## Project Notes

This project was undertaken to gain hands-on experience in data ingestion, dimensional modeling, and SQL-based business analysis. Alongside the guided workflow, additional exploratory analysis and data validation checks were performed to understand business performance and data quality.

Validation revealed issues such as whitespace inconsistencies and a large number of zero review counts, highlighting common real-world data quality challenges. To maintain focus on analytical modeling, lightweight standardization (e.g., `TRIM()`) was applied where appropriate while preserving the original dataset structure.


---

## 🙏 Acknowledgements

This project was inspired by a SQL tutorial from the **Data Tutorials** YouTube channel 😊, which provided valuable guidance on data ingestion, dimensional modeling, and SQL-based business analysis.

The tutorial served as a strong foundation for understanding the overall workflow, while additional exploratory analysis, data validation, and business insights were independently developed as part of my learning journey.

Special thanks to the **Data Tutorials** channel for their clear and practical content 🤝, which helped in gaining hands-on experience with real-world data and analytical workflows

[YouTube Video](https://www.youtube.com/watch?v=baVm9YUgBIQ)

---

## Author

**Saranya Koduru** 
