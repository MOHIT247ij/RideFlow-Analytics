/* =====================================================================
   RIDEFLOW ANALYTICS - DATABASE SETUP SCRIPT
   Star Schema for Online Ride Booking Power BI Dashboard
   Run this entire script in SQL Server Management Studio (SSMS)
   ===================================================================== */

CREATE DATABASE RideFlowDB;
GO

USE RideFlowDB;
GO

/* =====================================================================
   1. DIMENSION TABLES
   ===================================================================== */

CREATE TABLE Dim_Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    signup_date DATE,
    city VARCHAR(50),
    customer_type VARCHAR(20)  -- New / Regular / Premium
);

CREATE TABLE Dim_Driver (
    driver_id INT PRIMARY KEY,
    driver_name VARCHAR(100),
    vehicle_type VARCHAR(20),   -- Bike / Auto / Sedan / SUV
    driver_rating DECIMAL(2,1),
    joining_date DATE
);

CREATE TABLE Dim_Location (
    location_id INT PRIMARY KEY,
    area_name VARCHAR(100),
    city VARCHAR(50),
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6)
);

CREATE TABLE Dim_Date (
    date_id INT PRIMARY KEY,
    full_date DATE,
    day_name VARCHAR(10),
    day_num INT,
    month_name VARCHAR(10),
    month_num INT,
    quarter INT,
    year INT,
    is_weekend BIT
);

CREATE TABLE Dim_Time (
    time_id INT PRIMARY KEY,
    hour_24 INT,
    time_slot VARCHAR(20)   -- Morning Peak / Afternoon / Evening Peak / Night
);

/* =====================================================================
   2. FACT TABLE
   ===================================================================== */

CREATE TABLE Fact_Rides (
    ride_id INT PRIMARY KEY IDENTITY(1,1),
    customer_id INT FOREIGN KEY REFERENCES Dim_Customer(customer_id),
    driver_id INT FOREIGN KEY REFERENCES Dim_Driver(driver_id),
    pickup_location_id INT FOREIGN KEY REFERENCES Dim_Location(location_id),
    drop_location_id INT FOREIGN KEY REFERENCES Dim_Location(location_id),
    date_id INT FOREIGN KEY REFERENCES Dim_Date(date_id),
    time_id INT FOREIGN KEY REFERENCES Dim_Time(time_id),
    distance_km DECIMAL(5,2),
    duration_min INT,
    fare_amount DECIMAL(8,2),
    payment_mode VARCHAR(20),   -- Cash / UPI / Card / Wallet
    ride_status VARCHAR(20),    -- Completed / Cancelled / No Show
    customer_rating DECIMAL(2,1)
);
GO

/* =====================================================================
   3. POPULATE Dim_Date (2 years: 2024-2025)
   ===================================================================== */

DECLARE @StartDate DATE = '2024-01-01';
DECLARE @EndDate DATE = '2025-12-31';
DECLARE @id INT = 1;

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO Dim_Date VALUES (
        @id, @StartDate, DATENAME(WEEKDAY, @StartDate), DAY(@StartDate),
        DATENAME(MONTH, @StartDate), MONTH(@StartDate), DATEPART(QUARTER, @StartDate),
        YEAR(@StartDate),
        CASE WHEN DATENAME(WEEKDAY, @StartDate) IN ('Saturday','Sunday') THEN 1 ELSE 0 END
    );
    SET @StartDate = DATEADD(DAY, 1, @StartDate);
    SET @id = @id + 1;
END
GO

/* =====================================================================
   4. POPULATE Dim_Time (24 hours -> time slots)
   ===================================================================== */

DECLARE @h INT = 0;
WHILE @h < 24
BEGIN
    INSERT INTO Dim_Time VALUES (
        @h, @h,
        CASE
            WHEN @h BETWEEN 7 AND 10 THEN 'Morning Peak'
            WHEN @h BETWEEN 11 AND 16 THEN 'Afternoon'
            WHEN @h BETWEEN 17 AND 21 THEN 'Evening Peak'
            ELSE 'Night'
        END
    );
    SET @h = @h + 1;
END
GO

/* =====================================================================
   5. POPULATE Dim_Location (10 areas across 3 cities)
   ===================================================================== */

INSERT INTO Dim_Location VALUES
(1, 'Kothrud', 'Pune', 18.5074, 73.8077),
(2, 'Hinjewadi', 'Pune', 18.5912, 73.7389),
(3, 'Viman Nagar', 'Pune', 18.5679, 73.9143),
(4, 'Andheri', 'Mumbai', 19.1197, 72.8468),
(5, 'Bandra', 'Mumbai', 19.0596, 72.8295),
(6, 'Powai', 'Mumbai', 19.1176, 72.9060),
(7, 'Koramangala', 'Bengaluru', 12.9352, 77.6245),
(8, 'Whitefield', 'Bengaluru', 12.9698, 77.7500),
(9, 'Indiranagar', 'Bengaluru', 12.9719, 77.6412),
(10, 'Baner', 'Pune', 18.5590, 73.7868);
GO

/* =====================================================================
   6. POPULATE Dim_Customer (150 customers)
   ===================================================================== */

DECLARE @c INT = 1;
DECLARE @cities TABLE (city VARCHAR(50));
INSERT INTO @cities VALUES ('Pune'),('Mumbai'),('Bengaluru');

WHILE @c <= 150
BEGIN
    INSERT INTO Dim_Customer VALUES (
        @c,
        'Customer_' + CAST(@c AS VARCHAR),
        DATEADD(DAY, -(ABS(CHECKSUM(NEWID())) % 700), '2025-12-31'),
        (SELECT TOP 1 city FROM @cities ORDER BY NEWID()),
        CASE (ABS(CHECKSUM(NEWID())) % 3)
            WHEN 0 THEN 'New' WHEN 1 THEN 'Regular' ELSE 'Premium' END
    );
    SET @c = @c + 1;
END
GO

/* =====================================================================
   7. POPULATE Dim_Driver (40 drivers)
   ===================================================================== */

DECLARE @d INT = 1;
DECLARE @vtypes TABLE (vt VARCHAR(20));
INSERT INTO @vtypes VALUES ('Bike'),('Auto'),('Sedan'),('SUV');

WHILE @d <= 40
BEGIN
    INSERT INTO Dim_Driver VALUES (
        @d,
        'Driver_' + CAST(@d AS VARCHAR),
        (SELECT TOP 1 vt FROM @vtypes ORDER BY NEWID()),
        CAST(3.5 + (ABS(CHECKSUM(NEWID())) % 15) / 10.0 AS DECIMAL(2,1)),
        DATEADD(DAY, -(ABS(CHECKSUM(NEWID())) % 900), '2025-12-31')
    );
    SET @d = @d + 1;
END
GO

/* =====================================================================
   8. POPULATE Fact_Rides (5000 rides)
   ===================================================================== */

DECLARE @r INT = 1;
DECLARE @totalDates INT = (SELECT COUNT(*) FROM Dim_Date);

WHILE @r <= 5000
BEGIN
    DECLARE @dist DECIMAL(5,2) = CAST(1 + (ABS(CHECKSUM(NEWID())) % 250) / 10.0 AS DECIMAL(5,2));
    DECLARE @status VARCHAR(20) = CASE
            WHEN (ABS(CHECKSUM(NEWID())) % 100) < 85 THEN 'Completed'
            WHEN (ABS(CHECKSUM(NEWID())) % 100) < 95 THEN 'Cancelled'
            ELSE 'No Show' END;

    INSERT INTO Fact_Rides
        (customer_id, driver_id, pickup_location_id, drop_location_id,
         date_id, time_id, distance_km, duration_min, fare_amount,
         payment_mode, ride_status, customer_rating)
    VALUES (
        1 + ABS(CHECKSUM(NEWID())) % 150,
        1 + ABS(CHECKSUM(NEWID())) % 40,
        1 + ABS(CHECKSUM(NEWID())) % 10,
        1 + ABS(CHECKSUM(NEWID())) % 10,
        1 + ABS(CHECKSUM(NEWID())) % @totalDates,
        ABS(CHECKSUM(NEWID())) % 24,
        @dist,
        5 + ABS(CHECKSUM(NEWID())) % 55,
        CASE WHEN @status = 'Completed'
             THEN CAST(30 + (@dist * (8 + (ABS(CHECKSUM(NEWID())) % 6))) AS DECIMAL(8,2))
             ELSE 0 END,
        CASE (ABS(CHECKSUM(NEWID())) % 4)
            WHEN 0 THEN 'Cash' WHEN 1 THEN 'UPI' WHEN 2 THEN 'Card' ELSE 'Wallet' END,
        @status,
        CASE WHEN @status = 'Completed'
             THEN CAST(3.0 + (ABS(CHECKSUM(NEWID())) % 21) / 10.0 AS DECIMAL(2,1))
             ELSE NULL END
    );
    SET @r = @r + 1;
END
GO

PRINT 'RideFlowDB setup complete: 150 customers, 40 drivers, 10 locations, 5000 rides.';
