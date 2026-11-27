# Food Delivery Management — MySQL & Business Analytics Project

An end-to-end relational database and SQL analytics project built in **MySQL** (`food_delivery_db`) covering schema design, data validation, exploratory analysis, objective-driven analytics, custom functions, triggers, and business recommendations.

---

## Project Overview & Reference Date Rule

* **Database:** `food_delivery_db`
* **Core Tables & Row Counts:**
  * `customers`: `500` rows (`customer_id` PK)
  * `restaurants`: `40` rows (`restaurant_id` PK)
  * `menu_items`: `300` rows (`menu_item_id` PK, `restaurant_id` FK)
  * `orders`: `2,000` rows (`order_id` PK, `customer_id` FK, `restaurant_id` FK)
  * `order_items`: `5,000` rows (`order_item_id` PK, `order_id` FK, `menu_item_id` FK)
* **Reference Date Rule:** `MAX(order_date)` (`2026-08-01`) in `orders` is treated as the reference `"today"` anchor for recency and tenure calculations.

---

## Folder Structure

```text
food-delivery-sql-analysis/
├── README.md
├── Docs/
│   └── 00_sprint1_business_understanding.txt
├── SQL query files/
│   ├── 01_sprint2_schema_and_setup.sql
│   ├── 02_sprint3_exploration.sql
│   ├── 03_sprint4_analytics.sql
│   └── 04_functions_and_triggers.sql
├── DataSets/
│   ├── customers.csv
│   ├── restaurants.csv
│   ├── menu_items.csv
│   ├── orders_01.csv
│   └── order_items.csv
├── Diagrams/
│   └── ER_Diagram.png
└── Presentation/
    └── Food_Delivery_SQL_Project_Presentation.pdf
```

---

## Custom Functions & Triggers (`sql/04_functions_and_triggers.sql`)

* **Functions:**
  * `fn_net_order_amount(p_total, p_discount)`: Computes net payable amount (`GREATEST(total_amount - discount_amount, 0.00)`).
  * `fn_customer_recency_days(p_customer_id)`: Calculates days since a customer's last order relative to `MAX(order_date)`.
  * `fn_customer_tier(p_customer_id)`: Segments customers (`VIP`, `Regular`, `Occasional`, or `No Delivered Orders`) based on delivered order count and spend.
* **Triggers & Audit Log:**
  * `trg_order_items_before_insert`: Blocks non-positive quantities or negative unit prices and computes `subtotal`.
  * `trg_orders_before_insert`: Rejects negative amounts or discounts exceeding `total_amount`.
  * `trg_orders_after_update_status`: Logs order or delivery status transitions into `order_status_audit`.

---

## Key Findings & Business Insights

* **Customer Segmentation:** Out of `500` customers (`413` Active, `87` Inactive), `363` are repeat buyers (`> 1` order). Active customers generate `1,667` orders (`1,814,283.93` gross spend, `1,088.35` AOV), while inactive customers contribute `333` orders (`346,831.25` gross spend, `1,041.54` AOV). Top-spending cities include **Jaipur** (`131,687.35`), **Thiruvananthapuram** (`130,166.52`), and **Indore** (`129,427.89`).
* **Restaurants & Menu:** Among `40` restaurants (`38` Active, `2` Inactive), **North Indian** (`341,387.26` across `6` restaurants) and **Street Food** (`314,010.28` across `5` restaurants) lead revenue, supported by `300` menu items (`216` vegetarian, `84` non-vegetarian) across `8` categories.
* **Order Lifecycle:** Across `2,000` orders, `1,498` are **Delivered** (`1,633,864.63` gross; `46,564.49` discounts; `1,587,300.14` net after discount), `246` are **Cancelled** (`259,177.38` gross; `7,672.77` discounts), `163` are **Processing**, and `93` are **Pending**.
* **Payment & Delivery Outcomes:** Payment failure rates range from `5.26%` (**Net Banking**) to `8.74%` (**Cash on Delivery**) and `8.22%` (**UPI**).
* **Menu Engagement:** High-revenue segments include **Vegetarian Pizza** (`919` units, `366,536.61` item subtotal), **Non-Vegetarian Noodles & Rice** (`748` units, `348,927.42`), **Vegetarian Main Course** (`641` units, `245,973.91`), and **Vegetarian Dessert** (`1,219` units, `206,135.17`).

---

## How to Run in MySQL

1. Execute `sql/01_sprint2_schema_and_setup.sql` to create `food_delivery_db`, build the 5 relational tables with foreign keys, and verify row counts (`500`, `40`, `300`, `2000`, `5000`).
2. Import your 5 CSV datasets (`customers.csv`, `restaurants.csv`, `menu_items.csv`, `orders_01.csv`, `order_items.csv`) into `data/` and load them into MySQL.
3. Run `sql/02_sprint3_exploration.sql`, `sql/03_sprint4_analytics.sql`, and `sql/04_functions_and_triggers.sql` in sequence.
