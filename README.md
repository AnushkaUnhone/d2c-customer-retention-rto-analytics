
# D2C Customer Retention, RFM Segmentation & RTO Analytics

**Tech Stack:** Python (`pandas`), MySQL (Window Functions & CTEs), Google Looker Studio  
**Live Interactive Dashboard:** [View Dashboard on Looker Studio](https://datastudio.google.com/reporting/eb80db57-84f6-4d69-ba2f-d0f3f0e016af)

---

## 1. Business Problem
Indian Direct-to-Consumer (D2C) and e-commerce brands frequently lose margin to two core challenges:
1. **High Single-Order Churn & Discount Dependency:** Acquiring customers through heavy discounts who never return for a second purchase.
2. **Return-to-Origin (RTO) & Cancellation Leakage:** High return and cancellation rates across payment methods and city tiers.

This project analyzes **4,200 Indian retail & e-commerce orders** (₹264.27M total revenue across 3,782 active customers) to identify churn drivers, segment buyers using **RFM (Recency, Frequency, Monetary) analysis**, and pinpoint RTO leakage.

---

## 2. Project Pipeline
1. **Data Cleaning & Standardization (`Python / pandas`):**
   - Removed duplicate `order_id` records and standardized mixed date formats into `YYYY-MM-DD`.
   - Normalized categorical casing (`order_status`, `gender`), handled missing numeric fields, and filtered extreme age/quantity outliers prior to database ingestion.
2. **SQL Cohort, LTV & RTO Analysis (`MySQL`):**
   - Used `ROW_NUMBER()`, `LAG()`, `RANK()`, and `DATEDIFF()` window functions to measure repeat purchase rates, Customer Lifetime Value (LTV), and days between 1st and 2nd orders.
   - Mapped Indian cities into **Tier-1, Tier-2, and Tier-3** markets to compare RTO % across **COD vs. Prepaid** orders.
3. **Customer Segmentation (`Python`):**
   - Scored active customers on Recency and Monetary value to classify buyers into *Champions*, *Loyal Customers*, *At-Risk Repeaters*, *One-Time Discount Hunters* (≥25% discount), and *One-Time Regulars*.
4. **Executive BI Reporting (`Google Looker Studio`):**
   - Built a 2-page interactive dashboard with `City Tier` and `Product Category` filters.
  
> **Dataset Note** : This analysis uses a synthetic D2C e-commerce dataset of 4,200 orders (₹264.3M total revenue) generated to simulate multi-tier Indian retail operations. Because the data is synthetic, extreme patterns like a ~98.1% single-order rate and ~₹62.9k average order value reflect simulated distributions rather than live production benchmarks.

> **Why Frequency Scoring Was Omitted:** Because **98.12% of active customers (3,711 out of 3,782)** placed only a single order (leaving just **71 repeat buyers**), standard 1–5 Frequency quintiles collapse nearly the entire user base into a single bucket. Instead, customers were segmented using **Recency** and **Monetary** quartiles combined with behavioral order flags (separating *Cancelled Only* and *One-Time Discount Hunters* from *Champions*, *Loyal Customers*, and *At-Risk Repeaters*).


---

## 3. Key Findings & Business Recommendations

* **98.1% Single-Order Churn:** Out of 3,782 active customers, only **1.88% (71 buyers)** placed a repeat order (*44 Champions*, *19 At-Risk Repeaters*, *8 Loyal Customers*).
  * *Estimated Impact:* Lifting repeat customer rate from **1.88% to 3.00%** (~42 additional repeat orders at ₹62.9k AOV) would generate **~₹26.4 Lakhs (₹2.64M)** in incremental revenue.
* **37.4% Discount-Hunter Dependency:** **1,416 customers** purchased only once at a **≥ 25% discount**, indicating low organic retention from deep discounting.
  * *Recommendation:* Shift acquisition budgets from flat site-wide discounts toward 2nd-order loyalty credits and automated Day-30 win-back campaigns for *At-Risk Repeaters*.
* **22.81% Overall RTO Rate (Not Driven by COD):** Tier-1 (**24.25% Prepaid / 23.22% COD**) and Tier-3 (**23.05% Prepaid / 21.94% COD**) showed elevated return/cancellation rates, with *Electronics* (₹155.64M revenue, 23.19% RTO) carrying the highest absolute revenue exposure. Because Prepaid and COD RTO rates are nearly identical, payment mode is not the root driver.
  * *Recommendation:* Skip blanket prepaid discount incentives (which erode margin without solving the root cause). Instead, separate **pre-dispatch cancellations** from **courier RTOs** in order logs, enforce address/OTP verification on high-ticket *Electronics* orders, and audit courier partners in Tier-1 and Tier-3 hubs.
  * *Estimated Impact:* Reducing overall RTO by **2 percentage points** (from 22.81% to 20.81%, or ~84 orders) would recover **~₹52.8 Lakhs (₹5.28M)** in gross order value.

---


## 4. Dashboard Preview
![Executive Overview](images/dashboard_page1.png)


![RFM & Category Breakdown](images/dashboard_page2.png)

---

## 5. Limitations
* **Synthetic Data Distributions:** The 98.1% single-order rate and ~₹62.9k average order value reflect simulated dataset generation rather than live D2C industry benchmarks.
* **RTO vs. Pre-Dispatch Cancellations:** The dataset tracks `is_rto` at the order level without separating user-initiated pre-shipment cancellations from courier delivery failures.
* **Static Repeat Customer Metric:** Repeat Customer % (1.88%) is pre-aggregated at the customer level rather than dynamically recalculated across filtered date slices in Looker Studio.

  ---

 ## 6. How to Run
1. Clone the repository:
   ```bash
   git clone https://github.com/AnushkaUnhone/d2c-customer-retention-rto-analytics.git
   cd d2c-customer-retention-rto-analytics
   ```
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Open `d2c_cleaning_and_rfm.ipynb` in Jupyter or VS Code and run all cells to reproduce the segmentation and export the dashboard CSV (`data/d2cdashboard.csv`).
4. SQL queries are in `d2c_retention_and_rto_queries.sql` (MySQL).
