# Olist E-Commerce Business Analytics

**Author:** Koel Pandit  
**Tools:** SQLite, DB Browser for SQLite, Power BI Desktop, Power Query and DAX  
**Dataset:** Brazilian E-Commerce Public Dataset by Olist (2016–2018)

## Project overview

This project analyses historical transactions from the Olist marketplace to understand sales performance, customer purchasing behaviour, product demand, seller distribution, payment preferences and delivery performance.

The project combines relational database analysis with an interactive three-page Power BI report. SQL results were used to validate dashboard measures and support business recommendations.

## Business objectives

- Track sales, order volume and average order value over time.
- Identify leading product categories and customer and seller states.
- Measure repeat purchasing behaviour and payment method distribution.
- Evaluate delivery reliability and its relationship with customer ratings.
- Develop recommendations based on the observed results.

## Methodology

1. Imported and validated the source tables in SQLite, checking identifiers, relationships, unmatched records and numeric fields.
2. Used SQL joins, aggregations, conditional logic, common table expressions and date calculations to answer business questions.
3. Cleaned data in Power Query, assigned data types and merged product-category translations.
4. Created table relationships and a calendar table in Power BI, then developed DAX measures.
5. Built three interactive dashboard pages and compared the key results with SQL outputs.

## Dashboard

### 1. Executive Sales Overview

The dashboard summarises sales, order volume, delivered orders, items sold, freight and average order value. It also shows monthly sales trends, the top five customer states by sales and the distribution of payment records.

![Executive Sales Overview](Screenshots/Executive_Sales_Overview.png)

### 2. Products, Customers and Sellers

This page examines unique customers, one-time and repeat customers, repeat purchase rate, active sellers, the top ten product categories and the top five seller states by sales.

![Products, Customers and Sellers](Screenshots/Products_Customers_Sellers.png)

### 3. Logistics and Customer Experience

This page compares delivery time, on-time delivery rate, late orders and ratings for on-time versus late deliveries. Monthly trends include tooltips for valid delivered-order counts.

![Logistics and Customer Experience](Screenshots/Logistics_Customer_Experience.png)

## Key findings

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Delivered orders | 96,478 |
| Delivered merchandise sales | R$13,221,498.11 |
| Items sold in delivered orders | 110,197 |
| Freight on delivered orders | R$2,198,275.64 |
| Average delivered order value | R$137.04 |
| Unique customers with delivered orders | 93,358 |
| Repeat purchase rate | 3.00% |
| Active sellers with delivered item sales | 2,970 |
| Average delivery time | 12.56 days |
| On-time delivery rate | 93.23% |

- Merchandise sales increased **161.59%** from January–July 2017 to January–July 2018, broadly driven by increased order volume.
- Health and beauty was the leading product category by merchandise sales, at approximately R$1.23 million.
- São Paulo represented 38.33% of delivered merchandise sales by customer location and 64.36% by seller location.
- Credit cards accounted for 74.03% of payment records associated with delivered orders.
- On-time orders received an average review rating of 4.29 out of 5, compared with 2.27 for late orders.

## Business recommendations

- **Delivery reliability:** Investigate delays by seller, product and destination; monitor late-delivery rates and customer ratings.
- **Customer retention:** Test post-purchase communication and relevant offers, then evaluate repeat purchases using comparable customer cohorts.
- **Product strategy:** Review availability, demand and margins in leading categories before changing the assortment.
- **Marketplace concentration:** Support sellers in São Paulo while evaluating supply capacity and service quality in other states.
- **Payments:** Monitor payment reliability and conversion, especially for the dominant credit-card method.

## Project files

- [SQL analysis](SQL%20Analysis/Olist_SQL_Analysis.sql)
- [Power BI dashboard (PDF export)](Power%20BI%20Dashboard/Dashboard%20Export/Olist_Ecommerce_Dashboard.pdf)
- [Business insights and recommendations report](Documentation/Olist_Business_Insights_and_Recommendations.pdf)

This showcase includes the SQL analysis, static dashboard previews and the findings report. The editable Power BI file and row-level datasets are retained separately in the private project archive. To reproduce the SQL analysis, download the original dataset from the source linked below and import the corresponding tables into SQLite.

## Scope and limitations

Merchandise sales are the sum of item prices for delivered orders, excluding freight. They are not profit or Olist's platform revenue. Customer counts use unique customer identifiers; repeat purchase rate reflects observed purchases in this dataset, not lifetime retention. Delivery KPIs exclude missing or invalid delivery dates, and review comparisons average ratings at the order level. Payment shares are based on payment records rather than unique orders. The association between delivery delays and ratings does not establish causation.

The dataset covers historical transactions and is not a current forecast.

## Skills demonstrated

SQL querying, data validation, data cleaning, relational data modelling, DAX, KPI definition, dashboard development, exploratory analysis, business interpretation and analytical reporting.

## Data Source and Licence

**Dataset:** Brazilian E-Commerce Public Dataset by Olist

**Source:** [Kaggle - Olist Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Licence:** [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)

The original dataset was provided by Olist. Data transformations
performed in this project include data cleaning, category
translation, relational modelling and aggregation.

This project was developed for educational purposes. The source dataset is not redistributed in this showcase. Adapted dataset material, where applicable, is made available under the same CC BY-NC-SA 4.0 licence.

This project is not affiliated with or endorsed by Olist.
