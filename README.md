# 🚗 Ola Rides — Bengaluru Data Analytics Project

> **End-to-End Data Analytics Project** | SQL · Excel · Power BI Dashboard  
> Dataset: Bengaluru, January 2024 · 49,999 Ride Records

---

## 📌 Project Overview

This project is a **complete, end-to-end data analytics case study** on ride-booking data from **Ola Cabs, Bengaluru**. It covers the full analytics pipeline — from raw CSV ingestion and SQL analysis to Excel reporting and an interactive Power BI dashboard — simulating real-world business intelligence workflows used by ride-sharing companies.

The dataset contains **49,999 records** spanning one month (January 2024), with fields covering booking status, vehicle type, revenue, ride distance, driver/customer ratings, cancellation reasons, and payment methods.

---

## 🎯 Business Problem

OLA's Bengaluru operations team wants to answer the following:

1. What is the overall **booking success rate**, and how can it be improved?
2. Which **vehicle categories** drive the most revenue and have the best performance?
3. What are the **root causes of cancellations** — by driver and by customer?
4. What are **peak booking hours/days**, and how should supply be optimised?
5. How do **driver and customer ratings** vary across vehicle segments?
6. What **payment preferences** do customers show, and what is the revenue split?

---

## 📂 Repository Structure

```
ola-bengaluru-analytics/
│
├── data/
│   └── Bengaluru_Ola.csv              # Raw dataset (49,999 records)
│
├── sql/
│   └── ola_sql_analysis.sql           # All SQL queries (9 sections, 20+ queries)
│
├── excel/
│   └── Ola_Data_Analytics_Report.xlsx # Multi-sheet Excel workbook with charts
│
├── powerbi/
│   └── Ola_Dashboard.pbix             # Power BI dashboard file
│
├── screenshots/
│   ├── dashboard_overview.png
│   ├── vehicle_analysis.png
│   ├── cancellation_analysis.png
│   └── revenue_trends.png
│
└── README.md
```

---

## 📊 Dataset Description

| Column | Type | Description |
|---|---|---|
| Date | DATE | Booking date (Jan 2024) |
| Time | TIME | Hour of booking |
| Booking ID | VARCHAR | Unique ride identifier |
| Booking Status | VARCHAR | Success / Cancelled by Driver / Cancelled by Customer / Incomplete |
| Customer ID | INT | Anonymised customer reference |
| Vehicle Type | VARCHAR | Auto, Bike, Mini, Prime Plus, Prime Sedan, Prime SUV, eBike |
| Pickup Location | VARCHAR | Area-1 through Area-50 |
| Drop Location | VARCHAR | Area-1 through Area-50 |
| Avg VTAT | FLOAT | Vehicle Time to Arrival (mins) |
| Avg CTAT | FLOAT | Customer Time to Arrival (mins) |
| Cancelled by Customer | TINYINT | 0 or 1 |
| Reason for Cancelling by Customer | VARCHAR | Reason text |
| Cancelled Rides by Driver | TINYINT | 0 or 1 |
| Reason for Cancelling by Driver | VARCHAR | Reason text |
| Incomplete Rides | TINYINT | 0 or 1 |
| Incomplete Rides Reason | VARCHAR | Reason text |
| Booking Value | FLOAT | Fare in INR (₹) |
| Payment Method | VARCHAR | Cash / UPI / Card / Wallet |
| Ride Distance | FLOAT | Distance in km |
| Driver Ratings | FLOAT | 1.0 – 5.0 |
| Customer Rating | FLOAT | 1.0 – 5.0 |

---

## 🔍 Key Findings & Insights

### 1. Booking Status
| Status | Count | Share |
|---|---|---|
| ✅ Success | 33,484 | 66.97% |
| ❌ Cancelled by Driver | 9,610 | 19.22% |
| ❌ Cancelled by Customer | 3,799 | 7.60% |
| ⚠️ Incomplete | 3,106 | 6.21% |

**Insight:** Nearly **1 in 3 bookings does not complete** — the driver cancellation rate (19.22%) is the most critical operational lever.

---

### 2. Revenue Snapshot
- **Total Revenue (Successful rides):** ₹3,42,66,664.59 (~₹3.43 Crore)
- **Average Fare:** ₹1,023.37
- **Average Ride Distance:** 25.45 km
- Revenue is **evenly distributed** across all 7 vehicle categories (~₹49 lakh each)
- Payment split: Cash (25.55%) > UPI (25.20%) > Card (24.68%) > Wallet (24.57%)

---

### 3. Cancellation Root Causes

**Driver Cancellations (9,610 total):**
| Reason | Count | Share |
|---|---|---|
| More than permitted people in car | 2,512 | 26.1% |
| Personal & car-related issues | 2,413 | 25.1% |
| Customer-related issue | 2,402 | 25.0% |
| Customer was coughing/sick | 2,283 | 23.8% |

**Customer Cancellations (3,799 total):**
| Reason | Count | Share |
|---|---|---|
| Driver not moving to pickup | 793 | 20.9% |
| AC not working | 792 | 20.9% |
| Change of plans | 756 | 19.9% |
| Driver asked to cancel | 738 | 19.4% |
| Wrong Address | 720 | 19.0% |

**Insight:** The top driver cancellation reason (overcrowding) is a policy enforcement issue. The top customer reason (driver not moving) points to driver commitment quality.

---

### 4. Ratings
- **Average Driver Rating:** 4.00 / 5.0 (consistent across all vehicle types)
- **Average Customer Rating:** 4.00 / 5.0
- 79.2% of rides received a rating of 4.0 or higher
- Only 0.56% of rides rated below 3.0 (poor experience)

---

### 5. Vehicle Type Performance
All 7 vehicle categories show similar performance (~66–68% success rate), revenue (~₹49L), and ratings (~4.0). eBike leads slightly with a **68.83% success rate**.

---

## 🗄️ SQL Analysis Structure

The SQL script (`ola_sql_analysis.sql`) is divided into **9 sections**:

| Section | Focus Area | Key Queries |
|---|---|---|
| 0 | Database Setup | `CREATE TABLE`, `LOAD DATA` |
| 1 | Booking Overview | Overall KPIs, status breakdown |
| 2 | Vehicle Analysis | Performance, revenue, rating per vehicle |
| 3 | Revenue & Payments | By payment method, fare segmentation |
| 4 | Cancellations | Top reasons by driver/customer, rates by vehicle |
| 5 | Ratings | Distribution, by vehicle, summary stats |
| 6 | Distance & VTAT/CTAT | Arrival time analysis |
| 7 | Customer Analysis | Top customers, frequency segments |
| 8 | Time Analysis | Daily trend, hourly pattern, peak vs off-peak |
| 9 | Incomplete Rides | Reasons, rates by vehicle |

### Sample SQL — Success Rate by Vehicle:
```sql
SELECT
    vehicle_type,
    COUNT(*) AS total_bookings,
    COUNT(CASE WHEN booking_status = 'Success' THEN 1 END) AS successful_rides,
    ROUND(COUNT(CASE WHEN booking_status = 'Success' THEN 1 END)
        * 100.0 / COUNT(*), 2) AS success_rate_pct,
    ROUND(SUM(CASE WHEN booking_status = 'Success' THEN booking_value END), 2)
        AS total_revenue
FROM ola_rides
GROUP BY vehicle_type
ORDER BY total_revenue DESC;
```

---

## 📗 Excel Workbook — Sheet Guide

| Sheet | Content |
|---|---|
| 📊 Dashboard | KPI tiles, status table, vehicle revenue, payment split, top cancellation reasons |
| 🚗 Vehicle Analysis | Full vehicle performance table + column bar chart |
| ❌ Cancellations | Driver & customer reasons table + cancellation rate by vehicle |
| 💰 Revenue | Payment method breakdown, fare segmentation, pie chart |
| ⭐ Ratings | Ratings by vehicle, driver rating distribution band table |
| 📅 Daily Trend | Daily booking/revenue table + line chart (Jan 2024) |
| 📋 Raw Data | First 500 rows of raw data with formatted headers |

---

## 📊 Power BI Dashboard — Pages

Build the following 5-page dashboard in Power BI using the dataset:

### Page 1 — Executive Overview
- KPI cards: Total Bookings, Revenue, Success Rate, Avg Fare
- Donut chart: Booking Status %
- Bar chart: Bookings by Day of Month
- Slicer: Vehicle Type

### Page 2 — Vehicle Performance
- Clustered bar: Revenue by Vehicle Type
- Table: Success Rate, Avg Fare, Avg Distance by Vehicle
- Line chart: Daily Revenue by Vehicle Type
- Slicer: Date range

### Page 3 — Cancellation Analysis
- Bar chart: Top 5 Customer Cancellation Reasons
- Bar chart: Top 4 Driver Cancellation Reasons
- KPI cards: Driver Cancel Rate, Customer Cancel Rate
- Matrix: Cancel Rate by Vehicle Type

### Page 4 — Revenue & Payments
- Pie chart: Revenue by Payment Method
- Column chart: Revenue by Fare Segment
- Line chart: Daily Revenue Trend
- KPI: Total Revenue, Avg Fare, Avg Distance

### Page 5 — Ratings & Quality
- Bar chart: Avg Driver Rating by Vehicle Type
- Donut: Driver Rating Band Distribution
- Scatter: Driver Rating vs Booking Value
- Table: Bottom 100 Rated Rides (drill-through)

### DAX Measures Used:
```dax
-- Success Rate
Success Rate = 
DIVIDE(
    COUNTROWS(FILTER(ola_rides, ola_rides[Booking Status] = "Success")),
    COUNTROWS(ola_rides),
    0
)

-- Total Revenue
Total Revenue = 
CALCULATE(
    SUM(ola_rides[Booking Value]),
    ola_rides[Booking Status] = "Success"
)

-- Driver Cancel Rate
Driver Cancel Rate = 
DIVIDE(
    SUM(ola_rides[Cancelled Rides by Driver]),
    COUNTROWS(ola_rides),
    0
)

-- Avg Fare
Avg Fare = 
CALCULATE(
    AVERAGE(ola_rides[Booking Value]),
    ola_rides[Booking Status] = "Success"
)
```

---

## 🛠️ Tools & Technologies

| Tool | Purpose |
|---|---|
| **MySQL / PostgreSQL** | Data ingestion, querying, analysis |
| **Microsoft Excel** | Multi-sheet reporting, charts, KPI dashboard |
| **Power BI Desktop** | Interactive dashboard with DAX measures |
| **Python (pandas)** | Data exploration and preprocessing |
| **Git / GitHub** | Version control and project hosting |

---

## 🚀 How to Run This Project

### 1. Clone the repository
```bash
git clone https://github.com/sarahsair25/ola-bengaluru-analytics.git
cd ola-bengaluru-analytics
```

### 2. Set up MySQL database
```bash
mysql -u root -p
source sql/ola_sql_analysis.sql
```

Load the CSV:
```sql
LOAD DATA LOCAL INFILE 'data/Bengaluru_Ola.csv'
INTO TABLE ola_rides
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
```

### 3. Open Excel Report
Open `excel/Ola_Data_Analytics_Report.xlsx` in Microsoft Excel or LibreOffice Calc.

### 4. Open Power BI Dashboard
Open `powerbi/Ola_Dashboard.pbix` in Power BI Desktop and refresh the data source to point to your local CSV.

---

## 📈 Business Recommendations

1. **Reduce Driver Cancellations (19.22%):** Implement in-app capacity verification before ride acceptance. The #1 reason — overcrowding — can be eliminated at booking time.

2. **Address "Driver Not Moving" Issue:** Real-time GPS nudges and SLA timers for drivers post-acceptance would reduce customer cancellations by ~21%.

3. **Incentivise Digital Payments:** UPI and Wallet payments collectively account for ~50% of transactions. Offering cashback for digital payments can shift Cash users and improve reconciliation.

4. **eBike Expansion:** eBike shows the highest success rate (68.83%) — suggesting strong demand-supply alignment. Scaling eBike fleet in dense urban corridors is recommended.

5. **Quality Watch on Low Ratings:** 4.44% of rides are rated below 3.5 — these drivers should be flagged for coaching or reviewed for deactivation.

---

## 📄 License

This project is created for **educational and portfolio purposes**. The dataset is simulated/anonymised and does not represent proprietary OLA data.

---

## 🤝 Connect

**LinkedIn:** [https://www.linkedin.com/in/sarahsair/]  
**GitHub:** [https://github.com/sarahsair25]  
**Email:** [sarahsair@gmail.com]

---

*If you found this project useful, please ⭐ the repository!*
