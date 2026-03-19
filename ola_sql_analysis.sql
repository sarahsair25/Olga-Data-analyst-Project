-- ============================================================
-- OLA RIDES DATA ANALYTICS - SQL ANALYSIS SCRIPT
-- Dataset: Bengaluru Ola Rides | January 2024 | 49,999 Records
-- Author: Data Analytics Project
-- ============================================================

-- ============================================================
-- SECTION 0: DATABASE & TABLE SETUP
-- ============================================================

CREATE DATABASE IF NOT EXISTS ola_analytics;
USE ola_analytics;

DROP TABLE IF EXISTS ola_rides;

CREATE TABLE ola_rides (
    ride_date           DATE,
    ride_time           TIME,
    booking_id          VARCHAR(20)     PRIMARY KEY,
    booking_status      VARCHAR(50),
    customer_id         INT,
    vehicle_type        VARCHAR(50),
    pickup_location     VARCHAR(50),
    drop_location       VARCHAR(50),
    avg_vtat            DECIMAL(6,2),   -- Vehicle Time to Arrival (mins)
    avg_ctat            DECIMAL(6,2),   -- Customer Time to Arrival (mins)
    cancelled_by_customer   TINYINT,
    cancel_reason_customer  VARCHAR(100),
    cancelled_by_driver     TINYINT,
    cancel_reason_driver    VARCHAR(100),
    incomplete_ride         TINYINT,
    incomplete_ride_reason  VARCHAR(100),
    booking_value       DECIMAL(10,2),
    payment_method      VARCHAR(30),
    ride_distance       DECIMAL(6,2),
    driver_rating       DECIMAL(3,1),
    customer_rating     DECIMAL(3,1)
);

-- NOTE: Load CSV data using LOAD DATA or your ETL tool of choice
-- LOAD DATA LOCAL INFILE 'Bengaluru_Ola.csv'
-- INTO TABLE ola_rides
-- FIELDS TERMINATED BY ',' ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS
-- (ride_date, ride_time, booking_id, ...);


-- ============================================================
-- SECTION 1: OVERVIEW & BOOKING STATUS
-- ============================================================

-- 1.1 Total Bookings and Overall Summary
SELECT
    COUNT(*)                                            AS total_bookings,
    COUNT(CASE WHEN booking_status = 'Success' THEN 1 END)
                                                        AS successful_rides,
    COUNT(CASE WHEN booking_status = 'Cancelled by Driver' THEN 1 END)
                                                        AS cancelled_by_driver,
    COUNT(CASE WHEN booking_status = 'Cancelled by Customer' THEN 1 END)
                                                        AS cancelled_by_customer,
    COUNT(CASE WHEN booking_status = 'Incomplete' THEN 1 END)
                                                        AS incomplete_rides,
    ROUND(COUNT(CASE WHEN booking_status = 'Success' THEN 1 END)
        * 100.0 / COUNT(*), 2)                          AS success_rate_pct,
    ROUND(SUM(booking_value), 2)                        AS total_revenue,
    ROUND(AVG(booking_value), 2)                        AS avg_booking_value,
    ROUND(AVG(ride_distance), 2)                        AS avg_ride_distance_km
FROM ola_rides;


-- 1.2 Booking Status Breakdown (with percentages)
SELECT
    booking_status,
    COUNT(*)                                            AS total_rides,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM ola_rides), 2)
                                                        AS percentage
FROM ola_rides
GROUP BY booking_status
ORDER BY total_rides DESC;


-- ============================================================
-- SECTION 2: VEHICLE TYPE ANALYSIS
-- ============================================================

-- 2.1 Performance Metrics by Vehicle Type
SELECT
    vehicle_type,
    COUNT(*)                                            AS total_bookings,
    COUNT(CASE WHEN booking_status = 'Success' THEN 1 END)
                                                        AS successful_rides,
    ROUND(COUNT(CASE WHEN booking_status = 'Success' THEN 1 END)
        * 100.0 / COUNT(*), 2)                          AS success_rate_pct,
    ROUND(SUM(CASE WHEN booking_status = 'Success' THEN booking_value END), 2)
                                                        AS total_revenue,
    ROUND(AVG(CASE WHEN booking_status = 'Success' THEN booking_value END), 2)
                                                        AS avg_booking_value,
    ROUND(AVG(CASE WHEN booking_status = 'Success' THEN ride_distance END), 2)
                                                        AS avg_ride_distance_km,
    ROUND(AVG(driver_rating), 2)                        AS avg_driver_rating,
    ROUND(AVG(customer_rating), 2)                      AS avg_customer_rating
FROM ola_rides
GROUP BY vehicle_type
ORDER BY total_revenue DESC;


-- 2.2 Revenue Contribution % by Vehicle Type
SELECT
    vehicle_type,
    ROUND(SUM(booking_value), 2)                        AS revenue,
    ROUND(SUM(booking_value) * 100.0 /
        (SELECT SUM(booking_value) FROM ola_rides WHERE booking_status = 'Success'), 2)
                                                        AS revenue_share_pct
FROM ola_rides
WHERE booking_status = 'Success'
GROUP BY vehicle_type
ORDER BY revenue DESC;


-- ============================================================
-- SECTION 3: REVENUE & PAYMENT ANALYSIS
-- ============================================================

-- 3.1 Total Successful Booking Value
SELECT
    ROUND(SUM(booking_value), 2)                        AS total_revenue
FROM ola_rides
WHERE booking_status = 'Success';


-- 3.2 Revenue by Payment Method
SELECT
    payment_method,
    COUNT(*)                                            AS transactions,
    ROUND(SUM(booking_value), 2)                        AS total_revenue,
    ROUND(AVG(booking_value), 2)                        AS avg_transaction_value,
    ROUND(SUM(booking_value) * 100.0 /
        (SELECT SUM(booking_value) FROM ola_rides WHERE booking_status = 'Success'), 2)
                                                        AS revenue_share_pct
FROM ola_rides
WHERE booking_status = 'Success'
GROUP BY payment_method
ORDER BY total_revenue DESC;


-- 3.3 Revenue Distribution Buckets
SELECT
    CASE
        WHEN booking_value < 250  THEN 'Budget (< ₹250)'
        WHEN booking_value < 500  THEN 'Economy (₹250-500)'
        WHEN booking_value < 1000 THEN 'Standard (₹500-1000)'
        WHEN booking_value < 1500 THEN 'Premium (₹1000-1500)'
        ELSE 'Luxury (₹1500+)'
    END                                                 AS fare_segment,
    COUNT(*)                                            AS rides,
    ROUND(SUM(booking_value), 2)                        AS total_revenue,
    ROUND(AVG(booking_value), 2)                        AS avg_fare
FROM ola_rides
WHERE booking_status = 'Success'
GROUP BY fare_segment
ORDER BY avg_fare;


-- ============================================================
-- SECTION 4: CANCELLATION ANALYSIS
-- ============================================================

-- 4.1 Top Reasons for Cancellation by Customer
SELECT
    cancel_reason_customer                              AS cancellation_reason,
    COUNT(*)                                            AS total_cancellations,
    ROUND(COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM ola_rides WHERE cancelled_by_customer = 1), 2)
                                                        AS pct_of_customer_cancels
FROM ola_rides
WHERE cancelled_by_customer = 1
    AND cancel_reason_customer IS NOT NULL
    AND cancel_reason_customer != ''
GROUP BY cancel_reason_customer
ORDER BY total_cancellations DESC
LIMIT 10;


-- 4.2 Top Reasons for Cancellation by Driver
SELECT
    cancel_reason_driver                                AS cancellation_reason,
    COUNT(*)                                            AS total_cancellations,
    ROUND(COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM ola_rides WHERE cancelled_by_driver = 1), 2)
                                                        AS pct_of_driver_cancels
FROM ola_rides
WHERE cancelled_by_driver = 1
    AND cancel_reason_driver IS NOT NULL
    AND cancel_reason_driver != ''
GROUP BY cancel_reason_driver
ORDER BY total_cancellations DESC
LIMIT 10;


-- 4.3 Cancellation Rates by Vehicle Type
SELECT
    vehicle_type,
    COUNT(*)                                            AS total_bookings,
    SUM(cancelled_by_driver)                            AS driver_cancels,
    SUM(cancelled_by_customer)                          AS customer_cancels,
    ROUND(SUM(cancelled_by_driver) * 100.0 / COUNT(*), 2)
                                                        AS driver_cancel_rate_pct,
    ROUND(SUM(cancelled_by_customer) * 100.0 / COUNT(*), 2)
                                                        AS customer_cancel_rate_pct
FROM ola_rides
GROUP BY vehicle_type
ORDER BY driver_cancel_rate_pct DESC;


-- ============================================================
-- SECTION 5: RATINGS ANALYSIS
-- ============================================================

-- 5.1 Driver and Customer Ratings Summary
SELECT
    ROUND(AVG(driver_rating), 2)                        AS overall_avg_driver_rating,
    ROUND(MIN(driver_rating), 2)                        AS min_driver_rating,
    ROUND(MAX(driver_rating), 2)                        AS max_driver_rating,
    ROUND(AVG(customer_rating), 2)                      AS overall_avg_customer_rating,
    COUNT(CASE WHEN driver_rating >= 4.5 THEN 1 END)    AS excellent_driver_rides,
    COUNT(CASE WHEN driver_rating < 3.0 THEN 1 END)     AS poor_driver_rides
FROM ola_rides
WHERE booking_status = 'Success';


-- 5.2 Average Ratings by Vehicle Type
SELECT
    vehicle_type,
    ROUND(AVG(driver_rating), 2)                        AS avg_driver_rating,
    ROUND(AVG(customer_rating), 2)                      AS avg_customer_rating,
    COUNT(*)                                            AS rated_rides
FROM ola_rides
WHERE booking_status = 'Success'
    AND driver_rating IS NOT NULL
GROUP BY vehicle_type
ORDER BY avg_driver_rating DESC;


-- 5.3 Rating Distribution (Driver Ratings)
SELECT
    CASE
        WHEN driver_rating >= 4.5 THEN '4.5 - 5.0 (Excellent)'
        WHEN driver_rating >= 4.0 THEN '4.0 - 4.4 (Good)'
        WHEN driver_rating >= 3.5 THEN '3.5 - 3.9 (Average)'
        WHEN driver_rating >= 3.0 THEN '3.0 - 3.4 (Below Average)'
        ELSE 'Below 3.0 (Poor)'
    END                                                 AS rating_band,
    COUNT(*)                                            AS rides,
    ROUND(COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM ola_rides WHERE booking_status = 'Success'
         AND driver_rating IS NOT NULL), 2)             AS percentage
FROM ola_rides
WHERE booking_status = 'Success'
    AND driver_rating IS NOT NULL
GROUP BY rating_band
ORDER BY MIN(driver_rating) DESC;


-- ============================================================
-- SECTION 6: RIDE DISTANCE & VTAT/CTAT ANALYSIS
-- ============================================================

-- 6.1 Ride Distance Statistics by Vehicle Type
SELECT
    vehicle_type,
    ROUND(AVG(ride_distance), 2)                        AS avg_distance_km,
    ROUND(MIN(ride_distance), 2)                        AS min_distance_km,
    ROUND(MAX(ride_distance), 2)                        AS max_distance_km,
    COUNT(CASE WHEN ride_distance > 40 THEN 1 END)      AS long_distance_rides,
    COUNT(CASE WHEN ride_distance < 5  THEN 1 END)      AS short_distance_rides
FROM ola_rides
WHERE booking_status = 'Success'
GROUP BY vehicle_type
ORDER BY avg_distance_km DESC;


-- 6.2 Average Arrival Times (VTAT & CTAT) by Vehicle Type
SELECT
    vehicle_type,
    ROUND(AVG(avg_vtat), 2)                             AS avg_vtat_mins,
    ROUND(AVG(avg_ctat), 2)                             AS avg_ctat_mins,
    COUNT(*)                                            AS rides_measured
FROM ola_rides
WHERE booking_status = 'Success'
    AND avg_vtat IS NOT NULL
GROUP BY vehicle_type
ORDER BY avg_vtat_mins;


-- ============================================================
-- SECTION 7: CUSTOMER ANALYSIS
-- ============================================================

-- 7.1 Top 5 Customers by Total Booking Value
SELECT
    customer_id,
    COUNT(*)                                            AS total_bookings,
    COUNT(CASE WHEN booking_status = 'Success' THEN 1 END)
                                                        AS successful_rides,
    ROUND(SUM(booking_value), 2)                        AS total_spend,
    ROUND(AVG(booking_value), 2)                        AS avg_spend_per_ride,
    ROUND(AVG(customer_rating), 2)                      AS avg_rating_given
FROM ola_rides
GROUP BY customer_id
ORDER BY total_spend DESC
LIMIT 5;


-- 7.2 Customer Ride Frequency Segments
SELECT
    ride_frequency_segment,
    COUNT(*)                                            AS customers,
    ROUND(AVG(total_spend), 2)                          AS avg_spend
FROM (
    SELECT
        customer_id,
        COUNT(*)                                        AS total_bookings,
        ROUND(SUM(booking_value), 2)                    AS total_spend,
        CASE
            WHEN COUNT(*) = 1  THEN 'One-time'
            WHEN COUNT(*) <= 3 THEN 'Occasional (2-3 rides)'
            WHEN COUNT(*) <= 6 THEN 'Regular (4-6 rides)'
            ELSE 'Frequent (7+ rides)'
        END                                             AS ride_frequency_segment
    FROM ola_rides
    GROUP BY customer_id
) sub
GROUP BY ride_frequency_segment
ORDER BY customers DESC;


-- ============================================================
-- SECTION 8: TIME-BASED ANALYSIS
-- ============================================================

-- 8.1 Daily Booking Trend (January 2024)
SELECT
    ride_date,
    COUNT(*)                                            AS total_bookings,
    COUNT(CASE WHEN booking_status = 'Success' THEN 1 END)
                                                        AS successful_rides,
    ROUND(SUM(booking_value), 2)                        AS daily_revenue
FROM ola_rides
GROUP BY ride_date
ORDER BY ride_date;


-- 8.2 Hourly Booking Pattern
SELECT
    HOUR(ride_time)                                     AS hour_of_day,
    COUNT(*)                                            AS total_bookings,
    COUNT(CASE WHEN booking_status = 'Success' THEN 1 END)
                                                        AS successful_rides,
    ROUND(AVG(booking_value), 2)                        AS avg_booking_value
FROM ola_rides
GROUP BY hour_of_day
ORDER BY hour_of_day;


-- 8.3 Peak vs Off-Peak Revenue
SELECT
    CASE
        WHEN HOUR(ride_time) BETWEEN 6  AND 9  THEN 'Morning Peak (6-9 AM)'
        WHEN HOUR(ride_time) BETWEEN 10 AND 16 THEN 'Daytime (10 AM-4 PM)'
        WHEN HOUR(ride_time) BETWEEN 17 AND 20 THEN 'Evening Peak (5-8 PM)'
        ELSE 'Off-Peak (Night)'
    END                                                 AS time_segment,
    COUNT(*)                                            AS bookings,
    ROUND(SUM(booking_value), 2)                        AS revenue,
    ROUND(AVG(booking_value), 2)                        AS avg_fare
FROM ola_rides
WHERE booking_status = 'Success'
GROUP BY time_segment
ORDER BY revenue DESC;


-- ============================================================
-- SECTION 9: INCOMPLETE RIDES ANALYSIS
-- ============================================================

-- 9.1 Incomplete Rides Reasons
SELECT
    incomplete_ride_reason,
    COUNT(*)                                            AS total_incidents,
    ROUND(COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM ola_rides WHERE incomplete_ride = 1), 2)
                                                        AS percentage
FROM ola_rides
WHERE incomplete_ride = 1
    AND incomplete_ride_reason IS NOT NULL
    AND incomplete_ride_reason != ''
GROUP BY incomplete_ride_reason
ORDER BY total_incidents DESC;


-- 9.2 Incomplete Rides by Vehicle Type
SELECT
    vehicle_type,
    COUNT(*)                                            AS total_bookings,
    SUM(incomplete_ride)                                AS incomplete_rides,
    ROUND(SUM(incomplete_ride) * 100.0 / COUNT(*), 2)  AS incomplete_rate_pct
FROM ola_rides
GROUP BY vehicle_type
ORDER BY incomplete_rate_pct DESC;


-- ============================================================
-- END OF ANALYSIS
-- ============================================================
