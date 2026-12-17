# MetroEats Analytics Pipeline

ALY 6600 Final Project, Milestone 4
Author: Weixiang Cai

## Project overview

MetroEats is a food delivery platform, and the data is an export of its orders. The project went through four milestones: profiling first, then SQL, then the star schema and dbt, and finally the dashboard. For the dashboard I used Power BI. The goal is to answer the questions from earlier: where the revenue comes from, and where orders are lost.

## Data sources

The raw data has 5 tables: fp_orders, fp_customers, fp_restaurants, fp_menu_items and fp_drivers. During profiling I found problems like duplicate rows (23 repeated order_id and item_id pairs) and quantity 99 (62 lines).

The raw tables are in BigQuery, project `aly-6600-509318`, dataset `final_project`.

## Dimensional model

My star schema has 2 fact tables, fct_order_items and fct_orders, and 5 dimension tables: dim_customer, dim_restaurant, dim_menu_item, dim_driver and dim_date.

fct_order_items has one row per dish in an order. It is used for revenue, and it shows which dishes sell the best. fct_orders is where tip goes. Each order only shows up once, so the tip is counted once. Otherwise the tip would be counted more than once.

| Table | Grain | Rows |
|---|---|---|
| fct_order_items | One row per menu item per order | 4,988 |
| fct_orders | One row per order | 2,600 |
| dim_restaurant | One row per restaurant | 40 |
| dim_menu_item | One row per menu item | 214 |
| dim_driver | One row per driver | 30 |
| dim_date | One row per date with at least one order | 400 |
| dim_customer | One row per customer version (Type 2) | 201 (200 customers, 200 current rows plus 1 closed version for Eli Santos) |

## SCD decisions

I used Type 2 for SCD. If a customer moves and their address changes, Type 2 is the right choice. With Type 1, the reports would be wrong after the address changes.

Type 2 is used in dim_customer on city, state, zip and loyalty_tier, built with a dbt snapshot (snap_customers, check strategy). Example: customer 14, Eli Santos, moved from Portland to Seattle. He has two rows (customer_key 14 and 15), and his 9 orders stay on key 14 (Portland). The other dimensions are Type 1, and dim_date is Type 0.

## dbt pipeline

My pipeline starts from the raw tables in BigQuery, then goes through sources, staging, snapshot, intermediate and marts. In an earlier assignment, I found 23 repeated order_id + item_id pairs. Without layers, this would be a pain: fct_order_items needs to remove duplicates, fct_orders also needs to remove duplicates, and it is easy to make mistakes. With layers, I only write it once in stg_orders. And if there is a problem, I only need to fix it in stg_orders.

| Layer | Models | Purpose |
|---|---|---|
| sources | fp_orders, fp_customers, fp_restaurants, fp_menu_items, fp_drivers | Raw tables in BigQuery (dataset final_project) |
| staging | stg_orders, stg_customers, stg_restaurants, stg_menu_items, stg_drivers | One model per raw table: rename, cast types, remove duplicates |
| snapshot | snap_customers | Tracks customer changes for Type 2 (check strategy) |
| intermediate | int_orders, int_order_lines, int_driver_service_city | Joins and calculations to prepare the marts |
| marts | dim_customer, dim_restaurant, dim_menu_item, dim_driver, dim_date, fct_order_items, fct_orders | Star schema used by the dashboard |

All models are connected with ref(), so dbt knows the dependencies, runs them in the right order, and builds the DAG. Staging and intermediate models are views; marts are tables.

![dbt lineage graph](dag.png)

## Testing strategy

If an order shows up twice, its tip is counted twice. When I calculated the tip rate in an earlier milestone, I first got 11%, and only later found this problem. This is why I test.

The project has 28 tests in total:

| Type | Count | What it checks |
|---|---|---|
| unique + not_null | 18 | Keys are not repeated and not empty |
| relationships | 3 | Keys in the fact tables match a row in the dimension |
| accepted_values | 4 | order_status is only 'delivered' or 'cancelled'; is_current is only 'Y' or 'N' |
| Singular tests | 3 | One current version per customer; fct_order_items grain is unique; order totals match the sum of their lines |

The unique test on fct_orders.order_id catches the double-counted tip problem. Every test has a description in the .yml files that says what would break if it failed.

## Dashboard

When I looked at the finished charts, I saw that the peak was in 2024-08. The big drop in 2025-02 is not real; it is because that month only has 4 days of data. Also, vegan is first in revenue and burgers is last.

For lost orders, I used the cancellation rate, not the number of cancelled orders, because the number alone does not really tell us much. Sushi has the highest cancellation rate (14.04%), and burgers has the lowest (5.06%).

The dashboard has a PDF export in this repo (MetroEats_Dashboard_weixiang_cai.pdf). The .pbix file is over GitHub's 25 MB upload limit, so it is submitted on Canvas. The dashboard has:
- A KPI card: delivered net revenue of 83,136.16
- A line chart of monthly delivered net revenue
- A bar chart of delivered net revenue by cuisine
- A 100% stacked bar chart of the share of orders cancelled by cuisine
- A city slicer that filters every chart

Revenue charts only count delivered orders and leave out lines flagged as quantity_suspect (quantity 99).

## Assumptions and limitations

A weakness of my model is that payment_method and order_status should not be put directly in the fact table. If I change it, I would put them together in one table (a junk dimension), which I think is better.

Another weakness is that my surrogate keys are made with ROW_NUMBER. With a small amount of data you cannot see the problem, but with many, many restaurants it would get very complicated.

Another problem is that my dim_date only has dates with orders. Days with no orders are not counted, which makes the data less reliable.

Also, commission_rate does not keep its history. The restaurants' commission rates never changed in the data, but if they did, I would need Type 2 to keep the old rates.

The data ends on 2025-02-04, so February 2025 is a partial month and should not be compared with full months.

## Setup instructions

1. Load the 5 raw CSV files into BigQuery, project `aly-6600-509318`, dataset `final_project`, with the table names listed above.
2. Create a dbt Cloud project connected to BigQuery and to this repository. The dbt project name is `metroeats`.
3. Build everything in dependency order (snapshot, models and tests):
   ```
   dbt build
   ```
   Or step by step:
   ```
   dbt snapshot
   dbt run
   dbt test
   ```
4. Open `MetroEats_Dashboard_weixiang_cai.pbix` (submitted on Canvas) in Power BI Desktop and point it to the dataset where dbt built the marts. Refresh to load the 7 mart tables.
