# 🚕 RideFlow Analytics

An end-to-end **Power BI dashboard** for an online ride-booking platform, built on a **SQL Server star schema**. The project simulates a real-world ride-hailing business (like Ola/Uber) and analyzes rides, revenue, drivers, and customer behavior across 3 cities.

![Status](https://img.shields.io/badge/status-complete-brightgreen) ![SQL](https://img.shields.io/badge/SQL%20Server-star%20schema-blue) ![PowerBI](https://img.shields.io/badge/Power%20BI-DAX-yellow)

---

## 🖼️ Dashboard Preview

<img width="1922" height="1082" alt="Screenshot 2026-07-12 224600" src="https://github.com/user-attachments/assets/c12ec363-8828-4070-9ac3-4bf29e63dac8" />


## 📊 Project Overview

RideFlow Analytics answers key business questions for a ride-booking company:
- What's driving revenue growth month-over-month?
- Which cities, time slots, and vehicle types perform best?
- How do cancellations and no-shows impact the business?
- Who are the top drivers and customers by rating and volume?

---

## 🏗️ Architecture

**Database → Star Schema → Power BI**

```
Dim_Customer ─┐
Dim_Driver ───┤
Dim_Location ─┼──► Fact_Rides ──► Power BI (DAX measures, visuals, slicers)
Dim_Date ─────┤
Dim_Time ─────┘
```

### Tables
| Table | Description |
|---|---|
| `Fact_Rides` | 5,000 ride transactions — distance, duration, fare, status, rating |
| `Dim_Customer` | 150 customers with signup date, city, customer type |
| `Dim_Driver` | 40 drivers with vehicle type and rating |
| `Dim_Location` | 10 pickup/drop areas across Pune, Mumbai, Bengaluru |
| `Dim_Date` | 2-year calendar table (2024–2025) with weekday/weekend flags |
| `Dim_Time` | 24-hour table mapped to time slots (Morning Peak, Afternoon, Evening Peak, Night) |

---

## 🛠️ Tech Stack

- **SQL Server** — star schema design, data generation via `RideFlow_Database_Setup.sql`
- **Power BI Desktop** — data modeling, relationships, DAX measures
- **DAX** — TOTALYTD, CALCULATE with PREVIOUSMONTH, DIVIDE-based KPIs
- **Power BI features** — slicers, drill-through pages, bookmarks, interactive visuals

---

## 🚀 How to Run This Project

1. **Set up the database**
   - Open SQL Server Management Studio (SSMS)
   - Run `RideFlow_Database_Setup.sql` — this creates `RideFlowDB` with all 6 tables and populates 5,000 rides, 150 customers, 40 drivers, and 10 locations.

2. **Open the dashboard**
   - Open `rideDataDashboard.pbix` in Power BI Desktop
   - Update the SQL Server connection string (Home → Transform Data → Data Source Settings) to point to your local `RideFlowDB` instance
   - Click **Refresh**

---

## 📈 Key Metrics Tracked

- Total Rides, Completed vs Cancelled vs No-Show %
- Revenue (fare_amount) trends by month/quarter/year
- Average fare, distance, and duration by vehicle type
- City-wise and time-slot-wise demand patterns
- Driver performance (rating, ride volume)
- Customer segmentation (New / Regular / Premium)

---

## 📌 Notes

This is a portfolio project built to demonstrate end-to-end data analytics skills — database design, ETL/data population, dimensional modeling, and BI visualization — for Data Analyst roles.

---

## 👤 Author

**Mohit Hingase**
MCA (Data Analytics) — MIT World Peace University, Pune
GitHub: [MOHIT247ij](https://github.com/MOHIT247ij)
