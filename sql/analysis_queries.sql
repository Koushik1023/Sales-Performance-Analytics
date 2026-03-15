-- ============================================================
--  Sales Analytics Dashboard — SQL Analysis Queries
--  Dataset : sales_data.csv  (import into SQLite / SQL Server / BigQuery)
--  Author  : Data Analyst Portfolio Project
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- Q1. Total Revenue, Profit & Orders (Overall KPIs)
-- ────────────────────────────────────────────────────────────
SELECT
    COUNT(DISTINCT OrderID)        AS Total_Orders,
    ROUND(SUM(Revenue), 2)         AS Total_Revenue,
    ROUND(SUM(Profit), 2)          AS Total_Profit,
    ROUND(AVG(Revenue), 2)         AS Avg_Order_Value,
    ROUND(SUM(Profit)/SUM(Revenue)*100, 2) AS Profit_Margin_Pct
FROM sales_data;

-- ────────────────────────────────────────────────────────────
-- Q2. Annual Revenue (Year-over-Year)
-- ────────────────────────────────────────────────────────────
SELECT
    YEAR(Date)                     AS Year,
    COUNT(DISTINCT OrderID)        AS Total_Orders,
    ROUND(SUM(Revenue), 2)         AS Total_Revenue,
    ROUND(SUM(Profit), 2)          AS Total_Profit
FROM sales_data
GROUP BY YEAR(Date)
ORDER BY Year;

-- ────────────────────────────────────────────────────────────
-- Q3. YoY Revenue Growth %
-- ────────────────────────────────────────────────────────────
WITH YearlyRevenue AS (
    SELECT
        YEAR(Date)            AS Year,
        ROUND(SUM(Revenue),2) AS Revenue
    FROM sales_data
    GROUP BY YEAR(Date)
)
SELECT
    curr.Year,
    curr.Revenue                                             AS Current_Revenue,
    prev.Revenue                                             AS Previous_Revenue,
    ROUND((curr.Revenue - prev.Revenue)/prev.Revenue*100, 2) AS YoY_Growth_Pct
FROM YearlyRevenue curr
LEFT JOIN YearlyRevenue prev ON curr.Year = prev.Year + 1
ORDER BY curr.Year;

-- ────────────────────────────────────────────────────────────
-- Q4. Monthly Revenue Trend (all years)
-- ────────────────────────────────────────────────────────────
SELECT
    YEAR(Date)                     AS Year,
    MONTH(Date)                    AS Month,
    FORMAT(Date, 'MMM-yyyy')       AS Month_Label,
    ROUND(SUM(Revenue), 2)         AS Monthly_Revenue,
    ROUND(SUM(Profit), 2)          AS Monthly_Profit
FROM sales_data
GROUP BY YEAR(Date), MONTH(Date), FORMAT(Date, 'MMM-yyyy')
ORDER BY Year, Month;

-- ────────────────────────────────────────────────────────────
-- Q5. Revenue by Region
-- ────────────────────────────────────────────────────────────
SELECT
    Region,
    COUNT(DISTINCT OrderID)        AS Total_Orders,
    ROUND(SUM(Revenue), 2)         AS Total_Revenue,
    ROUND(SUM(Profit), 2)          AS Total_Profit,
    ROUND(SUM(Revenue)/SUM(SUM(Revenue)) OVER()*100, 2) AS Revenue_Share_Pct
FROM sales_data
GROUP BY Region
ORDER BY Total_Revenue DESC;

-- ────────────────────────────────────────────────────────────
-- Q6. Revenue & Profit by Category
-- ────────────────────────────────────────────────────────────
SELECT
    Category,
    COUNT(DISTINCT OrderID)                               AS Orders,
    ROUND(SUM(Revenue), 2)                                AS Revenue,
    ROUND(SUM(Profit), 2)                                 AS Profit,
    ROUND(SUM(Profit)/SUM(Revenue)*100, 2)                AS Profit_Margin_Pct
FROM sales_data
GROUP BY Category
ORDER BY Revenue DESC;

-- ────────────────────────────────────────────────────────────
-- Q7. Top 10 Products by Revenue
-- ────────────────────────────────────────────────────────────
SELECT TOP 10
    Product,
    Category,
    SUM(Quantity)                  AS Units_Sold,
    ROUND(SUM(Revenue), 2)         AS Total_Revenue,
    ROUND(SUM(Profit), 2)          AS Total_Profit,
    ROUND(AVG(Discount)*100, 1)    AS Avg_Discount_Pct
FROM sales_data
GROUP BY Product, Category
ORDER BY Total_Revenue DESC;

-- ────────────────────────────────────────────────────────────
-- Q8. Top 10 Customers by Revenue
-- ────────────────────────────────────────────────────────────
SELECT TOP 10
    CustomerID,
    CustomerName,
    COUNT(DISTINCT OrderID)        AS Total_Orders,
    ROUND(SUM(Revenue), 2)         AS Total_Revenue,
    ROUND(SUM(Profit), 2)          AS Total_Profit,
    ROUND(AVG(Revenue), 2)         AS Avg_Order_Value
FROM sales_data
GROUP BY CustomerID, CustomerName
ORDER BY Total_Revenue DESC;

-- ────────────────────────────────────────────────────────────
-- Q9. Impact of Discount on Revenue & Profit
-- ────────────────────────────────────────────────────────────
SELECT
    CASE
        WHEN Discount = 0    THEN 'No Discount'
        WHEN Discount <= 0.1 THEN '1-10%'
        WHEN Discount <= 0.2 THEN '11-20%'
        ELSE '20%+'
    END                            AS Discount_Band,
    COUNT(*)                       AS Orders,
    ROUND(SUM(Revenue), 2)         AS Revenue,
    ROUND(SUM(Profit), 2)          AS Profit,
    ROUND(SUM(Profit)/SUM(Revenue)*100, 2) AS Margin_Pct
FROM sales_data
GROUP BY
    CASE
        WHEN Discount = 0    THEN 'No Discount'
        WHEN Discount <= 0.1 THEN '1-10%'
        WHEN Discount <= 0.2 THEN '11-20%'
        ELSE '20%+'
    END
ORDER BY Margin_Pct DESC;

-- ────────────────────────────────────────────────────────────
-- Q10. Best Performing Month (avg across all years)
-- ────────────────────────────────────────────────────────────
SELECT
    MONTH(Date)                    AS Month_Num,
    DATENAME(MONTH, Date)          AS Month_Name,
    ROUND(AVG(Monthly_Rev), 2)     AS Avg_Monthly_Revenue
FROM (
    SELECT
        Date,
        SUM(Revenue) OVER (PARTITION BY YEAR(Date), MONTH(Date)) AS Monthly_Rev
    FROM sales_data
) sub
GROUP BY MONTH(Date), DATENAME(MONTH, Date)
ORDER BY Avg_Monthly_Revenue DESC;
